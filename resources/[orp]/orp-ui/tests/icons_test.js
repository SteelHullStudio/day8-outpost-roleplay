// Runs orp-ui's icon loader (html/orp-icons.js) against Day8's rules for __day8_icons answers, and checks that every
// ORP page asks for icons through it.
// usage: node tests/icons_test.js <path to resources/[orp]/orp-ui>
'use strict';
const fs = require('fs');
const path = require('path');
const vm = require('vm');

const dir = process.argv[2];
if (!dir) { console.error('usage: node tests/icons_test.js <orp-ui folder>'); process.exit(2); }
let passes = 0, failures = 0;
function check(ok, what) {
  if (ok) { passes++; console.log('PASS ' + what); } else { failures++; console.log('FAIL ' + what); }
}

const source = fs.readFileSync(path.join(dir, 'html', 'orp-icons.js'), 'utf8');
function load() {
  const window = {};
  vm.runInNewContext(source, { window, Promise, Set });
  return window.ORPIcons;
}

// Day8 (NuiHost.Icons): at most 200 names; what does not fit in 110 KB goes to `more`, but the first icon always goes
// in; a line over 126 KB is replaced by { error } (NuiHost.Send).
const REPLY_BUDGET = 110 * 1024, MAX_LINE = 126 * 1024;
function day8(sizes, asked) {
  return (name, data) => {
    asked.push((data.icons || []).slice());
    const result = {}, more = [];
    let size = 0;
    for (const n of (data.icons || []).slice(0, 200)) {
      if (n == null || Object.prototype.hasOwnProperty.call(result, n)) continue;
      const url = sizes[n] ? 'data:image/png;base64,' + 'A'.repeat(sizes[n]) : null;
      if (url && size + url.length > REPLY_BUDGET && Object.keys(result).length > 0) { more.push(n); continue; }
      size += (url ? url.length : 0) + n.length + 8;
      result[n] = url;
    }
    const o = { icons: result };
    if (more.length) o.more = more;
    const line = JSON.stringify({ t: 'reply', id: 1, data: o });
    return Promise.resolve(line.length > MAX_LINE ? { error: 'answer larger than 128 KB' } : o);
  };
}

async function run() {
  const ORPIcons = load();
  const KB = 1024;

  // 1. a big icon after small ones: the small ones arrive, the big one is asked alone and stays missing
  {
    const got = {}, asked = [];
    await ORPIcons.request(day8({ small1: 20 * KB, big: 186 * KB, small2: 30 * KB }, asked), ['small1', 'big', 'small2'], (m) => Object.assign(got, m));
    check(got.small1 && got.small2 && got.big === null, 'big after small: the small icons arrive, only the big one is missing');
  }

  // 2. the big icon first: Day8 sends it alone and the answer fails; the rest still arrives
  {
    const got = {}, asked = [];
    await ORPIcons.request(day8({ big: 186 * KB, small1: 20 * KB, small2: 10 * KB }, asked), ['big', 'small1', 'small2'], (m) => Object.assign(got, m));
    check(got.small1 && got.small2 && got.big === null, 'big first: the failed batch is asked again one by one');
  }

  // 3. many icons: Day8 reads 200 names per question, so the loader asks in parts and none is lost
  {
    const names = [], sizes = {};
    for (let i = 0; i < 450; i++) { names.push('item' + i); sizes['item' + i] = 200; }
    const got = {}, asked = [];
    await ORPIcons.request(day8(sizes, asked), names, (m) => Object.assign(got, m));
    check(Object.keys(got).length === 450 && names.every((n) => got[n]), '450 icons: all arrive');
    check(asked.every((a) => a.length <= 200), '450 icons: no question names more than 200');
  }

  // 4. more than fits in one answer: `more` is followed
  {
    const names = ['a', 'b', 'c', 'd', 'e'], sizes = { a: 50 * KB, b: 50 * KB, c: 50 * KB, d: 50 * KB, e: 50 * KB };
    const got = {}, asked = [];
    await ORPIcons.request(day8(sizes, asked), names, (m) => Object.assign(got, m));
    check(names.every((n) => got[n]) && asked.length >= 3, 'five 50 KB icons: all arrive in several answers');
  }

  // 5. no answer at all (the resource is restarting): every icon is reported missing, nothing hangs
  {
    const got = {};
    await ORPIcons.request(() => Promise.reject(new Error('gone')), ['x', 'y'], (m) => Object.assign(got, m));
    check(got.x === null && got.y === null, 'no answer: reported missing');
  }

  // 6. unknown icons and doubles
  {
    const got = {}, asked = [];
    await ORPIcons.request(day8({ a: 10 }, asked), ['a', 'a', '', null, 'nothing'], (m) => Object.assign(got, m));
    check(got.a && got.nothing === null && asked.length === 1 && asked[0].length === 2, 'doubles and empty names are dropped, unknown icons are null');
  }

  // 7. every page that wants icons asks through orp-icons.js, and every copy of it is the same as orp-ui's
  {
    const orp = path.join(dir, '..');
    const raw = [], stale = [], missing = [];
    for (const res of fs.readdirSync(orp)) {
      for (const sub of ['html', 'ui']) {
        const d = path.join(orp, res, sub);
        if (!fs.existsSync(d)) continue;
        for (const f of fs.readdirSync(d)) {
          const p = path.join(d, f);
          if (!/\.(js|html)$/.test(f) || !fs.statSync(p).isFile()) continue;
          const text = fs.readFileSync(p, 'utf8');
          if (f === 'orp-icons.js') { if (text !== source) stale.push(res); continue; }
          if (/preview/.test(f)) continue;
          if (text.includes('__day8_icons')) raw.push(res + '/' + sub + '/' + f);
          if (text.includes('ORPIcons') && !fs.existsSync(path.join(d, 'orp-icons.js'))) missing.push(res);
        }
      }
    }
    check(raw.length === 0, 'pages: none asks __day8_icons itself' + (raw.length ? ' (' + raw.join(', ') + ')' : ''));
    check(stale.length === 0, 'copies: all the same as orp-ui' + (stale.length ? ' (' + stale.join(', ') + ')' : ''));
    check(missing.length === 0, 'copies: every page that uses ORPIcons has orp-icons.js' + (missing.length ? ' (' + missing.join(', ') + ')' : ''));
  }

  console.log(`${passes} passed, ${failures} failed`);
  process.exit(failures === 0 ? 0 : 1);
}

run().catch((e) => { console.error(e); process.exit(1); });
