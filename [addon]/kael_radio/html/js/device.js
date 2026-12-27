// Device shell: open/close, screen routing, boot, toast, status bar and dragging.

import { state, set, subscribe, patchSettings } from './store.js';
import { post } from './nui.js';
import { t } from './i18n.js';
import { sfx } from './audio.js';
import * as roster from './roster.js';
import { $, clamp } from './util.js';

const device = $('#device');
const crumb = $('#crumb');
const crumbTitle = $('#crumb-title');
const signal = $('#signal');
const linkState = $('#link-state');
const clock = $('#clock');
const ledTx = $('#led-tx');
const ledRx = $('#led-rx');
const battery = $('#battery');
const lockout = $('#lockout');
const toastEl = $('#toast');
const boot = $('#boot');
const bootStatus = $('#boot-status');
const bootSerial = $('#boot-serial');

const BASE_WIDTH = 300;
const BASE_HEIGHT = 752;
const TITLES = { channels: 'ui.channels', keypad: 'ui.keypad', members: 'ui.members', settings: 'ui.settings' };
const screens = new Map();

/* ---------------- Screens ---------------- */

export function registerScreen(name, api = {}) {
    screens.set(name, { el: $(`[data-screen="${name}"]`), ...api });
}

export function go(name) {
    const target = screens.get(name);
    if (!target) return;
    screens.forEach((screen, key) => { screen.el.hidden = key !== name; });
    crumb.hidden = name === 'home';
    crumbTitle.textContent = t(TITLES[name] ?? '', name.toUpperCase());
    set({ screen: name, moving: name === 'settings' && state.moving });
    target.onShow?.();
}

/* ---------------- State from Lua ---------------- */

/** Applies a Lua state patch; the tuned frequency follows the connected channel. */
export function applyState(patch) {
    const next = { ...patch };
    if ('channel' in patch || 'connected' in patch) {
        const connected = patch.connected ?? state.connected;
        const channel = patch.channel ?? state.channel;
        if (connected && channel) next.tuned = channel;
    }
    set(next);
}

/* ---------------- Open / close ---------------- */

let bootTimers = [];
let clockTimer = 0;

function stopBoot() {
    bootTimers.forEach(clearTimeout);
    bootTimers = [];
    boot.hidden = true;
    boot.classList.remove('is-running', 'is-leaving');
}

function runBoot() {
    stopBoot();
    const duration = Number(state.config.bootDuration) || 1100;
    boot.style.setProperty('--boot-duration', `${duration}ms`);
    bootStatus.textContent = t('ui.booting');
    bootSerial.textContent = state.serial ? `${t('ui.serial')} ${state.serial}` : '';
    boot.hidden = false;
    void boot.offsetWidth; // restart the progress animation
    boot.classList.add('is-running');

    const steps = [[0.35, 'ui.secure_link'], [0.7, 'ui.calibrating'], [0.95, 'ui.ready']];
    bootTimers = steps.map(([at, key]) => setTimeout(() => { bootStatus.textContent = t(key); }, duration * at));
    bootTimers.push(setTimeout(() => { boot.classList.add('is-leaving'); sfx.connect(); }, duration + 80));
    bootTimers.push(setTimeout(stopBoot, duration + 300));
}

function localTime() {
    const now = new Date();
    return `${String(now.getHours()).padStart(2, '0')}:${String(now.getMinutes()).padStart(2, '0')}`;
}

function startLocalClock() {
    clearInterval(clockTimer);
    if (state.config.clock !== 'local') return;
    clock.textContent = localTime();
    clockTimer = setInterval(() => {
        const now = localTime();
        if (clock.textContent !== now) clock.textContent = now;
    }, 1000);
}

export function open({ state: snapshot = {}, boot: withBoot = false } = {}) {
    applyState({ serial: null, ...snapshot });
    if (!state.connected) set({ tuned: state.recent[0] ?? state.tuned });
    set({ open: true, justConnected: false });
    go('home');

    device.classList.add('is-open');
    device.setAttribute('aria-hidden', 'false');
    startLocalClock();
    if (withBoot) runBoot();
    else sfx.tune();
}

/** @param {boolean} fromLua true when Lua already closed (no callback needed) */
export function close(fromLua = false) {
    if (!state.open) return;
    set({ open: false, moving: false, joining: false });

    device.classList.remove('is-open', 'is-dragging');
    device.setAttribute('aria-hidden', 'true');
    document.activeElement?.blur();
    clearInterval(clockTimer);
    stopBoot();
    hideToast();

    if (!fromLua) post('close');
}

/* ---------------- Toast ---------------- */

let toastTimer = 0;
const TOAST_ICONS = { error: 'alert', warning: 'alert', success: 'check', info: 'info' };

function hideToast() {
    clearTimeout(toastTimer);
    toastEl.hidden = true;
}

