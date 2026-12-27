// Minimal keyed state store: subscribers run only when a key they watch changes.

import { post } from './nui.js';

export const state = {
    // from Lua
    config: { frequency: { min: 1, max: 500, decimals: 2 }, volume: { min: 0, max: 100 }, channels: {}, presets: [] },
    selfId: 0,
    connected: false,
    channel: 0,
    jammed: false,
    volume: 30,
    battery: 100,
    batteryEnabled: false,
    serial: null,
    favourites: { auto: [], user: [] },
    recent: [],
    settings: {},
    name: '',
    street: '',
    time: '00:00',
    // local UI
    open: false,
    screen: 'home',
    tuned: 1,
    joining: false,
    justConnected: false,
    moving: false,
};

const subscribers = new Map();

/** @param {string[]} keys @param {(state: object) => void} fn */
export function subscribe(keys, fn) {
    for (const key of keys) {
        if (!subscribers.has(key)) subscribers.set(key, new Set());
        subscribers.get(key).add(fn);
    }
}

/** Applies a patch and notifies each affected subscriber once. Objects always count as changed. */
export function set(patch) {
    const pending = new Set();
    for (const [key, value] of Object.entries(patch)) {
        if (state[key] === value && (value === null || typeof value !== 'object')) continue;
        state[key] = value;
        subscribers.get(key)?.forEach((fn) => pending.add(fn));
    }
    pending.forEach((fn) => fn(state));
}

/**
 * Updates player settings locally; persists to Lua unless `persist` is false
 * (used for live slider / drag previews that save on release).
 */
export function patchSettings(patch, persist = true) {
    set({ settings: { ...state.settings, ...patch } });
    if (persist) post('settings', patch);
}
