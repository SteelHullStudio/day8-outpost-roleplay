// node tests/page_test.js (from the resource folder): animations of the HUD that run without end must step, not glide.
// A gliding animation repaints the page 60 times a second; at 2560x1440 that costs the engine about a CPU core.
'use strict';
const fs = require('fs'), path = require('path'), assert = require('assert');
const css = fs.readFileSync(path.join(__dirname, '../html/style.css'), 'utf8').replace(/\/\*[\s\S]*?\*\//g, '');
const endless = [...css.matchAll(/([^{}]+)\{[^}]*animation:\s*([^;}]*\binfinite\b[^;}]*)/g)];
assert(endless.length >= 2, 'the low vital and the hurting condition pulse without end');
for (const [, selector, value] of endless) {
  const m = value.match(/steps\((\d+)\)/);
  const secs = parseFloat((value.match(/([\d.]+)s/) || [])[1]);
  assert(m, `${selector.trim()}: an endless animation steps (${value.trim()})`);
  const keySegments = 2;   // 0% -> 50% -> 100%
  const perSecond = (Number(m[1]) * keySegments) / secs;
  assert(perSecond <= 10, `${selector.trim()}: at most 10 changes a second (${perSecond.toFixed(1)})`);
}

// The voice sign of orp-voice changes only on a new state (orp-voice sends at most four a second): no animation and
// no transition in any of its rules, and the page skips a sign that is the same as the last one.
const voiceRules = [...css.matchAll(/([^{}]*\.voice[^{}]*)\{([^}]*)\}/g)];
assert(voiceRules.length >= 5, 'the voice sign has its styles');
for (const [, selector, body] of voiceRules) {
  assert(!/\b(animation|transition)\b/.test(body), `${selector.trim()}: no animation or transition`);
}
const app = fs.readFileSync(path.join(__dirname, '../html/app.js'), 'utf8');
assert(/case 'voice': voice\(m\.voice\)/.test(app), 'the page takes the voice sign');
assert(/if \(key === voiceKey\) return;/.test(app), 'the page skips a voice sign that did not change');
const html = fs.readFileSync(path.join(__dirname, '../html/index.html'), 'utf8');
assert(/<section class="voice" id="voice" hidden/.test(html), 'the voice sign is hidden until orp-voice shows it');
console.log('orp-hud page: all passed');
