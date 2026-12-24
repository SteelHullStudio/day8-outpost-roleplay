// node tests/colors_test.js: the compass dot of a blip whose icon does not load (orp-hud's blipColor).
const path = require('path');
const fs = require('fs');
const src = fs.readFileSync(path.join(__dirname, '..', 'html', 'app.js'), 'utf8');
const m = src.match(/function blipColor\(c\) \{[\s\S]*?\n  \}\n/);
let passes = 0;
let failures = 0;
function check(ok, what) {
  if (ok) { passes++; console.log('PASS ' + what); } else { failures++; console.log('FAIL ' + what); }
}
check(!!m, 'the page has blipColor');
const blipColor = m ? new Function(`${m[0]}; return blipColor;`)() : () => '';
check(blipColor([0.2, 0.5, 1]) === 'rgb(51,128,255)', 'Day8 colours from 0 to 1 are scaled (the dots were nearly black)');
check(blipColor([61, 134, 217]) === 'rgb(61,134,217)', 'colours from 0 to 255 stay as they are');
check(blipColor({ r: 255, g: 0, b: 0 }) === 'rgb(255,0,0)', 'a { r, g, b } table works too');
check(blipColor(null) === '' && blipColor(['x', 1, 2]) === '', 'no colour or a broken one: the default dot');
check(src.includes('const color = blipColor(b.color);'), 'the compass draws its dots through blipColor');
console.log(`${passes} passed, ${failures} failed`);
process.exit(failures === 0 ? 0 : 1);
