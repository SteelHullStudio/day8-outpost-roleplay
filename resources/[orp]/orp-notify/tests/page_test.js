// node tests/page_test.js (from the resource folder): the notification page, run against a tiny stand-in for the DOM
'use strict';
const fs = require('fs'), path = require('path'), assert = require('assert');
const nodes = [];
const el = () => ({ children: [], classList: { add() {}, remove() {}, contains: () => false }, isConnected: true, style: {}, hidden: true,
  prepend(n) { this.children.unshift(n); nodes.push(n); }, append(n) { this.children.push(n); }, remove() {}, querySelector: () => el(),
  setAttribute() {}, addEventListener() {} });
const box = el();
global.document = { getElementById: (id) => (id === 'toasts' ? box : el()), createElement: () => el(), addEventListener() {} };
global.window = { addEventListener() {} };
global.setTimeout = () => 0; global.clearTimeout = () => {};
global.fetch = () => Promise.resolve({ json: () => ({}) });
global.GetParentResourceName = () => 'orp-notify';
eval(fs.readFileSync(path.join(__dirname, '../html/app.js'), 'utf8'));

window.ORP_NOTIFY.onMessage({ action: 'notify', text: 'hi', type: 'success', seconds: 4 });
const html = nodes[0].innerHTML;
assert(/class="life"/.test(html), 'a toast has its life bar');
assert(/animation-duration:4s/.test(html), 'the bar runs for the toast\'s seconds');
assert(/steps\(40\)/.test(html), 'the bar shrinks in 10 steps a second, not in 60 repaints a second: ' + html);
window.ORP_NOTIFY.onMessage({ action: 'notify', text: 'long', seconds: 30 });
assert(/steps\(300\)/.test(nodes[1].innerHTML), 'also for a long toast');
console.log('orp-notify page: all passed');