export function toast(text, kind = 'info', duration = 4000) {
    if (!state.open || !text) return;
    toastEl.dataset.kind = kind;
    toastEl.querySelector('.toast__text').textContent = text;
    toastEl.querySelector('use').setAttribute('href', `#i-${TOAST_ICONS[kind] ?? 'info'}`);
    toastEl.hidden = false;
    toastEl.style.animation = 'none';
    void toastEl.offsetWidth;
    toastEl.style.animation = '';
    clearTimeout(toastTimer);
    toastTimer = setTimeout(hideToast, duration);
}

/* ---------------- Status bar ---------------- */

let wasJammed = false;
subscribe(['connected', 'jammed'], ({ connected, jammed }) => {
    const isJammed = connected && jammed;
    signal.dataset.bars = !connected ? '0' : isJammed ? '1' : '4';
    signal.classList.toggle('is-jammed', isJammed);
    linkState.textContent = t(isJammed ? 'ui.jammed' : connected ? 'ui.linked' : 'ui.standby');
    linkState.classList.toggle('is-linked', connected && !isJammed);
    linkState.classList.toggle('is-jammed', isJammed);
    if (isJammed && !wasJammed && state.open) sfx.alert();
    wasJammed = isJammed;
});

subscribe(['time'], ({ time, config }) => {
    if (config.clock !== 'local') clock.textContent = time;
});

subscribe(['battery', 'batteryEnabled'], ({ battery: level, batteryEnabled }) => {
    const value = clamp(Number(level) || 0, 0, 100);
    battery.classList.toggle('is-off', !batteryEnabled);
    battery.classList.toggle('is-low', value <= 20);
    battery.style.setProperty('--level', `${Math.max(8, value)}%`);
    battery.title = `${value}%`;
    lockout.hidden = !(batteryEnabled && value <= 0);
});

/* ---------------- Layout (theme, scale, position) ---------------- */

function scale() {
    return ((Number(state.settings.radioScale) || 50) * 2) / 100;
}

function clampPosition(x, y) {
    const s = scale();
    return {
        x: clamp(x, 0, Math.max(0, window.innerWidth - BASE_WIDTH * s)),
        y: clamp(y, 0, Math.max(0, window.innerHeight - BASE_HEIGHT * s)),
    };
}

function placeDevice(pos) {
    device.style.right = `${pos.x}px`;
    device.style.bottom = `${pos.y}px`;
}

subscribe(['settings'], ({ settings }) => {
    document.body.dataset.theme = settings.theme || 'cyan';
    device.style.setProperty('--scale', scale());
    if (!device.classList.contains('is-dragging')) {
        placeDevice(clampPosition(settings.radioPos?.x ?? 10, settings.radioPos?.y ?? 15));
    }
});

subscribe(['moving'], ({ moving }) => device.classList.toggle('is-moving', moving));

device.addEventListener('mousedown', (event) => {
    if (!state.moving || event.button !== 0) return;
    event.preventDefault();

    const origin = { mouseX: event.clientX, mouseY: event.clientY, ...clampPosition(state.settings.radioPos?.x ?? 10, state.settings.radioPos?.y ?? 15) };
    let pos = { x: origin.x, y: origin.y };
    let frame = 0;
    device.classList.add('is-dragging');

    const move = (e) => {
        pos = clampPosition(origin.x - (e.clientX - origin.mouseX), origin.y - (e.clientY - origin.mouseY));
        if (!frame) frame = requestAnimationFrame(() => { frame = 0; placeDevice(pos); });
    };
    const up = () => {
        window.removeEventListener('mousemove', move);
        window.removeEventListener('mouseup', up);
        cancelAnimationFrame(frame);
        placeDevice(pos);
        device.classList.remove('is-dragging');
        patchSettings({ radioPos: pos });
    };
    window.addEventListener('mousemove', move);
    window.addEventListener('mouseup', up);
});

/* ---------------- TX / RX indicators (real voice state) ---------------- */

let wasTransmitting = false;

function refreshTransmit() {
    const transmitting = roster.isTalking(state.selfId);
    const receiving = roster.talkers().some((member) => member.id !== state.selfId);
    ledTx.classList.toggle('is-on', transmitting);
    ledRx.classList.toggle('is-on', receiving);
    device.classList.toggle('is-transmitting', transmitting);
    if (transmitting !== wasTransmitting) {
        if (state.open) (transmitting ? sfx.pttOn : sfx.pttOff)();
        wasTransmitting = transmitting;
    }
}

roster.onChange((type) => {
    if (type === 'talking' || type === 'reset' || type === 'remove') refreshTransmit();
});

/* ---------------- Controls ---------------- */

$('#btn-power').addEventListener('click', () => close());
$('#btn-back').addEventListener('click', () => go('home'));
$('#btn-home').addEventListener('click', () => go('home'));

window.addEventListener('keydown', (event) => {
    if (event.key === 'Escape' && state.open) close();
});

// Tactile click for every enabled button press.
document.addEventListener('pointerdown', (event) => {
    const button = event.target.closest('button');
    if (button && !button.disabled && state.open) sfx.click();
});

window.addEventListener('resize', () => {
    if (state.settings.radioPos) placeDevice(clampPosition(state.settings.radioPos.x, state.settings.radioPos.y));
});
