// Home screen: frequency readout, TX/RX activity, connect, volume, soft keys.

import { state, set, subscribe } from '../store.js';
import { post } from '../nui.js';
import { t } from '../i18n.js';
import { sfx } from '../audio.js';
import * as roster from '../roster.js';
import { $, clamp, round, formatSegment, channelInfo, paintRange, formatFreq, icon, el } from '../util.js';
import { registerScreen, go } from '../device.js';
import { join, leave } from '../actions.js';

export function init() {
    registerScreen('home');

    const freqValue = $('#freq-value');
    const freqLabel = $('#freq-label');
    const onair = $('.onair');
    const onairLed = $('#onair-led');
    const onairText = $('#onair-text');
    const favButton = $('#btn-fav');
    const connect = $('#btn-connect');
    const connectText = $('#connect-text');
    const connectIcon = connect.querySelector('use');
    const activity = $('#activity');
    const activityTag = $('#activity-tag');
    const activityName = $('#activity-name');
    const volume = $('#volume');
    const volumeText = $('#volume-text');
    const mute = $('#btn-mute');
    const membersKey = $('#softkey-members');
    const homePresets = $('#home-presets');
    let adjustingVolume = false;

    /* ----- Frequency + connection ----- */

    function renderFrequency() {
        const { tuned, connected, channel, jammed, favourites, joining, justConnected } = state;
        const info = channelInfo(tuned);

        freqValue.textContent = formatSegment(tuned);
        freqLabel.textContent = info?.label ?? '';
        freqLabel.classList.toggle('is-restricted', !!info?.restricted);

        onair.classList.toggle('is-on', connected && !jammed);
        onair.classList.toggle('is-jammed', connected && jammed);
        onairLed.classList.toggle('is-on', connected);
        onairLed.classList.toggle('is-blink', connected);
        onairText.textContent = t(!connected ? 'ui.standby' : jammed ? 'ui.jammed' : 'ui.on_air');

        const locked = (favourites.auto ?? []).includes(tuned);
        const favourite = locked || (favourites.user ?? []).includes(tuned);
        favButton.classList.toggle('is-locked', locked);
        favButton.classList.toggle('is-fav', favourite && !locked);
        favButton.title = t(favourite ? 'ui.favourite_remove' : 'ui.favourite_add');

        const onTuned = connected && tuned === channel;
        let mode = 'connect';
        if (joining) mode = 'busy';
        else if (justConnected && onTuned) mode = 'done';
        else if (onTuned) mode = 'disconnect';
        else if (connected) mode = 'switch';

        connect.classList.toggle('hw-btn--primary', mode !== 'disconnect');
        connect.classList.toggle('hw-btn--danger', mode === 'disconnect');
        connect.classList.toggle('is-busy', mode === 'busy');
        connect.classList.toggle('is-done', mode === 'done');
        connectText.textContent = t({
            connect: 'ui.connect', switch: 'ui.switch', disconnect: 'ui.disconnect', busy: 'ui.connecting', done: 'ui.connected',
        }[mode]);
        connectIcon.setAttribute('href', mode === 'disconnect' ? '#i-power' : mode === 'done' ? '#i-check' : '#i-tower');

        membersKey.disabled = !connected;
    }

    subscribe(['tuned', 'connected', 'channel', 'jammed', 'favourites', 'joining', 'justConnected', 'config'], renderFrequency);

    $('.stepper').addEventListener('click', (event) => {
        const step = Number(event.target.closest('[data-step]')?.dataset.step);
        if (!step) return;
        const { min, max } = state.config.frequency;
        sfx.tune();
        set({ tuned: clamp(round(state.tuned + step), min, max) });
    });

    favButton.addEventListener('click', () => {
        const { tuned, favourites } = state;
        if ((favourites.auto ?? []).includes(tuned)) return;
        post('favourite', { channel: tuned, state: !(favourites.user ?? []).includes(tuned) });
    });

    connect.addEventListener('click', () => {
        if (state.joining) return;
        if (state.connected && state.tuned === state.channel) leave();
        else join(state.tuned);
    });

    /* ----- TX / RX activity (real voice state) ----- */

    function renderActivity() {
        const self = roster.isTalking(state.selfId);
        const others = roster.talkers().filter((member) => member.id !== state.selfId);

        activity.classList.toggle('is-tx', state.connected && (self || others.length > 0));
        activity.classList.toggle('is-self', state.connected && self);

        if (!state.connected) {
            activityTag.textContent = '';
            activityName.textContent = t('ui.no_carrier');
        } else if (self) {
            activityTag.textContent = t('ui.tx');
            activityName.textContent = state.name;
        } else if (others.length) {
            activityTag.textContent = t('ui.rx');
            activityName.textContent = others[0].name + (others.length > 1 ? ` +${others.length - 1}` : '');
        } else {
            activityTag.textContent = '';
            activityName.textContent = t('ui.channel_clear');
        }
    }

    roster.onChange(renderActivity);
    subscribe(['connected', 'name'], renderActivity);

    /* ----- Volume ----- */

    function renderVolume() {
        const value = Number(state.volume) || 0;
        if (!adjustingVolume) volume.value = value;
        volumeText.textContent = `${volume.value}%`;
        paintRange(volume);
        mute.classList.toggle('is-muted', value === 0);
        mute.querySelector('use').setAttribute('href', value === 0 ? '#i-volume-off' : value > 50 ? '#i-volume' : '#i-volume-low');
    }

    subscribe(['volume'], renderVolume);
    subscribe(['config'], ({ config }) => {
        volume.min = config.volume?.min ?? 0;
        volume.max = config.volume?.max ?? 100;
        renderVolume();
    });

    volume.addEventListener('input', () => {
        adjustingVolume = true;
        volumeText.textContent = `${volume.value}%`;
        paintRange(volume);
    });
    volume.addEventListener('change', () => {
        adjustingVolume = false;
        post('volume', { volume: Number(volume.value) });
    });
    mute.addEventListener('click', () => post('toggleMute'));

    /* ----- Home Quick Presets ----- */

    function renderHomePresets() {
        if (!homePresets) return;
        const { config, tuned, connected, channel } = state;
        const presets = config?.presets ?? [];
        if (!presets.length) {
            homePresets.hidden = true;
            return;
        }
        homePresets.hidden = false;
        const current = connected ? channel : tuned;
        const fragment = document.createDocumentFragment();
        presets.slice(0, 4).forEach((preset) => {
            const button = el('button', 'hw-btn home-preset');
            button.dataset.freq = preset.frequency;
            if (Number(preset.frequency) === Number(current)) {
                button.classList.add('is-active');
            }
            button.innerHTML = icon(preset.icon || 'tower');
            button.append(el('span', null, preset.label ?? formatFreq(preset.frequency)));
            fragment.append(button);
        });
        homePresets.replaceChildren(fragment);
    }

    subscribe(['config', 'tuned', 'connected', 'channel'], renderHomePresets);

    if (homePresets) {
        homePresets.addEventListener('click', (event) => {
            const button = event.target.closest('[data-freq]');
            if (!button) return;
            const freq = Number(button.dataset.freq);
            if (Number.isFinite(freq)) {
                sfx.tune();
                join(freq);
            }
        });
    }

    /* ----- Soft keys + footer ----- */

    $('.softkeys').addEventListener('click', (event) => {
        const target = event.target.closest('[data-go]');
        if (target && !target.disabled) go(target.dataset.go);
    });

    subscribe(['street'], ({ street }) => { $('#street').textContent = street || 'San Andreas'; });
    subscribe(['name'], ({ name }) => { $('#callsign').textContent = name || ''; });
}
