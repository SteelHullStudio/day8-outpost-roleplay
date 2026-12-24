// node tests/page_test.js (from the resource folder): animations of the weather badge that run without end must step, not glide.
// A gliding animation repaints the page 60 times a second; at 2560x1440 that costs the engine about a CPU core.
'use strict';
const fs = require('fs'), path = require('path'), assert = require('assert');
const css = fs.readFileSync(path.join(__dirname, '../html/style.css'), 'utf8').replace(/\/\*[\s\S]*?\*\//g, '');
const endless = [...css.matchAll(/([^{}]+)\{[^}]*animation:\s*([^;}]*\binfinite\b[^;}]*)/g)];
assert(endless.length >= 1, 'the event alert pulses without end');
for (const [, selector, value] of endless) {
  const m = value.match(/steps\((\d+)\)/);
  const secs = parseFloat((value.match(/([\d.]+)s/) || [])[1]);
  assert(m, `${selector.trim()}: an endless animation steps (${value.trim()})`);
  const keySegments = 2;   // 0% -> 50% -> 100%
  const perSecond = (Number(m[1]) * keySegments) / secs;
  assert(perSecond <= 10, `${selector.trim()}: at most 10 changes a second (${perSecond.toFixed(1)})`);
}
console.log('orp-weather page: all passed');
