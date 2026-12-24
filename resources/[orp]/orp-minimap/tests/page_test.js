// node tests/page_test.js: the page draws for a player who stands still when, and only when, an icon changes.
const path = require('path');
const fs = require('fs');
const vm = require('vm');
let passes = 0;
let failures = 0;
function check(ok, what) {
  if (ok) { passes++; console.log('PASS ' + what); } else { failures++; console.log('FAIL ' + what); }
}
let draws = 0;
let poll = null;
const frames = [];
let answer = { blips: [] };
const ctx = new Proxy({}, {
  get: (t, k) => (k in t ? t[k] : (...a) => { if (k === 'clearRect') draws++; return k === 'measureText' ? { width: 10 } : undefined; }),
  set: (t, k, v) => { t[k] = v; return true; },
});
const element = () => ({
  hidden: true, textContent: '', style: { setProperty() {}, removeProperty() {} }, width: 0, height: 0,
  getContext: () => ctx, getBoundingClientRect: () => ({ width: 200, height: 160 }),
});
const elements = {};
const box = {
  devicePixelRatio: 1, addEventListener() {}, console, JSON, Math, Number, Array, Object, Set, Promise, String,
  document: { getElementById: (id) => (elements[id] = elements[id] || element()) },
  Image: function Image() {},
  GetParentResourceName: () => 'orp-minimap',
  fetch: (url) => Promise.resolve({ json: () => Promise.resolve(url.includes('__day8_blips') ? JSON.parse(JSON.stringify(answer)) : {}) }),
  requestAnimationFrame: (fn) => { frames.push(fn); return frames.length; },
  setInterval: (fn) => { poll = fn; return 1; },
};
box.window = box;   // as in a page: what a script puts on window is global
vm.createContext(box);
for (const f of ['colors.js', 'blocks.js', 'app.js']) vm.runInContext(fs.readFileSync(path.join(__dirname, '..', 'html', f), 'utf8'), box);
const settle = () => new Promise((done) => setImmediate(() => setImmediate(done)));
const drawsOf = async (blips) => { answer = { blips }; const before = draws; poll(); await settle(); return draws - before; };

(async () => {
  await settle();
  const shop = { x: 4, z: 6, icon: 'ui_game_symbol_shop', color: [255, 255, 255] };
  const call = { x: -5, z: 2, icon: 'ui_game_symbol_call', color: [255, 0, 0] };
  check(typeof poll === 'function', 'the page asks for the icons again and again');
  check(await drawsOf([shop]) === 0, 'a minimap that is not shown is not drawn');
  box.ORP_MINIMAP.onMessage({ action: 'show' });
  box.ORP_MINIMAP.onMessage({ action: 'tick', x: 0, z: 0, heading: 0 });
  check(await drawsOf([shop]) === 0, 'standing still with the same icons draws nothing');
  check(await drawsOf([shop, call]) === 1, 'a new icon is drawn while the player stands still');
  check(await drawsOf([shop, { ...call, x: -4 }]) === 1, 'an icon that moved is drawn while the player stands still');
  check(await drawsOf([shop]) === 1, 'an icon that went away disappears while the player stands still');
  check(await drawsOf([shop]) === 0, 'and after that nothing is drawn again');
  // the place straight from Day8 (SetNuiPlace), and blocks without a place
  const frame = () => { const before = draws; frames.splice(0).forEach((f) => f()); return draws - before; };
  box.ORP_MINIMAP.onMessage({ action: 'tick', x: 0, z: 0, heading: 0 });
  const shown = () => JSON.stringify(Object.keys(elements).map((k) => elements[k].textContent));
  const start = shown();
  box.ORP_MINIMAP.onMessage({ type: 'day8:place', x: 120.4, y: 60, z: -340.2, heading: 90 });
  box.ORP_MINIMAP.onMessage({ action: 'tick', number: 0, blocks: { cx: 120, cy: 60, cz: -341, radius: 1, size: 3, heightLevels: 1, full: true, changes: '0:111111111' } });
  check(frame() === 1 && frame() === 0, 'the place and the blocks in one frame are one drawing');
  const own = shown();
  box.ORP_MINIMAP.onMessage({ action: 'tick', x: 0, z: 0, heading: 0 });
  const back = shown();
  box.ORP_MINIMAP.onMessage({ action: 'tick', x: 120.4, z: -340.2, heading: 90 });
  check(own !== start && back === start && shown() === own, 'the place of Day8 shows as the one of the script does');
  box.ORP_MINIMAP.onMessage({ action: 'hide' });
  box.ORP_MINIMAP.onMessage({ type: 'day8:place', x: 1, y: 60, z: 1, heading: 0 });
  check(frame() === 0, 'hidden: nothing is drawn');
  console.log(`${passes} passed, ${failures} failed`);
  process.exit(failures === 0 ? 0 : 1);
})();
