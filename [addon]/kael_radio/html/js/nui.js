// NUI bridge: POSTs to Lua callbacks and routes messages from Lua.
// Also provides clean mock interceptors for standalone localhost preview.

export const isEnvBrowser = () => typeof window.GetParentResourceName !== 'function';

const resource = !isEnvBrowser() ? window.GetParentResourceName() : 'kael_radio';
const handlers = new Map();
const mockHandlers = new Map();

/**
 * Registers a mock handler for browser development mode.
 * @param {string} event
 * @param {function} handler
 */
export function registerMock(event, handler) {
    mockHandlers.set(event, handler);
}

/**
 * Simulates a message arriving from Lua (useful for mock & dev previews).
 * @param {string} action
 * @param {object} [data]
 */
export function trigger(action, data = {}) {
    const handler = handlers.get(action);
    if (!handler) return;
    try {
        handler(data);
    } catch (err) {
        console.error(`[Kael Radio Dev] "${action}" mock trigger failed:`, err);
    }
}

/**
 * Calls a Lua NUI callback. Never throws; resolves { ok: false } on failure.
 * In localhost preview, routes to mock handlers.
 * @param {string} event
 * @param {object} [data]
 */
export async function post(event, data = {}) {
    if (isEnvBrowser()) {
        const mock = mockHandlers.get(event);
        if (mock) {
            try {
                return (await mock(data)) ?? { ok: true };
            } catch (err) {
                console.error(`[Kael Radio Dev Mock] "${event}" error:`, err);
                return { ok: false };
            }
        }
        return { ok: true };
    }

    try {
        const response = await fetch(`https://${resource}/${event}`, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json; charset=UTF-8' },
            body: JSON.stringify(data),
        });
        return (await response.json()) ?? { ok: true };
    } catch (err) {
        console.warn(`[Kael Radio] ${event} failed:`, err);
        return { ok: false };
    }
}

/** Registers the handler for a Lua message action (one handler per action). */
export function on(action, handler) {
    handlers.set(action, handler);
}

window.addEventListener('message', (event) => {
    const message = event.data;
    if (!message || typeof message.action !== 'string') return;
    const handler = handlers.get(message.action);
    if (!handler) return;
    try {
        handler(message.data ?? {});
    } catch (err) {
        console.error(`[Kael Radio] "${message.action}" handler failed:`, err);
    }
});
