// Connection actions shared by every screen.

import { post } from './nui.js';
import { state, set } from './store.js';
import { sfx } from './audio.js';
import { validFrequency } from './util.js';
import { go } from './device.js';

let confirmTimer = 0;

/**
 * Connects to a frequency. On success the home screen shows the confirmation;
 * Lua closes the UI afterwards when closeOnConnect is enabled.
 */
export async function join(value) {
    const freq = validFrequency(value);
    if (freq == null || state.joining) return false;

    set({ joining: true, tuned: freq });
    sfx.static();
    const result = await post('join', { channel: freq });
    set({ joining: false });

    if (!result?.ok) {
        sfx.alert();
        return false;
    }

    sfx.connect();
    go('home');
    clearTimeout(confirmTimer);
    set({ justConnected: true });
    confirmTimer = setTimeout(() => set({ justConnected: false }), 1200);
    return true;
}

export function leave() {
    sfx.disconnect();
    post('leave');
}
