// Members screen: channel roster with per-row TX state and local mute.

import { state, subscribe, patchSettings } from '../store.js';
import { post } from '../nui.js';
import { t } from '../i18n.js';
import * as roster from '../roster.js';
import { $, el, icon } from '../util.js';
import { registerScreen } from '../device.js';

export function init() {
    const list = $('#member-list');
    const empty = $('#members-empty');
    const count = $('#members-count');
    const hudButton = $('#btn-hud');
    const rows = new Map();
    let muted = new Set();

    function setMuted(ids) {
        muted = new Set((Array.isArray(ids) ? ids : []).map(Number));
        rows.forEach((row, id) => paintMute(row, id));
    }

    function paintMute(row, id) {
        const button = row.querySelector('.mute-btn');
        const isMuted = muted.has(id);
        button.classList.toggle('is-muted', isMuted);
        button.title = t(isMuted ? 'ui.unmute_unit' : 'ui.mute_unit');
        button.querySelector('use').setAttribute('href', isMuted ? '#i-mic-off' : '#i-mic');
    }

    function makeRow(member) {
        const self = member.id === state.selfId;
        const row = el('li', `row member-row${self ? ' is-self' : ''}${member.talking ? ' is-tx' : ''}`);
        row.dataset.id = member.id;

        const wave = el('span', 'wave');
        wave.innerHTML = '<i></i><i></i><i></i>';
        const button = el('button', 'icon-btn mute-btn');
        button.innerHTML = icon('mic');
        button.disabled = self;

        row.append(el('span', 'led'), wave, el('span', 'member-row__name', member.name), el('span', 'tx-tag', t('ui.tx')), button);
        rows.set(member.id, row);
        paintMute(row, member.id);
        return row;
    }

    function refreshCount() {
        count.textContent = roster.size();
        empty.hidden = roster.size() > 0;
    }

    function render() {
        rows.clear();
        const fragment = document.createDocumentFragment();
        roster.all().forEach((member) => fragment.append(makeRow(member)));
        list.replaceChildren(fragment);
        refreshCount();
    }

    roster.onChange((type, member) => {
        switch (type) {
            case 'reset': render(); break;
            case 'add': list.append(makeRow(member)); refreshCount(); break;
            case 'remove': rows.get(member.id)?.remove(); rows.delete(member.id); refreshCount(); break;
            case 'update': {
                const name = rows.get(member.id)?.querySelector('.member-row__name');
                if (name) name.textContent = member.name;
                break;
            }
            case 'talking': rows.get(member.id)?.classList.toggle('is-tx', member.talking); break;
        }
    });

    registerScreen('members', {
        onShow: async () => {
            const result = await post('getMuted');
            if (result?.ok) setMuted(result.muted);
        },
    });

    list.addEventListener('click', async (event) => {
        const button = event.target.closest('.mute-btn');
        if (!button || button.disabled) return;
        const result = await post('toggleMutePlayer', { id: Number(button.closest('[data-id]').dataset.id) });
        if (result?.ok) setMuted(result.muted);
    });

    subscribe(['settings', 'config'], ({ settings, config }) => {
        const on = settings.showHud !== false;
        hudButton.hidden = (config.hud ?? 'default') !== 'default';
        hudButton.classList.toggle('is-on', on);
        hudButton.querySelector('use').setAttribute('href', on ? '#i-eye-off' : '#i-eye');
        $('#hud-toggle-text').textContent = t(on ? 'ui.hide_hud' : 'ui.show_hud');
    });

    hudButton.addEventListener('click', () => patchSettings({ showHud: state.settings.showHud === false }));
}
