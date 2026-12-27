// Keypad screen: direct frequency entry (mouse or keyboard) and presets.

import { state, subscribe } from '../store.js';
import { sfx } from '../audio.js';
import { $, el, icon, decimals, formatFreq, validFrequency } from '../util.js';
import { registerScreen } from '../device.js';
import { join } from '../actions.js';

export function init() {
    const value = $('#entry-value');
    const tune = $('#btn-tune');
    const presets = $('#presets');
    let entry = '';

    function render() {
        value.textContent = entry || '000.00';
        value.classList.toggle('is-empty', !entry);
        tune.disabled = state.joining || validFrequency(entry) == null;
    }

    function press(key) {
        if (key === 'clear') entry = '';
        else if (key === 'back') entry = entry.slice(0, -1);
        else if (key === '.') {
            if (!entry.includes('.')) entry = (entry || '0') + '.';
        } else {
            const [int, frac] = entry.split('.');
            if (frac !== undefined ? frac.length >= decimals() : int.length >= 3) return;
            const next = entry + key;
            if (Number(next) > state.config.frequency.max) return;
            entry = next;
        }
        render();
    }

    async function submit() {
        if (tune.disabled) return;
        if (await join(Number(entry))) entry = '';
        render();
    }

    registerScreen('keypad', { onShow: () => { entry = ''; render(); } });
    subscribe(['joining'], render);

    subscribe(['config'], ({ config }) => {
        const fragment = document.createDocumentFragment();
        (config.presets ?? []).slice(0, 4).forEach((preset) => {
            const button = el('button', 'hw-btn preset');
            button.dataset.freq = preset.frequency;
            button.innerHTML = icon(preset.icon || 'tower');
            button.append(el('span', null, `${preset.label ?? ''} ${formatFreq(preset.frequency)}`.trim()));
            fragment.append(button);
        });
        presets.replaceChildren(fragment);
        presets.hidden = !presets.children.length;
    });

    presets.addEventListener('click', (event) => {
        const button = event.target.closest('[data-freq]');
        if (!button) return;
        sfx.tune();
        entry = formatFreq(button.dataset.freq);
        render();
    });

    $('#keypad').addEventListener('click', (event) => {
        const key = event.target.closest('[data-key]')?.dataset.key;
        if (key) press(key);
    });
    $('#btn-backspace').addEventListener('click', () => press('back'));
    tune.addEventListener('click', submit);

    window.addEventListener('keydown', (event) => {
        if (!state.open || state.screen !== 'keypad' || event.target.tagName === 'INPUT') return;
        if (/^[0-9]$/.test(event.key) || event.key === '.') press(event.key);
        else if (event.key === 'Backspace') press('back');
        else if (event.key === 'Delete') press('clear');
        else if (event.key === 'Enter') submit();
    });
}
