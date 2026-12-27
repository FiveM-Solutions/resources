// Channel members + real transmit state. Views subscribe to granular events
// so a talking change touches one row instead of re-rendering the list.
//
// Talking state is tracked independently of roster membership: pma-voice's
// talking relay and our own roster sync are two unrelated event streams with
// no ordering guarantee, so a "unit X is talking" message can arrive before
// the "unit X joined" message. Keeping a dedicated talkers map (rather than
// a flag on the roster entry) means isTalking()/talkers() are always correct
// even during that gap, and the member row picks up the right state as soon
// as it's created.
//
// Events: 'reset' | 'add' | 'remove' | 'update' | 'talking'

const members = new Map(); // id -> { id, name }
const talkers = new Map(); // id -> { id, name } - only ids currently transmitting
const listeners = new Set();

let channel = 0;

function emit(type, member) {
    listeners.forEach((fn) => fn(type, member));
}

function view(id, name) {
    return { id, name, talking: talkers.has(id) };
}

export function onChange(fn) {
    listeners.add(fn);
}

export function getChannel() {
    return channel;
}

export function all() {
    return [...members.values()].map((m) => view(m.id, m.name));
}

export function size() {
    return members.size;
}

export function isTalking(id) {
    return talkers.has(Number(id));
}

/** Members currently transmitting (falls back to a placeholder name if the roster hasn't caught up yet). */
export function talkersList() {
    return [...talkers.values()].map((m) => ({ ...m, talking: true }));
}
export { talkersList as talkers };

export function reset(list, newChannel) {
    channel = Number(newChannel) || 0;
    members.clear();
    if (!channel) talkers.clear();
    for (const entry of Array.isArray(list) ? list : []) {
        const id = Number(entry.id);
        members.set(id, { id, name: String(entry.name ?? `Unit ${id}`) });
    }
    emit('reset');
}

export function add(id, name) {
    id = Number(id);
    if (members.has(id)) return update(id, name);
    const member = { id, name: String(name ?? `Unit ${id}`) };
    members.set(id, member);
    if (talkers.has(id)) talkers.set(id, member); // adopt the real name for an already-transmitting id
    emit('add', view(id, member.name));
}

export function update(id, name) {
    id = Number(id);
    const member = members.get(id);
    if (!member) return add(id, name);
    member.name = String(name ?? member.name);
    if (talkers.has(id)) talkers.set(id, member);
    emit('update', view(id, member.name));
}

export function remove(id) {
    id = Number(id);
    const member = members.get(id);
    if (!member) return;
    members.delete(id);
    if (talkers.delete(id)) emit('talking', view(id, member.name));
    emit('remove', view(id, member.name));
}

/** Real PTT state from pma-voice (relayed by Lua) - never a timer. */
export function setTalking(id, state) {
    id = Number(id);
    state = state === true;
    const known = talkers.has(id);
    if (state === known) return;

    if (state) talkers.set(id, members.get(id) ?? { id, name: `Unit ${id}` });
    else talkers.delete(id);

    const name = (members.get(id) ?? talkers.get(id))?.name ?? `Unit ${id}`;
    emit('talking', view(id, name));
}

export function clearTalking() {
    const cleared = [...talkers.values()];
    talkers.clear();
    cleared.forEach((member) => emit('talking', view(member.id, member.name)));
}
