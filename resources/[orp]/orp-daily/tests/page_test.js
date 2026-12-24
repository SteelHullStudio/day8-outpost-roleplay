// node tests/page_test.js (from the resource folder): the week screen, run against a tiny stand-in for the page: which
// day is marked, what the button says, where the icons come from, and that Esc closes only an open screen.
'use strict';
const fs = require('fs'), path = require('path'), vm = require('vm');
let passes = 0, failures = 0;
const check = (ok, what) => { if (ok) { passes++; console.log('PASS ' + what); } else { failures++; console.log('FAIL ' + what); } };

const element = () => ({
  className: '', children: [], own: '', hidden: true, disabled: false,
  get textContent() { return this.own + this.children.map((c) => c.textContent).join(' '); },
  set textContent(v) { this.own = String(v); this.children = []; },
  set innerHTML(v) { this.own = v; this.children = []; },
  appendChild(c) { this.children.push(c); return c; },
});
const byId = {}, listeners = {}, posts = [];
const box = {
  document: {
    getElementById: (id) => (byId[id] = byId[id] || element()),
    createElement: element,
    createTextNode: (t) => ({ textContent: t, children: [] }),
  },
  addEventListener: (name, fn) => { listeners[name] = fn; },
  GetParentResourceName: () => 'orp-daily',
  fetch: (url, o) => {
    const name = url.split('/').pop(), data = JSON.parse(o.body);
    posts.push({ url, name, data });
    const icons = {};
    (data.icons || []).forEach((n) => { icons[n] = n === 'foodCanChili' ? 'data:image/png;base64,AAAA' : null; });
    return Promise.resolve({ json: () => Promise.resolve(name === '__day8_icons' ? { icons } : { ok: true }) });
  },
};
box.window = box;
vm.createContext(box);
for (const f of ['orp-icons.js', 'app.js']) vm.runInContext(fs.readFileSync(path.join(__dirname, '../html', f), 'utf8'), box);
const settle = () => new Promise((done) => setImmediate(() => setImmediate(done)));
const send = async (action, data) => { listeners.message({ data: { action, data } }); await settle(); };
const asked = (name) => posts.filter((p) => p.name === name);
const cards = () => byId.days.children;

const days = [250, 300, 400].map((money, i) => ({ day: i + 1, money, account: i === 1 ? 'cash' : 'bank' }));
days[2].items = [{ name: 'foodCanChili', label: 'Can of Chili', icon: 'foodCanChili', count: 2 }, { name: 'odd', label: 'Odd thing', icon: 'odd', count: 1 }];
const week = { days, today: 2, streak: 1, best: 4, total: 6, claimed: false, next: 2, waitMinutes: 0, resetHour: 6 };

(async () => {
  listeners.keydown({ key: 'Escape' });
  check(asked('close').length === 0, 'Esc does nothing while the screen is closed');

  await send('open', week);
  check(byId.root.hidden === false, 'the screen opens');
  check(cards().map((c) => c.className).join('|') === 'day done|day today|day', 'the day before is ticked, today is marked, the next is plain');
  check(cards()[0].textContent.includes('$250') && cards()[0].textContent.includes('bank') && cards()[1].textContent.includes('cash'), 'a card says how much and where it goes');
  check(byId.claim.textContent === 'Claim day 2' && byId.claim.disabled === false, 'the button claims today');
  check(byId.streak.textContent === '1' && byId.best.textContent === '4' && byId.total.textContent === '6', 'the numbers on top');
  check(asked('__day8_icons').length === 1 && asked('__day8_icons')[0].url === 'https://orp-daily/__day8_icons', "icons come from the player's own game");
  const last = cards()[2].textContent;
  check(!last.includes('Can of Chili') && last.includes('×2') && last.includes('Odd thing ×1'), 'an item shows its icon, one without an icon its name');

  byId.claim.onclick();
  check(asked('claim').length === 1 && byId.claim.disabled === true, 'a click claims once: the button waits for the answer');
  await send('refresh', { ...week, claimed: true, streak: 2, total: 7, next: 3 });
  check(cards()[1].className === 'day done' && byId.claim.textContent === 'Claimed' && byId.claim.disabled === true, 'claimed: today is ticked and the button is off');
  check(byId.hint.textContent.includes('06:00 server time') && byId.hint.textContent.includes('day 3'), 'and the hint says when to come back');
  check(asked('__day8_icons').length === 1, 'known icons are not asked again');

  await send('refresh', { ...week, waitMinutes: 7 });
  check(byId.claim.disabled === true && byId.claim.textContent === 'In 7 min', 'too early: the button says how long');

  listeners.keydown({ key: 'Escape' });
  byId.close.onclick();
  check(asked('close').length === 2, 'Esc and the button ask to close');
  await send('close');
  check(byId.root.hidden === true, 'the screen closes');
  console.log(`${passes} passed, ${failures} failed`);
  process.exit(failures === 0 ? 0 : 1);
})().catch((e) => { console.error(e); process.exit(1); });
