// Kael Radio NUI entry point: wires Lua messages to the views.

import { on, post } from './nui.js';
import { state, set } from './store.js';
import { setLocale } from './i18n.js';
import * as device from './device.js';
import * as roster from './roster.js';
import './hud.js';
import * as home from './screens/home.js';
import * as channels from './screens/channels.js';
import * as keypad from './screens/keypad.js';
import * as members from './screens/members.js';
import * as settings from './screens/settings.js';
import './mock.js';

[home, channels, keypad, members, settings].forEach((screen) => screen.init());
device.go('home');

on('init', ({ locale, config, selfId }) => {
    setLocale(locale);
    set({ config: { ...state.config, ...(config || {}) }, selfId: Number(selfId) || 0 });
});

on('open', device.open);
on('close', () => device.close(true));
on('state', device.applyState);
on('notify', ({ text, kind, duration }) => device.toast(text, kind, duration));

on('roster', ({ channel, members: list }) => roster.reset(list, channel));
on('member', ({ op, id, name }) => {
    if (op === 'remove') roster.remove(id);
    else if (op === 'add') roster.add(id, name);
    else roster.update(id, name);
});
on('talking', ({ id, state: talking }) => roster.setTalking(id, talking));
on('talkingReset', () => roster.clearTalking());

post('ready');
