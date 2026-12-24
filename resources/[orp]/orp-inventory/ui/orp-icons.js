/* orp-ui: item icons from the player's own game (Day8's built-in __day8_icons), asked in parts.
   One answer has to stay under 128 KB: Day8 sends what fits and names the rest in `more`, and reads at most 200 names
   per question. One icon that is too big on its own (some content packs ship very large icons) turns the whole answer
   into an error; such a batch is asked again one icon at a time, so only that icon stays missing.
   ORPIcons.request(post, names, onIcons): onIcons({ name: 'data:image/png;base64,...' or null }) for every part.
   post(name, data) returns the parsed answer (or a promise of it); leave it out to post to this page's resource. */
(function () {
  'use strict';
  if (window.ORPIcons) return;
  const PART = 100;

  function defaultPost(name, data) {
    const res = (typeof GetParentResourceName === 'function' && GetParentResourceName()) || 'orp';
    return fetch(`https://${res}/${name}`, { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(data || {}) })
      .then((r) => r.json());
  }

  function none(list) {
    const out = {};
    for (const n of list) out[n] = null;
    return out;
  }

  function ask(post, list, onIcons) {
    return new Promise((resolve) => resolve(post('__day8_icons', { icons: list }))).then((r) => {
      if (r && r.icons && typeof r.icons === 'object') {
        onIcons(r.icons);
        const more = Array.isArray(r.more) ? r.more.filter((n) => list.indexOf(n) >= 0) : [];
        if (more.length && more.length < list.length) return ask(post, more, onIcons);
        return undefined;
      }
      if (r && r.error && list.length > 1) return Promise.all(list.map((n) => ask(post, [n], onIcons)));
      onIcons(none(list));
      return undefined;
    }, () => { onIcons(none(list)); });
  }

  function request(post, names, onIcons) {
    const list = [...new Set((names || []).filter((n) => typeof n === 'string' && n !== ''))];
    const parts = [];
    for (let i = 0; i < list.length; i += PART) parts.push(list.slice(i, i + PART));
    return Promise.all(parts.map((p) => ask(post || defaultPost, p, onIcons))).then(() => undefined);
  }

  window.ORPIcons = { request };
})();
