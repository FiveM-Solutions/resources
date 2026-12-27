// Localhost development mock & preview system.
// Completely isolated from production FiveM via isEnvBrowser().

import { isEnvBrowser, registerMock, trigger } from './nui.js';
import { state } from './store.js';

if (isEnvBrowser()) {
    console.log('%c[Kael Radio]%c Localhost Dev Mode Active - http://localhost:3000', 'color: #00e5ff; font-weight: bold', 'color: #aaa');

    // Realistic Mock Dataset
    const mockData = {
        selfId: 1,
        channel: 155.10,
        signal: 92,
        battery: 87,
        serial: 'KR-883491-0924',
        members: [
            { id: 1, name: 'Officer 1 — 10-01' },
            { id: 2, name: 'Officer 2 — 10-24' },
            { id: 3, name: 'Officer 3 — 10-32' },
        ],
        channels: {
            [155.10]: { label: 'Police Dispatch', emergency: true },
            [1.00]: { label: 'LSPD TAC #1', emergency: true },
            [2.00]: { label: 'LSPD TAC #2', emergency: true },
            [4.00]: { label: 'EMS Primary', emergency: true },
            [6.00]: { label: 'Fire Dispatch', emergency: true },
            [420.00]: { label: 'Ballas CH#1' },
        },
        talking: new Set(),
        muted: new Set(),
    };

    // Load locales
    async function loadLocale() {
        try {
            const res = await fetch('/locales/en.json');
            return await res.json();
        } catch {
            return {};
        }
    }

    // Register Mock NUI Callbacks
    registerMock('ready', async () => {
        const localeData = await loadLocale();

        trigger('init', {
            locale: localeData,
            config: {
                bootDuration: 1100,
                defaultTheme: 'cyan',
                clock: 'local',
                presets: [
                    { label: 'DISP', frequency: 155.10, icon: 'shield' },
                    { label: 'TAC1', frequency: 1.0, icon: 'shield' },
                    { label: 'EMS',  frequency: 4.0, icon: 'medic' },
                    { label: 'FIRE', frequency: 6.0, icon: 'fire' },
                ]
            },
            selfId: mockData.selfId,
        });

        trigger('open', {
            state: {
                channel: mockData.channel,
                connected: true,
                battery: mockData.battery,
                batteryEnabled: true,
                serial: mockData.serial,
                volume: 30,
                jammed: mockData.jammed,
                name: 'Officer 1 — 10-01',
                recent: [155.10, 1.00, 4.00],
            },
            boot: true,
        });

        trigger('roster', {
            channel: mockData.channel,
            members: mockData.members,
        });

        return { ok: true };
    });

    registerMock('join', (data) => {
        const freq = Number(data.channel);
        mockData.channel = freq;
        trigger('state', { channel: freq, connected: true, jammed: mockData.jammed });
        trigger('roster', { channel: freq, members: mockData.members });
        updateDevToolbar();
        return { ok: true, channel: freq, autoClose: false };
    });

    registerMock('leave', () => {
        mockData.channel = 0;
        trigger('state', { channel: 0, connected: false });
        trigger('roster', { channel: 0, members: [] });
        updateDevToolbar();
        return { ok: true };
    });

    registerMock('volume', (data) => {
        trigger('state', { volume: data.volume });
        return { ok: true };
    });

    registerMock('toggleMute', () => {
        return { ok: true };
    });

    registerMock('favourite', () => ({ ok: true }));
    registerMock('settings', () => ({ ok: true }));
    registerMock('setName', (data) => {
        trigger('state', { name: data.name });
        return { ok: true };
    });

    registerMock('close', () => {
        updateDevToolbar();
        return { ok: true };
    });

    registerMock('getMuted', () => ({ ok: true, muted: [...mockData.muted] }));
    registerMock('toggleMutePlayer', (data) => {
        const id = Number(data.id);
        if (mockData.muted.has(id)) mockData.muted.delete(id);
        else mockData.muted.add(id);
        return { ok: true, muted: [...mockData.muted] };
    });

    // Dev Toolbar UI
    let toolbarEl = null;

    function buildDevToolbar() {
        toolbarEl = document.createElement('aside');
        toolbarEl.id = 'dev-toolbar';
        toolbarEl.className = 'dev-toolbar';
        toolbarEl.innerHTML = `
            <div class="dev-toolbar__header">
                <div class="dev-toolbar__title">
                    <span class="dev-badge">DEV PREVIEW</span>
                    <span class="dev-host">PORT :3000</span>
                </div>
                <button id="dev-btn-toggle" class="dev-btn-mini" title="Minimize / Expand">_</button>
            </div>
            <div class="dev-toolbar__body">
                <!-- TX CONTROL -->
                <div class="dev-group">
                    <label class="dev-label">VOICE ACTIVITY & PTT</label>
                    <button id="dev-ptt" class="dev-ptt-btn">
                        <span class="dev-ptt-icon">🎙️</span>
                        <span id="dev-ptt-text" class="dev-ptt-text">Push to Talk (TX)</span>
                    </button>
                    <div class="dev-hint">Hold button or press <b>[T]</b> / <b>[Space]</b></div>
                </div>

                <!-- RX CONTROL -->
                <div class="dev-group">
                    <label class="dev-label">INCOMING TRANSMISSIONS (RX)</label>
                    <div class="dev-btn-row">
                        <button id="dev-rx-off2" class="dev-btn">Officer 2 (10-24)</button>
                        <button id="dev-rx-off3" class="dev-btn">Officer 3 (10-32)</button>
                    </div>
                </div>

                <!-- CHANNELS -->
                <div class="dev-group">
                    <label class="dev-label">QUICK CHANNEL SELECT</label>
                    <div class="dev-btn-grid">
                        <button class="dev-btn dev-btn--ch" data-ch="155.10">155.10 Disp</button>
                        <button class="dev-btn dev-btn--ch" data-ch="1.00">1.00 TAC 1</button>
                        <button class="dev-btn dev-btn--ch" data-ch="4.00">4.00 EMS</button>
                        <button class="dev-btn dev-btn--ch" data-ch="6.00">6.00 Fire</button>
                        <button class="dev-btn dev-btn--ch" data-ch="420.00">420 Ballas</button>
                    </div>
                </div>

                <!-- SIGNAL -->
                <div class="dev-group">
                    <label class="dev-label">SIGNAL STRENGTH</label>
                    <div class="dev-btn-row">
                        <button class="dev-btn dev-btn--sig" data-sig="4">92% (Full)</button>
                        <button class="dev-btn dev-btn--sig" data-sig="2">50% (Med)</button>
                        <button class="dev-btn dev-btn--sig" data-sig="1">25% (Low)</button>
                        <button class="dev-btn dev-btn--sig" data-sig="0">0% (None)</button>
                    </div>
                </div>

                <!-- BATTERY -->
                <div class="dev-group">
                    <label class="dev-label">BATTERY LEVEL (<span id="dev-bat-val">87%</span>)</label>
                    <input id="dev-bat-range" type="range" min="0" max="100" value="87" class="dev-slider">
                    <div class="dev-btn-row">
                        <button class="dev-btn dev-btn--bat" data-bat="100">100%</button>
                        <button class="dev-btn dev-btn--bat" data-bat="87">87%</button>
                        <button class="dev-btn dev-btn--bat" data-bat="20">20% (Low)</button>
                        <button class="dev-btn dev-btn--bat" data-bat="0">0% (Lockout)</button>
                    </div>
                </div>

                <!-- ROSTER MODS -->
                <div class="dev-group">
                    <label class="dev-label">ROSTER USERS</label>
                    <div class="dev-btn-row">
                        <button id="dev-btn-add-unit" class="dev-btn">+ Add Unit 4</button>
                        <button id="dev-btn-rem-unit" class="dev-btn">- Remove Unit</button>
                    </div>
                </div>

                <!-- SYSTEM CONTROLS -->
                <div class="dev-group">
                    <label class="dev-label">DEVICE STATE</label>
                    <div class="dev-btn-row">
                        <button id="dev-btn-open-close" class="dev-btn">Toggle Open</button>
                        <button id="dev-btn-reboot" class="dev-btn">Replay Boot</button>
                    </div>
                </div>
            </div>
        `;
        document.body.appendChild(toolbarEl);

        // Bind Toolbar Listeners
        setupToolbarEvents();
    }

    let isPttActive = false;

    function setSelfTransmitting(active) {
        if (isPttActive === active) return;
        isPttActive = active;

        const pttBtn = document.querySelector('#dev-ptt');
        const pttText = document.querySelector('#dev-ptt-text');
        if (pttBtn) pttBtn.classList.toggle('is-active', active);
        if (pttText) pttText.textContent = active ? 'TRANSMITTING (TX ON)' : 'Push to Talk (TX)';

        // Dispatch real voice event to radio
        trigger('talking', { id: mockData.selfId, state: active });
    }

    function setupToolbarEvents() {
        // Minimize / Expand
        const toggleBtn = document.querySelector('#dev-btn-toggle');
        const bodyEl = document.querySelector('.dev-toolbar__body');
        toggleBtn.addEventListener('click', () => {
            bodyEl.hidden = !bodyEl.hidden;
            toggleBtn.textContent = bodyEl.hidden ? '+' : '_';
        });

        // PTT Button
        const pttBtn = document.querySelector('#dev-ptt');
        pttBtn.addEventListener('pointerdown', (e) => {
            e.preventDefault();
            setSelfTransmitting(true);
        });
        window.addEventListener('pointerup', () => {
            if (isPttActive) setSelfTransmitting(false);
        });

        // Keyboard PTT shortcuts: 't' or 'Space' when not typing
        window.addEventListener('keydown', (e) => {
            if (e.target.matches('input, textarea') || e.repeat) return;
            if (e.code === 'KeyT' || e.code === 'Space') {
                e.preventDefault();
                setSelfTransmitting(true);
            }
        });
        window.addEventListener('keyup', (e) => {
            if (e.code === 'KeyT' || e.code === 'Space') {
                if (isPttActive) setSelfTransmitting(false);
            }
        });

        // RX Listeners
        let rx2 = false, rx3 = false;
        const rx2Btn = document.querySelector('#dev-rx-off2');
        const rx3Btn = document.querySelector('#dev-rx-off3');

        rx2Btn.addEventListener('click', () => {
            rx2 = !rx2;
            rx2Btn.classList.toggle('is-active', rx2);
            trigger('talking', { id: 2, state: rx2 });
        });

        rx3Btn.addEventListener('click', () => {
            rx3 = !rx3;
            rx3Btn.classList.toggle('is-active', rx3);
            trigger('talking', { id: 3, state: rx3 });
        });

        // Quick Channel Select
        document.querySelectorAll('.dev-btn--ch').forEach((btn) => {
            btn.addEventListener('click', () => {
                const freq = Number(btn.dataset.ch);
                registerMock('join', () => {}); // handled by existing mock
                trigger('state', { channel: freq, connected: true, jammed: mockData.jammed });
                trigger('roster', { channel: freq, members: mockData.members });
            });
        });

        // Signal
        document.querySelectorAll('.dev-btn--sig').forEach((btn) => {
            btn.addEventListener('click', () => {
                const bars = Number(btn.dataset.sig);
                trigger('state', { connected: bars > 0, jammed: false });
                const sigEl = document.querySelector('#signal');
                if (sigEl) sigEl.dataset.bars = String(bars);
            });
        });

        // Battery Slider & Buttons
        const batSlider = document.querySelector('#dev-bat-range');
        const batVal = document.querySelector('#dev-bat-val');

        function updateBattery(val) {
            val = Number(val);
            batSlider.value = val;
            batVal.textContent = `${val}%`;
            trigger('state', { battery: val, batteryEnabled: true });
        }

        batSlider.addEventListener('input', (e) => updateBattery(e.target.value));

        document.querySelectorAll('.dev-btn--bat').forEach((btn) => {
            btn.addEventListener('click', () => updateBattery(btn.dataset.bat));
        });

        // Add / Remove Roster Units
        let unitCount = 4;
        document.querySelector('#dev-btn-add-unit').addEventListener('click', () => {
            const newMember = { id: unitCount, name: `Officer ${unitCount} — 10-${10 + unitCount}` };
            mockData.members.push(newMember);
            unitCount++;
            trigger('member', { op: 'add', id: newMember.id, name: newMember.name });
        });

        document.querySelector('#dev-btn-rem-unit').addEventListener('click', () => {
            if (mockData.members.length > 1) {
                const removed = mockData.members.pop();
                trigger('member', { op: 'remove', id: removed.id });
            }
        });

        // Device Open / Close / Reboot
        document.querySelector('#dev-btn-open-close').addEventListener('click', () => {
            if (state.open) {
                trigger('close');
            } else {
                trigger('open', {
                    state: {
                        channel: mockData.channel,
                        connected: true,
                        battery: Number(batSlider.value),
                        batteryEnabled: true,
                        serial: mockData.serial,
                    },
                    boot: false,
                });
            }
        });

        document.querySelector('#dev-btn-reboot').addEventListener('click', () => {
            trigger('open', {
                state: {
                    channel: mockData.channel,
                    connected: true,
                    battery: Number(batSlider.value),
                    batteryEnabled: true,
                    serial: mockData.serial,
                },
                boot: true,
            });
        });
    }

    function updateDevToolbar() {
        // Sync toolbar values with state
    }

    // Initialize dev toolbar on DOM load
    if (document.readyState === 'loading') {
        window.addEventListener('DOMContentLoaded', buildDevToolbar);
    } else {
        buildDevToolbar();
    }
}
