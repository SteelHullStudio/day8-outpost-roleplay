// node tests/voice_test.js (from the resource folder): the voice sign of orp-voice on the HUD page, driven through a
// small stand-in for the page's DOM: what it shows for each state, and that a sign like the last one changes nothing
// (each change is a frame the engine paints).
'use strict';
const fs = require('fs'), path = require('path'), assert = require('assert');
const dir = path.join(__dirname, '..');
const nodes = {};
function node(id) {
  if (!nodes[id]) nodes[id] = { id, hidden: false, textContent: '', title: '', dataset: {}, children: [], style: {},
    classList: { s: new Set(), toggle(c, on) { if (on) this.s.add(c); else this.s.delete(c); }, add(c) { this.s.add(c); }, remove(c) { this.s.delete(c); }, contains(c) { return this.s.has(c); } },
    appendChild() {}, prepend() {}, querySelectorAll() { return []; }, set innerHTML(v) {}, get lastElementChild() { return null; } };
  return nodes[id];
}
global.document = { getElementById: node, querySelectorAll: () => [], createElement: () => node('x' + Math.random()), body: node('body'),
  documentElement: node('html') };
global.getComputedStyle = () => ({ fontSize: '14px' });
global.window = { addEventListener() {} };
global.setTimeout = () => 0; global.clearTimeout = () => {}; global.setInterval = () => 0;
eval(fs.readFileSync(path.join(dir, 'html/app.js'), 'utf8'));
const hud = window.ORP_HUD;
const v = node('voice');
let changes = 0;
const watch = (o) => new Proxy(o, { set(t, k, val) { if (t[k] !== val) changes++; t[k] = val; return true; } });
hud.onMessage({ action: 'voice', voice: { shown: true, on: true, range: 'Normal', metres: 20, talking: false, radio: 'Police' } });
assert(!v.hidden && nodes['voice-range'].textContent === 'Normal 20 m' && nodes['voice-radio'].textContent === 'Police' && !nodes['voice-radio'].hidden, 'shows Normal 20 m on Police');
hud.onMessage({ action: 'voice', voice: { shown: true, on: true, range: 'Whisper', metres: 3, talking: true, onRadio: false, radio: 'Police' } });
assert(nodes['voice-range'].textContent === 'Whisper 3 m' && v.classList.contains('talking') && !v.classList.contains('on-radio'), 'whisper, talking nearby: green');
hud.onMessage({ action: 'voice', voice: { shown: true, on: true, range: 'Whisper', metres: 3, talking: true, onRadio: true, radio: 'Phone call' } });
assert(v.classList.contains('on-radio') && !v.classList.contains('talking') && nodes['voice-radio'].textContent === 'Phone call', 'talking on the phone: orange');
hud.onMessage({ action: 'voice', voice: { shown: true, on: false, silenced: true, range: 'Normal', metres: 20 } });
assert(v.classList.contains('off') && v.classList.contains('silenced') && nodes['voice-radio'].hidden, 'microphone off and silenced, no radio');
nodes['voice-range'] = watch(nodes['voice-range']);
hud.onMessage({ action: 'voice', voice: { shown: true, on: false, silenced: true, range: 'Normal', metres: 20 } });
assert(changes === 0, 'the same sign again changes nothing on the page');
hud.onMessage({ action: 'voice', voice: { shown: false } });
assert(v.hidden, 'hidden when orp-voice says so');
console.log('hud voice sign: all passed');
