// node tests/colors_test.js: the fallback dot of a blip whose icon does not load.
const path = require('path');
const fs = require('fs');
const { blipColor } = require(path.join(__dirname, '..', 'html', 'colors.js'));
let passes = 0;
let failures = 0;
function check(ok, what) {
  if (ok) { passes++; console.log('PASS ' + what); } else { failures++; console.log('FAIL ' + what); }
}
check(blipColor([0.2, 0.5, 1], '#e7e7e7') === 'rgb(51,128,255)', 'Day8 colours from 0 to 1 are scaled (they were drawn nearly black)');
check(blipColor([1, 1, 1], '#e7e7e7') === 'rgb(255,255,255)', 'white from 0 to 1 is white');
check(blipColor([61, 134, 217], '#e7e7e7') === 'rgb(61,134,217)', 'colours from 0 to 255 stay as they are');
check(blipColor({ r: 255, g: 0, b: 0 }, '#e7e7e7') === 'rgb(255,0,0)', 'a { r, g, b } table works too');
check(blipColor([300, -4, 20], '#e7e7e7') === 'rgb(255,0,20)', 'out of range is clamped');
check(blipColor(null, '#e7e7e7') === '#e7e7e7' && blipColor(['x', 1, 2], '#e7e7e7') === '#e7e7e7', 'no colour or a broken one: the fallback');
check(blipColor('#ff8800', '#e7e7e7') === '#ff8800', 'a CSS colour passes through');
const app = fs.readFileSync(path.join(__dirname, '..', 'html', 'app.js'), 'utf8');
const page = fs.readFileSync(path.join(__dirname, '..', 'html', 'index.html'), 'utf8');
const manifest = fs.readFileSync(path.join(__dirname, '..', 'resource.lua'), 'utf8');
check(app.includes('ORPMinimapColors.blipColor(') && !app.includes("b.color.join(','"), 'the page draws the dot through blipColor');
check(page.indexOf('colors.js') > -1 && page.indexOf('colors.js') < page.indexOf('app.js'), 'the page loads colors.js before app.js');
check(manifest.includes("'html/colors.js'"), 'the manifest sends colors.js to players');
console.log(`${passes} passed, ${failures} failed`);
process.exit(failures === 0 ? 0 : 1);
