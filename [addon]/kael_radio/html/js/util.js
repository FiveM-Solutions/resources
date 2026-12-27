// Formatting and small DOM helpers shared by every view.

import { state } from './store.js';

export const $ = (selector, root = document) => root.querySelector(selector);

export function decimals() {
    return state.config.frequency?.decimals ?? 2;
}

export function round(value) {
    const factor = 10 ** decimals();
    return Math.round(Number(value) * factor) / factor;
}

export function clamp(value, min, max) {
    return Math.min(max, Math.max(min, value));
}

/** Frequency inside the configured band, or null. */
export function validFrequency(value) {
    const freq = round(value);
    const { min, max } = state.config.frequency;
    return Number.isFinite(freq) && freq >= min && freq <= max ? freq : null;
}

/** "1.00" */
export function formatFreq(value) {
    return Number(value).toFixed(decimals());
}

/** Zero-padded for the segment display: "001.00" */
export function formatSegment(value) {
    const [int, frac] = formatFreq(value).split('.');
    return `${int.padStart(3, '0')}${frac ? `.${frac}` : ''}`;
}

/** Channel config entry: exact frequency first, then its integer channel. */
export function channelInfo(freq) {
    const channels = state.config.channels || {};
    return channels[String(round(freq))] ?? channels[String(Math.floor(freq))] ?? null;
}

export function icon(name, className = 'icon') {
    return `<svg class="${className}"><use href="#i-${name}"/></svg>`;
}

/** Creates an element with an optional class and text. */
export function el(tag, className, text) {
    const node = document.createElement(tag);
    if (className) node.className = className;
    if (text != null) node.textContent = text;
    return node;
}

/** Keeps a range input's filled track in sync with its value. */
export function paintRange(input) {
    const min = Number(input.min) || 0;
    const max = Number(input.max) || 100;
    input.style.setProperty('--fill', `${((Number(input.value) - min) / (max - min)) * 100}%`);
}
