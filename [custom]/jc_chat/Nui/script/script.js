(function() {
'use strict';

Vue.component('message', {
  template: '#message_template',
  data: function() { return {}; },
  computed: {
    classes: function() {
      var CONFIG = window.CONFIG || {};
      var tc = (CONFIG && CONFIG.templateClasses) || {};
      return tc[this.templateId] || {
        wrapper: 'chat-message-layout',
        header: 'message-header',
        label: 'message-header-label',
        author: 'message-header-id',
        body: 'player-message'
      };
    },
    label: function() {
      if (this.messageLabel != null && this.messageLabel !== '') return this.messageLabel;
      var CONFIG = window.CONFIG || {};
      var labels = (CONFIG && CONFIG.templateLabels) || {};
      return labels[this.templateId] || this.templateId;
    },
    authorDisplay: function() {
      if (!this.classes || this.classes.author === '') return null;
      var hd = this.headerDisplay === 1 || this.headerDisplay === 2 ? 1 : 0;
      var val = this.args[hd];
      return val != null && val !== '' ? String(val) : null;
    },
    authorIdDisplay: function() {
      if (this.headerDisplay !== 2 || !this.classes || this.classes.author === '') return null;
      var val = this.args[0];
      return val != null && val !== '' ? String(val) : null;
    },
    messageBody: function() {
      var text = this.args[2] != null ? String(this.args[2]) : '';
      return this.bodyHtml(text);
    },
    wrapperStyle: function() {
      return { '--msg-rgb': this.normalizeColor(this.color).join(', ') };
    },
    headerStyle: function() {
      var c = this.normalizeColor(this.color);
      var rgb = c[0] + ',' + c[1] + ',' + c[2];
      return {
        backgroundColor: 'rgba(' + rgb + ',0.35)',
        borderColor: 'rgba(' + rgb + ',0.5)',
        color: 'rgb(' + rgb + ')'
      };
    }
  },
  methods: {
    normalizeColor: function(color) {
      var def = [255, 255, 175];
      if (!color) return def;
      if (typeof color === 'string' && color.indexOf('#') === 0) {
        var hex = color.replace(/^#/, '');
        if (hex.length === 6) {
          return [
            parseInt(hex.substr(0, 2), 16),
            parseInt(hex.substr(2, 2), 16),
            parseInt(hex.substr(4, 2), 16)
          ];
        }
      }
      var arr = Array.isArray(color) ? color : (color[1] != null && color[2] != null ? [color[1], color[2], color[3]] : null);
      if (arr && arr.length >= 3) return [Number(arr[0]) || 255, Number(arr[1]) || 255, Number(arr[2]) || 175];
      if (typeof color === 'object' && color !== null) {
        var r = Number(color[0] != null ? color[0] : color['1'] != null ? color['1'] : color.r) || 255;
        var g = Number(color[1] != null ? color[1] : color['2'] != null ? color['2'] : color.g) || 255;
        var b = Number(color[2] != null ? color[2] : color['3'] != null ? color['3'] : color.b) || 175;
        return [r, g, b];
      }
      return def;
    },
    bodyHtml: function(str) {
      if (str == null) return '';
      var escaped = this.escape(String(str));
      return this.colorize(escaped);
    },
    colorize: function(str) {
      var s = "<span>" + (str.replace(/\^([0-9])/g, function() { return "</span><span>"; })) + "</span>";
      var styleDict = { '*': 'font-weight: bold;', '_': 'text-decoration: underline;', '~': 'text-decoration: line-through;', '=': 'text-decoration: underline line-through;', 'r': 'text-decoration: none;font-weight: normal;' };
      var styleRegex = /\^(\_|\*|\=|\~|\/|r)(.*?)(?=$|\^r|<\/em>)/;
      while (s.match(styleRegex)) {
        s = s.replace(styleRegex, function(_, style, inner) { return '<em style="' + styleDict[style] + '">' + inner + '</em>'; });
      }
      return s.replace(/<span[^>]*><\/span[^>]*>/g, '');
    },
    escape: function(unsafe) {
      if (this.templateId === 'warning' || this.templateId === 'system') return String(unsafe);
      var text = String(unsafe);
      if (text.startsWith('/')) {
        return text.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;').replace(/"/g, '&quot;').replace(/'/g, '&#039;');
      }
      return text.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;').replace(/"/g, '&quot;').replace(/'/g, '&#039;');
    }
  },
  props: {
    templates: { type: Object },
    args: { type: Array },
    template: { type: String, default: null },
    templateId: { type: String, default: function() { return (window.CONFIG && window.CONFIG.defaultTemplateId) || 'default'; } },
    headerDisplay: { type: Number, default: 0 },
    messageLabel: { type: String, default: null },
    multiline: { type: Boolean, default: false },
    color: { type: Array, default: false },
    bgcolor: { type: Array, default: false }
  }
});

var JC_SUGGESTIONS_VISIBLE = 4;

Vue.component('suggestions', {
  template: '#suggestions_template',
  props: ['message', 'suggestions', 'selected'],
  data: function() { return {}; },
  updated: function() { this.fitHeight(); },
  mounted: function() {
    var self = this;
    if (window.ResizeObserver) this._ro = new ResizeObserver(function() {
      if (self._roRaf) return;
      self._roRaf = requestAnimationFrame(function() { self._roRaf = 0; self.fitHeight(); });
    });
    this.fitHeight();
    if (document.fonts && document.fonts.ready) document.fonts.ready.then(function() { self.fitHeight(); });
  },
  beforeDestroy: function() { if (this._ro) this._ro.disconnect(); if (this._roRaf) cancelAnimationFrame(this._roRaf); },
  methods: {
    applySuggestion: function(suggestion) { this.$emit('apply-suggestion', suggestion); },
    scroller: function() { return this.$el && this.$el.querySelector && this.$el.querySelector('.suggestions'); },
    fitHeight: function() {
      var list = this.scroller();
      if (!list) return;
      var items = list.querySelectorAll('.suggestion');
      var watched = [].slice.call(items, 0, JC_SUGGESTIONS_VISIBLE);
      var prev = this._roItems || [];
      if (this._ro && (watched.length !== prev.length || watched.some(function(el, i) { return el !== prev[i]; }))) {
        this._ro.disconnect();
        watched.forEach(function(el) { this._ro.observe(el); }, this);
        this._roItems = watched;
      }
      var maxH = '', overflow = '';
      if (items.length > JC_SUGGESTIONS_VISIBLE) {
        var last = items[JC_SUGGESTIONS_VISIBLE - 1];
        var h = last.getBoundingClientRect().bottom - list.getBoundingClientRect().top + list.scrollTop;
        if (h > 0) { maxH = Math.ceil(h) + 'px'; overflow = 'auto'; }
      }
      if (list.style.maxHeight !== maxH) list.style.maxHeight = maxH;
      if (list.style.overflowY !== overflow) list.style.overflowY = overflow;
    }
  },
  watch: {
    selected: function(i) {
      var self = this;
      this.$nextTick(function() {
        var list = self.scroller(), el = list && list.querySelectorAll('.suggestion')[i];
        if (!el) return;
        var top = el.getBoundingClientRect().top - list.getBoundingClientRect().top + list.scrollTop;
        var bottom = top + el.offsetHeight;
        if (top < list.scrollTop) list.scrollTop = top;
        else if (bottom > list.scrollTop + list.clientHeight) list.scrollTop = bottom - list.clientHeight;
      });
    }
  },
  computed: {
    currentSuggestions: function() {
      if (this.message === '') return [];
      var self = this;
      var list = this.suggestions.filter(function(s) {
        if (!s.name.startsWith(self.message)) {
          var suggestionSplitted = s.name.split(' ');
          var messageSplitted = self.message.split(' ');
          for (var i = 0; i < messageSplitted.length; i++) {
            if (i >= suggestionSplitted.length) return i < suggestionSplitted.length + s.params.length;
            if (suggestionSplitted[i] !== messageSplitted[i]) return false;
          }
        }
        return true;
      });
      list.forEach(function(s) {
        s.disabled = !s.name.startsWith(self.message);
        s.params.forEach(function(p, index) {
          var wType = (index === s.params.length - 1) ? '.' : '\\S';
          var regex = new RegExp(s.name + ' (?:\\S+ ){' + index + '}(?:' + wType + '*)$', 'g');
          var match = self.message.match(regex);
          p.disabled = match == null;
          p.active = match != null;
        });
      });
      return list;
    }
  }
});

var JC_EMOJI_CATS = [
  ['smileys', 'fa-face-smile', '😀 😃 😄 😁 😆 😅 🤣 😂 🙂 🙃 😉 😊 😇 🥰 😍 🤩 😘 😗 😚 😋 😛 😜 🤪 😝 🤑 🤗 🤭 🤫 🤔 🤐 🤨 😐 😑 😶 😏 😒 🙄 😬 😌 😔 😪 🤤 😴 😷 🤒 🤕 🤢 🤮 🥵 🥶 🥴 😵 🤯 🤠 🥳 😎 🤓 🧐 😕 😟 🙁 😮 😯 😲 😳 🥺 😦 😧 😨 😰 😥 😢 😭 😱 😖 😣 😞 😓 😩 😫 🥱 😤 😡 😠 🤬 😈 👿 💀 ☠️ 💩 🤡 👹 👺 👻 👽 🤖'.split(' ')],
  ['people', 'fa-hand', '👋 🤚 🖐️ ✋ 🖖 👌 🤌 🤏 ✌️ 🤞 🤟 🤘 🤙 👈 👉 👆 👇 ☝️ 👍 👎 ✊ 👊 🤛 🤜 👏 🙌 👐 🤲 🤝 🙏 ✍️ 💪 🦾 👀 👁️ 👅 👄 🧠 💅 🤳 🙋 🙅 🙆 🤷 🤦 🙇 💁'.split(' ')],
  ['hearts', 'fa-heart', '❤️ 🧡 💛 💚 💙 💜 🖤 🤍 🤎 💔 ❣️ 💕 💞 💓 💗 💖 💘 💝 💟 💋 💯 💢 💥 💫 💦 💨 🕳️ 💬 🗨️ 💭 💤 🔥 ✨ ⭐ 🌟 ⚡ 🎉 🎊'.split(' ')],
  ['travel', 'fa-car', '🚗 🚕 🚙 🚌 🏎️ 🚓 🚑 🚒 🚐 🚚 🚛 🚜 🏍️ 🛵 🚲 🛴 🚨 🚔 🚍 🚘 🚖 ✈️ 🚁 🛥️ 🚤 ⛵ 🚢 ⛽ 🚦 🗺️ 🏠 🏢 🏥 🏦 🏪 🏨 🏛️ ⛪ 🏗️ 🌆 🌃 🌉'.split(' ')],
  ['food', 'fa-burger', '🍏 🍎 🍐 🍊 🍋 🍌 🍉 🍇 🍓 🍒 🍑 🥭 🍍 🥥 🥝 🍅 🥑 🍆 🥔 🥕 🌽 🌶️ 🥒 🥬 🍞 🥐 🧀 🥚 🍳 🥓 🍔 🍟 🍕 🌭 🥪 🌮 🌯 🍝 🍜 🍣 🍤 🍩 🍪 🎂 🍰 🍫 🍬 🍭 ☕ 🍺 🍻 🥂 🍷 🥃 🍸 🍹 🧃 🥤'.split(' ')],
  ['activity', 'fa-futbol', '⚽ 🏀 🏈 ⚾ 🎾 🏐 🏉 🎱 🏓 🏸 🥊 🥋 ⛳ 🎣 🏹 🎮 🕹️ 🎲 ♟️ 🎯 🎳 🎰 🎸 🎹 🥁 🎤 🎧 🎬 🏆 🥇 🥈 🥉 🏅'.split(' ')],
  ['objects', 'fa-lightbulb', '📱 💻 ⌨️ 🖥️ 📷 📹 📞 ☎️ 📺 📻 ⏰ ⌛ 💡 🔦 💸 💵 💰 💳 💎 ⚖️ 🔧 🔨 🛠️ ⛏️ 🔩 ⚙️ 🔫 💣 🔪 🗡️ ⚔️ 🛡️ 🚬 💊 💉 🩸 🩹 🔑 🗝️ 🔒 🔓 📦 ✉️ 📜 📄 📌 📎 ✂️'.split(' ')],
  ['symbols', 'fa-hashtag', '✅ ❌ ❎ ⭕ 🛑 ⛔ 🚫 ⚠️ 🚸 ❗ ❕ ❓ ❔ ‼️ ⁉️ 🔅 🔆 ♻️ ✔️ ☑️ ➕ ➖ ➗ ✖️ 💲 ©️ ®️ ™️ 🔴 🟠 🟡 🟢 🔵 🟣 ⚫ ⚪ 🟥 🟧 🟨 🟩 🟦 🟪 ⬛ ⬜ ▶️ ⏸️ ⏹️ ⏺️ 🔊 🔇 🔔 🔕 🆗 🆕 🆒 🆓 🆘 🆙'.split(' ')]
];
var JC_EMOJI_RECENT_MAX = 24;

var JC_BASE_FONTS = ['Poppins', 'Montserrat', 'Roboto', 'Open Sans', 'Lato', 'Kanit'];
var JC_EXTRA_FONTS = [
  ['Inter', 'wght@100..900'],
  ['Nunito', 'wght@200..1000'],
  ['Raleway', 'wght@100..900'],
  ['Rubik', 'wght@300..900'],
  ['Work Sans', 'wght@100..900'],
  ['Quicksand', 'wght@300..700'],
  ['Outfit', 'wght@100..900'],
  ['Manrope', 'wght@200..800'],
  ['DM Sans', 'wght@100..1000'],
  ['Plus Jakarta Sans', 'wght@200..800'],
  ['Urbanist', 'wght@100..900'],
  ['Lexend', 'wght@100..900'],
  ['Sora', 'wght@100..800'],
  ['Mulish', 'wght@200..1000'],
  ['Archivo', 'wght@100..900'],
  ['Heebo', 'wght@100..900'],
  ['Noto Sans', 'wght@100..900'],
  ['Source Sans 3', 'wght@200..900'],
  ['Fira Sans', 'wght@100;200;300;400;500;600;700;800;900'],
  ['Barlow', 'wght@100;200;300;400;500;600;700;800;900'],
  ['Ubuntu', 'wght@300;400;500;700'],
  ['PT Sans', 'wght@400;700'],
  ['Cabin', 'wght@400..700'],
  ['Signika', 'wght@300..700'],
  ['Exo 2', 'wght@100..900'],
  ['Josefin Sans', 'wght@100..700'],
  ['Comfortaa', 'wght@300..700'],
  ['Space Grotesk', 'wght@300..700'],
  ['Roboto Condensed', 'wght@100..900'],
  ['Roboto Slab', 'wght@100..900'],
  ['Oswald', 'wght@200..700'],
  ['Teko', 'wght@300..700'],
  ['Saira', 'wght@100..900'],
  ['Rajdhani', 'wght@300;400;500;600;700'],
  ['Titillium Web', 'wght@200;300;400;600;700;900'],
  ['Chakra Petch', 'wght@300;400;500;600;700'],
  ['Orbitron', 'wght@400..900'],
  ['Audiowide', ''],
  ['Russo One', ''],
  ['Righteous', ''],
  ['Bebas Neue', ''],
  ['Anton', ''],
  ['Bangers', ''],
  ['Bungee', ''],
  ['Press Start 2P', ''],
  ['Merriweather', 'wght@300..900'],
  ['Playfair Display', 'wght@400..900'],
  ['Lora', 'wght@400..700'],
  ['Roboto Mono', 'wght@100..700'],
  ['JetBrains Mono', 'wght@100..800'],
  ['Caveat', 'wght@400..700'],
  ['Dancing Script', 'wght@400..700'],
  ['Pacifico', ''],
  ['Permanent Marker', '']
];
var JC_FONTS = JC_BASE_FONTS.concat(JC_EXTRA_FONTS.map(function(f) { return f[0]; }));
(function loadExtraFonts() {
  JC_EXTRA_FONTS.forEach(function(f) {
    var link = document.createElement('link');
    link.rel = 'stylesheet';
    link.href = 'https://fonts.googleapis.com/css2?family=' + f[0].replace(/ /g, '+') + (f[1] ? ':' + f[1] : '') + '&display=swap';
    document.head.appendChild(link);
  });
})();

var JC_DEFAULT_THEME = {
  msgBg: '#000000', msgAlpha: 62,
  inputBg: '#000000', inputAlpha: 62,
  fieldBg: '#313c4b', fieldAlpha: 77,
  text: '#ffffff',
  accent: '#92c9da',
  radius: 6,
  font: 'Poppins',
  fontScale: 100,
  lineHeight: 1.9,
  letterSpacing: 0.5,
  textCase: 'none',
  italic: false,
  shadow: true,
  outline: false,
  glow: false,
  widthScale: 100,
  fadeSeconds: null,
  animations: true,
  layout: 'v2',
  bubbleStyle: 'pill'
};

var JC_BUBBLE_STYLES = ['pill', 'speech', 'minimal', 'glass', 'neon', 'card'];
var JC_LAYOUTS = ['v2', 'classic', 'bubble', 'accent', 'minimal', 'glass', 'card', 'tag', 'neon', 'terminal', 'compact', 'aqua', 'speech'];
var JC_DEFAULT_WEIGHT = 300;

var JC_COLOR_KEYS = ['msgBg', 'inputBg', 'fieldBg', 'text', 'accent'];
var JC_NUMBER_RULES = {
  msgAlpha: [0, 100], inputAlpha: [0, 100], fieldAlpha: [0, 100],
  radius: [0, 16], fontScale: [80, 130], lineHeight: [1.2, 2.4], letterSpacing: [-1, 4], widthScale: [70, 150]
};
var JC_SHARE_KEYS = ['msgBg', 'msgAlpha', 'inputBg', 'inputAlpha', 'fieldBg', 'fieldAlpha', 'text', 'accent', 'radius', 'font', 'fontScale', 'lineHeight', 'letterSpacing', 'textCase', 'italic', 'shadow', 'outline', 'glow', 'layout', 'bubbleStyle'];
var JC_TEXT_CASES = ['none', 'uppercase', 'lowercase', 'capitalize'];
var JC_SHARE_PREFIX = 'JC2-';

function jcClamp(v, min, max, def) {
  v = Number(v);
  if (!isFinite(v)) return def;
  return Math.min(max, Math.max(min, v));
}
function jcParseHex(str) {
  if (typeof str !== 'string') return null;
  var s = str.trim().replace(/^#/, '');
  if (/^[0-9a-f]{3}$/i.test(s)) s = s.charAt(0) + s.charAt(0) + s.charAt(1) + s.charAt(1) + s.charAt(2) + s.charAt(2);
  if (!/^[0-9a-f]{6}$/i.test(s)) return null;
  return '#' + s.toLowerCase();
}
function jcHexToRgb(hex) {
  var h = jcParseHex(hex) || '#000000';
  return [parseInt(h.substr(1, 2), 16), parseInt(h.substr(3, 2), 16), parseInt(h.substr(5, 2), 16)];
}
function jcRgbToHex(rgb) {
  return '#' + rgb.map(function(c) {
    var x = Math.round(jcClamp(c, 0, 255, 0)).toString(16);
    return x.length < 2 ? '0' + x : x;
  }).join('');
}
function jcRgba(hex, alpha) {
  var c = jcHexToRgb(hex);
  return 'rgba(' + c[0] + ', ' + c[1] + ', ' + c[2] + ', ' + (Math.round(jcClamp(alpha, 0, 1, 1) * 1000) / 1000) + ')';
}
function jcLighten(hex, amount) {
  return jcRgbToHex(jcHexToRgb(hex).map(function(c) { return c + (255 - c) * amount; }));
}
function jcLuminance(hex) {
  var c = jcHexToRgb(hex);
  return (0.299 * c[0] + 0.587 * c[1] + 0.114 * c[2]) / 255;
}
function jcRgbToHsv(rgb) {
  var r = rgb[0] / 255, g = rgb[1] / 255, b = rgb[2] / 255;
  var max = Math.max(r, g, b), min = Math.min(r, g, b), d = max - min, h = 0;
  if (d !== 0) {
    if (max === r) h = ((g - b) / d) % 6;
    else if (max === g) h = (b - r) / d + 2;
    else h = (r - g) / d + 4;
    h *= 60;
    if (h < 0) h += 360;
  }
  return [h, max === 0 ? 0 : d / max, max];
}
function jcHsvToRgb(h, s, v) {
  var c = v * s, x = c * (1 - Math.abs((h / 60) % 2 - 1)), m = v - c, r = 0, g = 0, b = 0;
  if (h < 60) { r = c; g = x; }
  else if (h < 120) { r = x; g = c; }
  else if (h < 180) { g = c; b = x; }
  else if (h < 240) { g = x; b = c; }
  else if (h < 300) { r = x; b = c; }
  else { r = c; b = x; }
  return [(r + m) * 255, (g + m) * 255, (b + m) * 255];
}
function jcNormalizeTheme(raw, base) {
  var t = Object.assign({}, base || JC_DEFAULT_THEME);
  if (!raw || typeof raw !== 'object') return t;
  JC_COLOR_KEYS.forEach(function(k) {
    var hex = jcParseHex(raw[k]);
    if (hex) t[k] = hex;
  });
  Object.keys(JC_NUMBER_RULES).forEach(function(k) {
    if (raw[k] == null) return;
    var r = JC_NUMBER_RULES[k];
    var n = jcClamp(raw[k], r[0], r[1], t[k]);
    t[k] = k === 'lineHeight' ? Math.round(n * 10) / 10 : k === 'letterSpacing' ? Math.round(n * 2) / 2 : Math.round(n);
  });
  if (JC_FONTS.indexOf(raw.font) > -1) t.font = raw.font;
  if (typeof raw.shadow === 'boolean') t.shadow = raw.shadow;
  ['italic', 'outline', 'glow'].forEach(function(k) { if (typeof raw[k] === 'boolean') t[k] = raw[k]; });
  if (JC_TEXT_CASES.indexOf(raw.textCase) > -1) t.textCase = raw.textCase;
  t.animations = true;
  if (JC_LAYOUTS.indexOf(raw.layout) > -1) t.layout = raw.layout;
  if (JC_BUBBLE_STYLES.indexOf(raw.bubbleStyle) > -1) t.bubbleStyle = raw.bubbleStyle;
  if (raw.fadeSeconds != null) t.fadeSeconds = Math.round(jcClamp(raw.fadeSeconds, 2, 30, 8));
  return t;
}
function jcNormalizeWeight(w) {
  return Math.round(jcClamp(w, 100, 900, JC_DEFAULT_WEIGHT) / 100) * 100;
}

Vue.component('jc-slider', {
  template: '#jc_slider_template',
  props: {
    label: String,
    value: [Number, String],
    min: { type: Number, default: 0 },
    max: { type: Number, default: 100 },
    step: { type: Number, default: 1 },
    display: [String, Number]
  },
  computed: {
    pct: function() {
      var span = (this.max - this.min) || 1;
      return jcClamp(((Number(this.value) - this.min) / span) * 100, 0, 100, 0);
    }
  },
  methods: {
    onInput: function(e) { this.$emit('input', Number(e.target.value)); }
  }
});

Vue.component('jc-color', {
  template: '#jc_color_template',
  props: {
    label: String,
    value: { type: String, default: '#000000' },
    alpha: { type: Number, default: null },
    open: { type: Boolean, default: false }
  },
  data: function() {
    var hsv = jcRgbToHsv(jcHexToRgb(this.value));
    return {
      h: hsv[0], s: hsv[1], v: hsv[2],
      quick: ['#000000', '#ffffff', '#313c4b', '#92c9da', '#6aa8ff', '#4ade80', '#fbbf24', '#ff5c6c', '#a78bfa']
    };
  },
  watch: {
    value: function(nv) {
      if (jcParseHex(nv) === this.currentHex()) return;
      var hsv = jcRgbToHsv(jcHexToRgb(nv));
      this.h = hsv[0]; this.s = hsv[1]; this.v = hsv[2];
    }
  },
  computed: {
    hasAlpha: function() { return this.alpha !== null && this.alpha !== undefined; },
    cssColor: function() { return jcRgba(this.value, this.hasAlpha ? this.alpha / 100 : 1); },
    hueColor: function() { return 'hsl(' + Math.round(this.h) + ', 100%, 50%)'; },
    dotStyle: function() { return { left: (this.s * 100) + '%', top: ((1 - this.v) * 100) + '%', background: this.value }; },
    alphaStyle: function() {
      return { background: 'linear-gradient(to right, ' + jcRgba(this.value, 0) + ', ' + jcRgba(this.value, 1) + '), repeating-conic-gradient(#8a919c 0% 25%, #d5dae1 0% 50%) 0 0 / 0.6em 0.6em' };
    }
  },
  beforeDestroy: function() { this.stopDrag(); },
  methods: {
    currentHex: function() { return jcRgbToHex(jcHsvToRgb(this.h, this.s, this.v)); },
    emitColor: function() { this.$emit('input', this.currentHex()); },
    startDrag: function(e) {
      var self = this;
      this.stopDrag();
      this._move = function(ev) {
        var el = self.$refs.sv;
        if (!el) return;
        var rect = el.getBoundingClientRect();
        self.s = jcClamp((ev.clientX - rect.left) / rect.width, 0, 1, 0);
        self.v = 1 - jcClamp((ev.clientY - rect.top) / rect.height, 0, 1, 0);
        self.emitColor();
      };
      this._up = function() { self.stopDrag(); };
      window.addEventListener('mousemove', this._move);
      window.addEventListener('mouseup', this._up);
      this._move(e);
    },
    stopDrag: function() {
      if (this._move) window.removeEventListener('mousemove', this._move);
      if (this._up) window.removeEventListener('mouseup', this._up);
      this._move = null;
      this._up = null;
    },
    onHue: function(e) {
      this.h = jcClamp(e.target.value, 0, 360, 0);
      if (this.h === 360) this.h = 359.9;
      this.emitColor();
    },
    onAlpha: function(e) { this.$emit('alpha', Math.round(jcClamp(e.target.value, 0, 100, 100))); },
    onHex: function(e) {
      var hex = jcParseHex(e.target.value);
      if (hex) this.pick(hex);
      else e.target.value = this.value;
    },
    pick: function(hex) {
      var hsv = jcRgbToHsv(jcHexToRgb(hex));
      this.h = hsv[0]; this.s = hsv[1]; this.v = hsv[2];
      this.$emit('input', jcParseHex(hex));
    }
  }
});

window.APP = {
  template: '#app_template',
  name: 'app',
  data: function() {
    return {
      style: (window.CONFIG && window.CONFIG.style) || {},
      showInput: false,
      showWindow: false,
      showMessages: true,
      shouldHide: true,
      labels: {},
      locale: null,
      backingSuggestions: [],
      removedSuggestions: [],
      templates: (window.CONFIG && window.CONFIG.templates) || {},
      message: '',
      messages: [],
      storedMessages: [],
      oldMessages: [],
      oldMessagesIndex: -1,
      tplBackups: [],
      msgTplBackups: [],
      showSettings: false,
      inputPosition: (window.CONFIG && window.CONFIG.defaultPositions) ? { x: window.CONFIG.defaultPositions.input.x, y: window.CONFIG.defaultPositions.input.y } : { x: 0.8, y: 2 },
      messagesPosition: (window.CONFIG && window.CONFIG.defaultPositions) ? { x: window.CONFIG.defaultPositions.messages.x, y: window.CONFIG.defaultPositions.messages.y } : { x: 0.8, y: 1.5 },
      baselineInputY: (window.CONFIG && window.CONFIG.defaultPositions) ? window.CONFIG.defaultPositions.input.y : 2,
      baselineMessagesY: (window.CONFIG && window.CONFIG.defaultPositions) ? window.CONFIG.defaultPositions.messages.y : 1.5,
      baselineInputX: (window.CONFIG && window.CONFIG.defaultPositions) ? window.CONFIG.defaultPositions.input.x : 1,
      baselineMessagesX: (window.CONFIG && window.CONFIG.defaultPositions) ? window.CONFIG.defaultPositions.messages.x : 0.8,
      textCases: JC_TEXT_CASES,
      fontWeight: JC_DEFAULT_WEIGHT,
      theme: Object.assign({}, JC_DEFAULT_THEME),
      settingsTab: 'general',
      settingsTabs: [
        { id: 'general', icon: 'fas fa-sliders', key: 'settings.tabGeneral', fallback: 'General' },
        { id: 'text', icon: 'fas fa-font', key: 'settings.tabText', fallback: 'Text' },
        { id: 'colors', icon: 'fas fa-droplet', key: 'settings.tabColors', fallback: 'Colors' },
        { id: 'themes', icon: 'fas fa-swatchbook', key: 'settings.tabThemes', fallback: 'Themes' }
      ],
      fontOptions: JC_FONTS,
      layouts: JC_LAYOUTS,
      bubbleStyles: JC_BUBBLE_STYLES,
      openColor: null,
      fontSearch: '',
      fontOpen: false,
      importCode: '',
      shareStatus: { text: '', error: false },
      copiedFlash: false,
      settingsSide: 'right',
      limitEnabled: true,
      maxLength: 100,
      draggingChat: false,
      messageFitContent: false,
      sugIndex: -1,
      showEmoji: false,
      emojiSec: 0,
      emojiRecent: [],
      meDo3DNUIEnabled: false,
      worldMeDoBubbles: [],
      typingDots: []
    };
  },
  destroyed: function() {
    clearInterval(this.focusTimer);
    window.removeEventListener('message', this.listener);
    if (this._escHandler) window.removeEventListener('keydown', this._escHandler);
  },
  mounted: function() {
    try { localStorage.removeItem('chatMessageHistory'); } catch (e) {}
    post('http://jc_chat/loaded', JSON.stringify({}));
    var self = this;
    this.listener = window.addEventListener('message', function(event) {
      var item = event.data || event.detail;
      if (self[item.type]) self[item.type](item);
    });
    this.loadSettings();
    this.loadMessageHistory();
    this._escHandler = function(e) {
      var isEsc = (e.key === 'Escape' || e.which === 27);
      if (!isEsc) return;
      if (self.showSettings) { e.preventDefault(); self.toggleSettings(); return; }
      if (self.showEmoji) { e.preventDefault(); self.showEmoji = false; return; }
      if (self.showInput) { e.preventDefault(); self.hideInput(true); return; }
    };
    window.addEventListener('keydown', this._escHandler);
    window.addEventListener('resize', function() { if (self.showSettings) self.fitPreview(); });
    setTimeout(function() {
      try {
        var hasLabels = self.labels && Object.keys(self.labels).length > 0;
        if (!hasLabels) post('http://jc_chat/requestLocale', JSON.stringify({}));
      } catch (e) {}
    }, 800);
  },
  watch: {
    'theme.widthScale': function() { this.$nextTick(this.fitPreview); },
    message: function() { this.sugIndex = -1; },
    showInput: function(v) { if (!v) this.showEmoji = false; },
    messages: function() {
      if (this.showWindowTimer) clearTimeout(this.showWindowTimer);
      this.showWindow = true;
      this.storedMessages = this.messages.slice();
      this.resetShowWindowTimer();
      var messagesObj = this.$refs.messages;
      this.$nextTick(function() { messagesObj.scrollTop = messagesObj.scrollHeight; });
    }
  },
  computed: {
    atDefaultPosition: function() {
      return Math.abs(this.inputPosition.x - Math.max(1, this.baselineInputX)) < 0.3 && Math.abs(this.inputPosition.y - this.baselineInputY) < 0.3;
    },
    suggestions: function() {
      var list = this.backingSuggestions.filter(function(el) {
        if (this.removedSuggestions.indexOf(el.name) > -1) return false;
        if (Array.isArray(el.params) && el.params.length > 0) el.paramsText = el.params.join(' ');
        else el.paramsText = '';
        return true;
      }.bind(this));
      // Commands with a description or arguments go first, bare command names last
      var described = function(el) { return !!(el.help || (el.params && el.params.length)); };
      return list.filter(described).concat(list.filter(function(el) { return !described(el); }));
    },
    windowStyle: function() {
      var s = Object.assign({}, this.style);
      s.width = 'calc(30% * ' + (this.theme.widthScale / 100) + ')';
      if (this.messagesPosition) { s.left = this.messagesPosition.x + '%'; s.top = this.messagesPosition.y + '%'; }
      return s;
    },
    inputStyle: function() {
      var p = this.inputPosition || { x: 1, y: 28 };
      return { left: p.x + '%', top: p.y + '%' };
    },
    emojiSections: function() {
      var secs = [];
      if (this.emojiRecent.length) secs.push({ key: 'recent', icon: 'fa-clock', list: this.emojiRecent });
      JC_EMOJI_CATS.forEach(function(c) { secs.push({ key: c[0], icon: c[1], list: c[2] }); });
      return secs;
    },
    filteredFonts: function() {
      var q = String(this.fontSearch || '').trim().toLowerCase();
      if (!q) return this.fontOptions;
      return this.fontOptions.filter(function(f) { return f.toLowerCase().indexOf(q) > -1; });
    },
    fadeSeconds: function() {
      if (this.theme.fadeSeconds != null) return this.theme.fadeSeconds;
      var ms = (window.CONFIG && window.CONFIG.fadeTimeout) || 8000;
      return Math.round(jcClamp(ms / 1000, 2, 30, 8));
    },
    fontWeightName: function() {
      var names = {
        100: ['thin', 'Thin (100)'], 200: ['extraLight', 'Extra Light (200)'], 300: ['light', 'Light (300)'],
        400: ['normal', 'Normal (400)'], 500: ['medium', 'Medium (500)'], 600: ['semiBold', 'Semi Bold (600)'],
        700: ['bold', 'Bold (700)'], 800: ['extraBold', 'Extra Bold (800)'], 900: ['black', 'Black (900)']
      };
      var n = names[this.fontWeight] || names[JC_DEFAULT_WEIGHT];
      return this.t('fontWeight.' + n[0], n[1]);
    },
    charCount: function() {
      var msg = this.message || '';
      if (this.isSlashMe(msg)) return this.getMeBody(msg).length;
      return msg.length;
    }
  },
  methods: {
    ON_CLEAR_HISTORY: function() { try { localStorage.removeItem('chatMessageHistory'); this.oldMessages = []; this.oldMessagesIndex = -1; } catch (e) {} },
    ON_LOCALE: function(payload) {
      if (payload.labels && typeof payload.labels === 'object') { this.labels = payload.labels; this.applyLocaleTemplates(); return; }
      if (typeof payload.labelsJson === 'string' && payload.labelsJson.length > 0) {
        try {
          var parsed = JSON.parse(payload.labelsJson);
          if (parsed && typeof parsed === 'object') { this.labels = parsed; this.applyLocaleTemplates(); }
        } catch (e) { console.warn('Error parsing labelsJson:', e); }
      }
    },
    applyLocaleTemplates: function() {
      try {
        var H = (this.labels && this.labels.headers) || {};
        var base = (window.CONFIG && window.CONFIG.templates) ? window.CONFIG.templates : {};
        var localized = Object.assign({}, base);
        Object.keys(base).forEach(function(tpl) {
          var html = base[tpl];
          if (H && typeof H === 'object') {
            html = html.replace(/(class="[\w-]*header">)([^<\-]+)([ -]*)(\[?\{?\d*\}?\]?\)?)/i, function(match, p1, p2, p3, p4) {
              if (H[tpl]) return p1 + H[tpl] + p3 + (p4 || '');
              return match;
            });
          }
          localized[tpl] = html;
        });
        this.templates = localized;
      } catch (e) { console.warn('applyLocaleTemplates error:', e); }
    },
    t: function(key, fallback) {
      var missing = (fallback != null) ? fallback : key;
      try {
        var parts = String(key || '').split('.');
        var cur = this.labels || {};
        for (var i = 0; i < parts.length; i++) {
          if (cur && Object.prototype.hasOwnProperty.call(cur, parts[i])) cur = cur[parts[i]];
          else return missing;
        }
        return (typeof cur === 'string') ? cur : missing;
      } catch (e) { return missing; }
    },
    ON_SCREEN_STATE_CHANGE: function(payload) { this.shouldHide = payload.shouldHide; },
    ON_OPEN: function() {
      this.showInput = true;
      this.showWindow = true;
      this.showMessages = true;
      if (this.storedMessages.length > 0) this.messages = this.storedMessages.slice();
      if (this.showWindowTimer) clearTimeout(this.showWindowTimer);
      var self = this;
      this.$nextTick(function() {
        var chatMessages = document.querySelector('.chat-messages');
        if (chatMessages) {
          chatMessages.classList.add('slide-in-left');
          setTimeout(function() { chatMessages.classList.remove('slide-in-left'); }, 260);
        }
      });
      this.$nextTick(function() {
        if (self.$refs.input) {
          self.$refs.input.focus();
          var len = self.$refs.input.value.length;
          self.$refs.input.setSelectionRange(len, len);
          try {
            var draft = localStorage.getItem('chatDraft');
            if (typeof draft === 'string') { self.message = draft; self.resize(); }
          } catch (err) {}
        }
      });
      this.$nextTick(function() { self.updateChatPosition(); });
      this.focusTimer = setInterval(function() {
        if (this.$refs.input) {
          this.$refs.input.focus();
          var l = this.$refs.input.value.length;
          this.$refs.input.setSelectionRange(l, l);
          clearInterval(this.focusTimer);
        } else clearInterval(this.focusTimer);
      }.bind(this), 100);
    },
    sanitizeHtml: function(text) {
      if (!text) return text;
      return String(text).replace(/</g, '&lt;').replace(/>/g, '&gt;');
    },
    sanitizeArgs: function(args) {
      if (!args || !Array.isArray(args)) return args;
      var self = this;
      return args.map(function(arg) {
        if (typeof arg === 'string') return self.sanitizeHtml(arg);
        if (Array.isArray(arg)) return self.sanitizeArgs(arg);
        if (typeof arg === 'object' && arg !== null) {
          var result = {};
          for (var k in arg) {
            if (Object.prototype.hasOwnProperty.call(arg, k)) {
              result[k] = typeof arg[k] === 'string' ? self.sanitizeHtml(arg[k]) : (Array.isArray(arg[k]) ? self.sanitizeArgs(arg[k]) : arg[k]);
            }
          }
          return result;
        }
        return arg;
      });
    },
    isSlashMe: function(msg) { return /^\s*\/me\b/i.test(msg || ''); },
    getMeBody: function(msg) {
      var m = msg || '';
      if (!this.isSlashMe(m)) return m;
      var after = m.replace(/^\s*\/me\b/i, '');
      return after.startsWith(' ') ? after.slice(1) : after;
    },
    ON_MESSAGE: function(payload) {
      if (!payload.message || payload.message.args == null) return;
      var args = payload.message.args;
      if (!Array.isArray(args) && typeof args === 'object' && args !== null) {
        var keys = Object.keys(args).filter(function(k) { return /^\d+$/.test(k); }).sort(function(a, b) { return Number(a) - Number(b); });
        args = keys.map(function(k) { return args[k]; });
      }
      if (!Array.isArray(args)) args = [];
      var safeMsgObj = Object.assign({}, payload.message, { args: args });
      safeMsgObj.args = this.sanitizeArgs(safeMsgObj.args);
      this.showWindow = true;
      this.showMessages = true;
      this.messages.push(safeMsgObj);
    },
    ON_CLEAR: function() { this.messages = []; },
    TYPING_DOTS: function(payload) {
      this.typingDots = Array.isArray(payload.dots) ? payload.dots : [];
    },
    WORLD_ME_DO_BUBBLES: function(payload) {
      if (!this.meDo3DNUIEnabled) {
        this.worldMeDoBubbles = [];
        return;
      }
      this.worldMeDoBubbles = Array.isArray(payload.bubbles) ? payload.bubbles : [];
    },
    ON_SUGGESTION_ADD: function(payload) {
      var suggestion = payload.suggestion;
      if (!Array.isArray(suggestion.params)) {
        if (typeof suggestion.params === 'string' && suggestion.params !== '') suggestion.params = [{ name: suggestion.params }];
        else if (suggestion.params == null) suggestion.params = [];
        else if (typeof suggestion.params === 'object') suggestion.params = Object.values(suggestion.params).map(function(p) { return { name: p }; });
        else suggestion.params = [];
      } else if (suggestion.params.length > 0 && typeof suggestion.params[0] === 'string') {
        suggestion.params = suggestion.params.map(function(p) { return { name: p }; });
      }
      var removedAt = this.removedSuggestions.indexOf(suggestion.name);
      if (removedAt > -1) {
        if (suggestion.auto) return;
        this.removedSuggestions.splice(removedAt, 1);
      }
      var duplicateSuggestion = this.backingSuggestions.find(function(a) { return a.name == suggestion.name; });
      if (duplicateSuggestion) {
        if (suggestion.help || suggestion.params.length) { duplicateSuggestion.help = suggestion.help || ''; duplicateSuggestion.params = suggestion.params; }
        return;
      }
      delete suggestion.auto;
      suggestion.help = suggestion.help || '';
      this.backingSuggestions.push(suggestion);
    },
    ON_SUGGESTION_REMOVE: function(payload) {
      if (this.removedSuggestions.indexOf(payload.name) <= -1) this.removedSuggestions.push(payload.name);
    },
    ON_TEMPLATE_ADD: function(payload) {
      if (this.templates[payload.template.id]) this.warn('Tried to add duplicate template \'' + payload.template.id + '\'');
      else this.templates[payload.template.id] = payload.template.html;
    },
    ON_UPDATE_THEMES: function(payload) {
      this.removeThemes();
      this.setThemes(payload.themes);
    },
    removeThemes: function() {
      for (var i = 0; i < document.styleSheets.length; i++) {
        var node = document.styleSheets[i].ownerNode;
        if (node.getAttribute('data-theme')) node.parentNode.removeChild(node);
      }
      this.tplBackups.reverse();
      this.tplBackups.forEach(function(item) { item[0].innerText = item[1]; });
      this.tplBackups = [];
      this.msgTplBackups.reverse();
      this.msgTplBackups.forEach(function(item) { this.templates[item[0]] = item[1]; }.bind(this));
      this.msgTplBackups = [];
    },
    setThemes: function(themes) {
      var self = this;
      Object.keys(themes).forEach(function(id) {
        var data = themes[id];
        if (data.style) {
          var style = document.createElement('style');
          style.type = 'text/css';
          style.setAttribute('data-theme', id);
          style.appendChild(document.createTextNode(data.style));
          document.head.appendChild(style);
        }
        if (data.styleSheet) {
          var link = document.createElement('link');
          link.rel = 'stylesheet';
          link.type = 'text/css';
          link.href = data.baseUrl + data.styleSheet;
          link.setAttribute('data-theme', id);
          document.head.appendChild(link);
        }
        if (data.templates) {
          Object.keys(data.templates).forEach(function(tplId) {
            var elem = document.getElementById(tplId);
            if (elem) { self.tplBackups.push([elem, elem.innerText]); elem.innerText = data.templates[tplId]; }
          });
        }
        if (data.script) {
          var script = document.createElement('script');
          script.type = 'text/javascript';
          script.src = data.baseUrl + data.script;
          document.head.appendChild(script);
        }
        if (data.msgTemplates) {
          Object.keys(data.msgTemplates).forEach(function(tplId) {
            self.msgTplBackups.push([tplId, self.templates[tplId]]);
            self.templates[tplId] = data.msgTemplates[tplId];
          });
        }
      });
    },
    warn: function(msg) { this.messages.push({ args: [msg], template: '^3<b>CHAT-WARN</b>: ^0{0}' }); },
    resetShowWindowTimer: function() {
      if (this.showWindowTimer) clearTimeout(this.showWindowTimer);
      var self = this;
      this.showWindowTimer = setTimeout(function() {
        if (!self.showInput) {
          if (self.messages.length > 0) self.storedMessages = self.messages.slice();
          var chatMessages = document.querySelector('.chat-messages');
          if (chatMessages) chatMessages.classList.add('slide-out-left');
          setTimeout(function() {
            self.showMessages = false;
            self.showWindow = false;
            if (chatMessages) chatMessages.classList.remove('slide-out-left');
          }, 400);
        }
      }, this.theme.fadeSeconds != null ? this.theme.fadeSeconds * 1000 : ((window.CONFIG && window.CONFIG.fadeTimeout) || 8000));
    },
    keyUp: function() {
      var msg = this.message || '';
      var maxLen = this.limitEnabled ? (Number(this.maxLength) || 100) : null;
      if (maxLen) {
        if (this.isSlashMe(msg)) {
          var body = this.getMeBody(msg);
          if (body.length > maxLen) this.message = '/me ' + body.slice(0, maxLen);
        } else {
          if (msg.length > maxLen) this.message = msg.slice(0, maxLen);
        }
      }
      this.resize();
      try { localStorage.setItem('chatDraft', this.message || ''); } catch (err) {}
    },
    keyDown: function(e) {
      if (e.which === 27 && this.showSettings) { e.preventDefault(); this.toggleSettings(); return; }
      var sugs = this.visibleSuggestions();
      if ((e.which === 38 || e.which === 40) && sugs.length > 0) {
        e.preventDefault();
        var n = sugs.length, i = this.sugIndex;
        i = e.which === 40 ? (i + 1) % n : (i <= 0 ? n - 1 : i - 1);
        this.sugIndex = i;
        return;
      }
      if (e.which === 9) {
        e.preventDefault();
        if (this.sugIndex >= 0 && sugs[this.sugIndex]) this.applySuggestion(sugs[this.sugIndex]);
        else if (sugs.length === 1) this.applySuggestion(sugs[0]);
        return;
      }
      if (e.which === 38 || e.which === 40) { e.preventDefault(); this.moveOldMessageIndex(e.which === 38); }
      else if (e.which === 33) { var buf = document.getElementsByClassName('chat-messages')[0]; if (buf) buf.scrollTop = buf.scrollTop - 100; }
      else if (e.which === 34) { var buf = document.getElementsByClassName('chat-messages')[0]; if (buf) buf.scrollTop = buf.scrollTop + 100; }
    },
    moveOldMessageIndex: function(up) {
      if (up && this.oldMessages.length > this.oldMessagesIndex + 1) { this.oldMessagesIndex += 1; this.message = this.oldMessages[this.oldMessagesIndex]; }
      else if (!up && this.oldMessagesIndex - 1 >= 0) { this.oldMessagesIndex -= 1; this.message = this.oldMessages[this.oldMessagesIndex]; }
      else if (!up && this.oldMessagesIndex - 1 === -1) { this.oldMessagesIndex = -1; this.message = ''; }
    },
    visibleSuggestions: function() {
      var msg = this.message || '';
      if (msg.charAt(0) !== '/' || msg.indexOf(' ') > -1) return [];
      var c = this.$refs.sugg;
      return (c && c.currentSuggestions) || [];
    },
    toggleEmoji: function() {
      this.showEmoji = !this.showEmoji;
      if (this.showEmoji) {
        try { this.emojiRecent = JSON.parse(localStorage.getItem('chatEmojiRecent') || '[]').slice(0, JC_EMOJI_RECENT_MAX); } catch (e) { this.emojiRecent = []; }
        this.emojiSec = 0;
      }
      var self = this;
      this.$nextTick(function() { if (self.$refs.input) self.$refs.input.focus(); });
    },
    rememberEmoji: function(emoji) {
      try {
        var list = JSON.parse(localStorage.getItem('chatEmojiRecent') || '[]').filter(function(e) { return e !== emoji; });
        list.unshift(emoji);
        localStorage.setItem('chatEmojiRecent', JSON.stringify(list.slice(0, JC_EMOJI_RECENT_MAX)));
      } catch (e) {}
    },
    scrollToEmojiSection: function(i) {
      var box = this.$refs.emojiScroll;
      var sec = box && box.querySelector('[data-sec="' + i + '"]');
      if (!sec) return;
      box.scrollTop = sec.offsetTop - box.offsetTop;
      this.emojiSec = i;
    },
    onEmojiScroll: function() {
      var box = this.$refs.emojiScroll;
      if (!box) return;
      var secs = box.querySelectorAll('[data-sec]'), cur = 0;
      for (var i = 0; i < secs.length; i++) {
        if (secs[i].offsetTop - box.offsetTop <= box.scrollTop + 8) cur = Number(secs[i].getAttribute('data-sec'));
      }
      this.emojiSec = cur;
    },
    insertEmoji: function(emoji) {
      var input = this.$refs.input;
      var msg = this.message || '';
      var start = input ? input.selectionStart : msg.length;
      var end = input ? input.selectionEnd : msg.length;
      if (start == null) { start = msg.length; end = msg.length; }
      var next = msg.slice(0, start) + emoji + msg.slice(end);
      var maxLen = this.limitEnabled ? (Number(this.maxLength) || 100) : null;
      var bodyLen = this.isSlashMe(next) ? this.getMeBody(next).length : next.length;
      if (maxLen && bodyLen > maxLen) return;
      this.rememberEmoji(emoji);
      this.message = next;
      var self = this;
      this.$nextTick(function() {
        if (!self.$refs.input) return;
        var pos = start + emoji.length;
        self.$refs.input.focus();
        self.$refs.input.setSelectionRange(pos, pos);
        self.resize();
        try { localStorage.setItem('chatDraft', self.message || ''); } catch (err) {}
      });
    },
    applySuggestion: function(suggestion) {
      if (suggestion && suggestion.name) {
        this.message = suggestion.name + (suggestion.params && suggestion.params.length ? ' ' : '');
        var self = this;
        this.$nextTick(function() {
          if (self.$refs.input) {
            self.$refs.input.focus();
            var len = self.$refs.input.value.length;
            self.$refs.input.setSelectionRange(len, len);
            self.resize();
          }
        });
      }
    },
    resize: function() {
      var input = this.$refs.input;
      if (input) { input.style.height = '5px'; input.style.height = (input.scrollHeight + 2) + 'px'; }
    },
    send: function() {
      var sugs = this.visibleSuggestions();
      if (this.sugIndex >= 0 && sugs[this.sugIndex]) { this.applySuggestion(sugs[this.sugIndex]); return; }
      this.showEmoji = false;
      var msg = this.message || '';
      var maxLen = this.limitEnabled ? (Number(this.maxLength) || 100) : null;
      var toSend = '';
      if (this.isSlashMe(msg)) {
        var bodyFull = this.getMeBody(msg);
        var body = maxLen ? bodyFull.slice(0, maxLen) : bodyFull;
        toSend = body ? ('/me ' + body) : '/me';
      } else toSend = maxLen ? msg.slice(0, maxLen) : msg;
      if (toSend !== '' && this.showSettings) {
        post('http://jc_chat/chatResult', JSON.stringify({ message: toSend, keepOpen: true }));
        this.oldMessages.unshift(toSend);
        if (this.oldMessages.length > 50) this.oldMessages = this.oldMessages.slice(0, 50);
        this.oldMessagesIndex = -1;
        this.saveMessageHistory();
        this.message = '';
        try { localStorage.removeItem('chatDraft'); } catch (err) {}
        return;
      }
      if (toSend !== '') {
        post('http://jc_chat/chatResult', JSON.stringify({ message: toSend }));
        this.oldMessages.unshift(toSend);
        if (this.oldMessages.length > 50) this.oldMessages = this.oldMessages.slice(0, 50);
        this.oldMessagesIndex = -1;
        this.saveMessageHistory();
        try { localStorage.removeItem('chatDraft'); } catch (err) {}
        this.hideInput();
      } else this.hideInput(true);
    },
    hideInput: function(canceled) {
      if (canceled === undefined) canceled = false;
      if (this.showSettings) this.closeSettings(false);
      var chatInput = document.querySelector('.chat-input');
      if (chatInput) chatInput.style.animation = 'slideOutToLeft var(--anim-fast) var(--ease-in) forwards';
      var self = this;
      setTimeout(function() {
        self.message = '';
        if (canceled) { post('http://jc_chat/chatResult', JSON.stringify({ canceled: true })); try { localStorage.setItem('chatDraft', ''); } catch (err) {} }
        else { try { localStorage.removeItem('chatDraft'); } catch (err) {} }
        self.showInput = false;
        clearInterval(self.focusTimer);
        self.resetShowWindowTimer();
        if (chatInput) chatInput.style.animation = 'slideInFromLeft var(--anim-fast) var(--ease-out) 0s both';
      }, 120);
    },
    toggleSettings: function() {
      if (this.showSettings) this.closeSettings(false);
      else this.openSettings();
    },
    openSettings: function() {
      this._settingsSnapshot = JSON.stringify({ inputPosition: this.inputPosition, fontWeight: this.fontWeight, theme: this.theme });
      this.openColor = null;
      this.importCode = '';
      this.shareStatus = { text: '', error: false };
      this.settingsSide = 'right';
      this.showSettings = true;
      var self = this;
      this.$nextTick(function() { self.fitPreview(); self.placeSettingsPanel(); });
    },
    fitPreview: function() {
      var box = this.$refs.previewBox, stage = this.$refs.previewStage;
      if (!box || !stage) return;
      var vw = window.innerWidth || document.documentElement.clientWidth;
      var real = Math.min(1000, vw * 0.30 * ((this.theme.widthScale || 100) / 100));
      var cs = window.getComputedStyle(box);
      var inner = box.clientWidth - (parseFloat(cs.paddingLeft) || 0) - (parseFloat(cs.paddingRight) || 0);
      stage.style.width = real + 'px';
      stage.style.transform = 'scale(' + Math.min(1, inner / real) + ')';
    },
    closeSettings: function(keepChanges) {
      if (!this.showSettings) return;
      if (!keepChanges && this._settingsSnapshot) {
        try {
          var snap = JSON.parse(this._settingsSnapshot);
          this.inputPosition = snap.inputPosition;
          this.fontWeight = snap.fontWeight;
          this.theme = snap.theme;
          this.applyTheme();
        } catch (e) {}
      }
      this._settingsSnapshot = null;
      ['.chat-window', '.chat-input'].forEach(function(sel) {
        var el = document.querySelector(sel);
        if (el) el.style.animation = 'none';
      });
      this.showSettings = false;
    },
    selectSettingsTab: function(id) {
      this.settingsTab = id;
      this.fontOpen = false;
      this.openColor = null;
    },
    toggleFontSelect: function() {
      this.fontOpen = !this.fontOpen;
      this.fontSearch = '';
      var self = this;
      if (this.fontOpen) this.$nextTick(function() {
        var act = self.$el.querySelector('.jcs-select-opt.active');
        var list = self.$el.querySelector('.jcs-select-list');
        if (act && list) list.scrollTop = act.offsetTop - list.clientHeight / 2;
      });
    },
    pickFont: function(f) {
      this.setTheme('font', f);
      this.fontOpen = false;
    },
    toggleColor: function(key) { this.openColor = (this.openColor === key) ? null : key; },
    setPosition: function(axis, value) {
      this.inputPosition = Object.assign({}, this.inputPosition, axis === 'x' ? { x: Number(value) } : { y: Number(value) });
      this.updateChatPosition();
    },
    startChatDrag: function(e) {
      if (!this.showSettings || e.button !== 0) return;
      if (e.target.closest && e.target.closest('.input-button, .jc-emoji, textarea, .suggestions-wrap')) return;
      e.preventDefault();
      var self = this;
      var vw = window.innerWidth || document.documentElement.clientWidth;
      var vh = window.innerHeight || document.documentElement.clientHeight;
      var sx = e.clientX, sy = e.clientY;
      var start = { x: this.inputPosition.x, y: this.inputPosition.y };
      this.draggingChat = true;
      var move = function(ev) {
        self.inputPosition = { x: start.x + (ev.clientX - sx) / vw * 100, y: start.y + (ev.clientY - sy) / vh * 100 };
        self.updateChatPosition();
        if (!self._sideRaf) self._sideRaf = requestAnimationFrame(function() { self._sideRaf = 0; self.placeSettingsPanel(); });
      };
      var up = function() {
        self.draggingChat = false;
        window.removeEventListener('mousemove', move);
        window.removeEventListener('mouseup', up);
      };
      window.addEventListener('mousemove', move);
      window.addEventListener('mouseup', up);
    },
    placeSettingsPanel: function() {
      var panel = this.$refs.settingsPanel;
      if (!this.showSettings || !panel) return;
      var vw = window.innerWidth || document.documentElement.clientWidth;
      var vh = window.innerHeight || document.documentElement.clientHeight;
      var chat = null;
      ['.chat-window', '.chat-input', '.suggestions-wrap'].forEach(function(sel) {
        var el = document.querySelector(sel);
        if (!el || !el.offsetParent) return;
        var r = el.getBoundingClientRect();
        if (r.width < 2 || r.height < 2) return;
        chat = chat ? { l: Math.min(chat.l, r.left), t: Math.min(chat.t, r.top), r: Math.max(chat.r, r.right), b: Math.max(chat.b, r.bottom) }
                    : { l: r.left, t: r.top, r: r.right, b: r.bottom };
      });
      if (!chat) return;
      var w = panel.offsetWidth, h = panel.offsetHeight, gap = vw * 0.015;
      var top = (vh - h) / 2, bottom = top + h;
      var overlap = function(l, r) {
        var x = Math.min(r, chat.r) - Math.max(l, chat.l), y = Math.min(bottom, chat.b) - Math.max(top, chat.t);
        return x > 0 && y > 0 ? x * y : 0;
      };
      var right = overlap(vw - gap - w, vw - gap), left = overlap(gap, gap + w);
      if (this.settingsSide === 'right' && right > 0 && left < right) this.settingsSide = 'left';
      else if (this.settingsSide === 'left' && left > 0 && right < left) this.settingsSide = 'right';
    },
    resetChatPosition: function() {
      this.inputPosition = { x: this.baselineInputX, y: this.baselineInputY };
      this.updateChatPosition();
      this.$nextTick(this.placeSettingsPanel);
    },
    setTheme: function(key, value) {
      var patch = {};
      patch[key] = value;
      this.theme = jcNormalizeTheme(patch, this.theme);
      this.applyTheme();
    },
    setFontWeight: function(value) {
      this.fontWeight = jcNormalizeWeight(value);
      this.updateFontWeight();
    },
    applyTheme: function() {
      var t = this.theme, d = JC_DEFAULT_THEME, root = document.documentElement.style;
      var set = function(name, isDefault, value) {
        if (isDefault) root.removeProperty(name);
        else root.setProperty(name, String(value));
      };
      var msgDefault = t.msgBg === d.msgBg && t.msgAlpha === d.msgAlpha;
      set('--jc-msg-bg', msgDefault, jcRgba(t.msgBg, t.msgAlpha / 100));
      set('--jc-msg-bg-strong', msgDefault, jcRgba(t.msgBg, Math.min(1, t.msgAlpha / 100 + 0.18)));
      set('--jc-input-bg', t.inputBg === d.inputBg && t.inputAlpha === d.inputAlpha, jcRgba(t.inputBg, t.inputAlpha / 100));
      var fieldDefault = t.fieldBg === d.fieldBg && t.fieldAlpha === d.fieldAlpha;
      set('--jc-field-bg', fieldDefault, jcRgba(t.fieldBg, t.fieldAlpha / 100));
      set('--jc-field-border', fieldDefault, jcRgba(jcLuminance(t.fieldBg) > 0.6 ? '#000000' : jcLighten(t.fieldBg, 0.18), jcLuminance(t.fieldBg) > 0.6 ? 0.16 : 0.43));
      set('--jc-u-msg', msgDefault, jcRgba(t.msgBg, t.msgAlpha / 100));
      set('--jc-u-input', t.inputBg === d.inputBg && t.inputAlpha === d.inputAlpha, jcRgba(t.inputBg, t.inputAlpha / 100));
      set('--jc-u-field', fieldDefault, jcRgba(t.fieldBg, t.fieldAlpha / 100));
      set('--jc-u-accent-rgb', t.accent === d.accent, jcHexToRgb(t.accent).join(', '));
      set('--jc-text', t.text === d.text, t.text);
      set('--jc-accent-rgb', t.accent === d.accent, jcHexToRgb(t.accent).join(', '));
      set('--jc-on-accent', t.accent === d.accent, jcLuminance(t.accent) > 0.55 ? '#0b141d' : '#ffffff');
      set('--jc-radius', t.radius === d.radius, t.radius + 'px');
      set('--jc-font', t.font === d.font, "'" + t.font + "', 'Noto Color Emoji', sans-serif");
      set('--jc-font-scale', t.fontScale === d.fontScale, t.fontScale / 100);
      set('--jc-line-height', t.lineHeight === d.lineHeight, t.lineHeight);
      set('--jc-letter-spacing', t.letterSpacing === d.letterSpacing, t.letterSpacing + 'px');
      set('--jc-text-transform', t.textCase === d.textCase, t.textCase);
      set('--jc-font-style', !t.italic, 'italic');
      var shadows = [];
      if (t.outline) shadows.push('1px 1px 0 #000', '-1px 1px 0 #000', '1px -1px 0 #000', '-1px -1px 0 #000');
      if (t.glow) shadows.push('0 0 6px rgba(' + jcHexToRgb(t.accent).join(', ') + ', 0.9)');
      if (t.shadow) shadows.push('0 0 3px rgba(0, 0, 0, 0.8)', '0 0 6px rgba(0, 0, 0, 0.6)');
      set('--jc-text-shadow', t.shadow && !t.outline && !t.glow, shadows.length ? shadows.join(', ') : 'none');
      set('--jc-width-scale', t.widthScale === d.widthScale, t.widthScale / 100);
      this.updateFontWeight();
      var self = this;
      this.$nextTick(function() { self.updateChatPosition(); });
    },
    themeCode: function() {
      var out = { w: this.fontWeight }, t = this.theme;
      JC_SHARE_KEYS.forEach(function(k) { out[k] = t[k]; });
      return JC_SHARE_PREFIX + btoa(JSON.stringify(out));
    },
    copyTheme: function() {
      var code = this.themeCode(), ok = false;
      try {
        var ta = document.createElement('textarea');
        ta.value = code;
        ta.style.position = 'fixed';
        ta.style.opacity = '0';
        document.body.appendChild(ta);
        ta.select();
        ok = document.execCommand('copy');
        document.body.removeChild(ta);
      } catch (e) { ok = false; }
      if (ok) {
        this.shareStatus = { text: '', error: false };
        this.copiedFlash = true;
        clearTimeout(this._copiedTimer);
        var me = this;
        this._copiedTimer = setTimeout(function() { me.copiedFlash = false; }, 1800);
      }
      else {
        this.importCode = code;
        this.shareStatus = { text: this.t('settings.copyManual', 'Copy the code from the field (Ctrl+C).'), error: false };
        var self = this;
        this.$nextTick(function() { if (self.$refs.importInput) self.$refs.importInput.select(); });
      }
    },
    importTheme: function() {
      var code = String(this.importCode || '').trim();
      var parsed = null;
      if (code.indexOf(JC_SHARE_PREFIX) === 0) {
        try { parsed = JSON.parse(atob(code.slice(JC_SHARE_PREFIX.length))); } catch (e) { parsed = null; }
      }
      if (!parsed || typeof parsed !== 'object') {
        this.shareStatus = { text: this.t('settings.importError', 'That code is not valid.'), error: true };
        return;
      }
      var look = {};
      JC_SHARE_KEYS.forEach(function(k) { if (parsed[k] != null) look[k] = parsed[k]; });
      this.theme = jcNormalizeTheme(look, this.theme);
      if (parsed.w != null) this.fontWeight = jcNormalizeWeight(parsed.w);
      this.applyTheme();
      this.importCode = '';
      this.shareStatus = { text: this.t('settings.importOk', 'Theme applied. Press Save to keep it.'), error: false };
    },
    updateChatPosition: function() {
      var self = this;
      var clamp = function(elem, xPct, yPct, opts) {
        opts = opts || {};
        var marginPct = opts.marginPct != null ? opts.marginPct : 1;
        var minX = opts.minX != null ? opts.minX : marginPct;
        var minY = opts.minY != null ? opts.minY : marginPct;
        var hardMaxY = opts.hardMaxY;
        var hardMaxX = opts.hardMaxX;
        var bottomReservePct = opts.bottomReservePct != null ? opts.bottomReservePct : marginPct;
        var vw = window.innerWidth || document.documentElement.clientWidth;
        var vh = window.innerHeight || document.documentElement.clientHeight;
        var ew = elem.offsetWidth || 0;
        var eh = elem.offsetHeight || 0;
        var maxX = Math.max(0, 100 - (ew / vw) * 100 - marginPct);
        var maxY = Math.max(0, 100 - (eh / vh) * 100 - Math.max(marginPct, bottomReservePct));
        var cx = Math.min(Math.max(xPct, minX), maxX);
        var cy = Math.min(Math.max(yPct, minY), maxY);
        if (typeof hardMaxX === 'number') cx = Math.min(cx, hardMaxX);
        if (typeof hardMaxY === 'number') cy = Math.min(cy, hardMaxY);
        return { x: cx, y: cy };
      };
      var chatInput = document.querySelector('.chat-input');
      if (chatInput) {
        var inputShowsSuggestionsBelow = !chatInput.classList.contains('chat-bottom');
        var bottomReservePct = (function() {
          var suggestionsWrap = document.querySelector('.suggestions-wrap');
          var vh = window.innerHeight || document.documentElement.clientHeight;
          var suggestionsPct = 0;
          if (suggestionsWrap && self.showInput) { var rect = suggestionsWrap.getBoundingClientRect(); suggestionsPct = vh ? (rect.height / vh) * 100 : 0; }
          var inputPct = (chatInput && vh) ? (chatInput.offsetHeight / vh) * 100 : 0;
          return inputShowsSuggestionsBelow ? (suggestionsPct + inputPct + 1) : 1;
        })();
        var clampedInput = clamp(chatInput, self.inputPosition.x, self.inputPosition.y, { marginPct: 1, minY: self.baselineInputY, bottomReservePct: bottomReservePct });
        self.inputPosition = clampedInput;
        chatInput.style.left = clampedInput.x + '%';
        chatInput.style.top = clampedInput.y + '%';
        chatInput.classList.remove('chat-right', 'chat-bottom');
        if (clampedInput.x >= 98.0) chatInput.classList.add('chat-right');
        if (clampedInput.y > 70) chatInput.classList.add('chat-bottom');
        var counter = document.querySelector('.char-counter-floating');
        if (counter) {
          var rect = chatInput.getBoundingClientRect();
          counter.style.left = (rect.right + 10) + 'px';
          counter.style.top = (rect.top + (rect.height / 2) - (counter.offsetHeight / 2)) + 'px';
        }
      }
      var chatWindow = document.querySelector('.chat-window');
      if (chatWindow) {
        if (Math.round(self.inputPosition.x) === 69) chatWindow.classList.add('chat-x-69');
        else chatWindow.classList.remove('chat-x-69');
        var desiredWindowY = self.inputPosition.y - (self.baselineInputY - self.baselineMessagesY);
        var desiredWindowX = self.inputPosition.x;
        chatWindow.classList.remove('right-aligned');
        self.messagesPosition = { x: desiredWindowX, y: desiredWindowY };
        var clampedMsgs = clamp(chatWindow, self.messagesPosition.x, self.messagesPosition.y, { marginPct: 0, minY: self.baselineMessagesY, bottomReservePct: 1 });
        self.messagesPosition = clampedMsgs;
        chatWindow.style.left = clampedMsgs.x + '%';
        chatWindow.style.top = clampedMsgs.y + '%';
      }
    },
    formatPct: function(v) { return Math.round(Number(v) || 0); },
    updateFontWeight: function() {
      document.documentElement.style.setProperty('--chat-font-weight', this.fontWeight);
    },
    ON_CONFIG: function(payload) {
      try {
        var config = payload.config;
        if (!config) return;
        var enabled = !!(config.limitEnabled);
        var maxLen = Number(config.maxLength);
        if (typeof config.locale === 'string') this.locale = config.locale;
        this.limitEnabled = enabled;
        this.maxLength = Number.isFinite(maxLen) ? maxLen : 100;
        if (!window.CONFIG) window.CONFIG = {};
        if (config.defaultTemplateId) window.CONFIG.defaultTemplateId = config.defaultTemplateId;
        if (config.defaultAltTemplateId) window.CONFIG.defaultAltTemplateId = config.defaultAltTemplateId;
        if (config.defaultPositions && typeof config.defaultPositions === 'object') {
          window.CONFIG.defaultPositions = config.defaultPositions;
          this.inputPosition = config.defaultPositions.input ? Object.assign({}, config.defaultPositions.input) : this.inputPosition;
          this.messagesPosition = config.defaultPositions.messages ? Object.assign({}, config.defaultPositions.messages) : this.messagesPosition;
          this.baselineInputY = (config.defaultPositions.input && config.defaultPositions.input.y) != null ? config.defaultPositions.input.y : 2;
          this.baselineMessagesY = (config.defaultPositions.messages && config.defaultPositions.messages.y) != null ? config.defaultPositions.messages.y : 1.5;
          this.baselineInputX = (config.defaultPositions.input && config.defaultPositions.input.x) != null ? config.defaultPositions.input.x : 0.8;
          this.baselineMessagesX = (config.defaultPositions.messages && config.defaultPositions.messages.x) != null ? config.defaultPositions.messages.x : 0.8;
        }
        if (typeof config.fadeTimeout === 'number') window.CONFIG.fadeTimeout = config.fadeTimeout;
        if (typeof config.suggestionLimit === 'number') window.CONFIG.suggestionLimit = config.suggestionLimit;
        if (config.style && typeof config.style === 'object') { window.CONFIG.style = config.style; this.style = config.style; }
        if (config.templateLabels && typeof config.templateLabels === 'object') window.CONFIG.templateLabels = config.templateLabels;
        if (config.templateClasses && typeof config.templateClasses === 'object') window.CONFIG.templateClasses = config.templateClasses;
        if (typeof config.meDo3DNUI === 'boolean') this.meDo3DNUIEnabled = config.meDo3DNUI;
        if (typeof config.messageFitContent === 'boolean') this.messageFitContent = config.messageFitContent;
      } catch (e) { this.limitEnabled = true; this.maxLength = 100; }
    },
    normalizeBubbleColor: function(color) {
      var def = [200, 200, 200];
      if (!color) return def;
      if (typeof color === 'string' && color.indexOf('#') === 0) {
        var hex = color.replace(/^#/, '');
        if (hex.length === 6) {
          return [
            parseInt(hex.substr(0, 2), 16),
            parseInt(hex.substr(2, 2), 16),
            parseInt(hex.substr(4, 2), 16)
          ];
        }
      }
      if (Array.isArray(color) && color.length >= 3) {
        return [Number(color[0]) || 200, Number(color[1]) || 200, Number(color[2]) || 200];
      }
      if (typeof color === 'object' && color !== null) {
        var r = Number(color[0] != null ? color[0] : color.r) || 200;
        var g = Number(color[1] != null ? color[1] : color.g) || 200;
        var b = Number(color[2] != null ? color[2] : color.b) || 200;
        return [r, g, b];
      }
      return def;
    },
    worldBubbleAccentStyle: function(b) {
      var rgb = this.normalizeBubbleColor(b && b.color);
      return {
        '--b-rgb': rgb.join(', '),
        borderColor: 'rgba(' + rgb[0] + ',' + rgb[1] + ',' + rgb[2] + ',0.65)',
        boxShadow: '0 3px 0 rgba(' + rgb[0] + ',' + rgb[1] + ',' + rgb[2] + ',0.85)'
      };
    },
    worldBubbleIconStyle: function(b) {
      var rgb = this.normalizeBubbleColor(b && b.color);
      return {
        background: 'rgba(' + rgb[0] + ',' + rgb[1] + ',' + rgb[2] + ',0.5)',
        border: '1px solid rgba(' + rgb[0] + ',' + rgb[1] + ',' + rgb[2] + ',0.75)'
      };
    },
    worldBubblePositionStyle: function(b) {
      var x = typeof b.x === 'number' ? b.x : 50;
      var y = typeof b.y === 'number' ? b.y : 50;
      return {
        left: x + '%',
        top: y + '%'
      };
    },
    resetSettings: function() {
      var def = window.CONFIG && window.CONFIG.defaultPositions;
      if (def && typeof def === 'object') {
        var inp = def.input || {}, msg = def.messages || {};
        this.baselineInputX = inp.x != null ? inp.x : 0.8;
        this.baselineInputY = inp.y != null ? inp.y : 2;
        this.baselineMessagesX = msg.x != null ? msg.x : 0.8;
        this.baselineMessagesY = msg.y != null ? msg.y : 1.5;
        this.inputPosition = { x: this.baselineInputX, y: this.baselineInputY };
        this.messagesPosition = { x: this.baselineMessagesX, y: this.baselineMessagesY };
      } else {
        this.baselineInputX = 1;
        this.baselineInputY = 28;
        this.baselineMessagesX = 1;
        this.baselineMessagesY = 0.5;
        this.inputPosition = { x: 1, y: 28 };
        this.messagesPosition = { x: 1, y: 0.5 };
      }
      this.fontWeight = JC_DEFAULT_WEIGHT;
      this.theme = Object.assign({}, JC_DEFAULT_THEME);
      this.openColor = null;
      this.fontOpen = false;
      this.fontSearch = '';
      this.shareStatus = { text: '', error: false };
      this.applyTheme();
      var self = this;
      this.$nextTick(function() {
        self.updateChatPosition();
        self.fitPreview();
        self.placeSettingsPanel();
      });
    },
    saveSettings: function() {
      try {
        localStorage.setItem('chatSettings', JSON.stringify({ version: 3, inputPosition: this.inputPosition, messagesPosition: this.messagesPosition, fontWeight: this.fontWeight, theme: this.theme }));
      } catch (e) {}
      this.closeSettings(true);
    },
    loadSettings: function() {
      var savedSettings = null;
      try { savedSettings = localStorage.getItem('chatSettings'); } catch (e) {}
      if (savedSettings) {
        try {
          var settings = JSON.parse(savedSettings);
          if (settings && typeof settings === 'object') {
            if (settings.inputPosition) this.inputPosition = settings.inputPosition;
            if (settings.messagesPosition) this.messagesPosition = settings.messagesPosition;
            if (settings.fontWeight) this.fontWeight = jcNormalizeWeight(settings.fontWeight);
            if (settings.theme) {
              if ((settings.version || 0) < 3 && (!settings.theme.layout || settings.theme.layout === 'classic')) settings.theme.layout = 'v2';
              this.theme = jcNormalizeTheme(settings.theme);
            }
          }
        } catch (e) {}
      } else {
        var chatInput = document.querySelector('.chat-input');
        if (chatInput) {
          var csIn = window.getComputedStyle(chatInput);
          var topStrIn = csIn.top || '';
          var leftStrIn = csIn.left || '';
          var topPctMatchIn = /([0-9.]+)%/.exec(topStrIn);
          var leftPctMatchIn = /([0-9.]+)%/.exec(leftStrIn);
          if (leftPctMatchIn) this.inputPosition.x = parseFloat(leftPctMatchIn[1]);
          if (topPctMatchIn) this.inputPosition.y = parseFloat(topPctMatchIn[1]);
          if (leftPctMatchIn) this.baselineInputX = parseFloat(leftPctMatchIn[1]);
        } else {
          var def = (window.CONFIG && window.CONFIG.defaultPositions) || null;
          if (def) { this.inputPosition = { x: def.input.x, y: def.input.y }; this.baselineInputX = def.input.x; }
        }
        var def = (window.CONFIG && window.CONFIG.defaultPositions) || null;
        if (def) { this.messagesPosition = { x: def.messages.x, y: def.messages.y }; this.baselineMessagesX = def.messages.x; }
      }
      this.baselineInputY = 28;
      this.baselineInputX = 1;
      if (this.inputPosition && typeof this.inputPosition.y === 'number') {
        if (this.inputPosition.y < 28) this.inputPosition.y = 28;
        if (this.inputPosition.y > 95) this.inputPosition.y = 95;
      }
      var chatWindow = document.querySelector('.chat-window');
      var chatMsgs = document.querySelector('.chat-messages');
      if (chatWindow) {
        var cs = window.getComputedStyle(chatWindow);
        var topStr = cs.top || '';
        var leftStr = cs.left || '';
        var topPctMatch = /([0-9.]+)%/.exec(topStr);
        var leftPctMatch = /([0-9.]+)%/.exec(leftStr);
        if (topPctMatch) this.baselineMessagesY = parseFloat(topPctMatch[1]);
        if (leftPctMatch) this.messagesPosition.x = parseFloat(leftPctMatch[1]);
        if (topPctMatch) this.messagesPosition.y = parseFloat(topPctMatch[1]);
        if (leftPctMatch) this.baselineMessagesX = parseFloat(leftPctMatch[1]);
      }
      if (chatMsgs) {
        var csM = window.getComputedStyle(chatMsgs);
        var topStrM = csM.top || '';
        var topPctMatchM = /([0-9.]+)%/.exec(topStrM);
        if (topPctMatchM) this.baselineMessagesY = parseFloat(topPctMatchM[1]);
      }
      this.applyTheme();
    },
    loadMessageHistory: function() {
      try {
        var savedHistory = localStorage.getItem('chatMessageHistory');
        if (savedHistory) {
          var history = JSON.parse(savedHistory);
          if (Array.isArray(history)) this.oldMessages = history.slice(0, 50);
        }
      } catch (e) {}
    },
    saveMessageHistory: function() {
      try { localStorage.setItem('chatMessageHistory', JSON.stringify(this.oldMessages)); } catch (e) {}
    }
  }
};

window.post = function(url, data) {
  var request = new XMLHttpRequest();
  request.open('POST', url, true);
  request.setRequestHeader('Content-Type', 'application/json; charset=UTF-8');
  request.send(data);
};

new Vue({
  el: '#app',
  render: function(h) { return h(APP); }
});

window.emulate = function(type, detail) {
  if (detail == null) detail = {};
  detail.type = type;
  window.dispatchEvent(new CustomEvent('message', { detail: detail }));
};

})();
