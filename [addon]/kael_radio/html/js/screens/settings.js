// Settings screen: accent, callsign, scale, toggles.

import { state, set, subscribe, patchSettings } from '../store.js';
import { post } from '../nui.js';
import { t } from '../i18n.js';
import { $, paintRange } from '../util.js';
import { registerScreen } from '../device.js';

export function init() {
    const screen = $('[data-screen="settings"]');
    const form = $('#callsign-form');
    const input = $('#callsign-input');
    const submit = $('#callsign-submit');
    const radioScale = $('#radio-scale');
    const hudScale = $('#hud-scale');
    let savedTimer = 0;

    registerScreen('settings', {
        onShow: () => { input.value = state.settings.name ?? ''; },
    });

    /* ----- Render ----- */

    subscribe(['settings', 'moving', 'config', 'serial'], ({ settings, moving, config, serial }) => {
        const theme = settings.theme || 'cyan';
        screen.querySelectorAll('[data-theme-id]').forEach((swatch) => {
            swatch.classList.toggle('is-active', swatch.dataset.themeId === theme);
        });
        $('#theme-name').textContent = theme.toUpperCase();

        for (const [range, key, label] of [[radioScale, 'radioScale', '#radio-scale-text'], [hudScale, 'hudScale', '#hud-scale-text']]) {
            if (document.activeElement !== range) range.value = settings[key] ?? 50;
            $(label).textContent = `${range.value}%`;
            paintRange(range);
        }

        screen.querySelectorAll('[data-toggle]').forEach((toggle) => {
            const key = toggle.dataset.toggle;
            toggle.classList.toggle('is-on', key === 'move' ? moving : key === 'uiSounds' ? settings.uiSounds !== false : settings[key] === true);
        });
        screen.querySelector('[data-toggle="walk"]').hidden = config.allowWalking === false;
        $('#serial').textContent = serial || '----';
    });

    /* ----- Controls ----- */

    $('#swatches').addEventListener('click', (event) => {
        const swatch = event.target.closest('[data-theme-id]');
        if (swatch) patchSettings({ theme: swatch.dataset.themeId });
    });

    form.addEventListener('submit', (event) => {
        event.preventDefault();
        post('setName', { name: input.value });
        input.blur();
        submit.textContent = t('ui.saved');
        clearTimeout(savedTimer);
        savedTimer = setTimeout(() => { submit.textContent = t('ui.set'); }, 1200);
    });

    // Walk mode keeps game input; drop it while typing so keys do not move the ped.
    input.addEventListener('focus', () => post('inputFocus', { state: true }));
    input.addEventListener('blur', () => post('inputFocus', { state: false }));

    for (const [range, key] of [[radioScale, 'radioScale'], [hudScale, 'hudScale']]) {
        range.addEventListener('input', () => patchSettings({ [key]: Number(range.value) }, false));
        range.addEventListener('change', () => { patchSettings({ [key]: Number(range.value) }); range.blur(); });
    }

    screen.querySelector('.toggles').addEventListener('click', (event) => {
        const key = event.target.closest('[data-toggle]')?.dataset.toggle;
        if (!key) return;
        if (key === 'move') set({ moving: !state.moving });
        else if (key === 'uiSounds') patchSettings({ uiSounds: state.settings.uiSounds === false });
        else patchSettings({ [key]: state.settings[key] !== true });
    });
}
