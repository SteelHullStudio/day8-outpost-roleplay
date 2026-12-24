(() => {
  'use strict';
  const resource = typeof GetParentResourceName === 'function' ? GetParentResourceName() : 'orp-daily';
  const $ = (id) => document.getElementById(id);
  const root = $('root');
  const icons = {};
  let current = null;

  const post = (name, data) => fetch(`https://${resource}/${name}`, {
    method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(data || {}),
  }).then((r) => r.json()).catch(() => ({}));
  const list = (v) => Array.isArray(v) ? v : (v && typeof v === 'object' ? Object.values(v) : []);
  const money = (n) => '$' + Math.floor(n || 0).toLocaleString('en-US');

  function add(parent, tag, cls, text) {
    const e = document.createElement(tag);
    e.className = cls;
    if (text !== undefined) e.textContent = text;
    parent.appendChild(e);
    return e;
  }

  function loadIcons(p) {
    const names = [];
    list(p.days).forEach((d) => list(d.items).forEach((it) => names.push(it.icon || it.name)));
    const missing = [...new Set(names.filter((n) => n && !(n in icons)))];
    if (!missing.length || !window.ORPIcons) return;
    missing.forEach((n) => { icons[n] = null; });
    window.ORPIcons.request(post, missing, (m) => { Object.assign(icons, m); if (current) render(current); });
  }

  function itemOf(parent, it) {
    const s = add(parent, 'span', 'it');
    s.title = it.label || it.name;
    const src = icons[it.icon || it.name];
    if (src) { const img = add(s, 'img', ''); img.src = src; img.alt = s.title; }
    s.appendChild(document.createTextNode((src ? '' : s.title + ' ') + '×' + it.count));
  }

  function render(p) {
    current = p;
    $('streak').textContent = p.streak || 0;
    $('best').textContent = Math.max(p.best || 0, p.streak || 0);
    $('total').textContent = p.total || 0;
    const box = $('days');
    box.innerHTML = '';
    list(p.days).forEach((d) => {
      const done = d.day < p.today || (d.day === p.today && p.claimed);
      const card = add(box, 'div', 'day' + (done ? ' done' : d.day === p.today ? ' today' : ''));
      add(card, 'div', 'n', 'Day ' + d.day);
      if (d.money > 0) {
        add(card, 'div', 'm', money(d.money));
        add(card, 'div', 'acc', d.account === 'cash' ? 'cash' : 'bank');
      }
      const items = list(d.items);
      if (items.length) {
        const wrap = add(card, 'div', 'items');
        items.forEach((it) => itemOf(wrap, it));
      }
    });
    const button = $('claim'), hint = $('hint');
    const hour = String(p.resetHour || 0).padStart(2, '0') + ':00';
    button.disabled = !!p.claimed || p.waitMinutes > 0;
    if (p.claimed) {
      button.textContent = 'Claimed';
      hint.textContent = `Come back after ${hour} server time for day ${p.next}.`;
    } else if (p.waitMinutes > 0) {
      button.textContent = `In ${p.waitMinutes} min`;
      hint.textContent = 'Stay online a little longer before you can claim today.';
    } else {
      button.textContent = `Claim day ${p.next}`;
      hint.textContent = 'Miss a day and the streak starts again at day 1.';
    }
  }

  function show(p) { loadIcons(p); render(p); }

  $('close').onclick = () => post('close');
  $('claim').onclick = () => { $('claim').disabled = true; post('claim'); };
  window.addEventListener('message', (e) => {
    const d = e.data || {};
    if (d.action === 'open') { root.hidden = false; show(d.data); }
    else if (d.action === 'refresh') show(d.data);
    else if (d.action === 'close') root.hidden = true;
  });
  window.addEventListener('keydown', (e) => { if (e.key === 'Escape' && !root.hidden) post('close'); });
})();
