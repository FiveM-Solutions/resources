// Channels screen: favourites (job channels + personal) and recent frequencies.

import { state, subscribe } from '../store.js';
import { post } from '../nui.js';
import { t } from '../i18n.js';
import { $, el, icon, formatFreq, channelInfo } from '../util.js';
import { registerScreen } from '../device.js';
import { join } from '../actions.js';

export function init() {
    const screen = $('[data-screen="channels"]');
    const list = $('#channel-list');
    const empty = $('#channel-empty');
    let tab = 'favourites';

    function entries() {
        const auto = state.favourites.auto ?? [];
        const user = state.favourites.user ?? [];
        if (tab === 'recent') {
            return state.recent.map((freq) => ({ freq, locked: auto.includes(freq), fav: user.includes(freq) }));
        }
        return [
            ...auto.map((freq) => ({ freq, locked: true })),
            ...user.filter((freq) => !auto.includes(freq)).map((freq) => ({ freq, fav: true })),
        ];
    }

    function row({ freq, locked, fav }, index) {
        const active = state.connected && state.channel === freq;
        const item = el('li', `row channel-row${active ? ' is-active' : ''}`);
        item.dataset.freq = freq;

        const main = el('span', 'row__main');
        const freqText = el('span', 'row__freq', formatFreq(freq));
        freqText.append(el('small', null, t('ui.mhz')));
        main.append(freqText);
        const label = channelInfo(freq)?.label;
        if (label) main.append(el('span', 'row__label', label));

        const end = el('span', 'row__end');
        if (active) end.append(el('span', null, t('ui.active')));
        if (locked) {
            end.insertAdjacentHTML('beforeend', icon('lock'));
        } else {
            const star = el('button', `icon-btn${fav ? ' is-fav' : ''}`);
            star.dataset.fav = fav ? '1' : '0';
            star.title = t(fav ? 'ui.favourite_remove' : 'ui.favourite_add');
            star.innerHTML = icon('star');
            end.append(star);
        }

        item.append(el('span', 'row__index', String(index + 1).padStart(2, '0')), el('span', 'led'), main, end);
        return item;
    }

    function render() {
        if (screen.hidden) return;
        const items = entries();
        const fragment = document.createDocumentFragment();
        items.forEach((entry, index) => fragment.append(row(entry, index)));
        list.replaceChildren(fragment);
        empty.hidden = items.length > 0;
    }

    registerScreen('channels', { onShow: render });
    subscribe(['favourites', 'recent', 'connected', 'channel'], render);

    $('.tabs').addEventListener('click', (event) => {
        const button = event.target.closest('[data-tab]');
        if (!button || button.dataset.tab === tab) return;
        tab = button.dataset.tab;
        screen.querySelectorAll('[data-tab]').forEach((b) => b.classList.toggle('is-active', b === button));
        render();
    });

    list.addEventListener('click', (event) => {
        const item = event.target.closest('[data-freq]');
        if (!item) return;
        const freq = Number(item.dataset.freq);
        const star = event.target.closest('[data-fav]');
        if (star) {
            post('favourite', { channel: freq, state: star.dataset.fav !== '1' });
            return;
        }
        if (!(state.connected && state.channel === freq)) join(freq);
    });
}
