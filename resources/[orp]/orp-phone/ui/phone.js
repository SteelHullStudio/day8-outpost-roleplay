// orp-phone page: a home screen with apps (Messages, Contacts, Bank, 911, City Feed, Directory), and calls between
// phones when the server has voice (a bar above every app while a call rings or lasts).
// Everything a player typed reaches the page through textContent only, never as HTML.
(function () {
  'use strict';
  const RES = (typeof GetParentResourceName === 'function' && GetParentResourceName()) || 'orp-phone';
  const $ = (id) => document.getElementById(id);
  const wrap = $('wrap');

  function post(name, data) {
    return fetch(`https://${RES}/${name}`, {
      method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(data || {}),
    }).catch(() => {});
  }

  // Lua sends an empty list as {} (an object): anything list-like is a list, anything else is empty.
  const list = (v) => Array.isArray(v) ? v : (v && typeof v === 'object' ? Object.values(v) : []);
  const el = (tag, cls, text) => {
    const e = document.createElement(tag);
    if (cls) e.className = cls;
    if (text != null) e.textContent = String(text);
    return e;
  };
  const isNumber = (p) => /^555-\d{4}$/.test(p || '');
  const money = (n) => '$' + Math.floor(Number(n) || 0).toLocaleString('en-US');
  const pad = (n) => String(Math.floor(Number(n) || 0)).padStart(2, '0');

  let S = null;          // the phone's state from the server
  let closeKey = 'k';
  let view = { app: null, peer: null, compose: false, service: null, prefill: null, prefillName: null };
  const drafts = {};     // what was typed per input, kept when the server sends a new state

  const ICONS = {
    messages: '<svg viewBox="0 0 24 24"><path d="M4 5h16v11H9l-5 4z"/><path d="M8 9h8M8 12h5"/></svg>',
    contacts: '<svg viewBox="0 0 24 24"><circle cx="12" cy="8" r="4"/><path d="M4 20c1.5-4 4.5-6 8-6s6.5 2 8 6"/></svg>',
    bank: '<svg viewBox="0 0 24 24"><path d="M3 9l9-5 9 5"/><path d="M5 10v8M10 10v8M14 10v8M19 10v8M3 20h18"/></svg>',
    call: '<svg viewBox="0 0 24 24"><path d="M12 3l8 4v5c0 5-3.5 8-8 9-4.5-1-8-4-8-9V7z"/><path d="M12 8v5M12 16h.01"/></svg>',
    feed: '<svg viewBox="0 0 24 24"><path d="M4 5h13v14H6a2 2 0 0 1-2-2z"/><path d="M17 9h3v8a2 2 0 0 1-2 2"/><path d="M7 9h7M7 12.5h7M7 16h4"/></svg>',
    directory: '<svg viewBox="0 0 24 24"><circle cx="9" cy="8" r="3"/><circle cx="17" cy="9" r="2.5"/><path d="M3 19c1-3.5 3.3-5 6-5s5 1.5 6 5"/><path d="M15 14.5c2.6.2 4.4 1.6 5 4.5"/></svg>',
  };
  const APPS = [
    { id: 'messages', label: 'Messages' },
    { id: 'contacts', label: 'Contacts' },
    { id: 'bank', label: 'Bank' },
    { id: 'call', label: '911', cls: 'danger' },
    { id: 'feed', label: 'City Feed' },
    { id: 'directory', label: 'Directory', when: (s) => !!s.directoryOn },
  ];

  // ------------------------------------------------------------------------------------------------ data
  function books() {
    const contacts = {};
    list(S.contacts).forEach((c) => { if (c && c.number) contacts[c.number] = c.name; });
    return { contacts };
  }

  function nameOf(peer, msgName) {
    if (!peer) return 'Unknown';
    if (peer.startsWith('svc:')) return peer.slice(4);
    if (peer.startsWith('old:')) return (msgName || peer.slice(4)) + ' (old)';
    return books().contacts[peer] || peer;
  }

  function threads() {
    const by = new Map();
    list(S.messages).forEach((m) => {
      if (!m) return;
      const peer = m.peer || '';
      let t = by.get(peer);
      if (!t) { t = { peer, name: m.name, unread: 0, at: 0 }; by.set(peer, t); }
      t.last = m;
      t.at = Math.max(t.at, Number(m.at) || 0);
      if (m.dir === 'in' && !m.read) t.unread += 1;
    });
    return [...by.values()].sort((a, b) => b.at - a.at);
  }

  const unreadTotal = () => threads().reduce((n, t) => n + t.unread, 0);

  // A typed number (1234, 5551234, 555-1234) or the name of a contact or of someone in the directory.
  function resolveNumber(v) {
    v = String(v || '').trim();
    if (!v) return null;
    const digits = v.replace(/\D/g, '');
    if (digits.length === 4) return '555-' + digits;
    if (digits.length === 7 && digits.startsWith('555')) return '555-' + digits.slice(3);
    const lower = v.toLowerCase();
    const hit = list(S.contacts).find((c) => (c.name || '').toLowerCase() === lower)
      || list(S.directory).find((d) => (d.name || '').toLowerCase() === lower);
    return hit ? hit.number : null;
  }

  // ------------------------------------------------------------------------------------------------ inputs
  function input(key, placeholder, opts) {
    const i = el('input');
    i.dataset.keep = key;
    i.placeholder = placeholder || '';
    if (opts && opts.max) i.maxLength = opts.max;
    if (opts && opts.type) i.type = opts.type;
    if (opts && opts.list) i.setAttribute('list', opts.list);
    i.addEventListener('input', () => { drafts[key] = i.value; });
    return i;
  }

  function val(key, i) { return String((drafts[key] != null ? drafts[key] : i.value) || ''); }

  function clearInput(key) {
    drafts[key] = '';
    const i = document.querySelector(`[data-keep="${key}"]`);
    if (i) i.value = '';
  }

  function flash(i) {
    i.style.borderColor = 'var(--orp-danger)';
    setTimeout(() => { i.style.borderColor = ''; }, 900);
    i.focus();
  }

  // Re-draws the open app without losing what is being typed (or where the cursor is).
  function keepInputs(draw) {
    const a = document.activeElement;
    const activeKey = a && a.dataset ? a.dataset.keep : null;
    let caret = null;
    if (activeKey) { try { caret = a.selectionStart; } catch (e) { caret = null; } }
    document.querySelectorAll('[data-keep]').forEach((i) => { drafts[i.dataset.keep] = i.value; });
    draw();
    document.querySelectorAll('[data-keep]').forEach((i) => { if (drafts[i.dataset.keep] != null) i.value = drafts[i.dataset.keep]; });
    if (activeKey) {
      const i = document.querySelector(`[data-keep="${activeKey}"]`);
      if (i) { i.focus(); try { if (caret != null) i.setSelectionRange(caret, caret); } catch (e) { /* number inputs */ } }
    }
  }

  // ------------------------------------------------------------------------------------------------ navigation
  function render() {
    if (!S) return;
    const me = S.me || {};
    const c = S.clock || {};
    $('sClock').textContent = `Day ${c.day || 1} · ${pad(c.hour)}:${pad(c.minute)}`;
    $('sNum').textContent = me.number || '';
    $('hName').textContent = me.name || 'Citizen';
    const job = $('hJob');
    job.textContent = me.job || 'Unemployed';
    if (me.onDuty) job.appendChild(el('b', null, '  · on duty'));
    $('homeFoot').textContent = `Your number ${me.number || '—'}  ·  ${closeKey.toUpperCase()} or Esc puts the phone away`;
    renderCall();
    renderApps();
    renderPeek();
    datalist();
    if (view.app) keepInputs(renderApp);
    $('home').classList.toggle('active', !view.app);
    $('app').classList.toggle('active', !!view.app);
  }

  function renderApps() {
    const box = $('apps');
    box.innerHTML = '';
    APPS.forEach((a) => {
      if (a.when && !a.when(S)) return;
      const b = el('button', 'appt' + (a.cls ? ' ' + a.cls : ''));
      b.innerHTML = ICONS[a.id];   // fixed icons, no player text
      b.appendChild(el('span', null, a.label));
      if (a.id === 'messages') {
        const n = unreadTotal();
        if (n > 0) b.appendChild(el('span', 'badge', n > 99 ? '99+' : n));
      }
      b.onclick = () => open(a.id);
      box.appendChild(b);
    });
  }

  // Under the apps: up to two conversations with new messages and the latest post on the feed.
  function renderPeek() {
    const box = $('peek');
    box.innerHTML = '';
    const unread = threads().filter((t) => t.unread).slice(0, 2);
    if (unread.length) {
      box.appendChild(el('div', 'lbl', 'New messages'));
      unread.forEach((t) => box.appendChild(row(nameOf(t.peer, t.name), t.last.text || '', t.last.time || '', () => openThread(t.peer))));
    }
    const p = list(S.feed)[0];
    if (p) {
      box.appendChild(el('div', 'lbl', 'City Feed'));
      const r = row(p.author || 'Citizen', p.text || '', p.time || '', () => open('feed'));
      r.querySelector('.sub').style.whiteSpace = 'normal';
      box.appendChild(r);
    }
  }

  function datalist() {
    let dl = $('dlContacts');
    if (!dl) { dl = el('datalist'); dl.id = 'dlContacts'; document.body.appendChild(dl); }
    dl.innerHTML = '';
    list(S.contacts).forEach((c) => { const o = el('option'); o.value = c.number; o.label = c.name; dl.appendChild(o); });
  }

  function open(app, extra) {
    view = Object.assign({ app, peer: null, compose: false, service: view.service, prefill: null, prefillName: null }, extra || {});
    if (view.prefill) {
      if (app === 'bank') drafts['bank:to'] = view.prefill;
      if (app === 'contacts') { drafts['contact:number'] = view.prefill; drafts['contact:name'] = view.prefillName || ''; }
    }
    render();
  }

  function home() { open(null); }

  function back() {
    if (view.app === 'messages' && (view.peer != null || view.compose)) { open('messages'); return; }
    if (view.app) { home(); return; }
    close();
  }

  function close() { post('close'); }

  function openThread(peer) {
    open('messages', { peer });
    const t = threads().find((x) => x.peer === peer);
    if (t && t.unread) post('read', { peer });
  }

  // ------------------------------------------------------------------------------------------------ apps
  function renderApp() {
    const body = $('appBody'); const foot = $('appFoot'); const side = $('appSide');
    body.innerHTML = ''; foot.innerHTML = ''; side.innerHTML = ''; foot.style.display = 'none';
    const draw = { messages: appMessages, contacts: appContacts, bank: appBank, call: appCall, feed: appFeed, directory: appDirectory }[view.app];
    if (draw) draw(body, foot, side);
  }

  function row(name, sub, time, onClick) {
    const r = el('div', 'li');
    const main = el('div', 'main');
    const top = el('div', 'top');
    top.appendChild(el('div', 'name', name));
    if (time) top.appendChild(el('div', 'time', time));
    main.appendChild(top);
    if (sub != null) main.appendChild(el('div', 'sub', sub));
    r.appendChild(main);
    if (onClick) r.onclick = onClick; else r.style.cursor = 'default';
    return r;
  }

  // ------------------------------------------------------------------------------------------------ calls
  // The server offers calls only with voice (S.calls); a call that rings or lasts shows above every app.
  const canCall = () => !!(S && S.calls) && !(S && S.call);
  function callButton(number) { return actButton('Call', 'Call ' + number, () => post('dial', { number })); }

  function renderCall() {
    const bar = $('callBar');
    const c = S && S.call;
    bar.hidden = !c;
    if (!c) return;
    const ringing = c.state === 'ringing';
    bar.classList.toggle('ringing', ringing);
    $('callName').textContent = nameOf(c.number);
    $('callState').textContent = ringing ? (c.incoming ? 'Incoming call' : 'Calling…') : 'On the phone · talk with the radio key';
    const acts = $('callActs');
    acts.innerHTML = '';
    if (ringing && c.incoming) {
      const a = el('button', 'btn answer', 'Answer');
      a.onclick = () => post('answer');
      acts.appendChild(a);
    }
    const h = el('button', 'btn end', ringing ? (c.incoming ? 'Decline' : 'Cancel') : 'Hang up');
    h.onclick = () => post('hangup');
    acts.appendChild(h);
  }

  function actButton(text, title, fn) {
    const b = el('button', 'iconbtn', text);
    if (title) b.title = title;
    b.onclick = (e) => { e.stopPropagation(); fn(); };
    return b;
  }

  function appMessages(body, foot, side) {
    if (view.peer != null) return appThread(body, foot, side);
    if (view.compose) return appCompose(body);
    $('appTitle').textContent = 'Messages';
    side.appendChild(actButton('+ New', 'New message', () => open('messages', { compose: true })));
    const ts = threads();
    if (!ts.length) body.appendChild(el('div', 'empty', 'No messages yet. Text a number with + New.'));
    ts.forEach((t) => {
      const r = row(nameOf(t.peer, t.name), (t.last.dir === 'out' ? 'You: ' : '') + (t.last.text || ''), t.last.time || '', () => openThread(t.peer));
      if (t.unread) { r.classList.add('unread'); r.appendChild(el('span', 'badge', t.unread)); }
      body.appendChild(r);
    });
  }

  function appThread(body, foot, side) {
    const peer = view.peer;
    $('appTitle').textContent = nameOf(peer);
    if (isNumber(peer)) {
      if (canCall()) side.appendChild(callButton(peer));
      if (!books().contacts[peer]) side.appendChild(actButton('Save', 'Save as contact', () => open('contacts', { prefill: peer })));
      side.appendChild(actButton('$', 'Send money', () => open('bank', { prefill: peer })));
    }
    const box = el('div', 'bubbles');
    list(S.messages).filter((m) => m && (m.peer || '') === peer).forEach((m) => {
      const b = el('div', 'bub ' + (m.dir === 'out' ? 'out' : 'in') + (m.money ? ' money' : ''), m.text || '');
      b.appendChild(el('span', 'ts', m.time || ''));
      box.appendChild(b);
    });
    body.appendChild(box);
    if (!isNumber(peer)) { body.appendChild(el('div', 'hint', 'You cannot answer this message.')); return; }
    foot.style.display = 'flex';
    const key = 'thread:' + peer;
    const i = input(key, 'Message…', { max: (S.limits && S.limits.text) || 200 });
    const go = () => {
      const t = val(key, i).trim();
      if (!t) return;
      post('sms', { to: peer, text: t });
      clearInput(key);
    };
    i.addEventListener('keydown', (e) => { if (e.key === 'Enter') { e.preventDefault(); go(); } });
    const send = el('button', 'btn', 'Send');
    send.onclick = go;
    foot.append(i, send);
    requestAnimationFrame(() => { body.scrollTop = body.scrollHeight; });
  }

  function appCompose(body) {
    $('appTitle').textContent = 'New message';
    const card = el('div', 'card');
    card.appendChild(el('div', 'lbl', 'To'));
    const to = input('compose:to', '555-1234 or a contact', { list: 'dlContacts' });
    card.appendChild(to);
    card.appendChild(el('div', 'lbl', 'Message'));
    const tx = input('compose:text', 'Type a message…', { max: (S.limits && S.limits.text) || 200 });
    card.appendChild(tx);
    const send = el('button', 'btn', 'Send');
    send.onclick = () => {
      const number = resolveNumber(val('compose:to', to));
      const text = val('compose:text', tx).trim();
      if (!number) return flash(to);
      if (!text) return flash(tx);
      post('sms', { to: number, text });
      clearInput('compose:text'); clearInput('compose:to');
      openThread(number);
    };
    card.appendChild(send);
    body.appendChild(card);
    body.appendChild(el('div', 'hint', 'A text also reaches a phone whose owner is not in town.'));
  }

  function appContacts(body) {
    $('appTitle').textContent = 'Contacts';
    const card = el('div', 'card');
    card.appendChild(el('div', 'lbl', 'Add a contact'));
    const r2 = el('div', 'row2');
    const nm = input('contact:name', 'Name', { max: 32 });
    const nu = input('contact:number', '555-1234');
    r2.append(nm, nu);
    card.appendChild(r2);
    const save = el('button', 'btn', 'Save');
    save.onclick = () => {
      const name = val('contact:name', nm).trim();
      const number = resolveNumber(val('contact:number', nu));
      if (!name) return flash(nm);
      if (!number) return flash(nu);
      post('contact', { action: 'save', number, name });
      clearInput('contact:name'); clearInput('contact:number');
    };
    card.appendChild(save);
    body.appendChild(card);
    const cs = list(S.contacts);
    if (!cs.length) body.appendChild(el('div', 'empty', 'No contacts yet.'));
    cs.forEach((c) => {
      const r = row(c.name, c.number, null, () => openThread(c.number));
      const acts = el('div', 'acts');
      if (canCall()) acts.appendChild(callButton(c.number));
      acts.append(
        actButton('Text', 'Send a message', () => openThread(c.number)),
        actButton('$', 'Send money', () => open('bank', { prefill: c.number })),
        actButton('✕', 'Delete', () => post('contact', { action: 'delete', number: c.number })),
      );
      r.appendChild(acts);
      body.appendChild(r);
    });
  }

  function appBank(body) {
    $('appTitle').textContent = 'Bank';
    const a = el('div', 'card');
    a.append(el('div', 'lbl', 'Bank balance'), el('div', 'big', money(S.bank)));
    const b = el('div', 'card');
    const cash = el('div', 'big', money(S.cash));
    cash.style.color = 'var(--orp-ok)';
    b.append(el('div', 'lbl', 'Cash'), cash);
    const t = el('div', 'card');
    t.appendChild(el('div', 'lbl', 'Transfer'));
    const to = input('bank:to', '555-1234 or a contact', { list: 'dlContacts' });
    const amt = input('bank:amount', 'Amount ($)', { type: 'number' });
    const send = el('button', 'btn', 'Send money');
    send.onclick = () => {
      const number = resolveNumber(val('bank:to', to));
      const amount = Math.floor(Number(val('bank:amount', amt)) || 0);
      if (!number) return flash(to);
      if (amount <= 0) return flash(amt);
      post('transfer', { to: number, amount });
      clearInput('bank:amount');
    };
    t.append(to, amt, send, el('div', 'hint', 'The receiver has to be in town. Transfers show in Messages.'));
    body.append(a, b, t);
  }

  function appCall(body) {
    $('appTitle').textContent = 'Emergency & services';
    const svcs = list(S.services);
    if (!svcs.length) { body.appendChild(el('div', 'empty', 'No services in this town.')); return; }
    if (!view.service || !svcs.find((s) => s.id === view.service)) view.service = svcs[0].id;
    const grid = el('div', 'svcs');
    svcs.forEach((s) => {
      const b = el('button', 'svc' + (s.id === view.service ? ' sel' : ''));
      b.append(el('div', 'l', s.label), el('div', 'd', s.onDuty > 0 ? `${s.onDuty} on duty` : 'nobody on duty'));
      b.onclick = () => { view.service = s.id; render(); };
      grid.appendChild(b);
    });
    body.appendChild(grid);
    const card = el('div', 'card');
    card.appendChild(el('div', 'lbl', 'What happened?'));
    const msg = input('call:msg', 'The emergency and where you are…', { max: 160 });
    const send = el('button', 'btn', 'Call');
    send.onclick = () => { post('service', { service: view.service, message: val('call:msg', msg).trim() }); clearInput('call:msg'); };
    card.append(msg, send, el('div', 'hint', 'Your location goes with the call.'));
    body.appendChild(card);
  }

  function appFeed(body) {
    $('appTitle').textContent = 'City Feed';
    const card = el('div', 'card');
    card.appendChild(el('div', 'lbl', 'Post'));
    const tx = input('feed:text', 'An update or a classified ad…', { max: (S.limits && S.limits.post) || 180 });
    const send = el('button', 'btn', 'Post');
    send.onclick = () => {
      const t = val('feed:text', tx).trim();
      if (!t) return flash(tx);
      post('post', { text: t });
      clearInput('feed:text');
    };
    card.append(tx, send);
    body.appendChild(card);
    const posts = list(S.feed);
    if (!posts.length) body.appendChild(el('div', 'empty', 'Nothing posted yet.'));
    const mine = (S.me || {}).number;
    posts.forEach((p) => {
      const canText = isNumber(p.number) && p.number !== mine;
      const r = row(p.author || 'Citizen', p.text || '', p.time || '', canText ? () => openThread(p.number) : null);
      r.querySelector('.sub').style.whiteSpace = 'normal';
      if (canText) r.title = 'Text ' + p.number;
      body.appendChild(r);
    });
  }

  function appDirectory(body) {
    $('appTitle').textContent = 'Directory';
    const ds = list(S.directory);
    if (!ds.length) body.appendChild(el('div', 'empty', 'Nobody else is in town right now.'));
    const known = books().contacts;
    ds.forEach((d) => {
      const r = row(d.name, d.number, null, () => openThread(d.number));
      const acts = el('div', 'acts');
      if (canCall()) acts.appendChild(callButton(d.number));
      acts.appendChild(actButton('Text', 'Send a message', () => openThread(d.number)));
      if (!known[d.number]) acts.appendChild(actButton('Save', 'Save as contact', () => open('contacts', { prefill: d.number, prefillName: d.name })));
      r.appendChild(acts);
      body.appendChild(r);
    });
  }

  // ------------------------------------------------------------------------------------------------ wiring
  $('backBtn').onclick = back;
  $('navBack').onclick = back;
  $('navHome').onclick = home;
  $('navClose').onclick = close;

  window.addEventListener('message', (e) => {
    const d = e.data || {};
    if (d.key) closeKey = String(d.key).toLowerCase();
    if (d.action === 'open') {
      // a page that fails to draw must not keep the mouse: close again instead of leaving the cursor stuck
      try {
        S = d.state || {};
        view = { app: null, peer: null, compose: false, service: view.service, prefill: null, prefillName: null };
        render();
        if (d.app && APPS.some((x) => x.id === d.app)) open(d.app);
        wrap.style.display = 'flex';
      } catch (err) {
        console.error('orp-phone: could not draw the phone: ' + err);
        post('close');
      }
    } else if (d.action === 'sync') {
      try {
        if (d.state) S = d.state;
        render();
        // a message that comes in while its conversation is open is read at once
        if (view.app === 'messages' && view.peer != null) {
          const t = threads().find((x) => x.peer === view.peer);
          if (t && t.unread) post('read', { peer: view.peer });
        }
      } catch (err) { console.error('orp-phone: ' + err); }
    } else if (d.action === 'close') {
      wrap.style.display = 'none';
    }
  });

  window.addEventListener('keydown', (e) => {
    if (wrap.style.display !== 'flex') return;
    const typing = document.activeElement && document.activeElement.tagName === 'INPUT';
    if (e.key === 'Escape') {
      e.preventDefault();
      if (typing) document.activeElement.blur(); else back();
      return;
    }
    if (!typing && e.key && e.key.toLowerCase() === closeKey) { e.preventDefault(); close(); }
  });
})();
