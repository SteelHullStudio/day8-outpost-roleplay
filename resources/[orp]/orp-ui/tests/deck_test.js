// The ORP pages on a Steam Deck screen (1280 x 800 on 7 inches) and with the controller cursor. The root font size is
// at least 13 px (orp.css), so a size under 0.923rem is under 12 px there unless it is kept at 12 px or more; every
// page's copy of orp.css is orp-ui's, which keeps buttons and fields at least 32 px; the layouts that broke at 800 px
// high stay fixed. The full check opens the pages in a browser (Day8's page bench).
// usage: node tests/deck_test.js <path to resources/[orp]/orp-ui>
'use strict';
const fs = require('fs'), path = require('path');
const dir = process.argv[2] || path.join(__dirname, '..');
const orp = path.join(dir, '..');
let pass = 0, fail = 0;
const check = (ok, what) => { if (ok) pass++; else { fail++; console.log('FAIL ' + what); } };
const strip = (s) => s.replace(/\/\*[\s\S]*?\*\//g, '');
const ui = fs.readFileSync(path.join(dir, 'html/orp.css'), 'utf8');
function smallRem(css) {
  const found = [];
  for (const m of strip(css).matchAll(/\bfont(?:-size)?:\s*([^;}]*)/g)) {
    const v = m[1].replace(/max\(12px,\s*[\d.]+rem\)/g, '');
    for (const r of v.matchAll(/(?<![\w.])(\d*\.?\d+)rem/g)) if (Number(r[1]) < 12 / 13 - 1e-9) found.push(r[1] + 'rem');
  }
  return found;
}
check(/button, select[^{]*\{\s*min-height:\s*32px/.test(ui) && /button\s*\{\s*min-width:\s*32px/.test(ui), 'orp.css keeps buttons and fields at least 32 px');
check(/\.orp-range\s*\{\s*height:\s*max\(32px/.test(ui), 'orp.css keeps sliders at least 32 px high');
check(smallRem(ui).length === 0, 'orp.css has no text under 12 px: ' + smallRem(ui).join(' '));
for (const name of fs.readdirSync(orp).sort()) {
  const html = path.join(orp, name, 'html');
  if (name === 'orp-ui' || !fs.existsSync(path.join(html, 'index.html'))) continue;
  check(fs.readFileSync(path.join(html, 'orp.css'), 'utf8') === ui, `${name}: orp.css is orp-ui's`);
  const css = fs.readFileSync(path.join(html, 'style.css'), 'utf8');
  const small = smallRem(css);
  check(small.length === 0, `${name}: no text under 12 px (found ${small.join(' ')})`);
}
const id = strip(fs.readFileSync(path.join(orp, 'orp-identity/html/style.css'), 'utf8'));
check(/\.live-model \.slots\s*\{[^}]*overflow-y:\s*auto/.test(id), 'orp-identity: the character list scrolls, so Play stays on an 800 px screen');
const rail = strip(fs.readFileSync(path.join(orp, 'orp-railways/html/style.css'), 'utf8'));
check(/\.grid-2\s*\{\s*grid-template-columns:\s*repeat\(2,\s*minmax\(0,\s*1fr\)\)/.test(rail), 'orp-railways: both columns stay inside the tablet');
const elec = strip(fs.readFileSync(path.join(orp, 'orp-electrician/html/style.css'), 'utf8'));
check(/\.row\s*\{\s*flex-wrap:\s*wrap/.test(elec), 'orp-electrician: buttons move under the order text');
console.log(`deck_test: ${pass} passed, ${fail} failed`);
process.exit(fail ? 1 : 0);
