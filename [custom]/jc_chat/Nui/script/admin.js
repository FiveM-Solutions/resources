(function() {
'use strict';

var RESOURCE = 'jc_chat';
var inBrowser = typeof window.GetParentResourceName !== 'function';

function nui(name, data) {
  if (inBrowser) return;
  try {
    var r = new XMLHttpRequest();
    r.open('POST', 'https://' + RESOURCE + '/' + name, true);
    r.setRequestHeader('Content-Type', 'application/json; charset=UTF-8');
    r.send(JSON.stringify(data || {}));
  } catch (e) {}
}

function blankCommand() {
  return {
    name: '', label: '', help: '', params: [], color: '#6fabc5',
    headerDisplay: 0, anonymous: false,
    access: 'all', jobs: [], broadcastAll: false,
    audience: 'all', proximityRadius: 15,
    blockProfanity: true, allowHTML: false,
    bubble3d: false, bubble3dDuration: 8, bubble3dHeight: 1.08
  };
}

function toForm(c) {
  var f = blankCommand();
  f.name = c.name || '';
  f.label = c.label || '';
  f.help = c.help || '';
  f.params = (c.params || []).slice();
  f.color = /^#[0-9a-f]{6}$/i.test(c.color || '') ? c.color : '#6fabc5';
  f.headerDisplay = (c.headerDisplay === 1 || c.headerDisplay === 2) ? c.headerDisplay : 0;
  f.anonymous = !!c.anonymous;
  f.jobs = (c.jobs || []).slice();
  f.access = c.adminOnly ? 'admin' : (f.jobs.length ? 'jobs' : 'all');
  f.broadcastAll = !!c.broadcastAll;
  f.audience = c.privateMessage ? 'private' : ((c.proximityRadius || 0) > 0 ? 'near' : 'all');
  f.proximityRadius = (c.proximityRadius || 0) > 0 ? c.proximityRadius : 15;
  if (f.audience === 'private') f.params = f.params.slice(1);
  f.blockProfanity = c.blockProfanity !== false;
  f.allowHTML = !!c.allowHTML;
  f.labelText = c.labelText || '';
  f.helpText = c.helpText || '';
  f.paramsText = c.paramsText || [];
  f.bubble3d = !!c.bubble3d;
  f.bubble3dDuration = Math.round((c.bubble3dDuration || 8000) / 1000);
  f.bubble3dHeight = c.bubble3dHeight || 1.08;
  return f;
}

function toServer(f) {
  return {
    name: f.name.trim().toLowerCase().replace(/^\//, ''),
    label: f.label.trim(),
    help: f.help.trim(),
    params: f.params.slice(),
    color: f.color,
    headerDisplay: f.headerDisplay,
    anonymous: f.anonymous,
    adminOnly: f.access === 'admin',
    jobs: f.access === 'jobs' ? f.jobs.slice() : [],
    broadcastAll: f.access === 'jobs' && f.broadcastAll,
    privateMessage: f.audience === 'private',
    proximityRadius: f.audience === 'near' ? Number(f.proximityRadius) || 0 : 0,
    blockProfanity: f.blockProfanity,
    allowHTML: f.allowHTML,
    bubble3d: !!f.bubble3d,
    bubble3dDuration: (Number(f.bubble3dDuration) || 8) * 1000,
    bubble3dHeight: Number(f.bubble3dHeight) || 1.08
  };
}

function hexToRgb(hex) {
  var m = /^#?([0-9a-f]{2})([0-9a-f]{2})([0-9a-f]{2})$/i.exec(hex || '');
  return m ? [parseInt(m[1], 16), parseInt(m[2], 16), parseInt(m[3], 16)] : [111, 171, 197];
}

var MOCK = {
  commands: [
    { name: 'ooc', label: 'OOC', help: 'OOC global', params: ['message'], color: '#8fd692', blockProfanity: true },
    { name: 'me', label: 'ME', help: 'Close Action', params: ['message'], color: '#d68f8f', proximityRadius: 15, blockProfanity: true },
    { name: 'rpol', label: 'INTERNAL RADIO POLICE', help: 'Internal Police Radio', params: ['message'], color: '#8faed6', jobs: ['police'], blockProfanity: true },
    { name: 'police', label: 'Command Police', help: 'Notification Police', params: ['mensaje'], color: '#4d6cd1', jobs: ['police'], broadcastAll: true },
    { name: 'msg', label: 'MSG', params: ['ID', 'Message'], color: '#8fd69e', privateMessage: true, headerDisplay: 1 },
    { name: 'taxi', label: 'TAXI', help: 'Llamar a un taxi', params: ['message'], color: '#e8c547', jobs: ['taxi'], broadcastAll: true, custom: true, createdBy: 'Juan (1)', updatedAt: 1765400000 },
    { name: 'staff', label: 'STAFF', help: 'Aviso del staff', params: ['message'], color: '#c084fc', adminOnly: true, custom: true, createdBy: 'Juan (1)', updatedAt: 1765300000 }
  ],
  maxCustom: 100,
  command: 'chatadmin'
};

var JCA_PRESETS = ['#6fabc5', '#8fd692', '#d68f8f', '#8faed6', '#4d6cd1', '#e8c547', '#f59e0b', '#ef4444',
                   '#ec4899', '#c084fc', '#8b5cf6', '#14b8a6', '#22c55e', '#94a3b8', '#e2e8f0', '#f97316'];
function hexToHsv(hex) {
  var c = hexToRgb(hex), r = c[0] / 255, g = c[1] / 255, b = c[2] / 255;
  var max = Math.max(r, g, b), min = Math.min(r, g, b), d = max - min, h = 0;
  if (d) {
    if (max === r) h = ((g - b) / d) % 6; else if (max === g) h = (b - r) / d + 2; else h = (r - g) / d + 4;
    h *= 60; if (h < 0) h += 360;
  }
  return { h: h, s: max ? d / max : 0, v: max };
}
function hsvToHex(h, s, v) {
  var f = function(n) { var k = (n + h / 60) % 6; return v - v * s * Math.max(0, Math.min(k, 4 - k, 1)); };
  return '#' + [f(5), f(3), f(1)].map(function(x) { return ('0' + Math.round(x * 255).toString(16)).slice(-2); }).join('');
}
Vue.component('jca-color-picker', {
  props: { value: String, applyTitle: String },
  data: function() { return { open: false, h: 0, s: 0, v: 0, hex: '', presets: JCA_PRESETS, pos: {} }; },
  template:
    '<div class="jca-color" @keydown.esc.stop="open = false">' +
      '<button type="button" class="jca-color-swatch" :style="{ background: value }" @click="toggle"></button>' +
      '<input class="jca-input" :value="value" @input="typed($event.target.value)" @focus="open = true" maxlength="7" spellcheck="false">' +
      '<transition name="jca-cpick"><div class="jca-cpick" v-if="open" :style="pos" @mousedown.stop>' +
        '<div class="jca-cpick-sv" ref="sv" :style="{ backgroundColor: hueHex }" @mousedown="drag($event, \'sv\')">' +
          '<span class="jca-cpick-knob" :style="{ left: (s * 100) + \'%\', top: ((1 - v) * 100) + \'%\', background: current }"></span>' +
        '</div>' +
        '<div class="jca-cpick-hue" ref="hue" @mousedown="drag($event, \'hue\')">' +
          '<span class="jca-cpick-hknob" :style="{ left: (h / 360 * 100) + \'%\', background: hueHex }"></span>' +
        '</div>' +
        '<div class="jca-cpick-presets">' +
          '<button type="button" v-for="p in presets" :key="p" :class="{ on: p === (value || \'\').toLowerCase() }" :style="{ background: p }" @click="pick(p)"></button>' +
        '</div>' +
        '<div class="jca-cpick-row">' +
          '<span class="jca-cpick-preview" :style="{ background: current }"></span>' +
          '<input class="jca-cpick-hex" v-model="hex" @keydown.enter.prevent="applyHex" @blur="applyHex" maxlength="7" spellcheck="false">' +
          '<button type="button" class="jca-cpick-apply" :title="applyTitle" @click="applyHex(); open = false"><i class="fas fa-check"></i></button>' +
        '</div>' +
      '</div></transition>' +
    '</div>',
  computed: {
    current: function() { return hsvToHex(this.h, this.s, this.v); },
    hueHex: function() { return hsvToHex(this.h, 1, 1); }
  },
  watch: {
    value: { immediate: true, handler: function(v) { this.sync(v); } },
    open: function(o) { if (o) this.place(); }
  },
  mounted: function() {
    var self = this;
    this._out = this.outside.bind(this);
    this._scroll = function(e) { if (self.open && !(e.target.closest && e.target.closest('.jca-cpick'))) self.open = false; };
    document.addEventListener('mousedown', this._out);
    document.addEventListener('scroll', this._scroll, true);
  },
  beforeDestroy: function() {
    document.removeEventListener('mousedown', this._out);
    document.removeEventListener('scroll', this._scroll, true);
  },
  methods: {
    valid: function(v) { return /^#[0-9a-f]{6}$/i.test(v || ''); },
    sync: function(v) {
      if (!this.valid(v) || v.toLowerCase() === this.current) { this.hex = v || ''; return; }
      var hsv = hexToHsv(v);
      if (hsv.s === 0 || hsv.v === 0) hsv.h = this.h;
      this.h = hsv.h; this.s = hsv.s; this.v = hsv.v; this.hex = v.toLowerCase();
    },
    toggle: function() { this.open = !this.open; },
    place: function() {
      var r = this.$el.getBoundingClientRect(), h = 330;
      var below = window.innerHeight - r.bottom - 12 >= h;
      this.pos = { left: r.left + 'px', top: (below ? r.bottom + 8 : Math.max(8, r.top - h - 8)) + 'px' };
    },
    outside: function(e) { if (this.open && !this.$el.contains(e.target)) this.open = false; },
    emit: function() { this.hex = this.current; this.$emit('input', this.current); },
    pick: function(p) { this.$emit('input', p); },
    typed: function(v) {
      v = v.trim(); if (v && v[0] !== '#') v = '#' + v;
      this.$emit('input', v);
    },
    applyHex: function() {
      var v = (this.hex || '').trim(); if (v && v[0] !== '#') v = '#' + v;
      if (this.valid(v)) this.$emit('input', v.toLowerCase()); else this.hex = this.value;
    },
    drag: function(e, what) {
      var self = this, el = this.$refs[what];
      var move = function(ev) {
        var r = el.getBoundingClientRect();
        var x = Math.min(1, Math.max(0, (ev.clientX - r.left) / r.width));
        if (what === 'hue') self.h = x * 360;
        else { self.s = x; self.v = 1 - Math.min(1, Math.max(0, (ev.clientY - r.top) / r.height)); }
        self.emit();
      };
      var up = function() { document.removeEventListener('mousemove', move); document.removeEventListener('mouseup', up); };
      move(e); e.preventDefault();
      document.addEventListener('mousemove', move); document.addEventListener('mouseup', up);
    }
  }
});

new Vue({
  el: '#jc-admin',
  template: '#jc_admin_template',
  data: function() {
    return {
      open: false,
      locale: 'en',
      closing: false,
      labels: {},
      commands: [],
      maxCustom: 100,
      search: '',
      editing: null,
      originalName: null,
      paramDraft: '',
      jobDraft: '',
      saving: false,
      formError: '',
      confirmDelete: null,
      deleting: false,
      toasts: []
    };
  },
  computed: {
    counts: function() { return { all: this.commands.length }; },
    visible: function() {
      var q = this.search.trim().toLowerCase().replace(/^\//, '');
      return this.commands.filter(function(c) {
        if (!q) return true;
        return [c.name, c.label, c.help].concat(c.jobs || []).join(' ').toLowerCase().indexOf(q) !== -1;
      }).sort(function(a, b) { return a.name.localeCompare(b.name); });
    },
    previewRgb: function() { return this.editing ? hexToRgb(this.editing.color).join(', ') : ''; },
    previewLabel: function() {
      if (!this.editing) return '';
      return this.editing.label.trim() || this.editing.labelText || (this.editing.name.trim() || this.t('previewCommand', 'command')).toUpperCase();
    },
    previewUsage: function() {
      if (!this.editing) return '';
      var f = this.editing;
      var base = f.params.length ? f.params : (f.paramsText || []);
      var params = f.audience === 'private' ? [this.t('paramId', 'ID')].concat(base.length ? base.slice(f.params.length ? 0 : 1) : [this.t('fParamPh', 'message')]) : base;
      return '/' + (f.name.trim().toLowerCase() || this.t('previewCommand', 'command')) + params.map(function(p) { return ' [' + p + ']'; }).join('');
    },
    previewAuthor: function() {
      if (!this.editing || this.editing.anonymous) return null;
      return this.editing.headerDisplay === 0 ? '12' : this.t('previewName', 'John Doe');
    },
    previewAuthorId: function() {
      if (!this.editing || this.editing.anonymous || this.editing.headerDisplay !== 2) return null;
      return '12';
    }
  },
  mounted: function() {
    var self = this;
    window.addEventListener('message', function(event) {
      var item = event.data || event.detail;
      if (!item || !item.type) return;
      if (item.type === 'ON_LOCALE' && item.labels) self.labels = item.labels.adminPanel || {};
      if (item.type === 'ADMIN_OPEN') self.show(item.data || {});
      if (item.type === 'ADMIN_RESULT') self.onResult(item.data || {});
    });
    window.addEventListener('keydown', function(e) {
      if (!self.open || (e.key !== 'Escape' && e.which !== 27)) return;
      e.preventDefault();
      if (self.confirmDelete) self.confirmDelete = null;
      else if (self.editing) self.closeForm();
      else self.close();
    });
    if (inBrowser && /[?&]admin\b/.test(location.search)) this.show(JSON.parse(JSON.stringify(MOCK)));
  },
  methods: {
    t: function(key, fallback) {
      var cur = this.labels;
      var parts = String(key).split('.');
      for (var i = 0; i < parts.length; i++) {
        if (cur && Object.prototype.hasOwnProperty.call(cur, parts[i])) cur = cur[parts[i]];
        else return fallback;
      }
      return typeof cur === 'string' ? cur : fallback;
    },
    tf: function(key, fallback, value) { return this.t(key, fallback).replace('%s', value); },
    show: function(data) {
      this.setData(data);
      this.search = '';
      this.editing = null;
      this.confirmDelete = null;
      this.closing = false;
      this.open = true;
    },
    setData: function(data) {
      if (Array.isArray(data.commands)) this.commands = data.commands;
      if (data.maxCustom) this.maxCustom = data.maxCustom;
      if (data.locale) this.locale = data.locale;
    },
    close: function() {
      if (!this.open || this.closing) return;
      this.closing = true;
      var self = this;
      setTimeout(function() { self.open = false; self.closing = false; self.editing = null; }, 180);
      nui('adminClose');
    },
    onResult: function(data) {
      this.setData(data);
      this.saving = false;
      this.deleting = false;
      if (!data.ok) {
        var msg = this.t('errors.' + (data.error || 'invalid'), this.t('errors.invalid', 'Something went wrong. Check the fields.'));
        if (this.editing) this.formError = msg;
        else this.toast('error', msg);
        return;
      }
      if (data.saved) {
        this.toast('success', this.tf(this.originalName ? 'toastUpdated' : 'toastCreated', this.originalName ? 'Command /%s updated' : 'Command /%s created', data.saved));
        this.editing = null;
      }
      if (data.deleted) {
        this.toast('success', this.tf('toastDeleted', 'Command /%s deleted', data.deleted));
        this.confirmDelete = null;
      }
    },
    toast: function(kind, text) {
      var id = Date.now() + Math.random();
      this.toasts.push({ id: id, kind: kind, text: text });
      var self = this;
      setTimeout(function() { self.toasts = self.toasts.filter(function(x) { return x.id !== id; }); }, 3200);
    },
    newCommand: function() {
      this.editing = blankCommand();
      this.originalName = null;
      this.formError = '';
      this.paramDraft = '';
      this.jobDraft = '';
      this.editing.params = ['message'];
      var self = this;
      this.$nextTick(function() { if (self.$refs.nameInput) self.$refs.nameInput.focus(); });
    },
    duplicate: function(c) {
      this.editing = toForm(c);
      this.editing.name = (c.name + '2').slice(0, 32);
      this.originalName = null;
      this.formError = '';
      this.paramDraft = '';
      this.jobDraft = '';
    },
    edit: function(c) {
      this.editing = toForm(c);
      this.originalName = c.name;
      this.formError = '';
      this.paramDraft = '';
      this.jobDraft = '';
    },
    closeForm: function() { if (!this.saving) this.editing = null; },
    addTag: function(list, draftKey) {
      var v = (this[draftKey] || '').trim().replace(/[,\s]+/g, list === 'jobs' ? '' : '_');
      if (!v) return;
      var arr = this.editing[list];
      var max = list === 'jobs' ? 10 : 5;
      if (arr.length < max && arr.indexOf(v) === -1) arr.push(v);
      this[draftKey] = '';
    },
    tagKey: function(e, list, draftKey) {
      if (e.key === 'Enter' || e.key === ',' || e.key === 'Tab') {
        if ((this[draftKey] || '').trim()) { e.preventDefault(); this.addTag(list, draftKey); }
      } else if (e.key === 'Backspace' && !this[draftKey] && this.editing[list].length) {
        this.editing[list].pop();
      }
    },
    removeTag: function(list, i) { this.editing[list].splice(i, 1); },
    onNameInput: function() {
      this.editing.name = this.editing.name.toLowerCase().replace(/^\//, '').replace(/[^a-z0-9_\-]/g, '');
    },
    localCheck: function(f) {
      var name = f.name.trim();
      if (!name) return 'name_required';
      var self = this;
      var clash = this.commands.some(function(c) { return c.name === name && c.name !== self.originalName; });
      if (clash) return 'name_taken';
      if (f.access === 'jobs' && !f.jobs.length) return 'jobs_required';
      if (f.audience === 'near' && !(Number(f.proximityRadius) > 0)) return 'radius_invalid';
      return '';
    },
    save: function() {
      if (!this.editing || this.saving) return;
      if (this.paramDraft.trim()) this.addTag('params', 'paramDraft');
      if (this.jobDraft.trim()) this.addTag('jobs', 'jobDraft');
      var err = this.localCheck(this.editing);
      if (err) { this.formError = this.t('errors.' + err, err); return; }
      this.formError = '';
      this.saving = true;
      var payload = toServer(this.editing);
      if (inBrowser) {
        var self = this, orig = this.originalName;
        setTimeout(function() {
          var cmd = Object.assign({}, payload, { custom: true, createdBy: 'Preview (1)', updatedAt: Math.floor(Date.now() / 1000) });
          if (cmd.privateMessage) cmd.params = ['ID'].concat(cmd.params.length ? cmd.params.slice(0, 1) : ['message']);
          var list = self.commands.filter(function(c) { return c.name !== orig && c.name !== cmd.name; });
          list.push(cmd);
          self.onResult({ ok: true, saved: cmd.name, commands: list });
        }, 250);
        return;
      }
      nui('adminSave', { command: payload, originalName: this.originalName });
    },
    askDelete: function(c) { this.confirmDelete = c; },
    doDelete: function() {
      if (!this.confirmDelete || this.deleting) return;
      this.deleting = true;
      var name = this.confirmDelete.name;
      if (inBrowser) {
        var self = this;
        setTimeout(function() { self.onResult({ ok: true, deleted: name, commands: self.commands.filter(function(c) { return c.name !== name; }) }); }, 250);
        return;
      }
      nui('adminDelete', { name: name });
    },
    cardRgb: function(c) { return hexToRgb(c.color).join(', '); },
    usage: function(c) { return '/' + c.name + ((c.params && c.params.length) ? c.params : (c.paramsText || [])).map(function(p) { return ' [' + p + ']'; }).join(''); },
    audienceOf: function(c) {
      if (c.privateMessage) return { icon: 'fa-envelope', text: this.t('audPrivate', 'Private message') };
      if ((c.proximityRadius || 0) > 0) return { icon: 'fa-location-crosshairs', text: this.tf('audNearShort', 'Nearby · %s m', c.proximityRadius) };
      if (c.jobs && c.jobs.length && !c.broadcastAll) return { icon: 'fa-briefcase', text: this.t('audJobShort', 'Same job only') };
      return { icon: 'fa-earth-europe', text: this.t('audAll', 'Everyone') };
    },
    formatDate: function(ts) {
      if (!ts) return '';
      var d = new Date(ts * 1000);
      try { return d.toLocaleDateString(this.locale, { day: 'numeric', month: 'short', year: 'numeric' }); }
      catch (e) { return d.toLocaleDateString(); }
    }
  }
});

})();
