// node tests/countdown_test.js (from the resource folder): the page counts a buff down by itself and draws nothing for a
// second that changes nothing on screen, and it takes the location straight from Day8.
'use strict';
const fs = require('fs'), path = require('path'), vm = require('vm'), assert = require('assert');
let now = 1000000, timers = new Map(), nextId = 1, metaWrites = 0;
function element() {
  const kids = [];
  const known = { hidden: false, textContent: '', style: { setProperty() {} }, dataset: {}, children: kids,
    classList: { toggle() {}, add() {}, remove() {}, contains: () => false }, appendChild(c) { kids.push(c); return c; }, append() {}, replaceChildren() {}, insertAdjacentHTML() {}, remove() {}, setAttribute() {}, addEventListener() {},
    querySelector: () => element(), querySelectorAll: () => [], getBoundingClientRect: () => ({ left: 0, top: 0, width: 100, height: 100 }), offsetWidth: 100 };
  let html = '';
  Object.defineProperty(known, 'innerHTML', { get: () => html, set(v) {
    html = v; kids.length = 0;
    for (const m of String(v).matchAll(/<span class="meta">([^<]*)<\/span>/g)) {
      let text = m[1];
      const meta = { get textContent() { return text; }, set textContent(t) { metaWrites++; text = t; } };
      kids.push({ querySelector: () => meta });
    }
  } });
  return known;
}
const byId = {};
const document = { getElementById: (id) => (byId[id] = byId[id] || element()), createElement: element, createElementNS: element, createDocumentFragment: element, createTextNode: element, body: element(), documentElement: element(),
  querySelector: element, querySelectorAll: () => [], addEventListener() {}, fonts: { ready: Promise.resolve() } };
class FakeDate extends Date { static now() { return now; } }
const window = { addEventListener() {}, innerWidth: 1920, innerHeight: 1080 };
const box = { window, document, getComputedStyle: () => ({ fontSize: '14px', getPropertyValue: () => '' }), console, Math, Number, Date: FakeDate, fetch: () => Promise.resolve({ json: () => ({}) }), requestAnimationFrame() {}, performance: { now: () => now },
  setTimeout: () => 0, clearTimeout() {}, setInterval: (fn, ms) => { timers.set(nextId, fn); return nextId++; }, clearInterval: (id) => timers.delete(id) };
window.document = document;
vm.runInNewContext(fs.readFileSync(path.join(__dirname, '../html/app.js'), 'utf8'), box);
const send = window.ORP_HUD.onMessage;
const text = (i) => byId.conditions.children[i].querySelector('.meta').textContent;
const wait = (s) => { for (let i = 0; i < s; i++) { now += 1000; for (const fn of [...timers.values()]) fn(); } };
const idle = timers.size;

send({ action: 'conditions', list: [{ name: 'a', label: 'Bleeding', left: 50 }] });
assert.strictEqual(timers.size, idle, 'a line of another resource is not counted: that one sends its own');
send({ action: 'conditions', list: [{ name: 'a', label: 'Bleeding', left: 50 }, { name: 'b', label: 'Radiation', left: 185, counts: true }] });
assert.strictEqual(timers.size, idle + 1, 'one timer while something counts down');
assert.strictEqual(text(1), '3m');
wait(4); assert.strictEqual(metaWrites, 0, 'four seconds in the same minute: nothing drawn');
wait(2); assert.strictEqual(text(1), '2m'); assert.strictEqual(metaWrites, 1);
wait(149); assert.strictEqual(text(1), '30s'); assert.strictEqual(text(0), '50s', 'the other line stays');
wait(40); assert.strictEqual(text(1), '', 'over: no time, until Day8 says the buff is gone');
send({ action: 'conditions', list: [] });
assert.strictEqual(timers.size, idle, 'nothing counts any more: the timer stops');

send({ type: 'day8:location', location: { pos: { x: 1, y: 2, z: 3 }, heading: 90, biome: 'pine_forest', poi: 'Gas Station', day: 3, hour: 14, minute: 5 } });
assert(/^Gas Station · /.test(byId.place.textContent), 'the place straight from Day8');
assert(/14:05|2:05/.test(byId.clock.textContent), 'and the time: ' + byId.clock.textContent);
console.log('orp-hud countdown: all passed');
