// Roster HUD shown while connected. Rows are updated individually:
// a talking change only toggles one row's class.

import { state, subscribe, patchSettings } from './store.js';
import { t } from './i18n.js';
import * as roster from './roster.js';
import { $, el, clamp, formatFreq } from './util.js';

const hud = $('#hud');
const list = $('#hud-list');
const count = $('#hud-count');
const freq = $('#hud-freq');
const rows = new Map();

function makeRow(member) {
    const row = el('li', 'hud-row');
    row.classList.toggle('is-self', member.id === state.selfId);
    row.classList.toggle('is-tx', member.talking);
    row.append(
        el('span', 'hud-row__id', `[${member.id}]`),
        el('span', 'hud-row__name', member.name),
        el('span', 'hud-row__tx', t('ui.tx')),
    );
    const wave = el('span', 'wave');
    wave.innerHTML = '<i></i><i></i><i></i>';
    row.append(wave, el('span', 'led'));
    rows.set(member.id, row);
    return row;
}

function render() {
    rows.clear();
    const fragment = document.createDocumentFragment();
    roster.all().forEach((member) => fragment.append(makeRow(member)));
    list.replaceChildren(fragment);
}

function isVisible() {
    const mode = state.config.hud ?? 'default';
    if (mode === 'never' || !state.connected || roster.size() === 0) return false;
    if (mode === 'always' || state.settings.showHud !== false) return true;
    return state.open && (state.screen === 'members' || state.screen === 'settings');
}

function refresh() {
    count.textContent = roster.size();
    freq.textContent = state.connected ? formatFreq(state.channel) : '';
    hud.hidden = !isVisible();
    hud.classList.toggle('is-interactive', state.open);
}

function layout() {
    const { hudPos, hudScale } = state.settings;
    hud.style.setProperty('--scale', ((Number(hudScale) || 50) * 2) / 100);
    if (!hud.classList.contains('is-dragging')) {
        hud.style.right = `${hudPos?.x ?? 15}px`;
        hud.style.top = `${hudPos?.y ?? 40}px`;
    }
}

roster.onChange((type, member) => {
    switch (type) {
        case 'reset': render(); break;
        case 'add': list.append(makeRow(member)); break;
        case 'remove': rows.get(member.id)?.remove(); rows.delete(member.id); break;
        case 'update': {
            const name = rows.get(member.id)?.querySelector('.hud-row__name');
            if (name) name.textContent = member.name;
            return;
        }
        case 'talking': rows.get(member.id)?.classList.toggle('is-tx', member.talking); return;
    }
    refresh();
});

subscribe(['connected', 'channel', 'open', 'screen', 'config', 'settings'], refresh);
subscribe(['settings'], layout);

// Drag while the radio is open (the page only has focus then).
hud.addEventListener('mousedown', (event) => {
    if (!state.open || event.button !== 0) return;
    event.preventDefault();

    const start = { mouseX: event.clientX, mouseY: event.clientY, x: state.settings.hudPos?.x ?? 15, y: state.settings.hudPos?.y ?? 40 };
    let pos = { x: start.x, y: start.y };
    let frame = 0;
    hud.classList.add('is-dragging');

    const move = (e) => {
        pos = {
            x: clamp(start.x - (e.clientX - start.mouseX), 0, window.innerWidth - 60),
            y: clamp(start.y + (e.clientY - start.mouseY), 0, window.innerHeight - 30),
        };
        if (!frame) frame = requestAnimationFrame(() => {
            frame = 0;
            hud.style.right = `${pos.x}px`;
            hud.style.top = `${pos.y}px`;
        });
    };
    const up = () => {
        window.removeEventListener('mousemove', move);
        window.removeEventListener('mouseup', up);
        cancelAnimationFrame(frame);
        hud.classList.remove('is-dragging');
        patchSettings({ hudPos: pos });
    };
    window.addEventListener('mousemove', move);
    window.addEventListener('mouseup', up);
});
