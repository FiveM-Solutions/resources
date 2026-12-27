// Synthesised radio UI sounds (Web Audio - no audio files to load).

import { state } from './store.js';

let ctx = null;

function context() {
    if (!ctx) ctx = new (window.AudioContext || window.webkitAudioContext)();
    if (ctx.state === 'suspended') ctx.resume();
    return ctx;
}

function enabled() {
    return state.settings?.uiSounds !== false;
}

function tone({ type = 'sine', from, to, gain, duration, delay = 0, ramp = 'exp' }) {
    const ac = context();
    const start = ac.currentTime + delay;
    const osc = ac.createOscillator();
    const amp = ac.createGain();
    osc.type = type;
    osc.frequency.setValueAtTime(from, start);
    if (to) {
        if (ramp === 'step') osc.frequency.setValueAtTime(to, start + duration / 2);
        else osc.frequency.exponentialRampToValueAtTime(to, start + duration);
    }
    amp.gain.setValueAtTime(gain, start);
    amp.gain.exponentialRampToValueAtTime(0.001, start + duration);
    osc.connect(amp).connect(ac.destination);
    osc.start(start);
    osc.stop(start + duration);
}

function noise(duration, gain, frequency) {
    const ac = context();
    const length = Math.max(1, Math.floor(ac.sampleRate * duration));
    const buffer = ac.createBuffer(1, length, ac.sampleRate);
    const data = buffer.getChannelData(0);
    for (let i = 0; i < length; i++) data[i] = Math.random() * 2 - 1;

    const source = ac.createBufferSource();
    const filter = ac.createBiquadFilter();
    const amp = ac.createGain();
    source.buffer = buffer;
    filter.type = 'bandpass';
    filter.frequency.value = frequency;
    filter.Q.value = 0.7;
    amp.gain.setValueAtTime(gain, ac.currentTime);
    amp.gain.exponentialRampToValueAtTime(0.001, ac.currentTime + duration);
    source.connect(filter).connect(amp).connect(ac.destination);
    source.start();
    source.stop(ac.currentTime + duration);
}

function play(fn) {
    if (!enabled()) return;
    try { fn(); } catch { /* audio is cosmetic */ }
}

export const sfx = {
    click: () => play(() => tone({ from: 1400, to: 300, gain: 0.08, duration: 0.025 })),
    tune: () => play(() => tone({ type: 'triangle', from: 950, to: 1400, gain: 0.09, duration: 0.07, ramp: 'step' })),
    connect: () => play(() => tone({ from: 587.33, to: 880, gain: 0.12, duration: 0.15, ramp: 'step' })),
    disconnect: () => play(() => tone({ from: 700, to: 250, gain: 0.1, duration: 0.1 })),
    static: () => play(() => noise(0.12, 0.05, 2200)),
    pttOn: () => play(() => { tone({ type: 'square', from: 480, to: 920, gain: 0.045, duration: 0.06 }); noise(0.05, 0.025, 3000); }),
    pttOff: () => play(() => tone({ type: 'square', from: 920, to: 420, gain: 0.04, duration: 0.06 })),
    alert: () => play(() => {
        tone({ from: 660, gain: 0.1, duration: 0.1 });
        tone({ from: 523, gain: 0.1, duration: 0.1, delay: 0.11 });
    }),
};
