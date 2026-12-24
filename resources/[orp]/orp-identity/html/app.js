(() => {
  const $ = (id) => document.getElementById(id);
  const el = (tag, attrs = {}, ...kids) => {
    const n = document.createElement(tag);
    for (const [k, v] of Object.entries(attrs)) {
      if (v === undefined || v === null || v === false) continue;
      if (k === 'class') n.className = v;
      else if (k === 'text') n.textContent = v;
      else if (k.startsWith('on')) n.addEventListener(k.slice(2), v);
      else n.setAttribute(k, v === true ? '' : v);
    }
    for (const kid of kids.flat()) if (kid !== null && kid !== undefined) n.append(kid);
    return n;
  };

  const resource = typeof GetParentResourceName === 'function' ? GetParentResourceName() : null;
  const preview = !resource;

  const money = new Intl.NumberFormat('en-US', { style: 'currency', currency: 'USD', maximumFractionDigits: 0 });
  const MONTHS = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];
  const BASE_STEPS = [
    { id: 'identity', label: 'Identity' },
    { id: 'appearance', label: 'Appearance' },
    { id: 'body', label: 'Body' },
    { id: 'clothing', label: 'Clothing' },
    { id: 'review', label: 'Review' },
  ];
  const KIT_STEP = { id: 'kit', label: 'Starter kit' };
  let STEPS = BASE_STEPS;
  const QNAME = ['', 'Faulty', 'Poor', 'Good', 'Fine', 'Superior', 'Masterwork'];

  const state = {
    server: '', maxSlots: 3, slots: [], selected: null,
    options: null, rules: { nameMin: 2, nameMax: 20, minAge: 18, maxAge: 90, year: new Date().getFullYear() },
    view: 'select', step: 0, reached: 0, draft: null, busy: false, kits: null,
  };

  // Item icons come from the player's own game, the same way the inventory gets them.
  const icons = {};
  // In parts (orp-icons.js): an icon too big for one answer stays missing, the others still come.
  function loadIcons(names) {
    const missing = [...new Set(names.filter((n) => n && !(n in icons)))];
    if (!missing.length || !window.ORPIcons) return;
    missing.forEach((n) => { icons[n] = null; });
    window.ORPIcons.request(post, missing, (map) => {
      Object.assign(icons, map);
      if (state.view === 'create' && STEPS[state.step] && STEPS[state.step].id === 'kit') renderStep();
    });
  }

  async function post(name, data = {}) {
    if (preview) return (window.ORP_PREVIEW && window.ORP_PREVIEW.reply(name, data, state)) || { ok: true };
    try {
      const r = await fetch(`https://${resource}/${name}`, { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(data) });
      return r.ok ? await r.json().catch(() => ({ ok: true })) : { ok: false, error: 'No answer from the server.' };
    } catch {
      return { ok: false, error: 'No answer from the server.' };
    }
  }

  let lookTimer = null;
  function sendLook() {
    clearTimeout(lookTimer);
    lookTimer = setTimeout(() => {
      const d = state.draft;
      if (!d) return;
      const r = $('stage').getBoundingClientRect();
      const W = window.innerWidth || 1, H = window.innerHeight || 1;
      const rect = r.width > 0 ? { x: r.left / W, y: r.top / H, w: r.width / W, h: r.height / H } : null;
      post('preview', { male: d.male, appearance: d.appearance, body: d.body, clothing: d.clothing, rect });
    }, 120);
  }

  function initials(name) {
    return (name || '?').split(/\s+/).filter(Boolean).slice(0, 2).map((p) => p[0].toUpperCase()).join('');
  }

  function ago(unix) {
    if (!unix) return 'Never played';
    const s = Math.max(0, Date.now() / 1000 - unix);
    if (s < 3600) return `Played ${Math.max(1, Math.round(s / 60))} min ago`;
    if (s < 86400) return `Played ${Math.round(s / 3600)} h ago`;
    if (s < 172800) return 'Played yesterday';
    if (s < 30 * 86400) return `Played ${Math.round(s / 86400)} days ago`;
    const d = new Date(unix * 1000);
    return `Played ${d.getDate()} ${MONTHS[d.getMonth()].slice(0, 3)} ${d.getFullYear()}`;
  }

  function playtime(min) {
    if (!min) return '';
    return min < 60 ? `${min} min played` : `${Math.round(min / 60)} h played`;
  }

  const trashIcon = () => {
    const ns = 'http://www.w3.org/2000/svg';
    const svg = document.createElementNS(ns, 'svg');
    svg.setAttribute('viewBox', '0 0 24 24');
    svg.setAttribute('fill', 'none');
    svg.setAttribute('stroke', 'currentColor');
    svg.setAttribute('stroke-width', '2');
    svg.setAttribute('stroke-linecap', 'round');
    svg.setAttribute('stroke-linejoin', 'round');
    for (const d of ['M3 6h18', 'M8 6V4h8v2', 'M19 6l-1 14H6L5 6', 'M10 11v6', 'M14 11v6']) {
      const p = document.createElementNS(ns, 'path');
      p.setAttribute('d', d);
      svg.append(p);
    }
    return svg;
  };

  const ICONS = {
    user: ['M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2', 'M12 3a4 4 0 1 0 0 8 4 4 0 0 0 0-8z'],
    card: ['M3 5h18v14H3z', 'M7 9h4', 'M7 13h6', 'M15 9h2v4h-2z'],
    calendar: ['M3 6h18v15H3z', 'M3 10h18', 'M8 3v5', 'M16 3v5'],
    male: ['M10 20a6 6 0 1 0 0-12 6 6 0 0 0 0 12z', 'M14.5 9.5 21 3', 'M15 3h6v6'],
    female: ['M12 15a6 6 0 1 0 0-12 6 6 0 0 0 0 12z', 'M12 15v7', 'M9 19h6'],
  };
  function icon(name) {
    const ns = 'http://www.w3.org/2000/svg';
    const svg = document.createElementNS(ns, 'svg');
    svg.setAttribute('viewBox', '0 0 24 24');
    svg.setAttribute('fill', 'none');
    svg.setAttribute('stroke', 'currentColor');
    svg.setAttribute('stroke-width', '2');
    svg.setAttribute('stroke-linecap', 'round');
    svg.setAttribute('stroke-linejoin', 'round');
    svg.setAttribute('aria-hidden', 'true');
    for (const d of ICONS[name]) {
      const path = document.createElementNS(ns, 'path');
      path.setAttribute('d', d);
      svg.append(path);
    }
    return svg;
  }

  function citizenNo(c) {
    const raw = String(c.citizenid || c.id || c.name || '');
    let h = 0;
    for (const ch of raw) h = (h * 33 + ch.charCodeAt(0)) >>> 0;
    return String(h % 90 + 10) + '-' + String(h % 9000 + 1000);
  }

  function renderSlots() {
    const box = $('slots');
    box.replaceChildren();
    for (let i = 1; i <= state.maxSlots; i++) {
      const c = state.slots.find((s) => s.slot === i && !s.empty);
      const fileNo = 'FILE ' + String(i).padStart(2, '0');
      if (!c) {
        box.append(el('button', { class: 'slot empty', 'data-slot': i, onclick: () => startCreate(i) },
          el('div', { class: 'file-tab' }, el('span', { text: fileNo }), el('span', { class: 'file-state', text: 'empty' })),
          el('div', { class: 'file-empty' },
            el('div', { class: 'avatar', 'aria-hidden': 'true', text: '+' }),
            el('div', { class: 'slot-name', text: 'New file' }),
            el('div', { class: 'slot-job', text: `slot ${i} is free · create a character` }))));
        continue;
      }
      const pressed = state.selected === i;
      const job = [c.job, c.grade].filter(Boolean).join(' · ');
      const field = (k, v, cls) => el('div', { class: 'field' + (cls ? ' ' + cls : '') }, el('span', { text: k }), el('b', { text: v }));
      box.append(el('div', {
        class: 'slot', role: 'button', tabindex: '0', 'data-slot': i, 'aria-pressed': String(pressed),
        onclick: () => select(i),
        ondblclick: () => { select(i); play(); },
        onkeydown: (e) => { if (e.key === 'Enter') { select(i); play(); } else if (e.key === ' ') { e.preventDefault(); select(i); } },
      },
        el('div', { class: 'file-tab' }, el('span', { text: fileNo }), el('span', { class: 'file-state', text: pressed ? 'selected' : 'on file' })),
        el('div', { class: 'file-who' },
          el('div', { class: 'avatar', 'aria-hidden': 'true' }, el('span', { text: initials(c.name) })),
          el('div', { class: 'slot-main' },
            el('div', { class: 'slot-id', text: 'ID ' + citizenNo(c) }),
            el('div', { class: 'slot-name', text: c.name }),
            el('div', { class: 'slot-job', text: job || 'Unemployed' }))),
        el('div', { class: 'slot-stats' },
          field('cash', money.format(c.cash || 0)),
          field('bank', money.format(c.bank || 0)),
          field('last seen', (ago(c.lastPlayed) || '—').replace(/^Played /, '').replace('Never played', 'never')),
          field('played', (playtime(c.playtime) || '—').replace(/ played$/, ''))),
        el('button', {
          class: 'slot-delete', title: 'Delete character', 'aria-label': `Delete ${c.name}`,
          onclick: (e) => { e.stopPropagation(); confirmDelete(c); },
        }, trashIcon())));
    }
    $('play').disabled = !state.selected || state.busy;
    const sel = state.slots.find((s) => s.slot === state.selected && !s.empty);
    $('play').textContent = sel ? `Play as ${sel.name.split(' ')[0]}` : 'Play';
  }

  function select(slot) {
    if (state.selected === slot) return;
    state.selected = slot;
    renderSlots();
    post('selectSlot', { slot });
    const node = document.querySelector(`.slot[data-slot="${slot}"]`);
    if (node) node.focus();
  }

  async function play() {
    if (!state.selected || state.busy) return;
    state.busy = true;
    renderSlots();
    const r = await post('play', { slot: state.selected });
    state.busy = false;
    if (r && r.ok === false) { showSelectError(r.error); renderSlots(); }
  }

  function showSelectError(msg) {
    $('subtitle').textContent = msg || 'Something went wrong.';
    $('subtitle').style.color = 'var(--orp-danger)';
    setTimeout(() => { $('subtitle').style.color = ''; setHeader(); }, 4000);
  }

  function confirmDelete(c) {
    const frag = $('tpl-modal').content.cloneNode(true);
    const root = frag.firstElementChild;
    frag.getElementById('modal-title').textContent = `Delete ${c.name}?`;
    frag.getElementById('modal-text').textContent = 'This removes the character for good: money, job, items, homes and vehicles. It cannot be undone.';
    frag.getElementById('modal-label').textContent = `Type ${c.name} to confirm`;
    const input = frag.getElementById('modal-input');
    const ok = frag.getElementById('modal-ok');
    ok.textContent = 'Delete';
    const close = () => { root.remove(); document.removeEventListener('keydown', onKey); };
    const onKey = (e) => { if (e.key === 'Escape') close(); };
    input.addEventListener('input', () => { ok.disabled = input.value.trim().toLowerCase() !== c.name.toLowerCase(); });
    input.addEventListener('keydown', (e) => { if (e.key === 'Enter' && !ok.disabled) ok.click(); });
    frag.getElementById('modal-cancel').addEventListener('click', close);
    root.addEventListener('mousedown', (e) => { if (e.target === root) close(); });
    ok.addEventListener('click', async () => {
      ok.disabled = true;
      const r = await post('delete', { slot: c.slot });
      if (r && r.ok === false) { ok.disabled = false; root.querySelector('#modal-text').textContent = r.error || 'Not deleted.'; return; }
      close();
      state.slots = state.slots.filter((s) => s.slot !== c.slot);
      if (state.selected === c.slot) state.selected = null;
      renderSlots();
    });
    document.addEventListener('keydown', onKey);
    document.body.append(frag);
    input.focus();
  }

  function setHeader() {
    $('server').textContent = state.server || 'Outpost Roleplay';
    if (state.view === 'select') {
      $('title').textContent = 'Choose your character';
      $('subtitle').textContent = state.slots.some((s) => !s.empty) ? 'Pick a character to play, or create a new one.' : 'Create your first character to start.';
    } else {
      $('title').textContent = 'Character creation';
      $('subtitle').textContent = `Step ${state.step + 1} of ${STEPS.length} · ${STEPS[state.step].label}`;
    }
  }

  function show(view) {
    state.view = view;
    $('view-select').hidden = view !== 'select';
    $('view-create').hidden = view !== 'create';
    $('app').dataset.view = view;
    $('app').classList.toggle('live-model', !!state.liveModel);
    $('stage-hint').hidden = view !== 'create' || !state.liveModel;
    setHeader();
  }

  function first(list, fallback) { return list && list.length ? list[0].id ?? list[0] : fallback; }

  function startCreate(slot) {
    const o = state.options;
    state.draft = {
      slot,
      firstname: '', lastname: '', day: '', month: '', year: '',
      male: true,
      appearance: {
        race: first(o.races), variant: 1, eyeColor: first(o.eyeColors), hair: first(o.hair),
        hairColor: first(o.hairColors), mustache: 0, chops: 0, beard: 0,
      },
      body: { weight: 0, height: 0, muscle: 0 },
      clothing: { head: '', body: '', hands: '', feet: '' },
      kit: null,
    };
    state.step = 0;
    state.reached = 0;
    state.selected = null;
    show('create');
    renderStep();
    sendLook();
    post('creating', { slot });
  }

  function renderSteps() {
    const box = $('steps');
    box.replaceChildren();
    STEPS.forEach((s, i) => {
      const cls = i === state.step ? 'current' : i < state.step || i <= state.reached ? 'done' : '';
      box.append(el('li', { class: cls },
        el('button', { type: 'button', disabled: i > state.reached, 'aria-current': i === state.step ? 'step' : null, onclick: () => goStep(i) },
          el('span', { text: i < state.step || (i <= state.reached && i !== state.step) ? '✓' : String(i + 1) }), s.label)));
    });
  }

  function goStep(i) {
    if (i === state.step) return;
    if (i > state.step && !validateStep()) return;
    state.step = i;
    renderStep();
  }

  function head(label, id, extra) {
    return el('div', { class: 'field-head' }, el('label', { class: 'orp-label', for: id, text: label }), extra || null);
  }

  function field(label, control, hint, id) {
    return el('div', { class: 'field' },
      label ? head(label, id) : null,
      control,
      hint ? el('div', { class: 'orp-hint swatch-name', text: hint }) : null);
  }

  function segmented(values, current, onPick, labelOf = (v) => v) {
    const box = el('div', { class: 'orp-segmented', role: 'group' });
    for (const v of values) {
      box.append(el('button', {
        type: 'button', 'aria-pressed': String(v === current), text: labelOf(v),
        onclick: () => { onPick(v); renderStep(); },
      }));
    }
    return box;
  }

  function swatches(list, current, onPick) {
    const box = el('div', { class: 'orp-swatches', role: 'group' });
    for (const s of list) {
      box.append(el('button', {
        type: 'button', class: 'orp-swatch', 'aria-pressed': String(s.id === current), 'aria-label': s.label, title: s.label,
        style: `background:${s.color}`, onclick: () => { onPick(s.id); renderStep(); },
      }));
    }
    return box;
  }

  function chips(list, current, onPick) {
    const box = el('div', { class: 'orp-chips', role: 'group' });
    for (const c of list) {
      box.append(el('button', {
        type: 'button', class: 'orp-chip', 'aria-pressed': String(c.id === current), text: c.label,
        onclick: () => { onPick(c.id); renderStep(); },
      }));
    }
    return box;
  }

  function signed(v) { return v > 0 ? `+${v}` : String(v); }

  function slider(label, value, lowText, highText, onInput, id, show = signed) {
    const pct = (v) => `${(v + 100) / 2}%`;
    const out = el('output', { text: show(value) });
    const input = el('input', { class: 'orp-range', type: 'range', min: '-100', max: '100', step: '5', value: String(value), id, style: `--fill:${pct(value)}` });
    input.addEventListener('input', () => {
      const v = Number(input.value);
      input.style.setProperty('--fill', pct(v));
      out.textContent = show(v);
      onInput(v);
      sendLook();
      renderCard();
    });
    return el('div', { class: 'field' },
      head(label, id, out),
      input,
      el('div', { class: 'range-ends orp-hint' }, el('span', { text: lowText }), el('span', { text: highText })));
  }

  function labelOf(list, id) { const f = (list || []).find((x) => x.id === id); return f ? f.label : '—'; }

  const errors = {};

  function checkName(v) {
    const r = state.rules;
    const s = v.trim();
    if (!s) return 'Required';
    if (s.length < r.nameMin || s.length > r.nameMax) return `${r.nameMin} to ${r.nameMax} letters`;
    if (!/^[A-Za-zÀ-ÖØ-öø-ÿ]+([-' ][A-Za-zÀ-ÖØ-öø-ÿ]+)*$/.test(s)) return 'Letters only (a hyphen or apostrophe is fine)';
    return '';
  }

  function checkDob(d) {
    const r = state.rules;
    if (!d.day || !d.month || !d.year) return 'Pick a full date';
    const day = Number(d.day), month = Number(d.month), year = Number(d.year);
    const date = new Date(Date.UTC(year, month - 1, day));
    if (date.getUTCMonth() !== month - 1) return `${MONTHS[month - 1]} ${year} has no day ${day}`;
    const age = r.year - year;
    if (age < r.minAge || age > r.maxAge) return `Age must be ${r.minAge} to ${r.maxAge}`;
    return '';
  }

  function kitClaimed(slot) {
    const k = state.kits;
    return !!(k && k.claimed && k.claimed[String(slot)]);
  }

  function packOf(id) { return state.kits && state.kits.packs.find((p) => p.id === id); }

  function validateStep() {
    const d = state.draft;
    if (STEPS[state.step].id === 'kit') {
      errors.kit = kitClaimed(d.slot) || packOf(d.kit) ? '' : 'Choose one pack to continue';
      if (errors.kit) renderStep();
      return !errors.kit;
    }
    if (STEPS[state.step].id !== 'identity') return true;
    errors.firstname = checkName(d.firstname);
    errors.lastname = checkName(d.lastname);
    errors.dob = checkDob(d);
    const ok = !errors.firstname && !errors.lastname && !errors.dob;
    if (!ok) renderStep();
    return ok;
  }

  function textField(key, label, placeholder, iconName) {
    const d = state.draft;
    const input = el('input', {
      class: `orp-input${errors[key] ? ' is-invalid' : ''}`, id: `f-${key}`, value: d[key], placeholder,
      maxlength: String(state.rules.nameMax), autocomplete: 'off', spellcheck: 'false',
    });
    const err = el('span', { class: 'orp-error', text: errors[key] || '' });
    input.addEventListener('input', () => {
      d[key] = input.value;
      renderCard();
      if (errors[key]) { errors[key] = checkName(input.value); err.textContent = errors[key]; input.classList.toggle('is-invalid', !!errors[key]); }
    });
    input.addEventListener('keydown', (e) => { if (e.key === 'Enter') next(); });
    return el('div', { class: 'field' }, head(label, `f-${key}`, err), el('div', { class: 'icon-input' }, input, icon(iconName)));
  }

  // Own dropdowns: a native <select> opens a separate popup window that the game's HTML engine does not draw.
  let openList = null;
  function closeList() { if (openList) { openList.remove(); openList = null; } }
  document.addEventListener('mousedown', (e) => { if (openList && !e.target.closest('.dd')) closeList(); });
  document.addEventListener('scroll', (e) => { if (openList && e.target !== openList) closeList(); }, true);
  window.addEventListener('resize', () => closeList());

  function dropdown(id, values, current, placeholder, onPick) {
    const cur = values.find((v) => String(v.value) === String(current));
    const box = el('div', { class: 'dd' });
    const btn = el('button', {
      type: 'button', id, class: `orp-select dd-btn${errors.dob ? ' is-invalid' : ''}${cur ? '' : ' is-empty'}`, 'aria-haspopup': 'listbox', text: cur ? cur.label : placeholder,
    });
    const pick = (v) => {
      closeList();
      onPick(String(v.value));
      btn.textContent = v.label; btn.classList.remove('is-empty');
      if (errors.dob) { errors.dob = ''; renderStep(); } else renderCard();
    };
    btn.addEventListener('click', () => {
      const wasOpen = openList && openList.owner === btn;
      closeList();
      if (wasOpen) return;
      const list = el('div', { class: 'dd dd-list orp-scroll', role: 'listbox' });
      list.owner = btn;
      for (const v of values) {
        const sel = String(v.value) === String(current);
        list.append(el('button', { type: 'button', class: `dd-item${sel ? ' is-selected' : ''}`, role: 'option', 'aria-selected': String(sel), text: v.label, onclick: () => pick(v) }));
      }
      const r = btn.getBoundingClientRect();
      list.style.left = `${r.left}px`; list.style.width = `${r.width}px`;
      const below = window.innerHeight - r.bottom - 12;
      if (below > 160) { list.style.top = `${r.bottom + 4}px`; list.style.maxHeight = `${Math.min(below, 15 * 16 * (window.innerHeight / 900))}px`; }
      else { list.style.bottom = `${window.innerHeight - r.top + 4}px`; list.style.maxHeight = `${r.top - 12}px`; }
      document.body.append(list);
      openList = list;
      const selEl = list.querySelector('.is-selected');
      if (selEl) list.scrollTop = selEl.offsetTop - list.clientHeight / 2;
    });
    box.append(btn);
    return box;
  }

  function kitSlot(it) {
    const q = it.quality ? Math.min(6, it.quality) : 0;
    const node = el('div', { class: 'orp-slot kit-slot', 'data-q': q ? String(q) : null });
    const src = icons[it.icon || it.name];
    node.append(src ? el('img', { src, alt: '' }) : el('div', { class: 'ph', text: it.label || it.name }));
    if (it.count > 1) node.append(el('span', { class: 'cnt', text: String(it.count) }));
    node.addEventListener('mouseenter', (e) => showTip(it, e));
    node.addEventListener('mousemove', moveTip);
    node.addEventListener('mouseleave', hideTip);
    return node;
  }

  function packCard(p, picked) {
    const choose = () => {
      state.draft.kit = p.id;
      errors.kit = '';
      renderStep();
    };
    return el('div', {
      class: `kit${picked ? ' is-picked' : ''}`, role: 'radio', tabindex: '0', 'aria-checked': String(picked), 'data-kit': p.id,
      onclick: choose,
      onkeydown: (e) => { if (e.key === 'Enter' || e.key === ' ') { e.preventDefault(); choose(); } },
    },
      el('div', { class: 'kit-top' },
        el('span', { class: 'kit-radio', 'aria-hidden': 'true' }),
        el('div', { class: 'kit-title' },
          el('b', { text: p.label }),
          el('div', { class: 'kit-suits' }, (p.suits || []).map((t) => el('span', { class: 'kit-tag', text: t })))),
        p.money > 0 ? el('div', { class: 'kit-money', title: 'Cash in your wallet' }, el('b', { text: money.format(p.money) }), el('span', { text: 'Cash' })) : null),
      p.description ? el('p', { class: 'kit-desc', text: p.description }) : null,
      el('div', { class: 'kit-items' }, p.items.map(kitSlot)));
  }

  const esc = (v) => String(v == null ? '' : v).replace(/[&<>"]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));

  function showTip(it, e) {
    const tip = $('tip');
    if (!tip) return;
    const meta = [];
    if (it.quality) {
      const q = Math.min(6, it.quality);
      meta.push(`<span class="q" style="color:var(--orp-q${q})">${QNAME[q] || `Quality ${q}`} · ${q}</span>`);
    }
    const stack = it.stack > 1 && it.stack < 100000 ? ` / ${it.stack}` : '';
    meta.push(`<span>${it.count}${stack}</span>`);
    if (it.group) meta.push(`<span>${esc(String(it.group).split(',')[0])}</span>`);
    tip.innerHTML = `<h3>${esc(it.label || it.name)}</h3><div class="meta">${meta.join('')}</div>` + (it.description ? `<p>${esc(String(it.description).replace(/\\n/g, '\n'))}</p>` : '');
    tip.style.display = 'block';
    moveTip(e);
  }
  function moveTip(e) {
    const tip = $('tip');
    if (!tip) return;
    const w = tip.offsetWidth, h = tip.offsetHeight;
    let x = e.clientX + 18, y = e.clientY + 18;
    if (x + w > innerWidth - 8) x = e.clientX - w - 18;
    if (y + h > innerHeight - 8) y = e.clientY - h - 18;
    tip.style.left = `${x}px`; tip.style.top = `${y}px`;
  }
  function hideTip() { const tip = $('tip'); if (tip) tip.style.display = 'none'; }

  const views = {
    identity() {
      const d = state.draft, r = state.rules;
      const days = Array.from({ length: 31 }, (_, i) => ({ value: i + 1, label: String(i + 1) }));
      const months = MONTHS.map((m, i) => ({ value: i + 1, label: m }));
      const years = [];
      for (let y = r.year - r.minAge; y >= r.year - r.maxAge; y--) years.push({ value: y, label: String(y) });
      return [
        el('div', { class: 'field-row' }, textField('firstname', 'First name', 'Mia', 'user'), textField('lastname', 'Last name', 'Kowalski', 'card')),
        el('div', { class: 'field' },
          head('Date of birth', 'f-day', el('span', { class: 'orp-error', text: errors.dob || '' })),
          el('div', { class: 'field-row three' },
            dropdown('f-day', days, d.day, 'Day', (v) => { d.day = v; }),
            dropdown('f-month', months, d.month, 'Month', (v) => { d.month = v; }),
            dropdown('f-year', years, d.year, 'Year', (v) => { d.year = v; }))),
        el('div', { class: 'field' }, head('Gender', null),
          el('div', { class: 'gender', role: 'group' }, [true, false].map((m) => el('button', {
            type: 'button', 'aria-pressed': String(d.male === m),
            onclick: () => {
              d.male = m;
              if (!m) { d.appearance.mustache = 0; d.appearance.chops = 0; d.appearance.beard = 0; }
              sendLook();
              renderStep();
            },
          }, icon(m ? 'male' : 'female'), m ? 'Male' : 'Female')))),
        el('div', { class: 'review-note', text: 'Your name and date of birth stay with this character. Choose them the way you want to be known in the city.' }),
      ];
    },
    appearance() {
      const d = state.draft, a = d.appearance, o = state.options;
      const set = (k) => (v) => { a[k] = v; sendLook(); };
      const facial = (key, label, list) => field(label, segmented(list, a[key], set(key), (v) => (v ? `Style ${list.filter(Boolean).indexOf(v) + 1}` : 'None')));
      return [
        field('Skin', swatches(o.races, a.race, set('race')), labelOf(o.races, a.race)),
        field('Face', segmented(o.variants, a.variant, set('variant'), (v) => `Face ${v}`)),
        field('Eyes', swatches(o.eyeColors, a.eyeColor, set('eyeColor')), labelOf(o.eyeColors, a.eyeColor)),
        field('Hair', chips(o.hair, a.hair, set('hair'))),
        field('Hair colour', swatches(o.hairColors, a.hairColor, set('hairColor')), labelOf(o.hairColors, a.hairColor)),
        d.male ? facial('mustache', 'Mustache', o.mustache) : null,
        d.male ? facial('chops', 'Sideburns', o.chops) : null,
        d.male ? facial('beard', 'Beard', o.beard) : null,
      ];
    },
    body() {
      const b = state.draft.body;
      return [
        slider('Weight', b.weight, 'Slim', 'Heavy', (v) => { b.weight = v; }, 'f-weight'),
        slider('Height', b.height, 'Shorter', 'Taller', (v) => { b.height = v; }, 'f-height', (v) => `${heightCm(v)} cm`),
        slider('Build', b.muscle, 'Lean', 'Strong', (v) => { b.muscle = v; }, 'f-muscle'),
        el('div', { class: 'review-note', text: 'Your body changes with how you live in the city: what you eat and how much you move.' }),
      ];
    },
    clothing() {
      const c = state.draft.clothing, o = state.options.outfits || {};
      const part = (key, label) => {
        const list = [{ id: '', label: 'Standard' }, ...(o[key] || [])];
        return field(label, chips(list, c[key], (v) => { c[key] = v; sendLook(); }));
      };
      return [part('head', 'Head'), part('body', 'Body'), part('hands', 'Hands'), part('feet', 'Feet')];
    },
    kit() {
      const d = state.draft, k = state.kits;
      if (kitClaimed(d.slot)) {
        const had = packOf(k.claimed[String(d.slot)]);
        return [el('div', { class: 'review-note', text: `This slot already received the ${had ? had.label : ''} starter kit once. A new character here starts without one.` })];
      }
      const names = [];
      k.packs.forEach((p) => p.items.forEach((it) => names.push(it.icon || it.name)));
      loadIcons(names);
      return [
        el('div', { class: 'field-head kit-head' },
          el('span', { class: 'orp-label', text: 'Choose one pack' }),
          el('span', { class: 'orp-error', text: errors.kit || '' })),
        el('div', { class: 'kits', role: 'radiogroup', 'aria-label': 'Starter packs' }, k.packs.map((p) => packCard(p, d.kit === p.id))),
        el('div', { class: 'review-note', text: 'You get the pack once, in your backpack, right after you arrive in the city. What does not fit is dropped at your feet.' }),
      ];
    },
    review() {
      const d = state.draft, a = d.appearance, o = state.options, b = d.body;
      const dob = d.year ? `${d.day} ${MONTHS[d.month - 1]} ${d.year}` : '—';
      const shape = (v, lo, hi) => (v === 0 ? 'Average' : v < 0 ? `${lo} ${-v}` : `${hi} ${v}`);
      const rows = [
        ['Name', `${d.firstname.trim()} ${d.lastname.trim()}`],
        ['Date of birth', dob],
        ['Gender', d.male ? 'Male' : 'Female'],
        ['Skin', labelOf(o.races, a.race)],
        ['Face', `Face ${a.variant}`],
        ['Eyes', labelOf(o.eyeColors, a.eyeColor)],
        ['Hair', `${labelOf(o.hair, a.hair)}, ${labelOf(o.hairColors, a.hairColor).toLowerCase()}`],
        ['Weight', shape(b.weight, 'Slim', 'Heavy')],
        ['Height', `${heightCm(b.height)} cm`],
        ['Build', shape(b.muscle, 'Lean', 'Strong')],
        ['Clothing', ['head', 'body', 'hands', 'feet'].map((k) => labelOf(o.outfits && o.outfits[k], d.clothing[k])).filter((l) => l !== '—').join(', ') || 'Standard'],
      ];
      if (state.kits) {
        const p = packOf(d.kit);
        rows.push(['Starter kit', kitClaimed(d.slot) ? 'Already received' : p ? p.label : '—']);
      }
      return [
        el('dl', { class: 'review' }, rows.flatMap(([k, v]) => [el('dt', { text: k }), el('dd', { text: v })])),
        el('div', { class: 'review-note', text: state.kits && !kitClaimed(d.slot) ? 'You start with the city\'s starting money, no job and the starter kit you chose. The job centre is the place to begin.' : 'You start with the city\'s starting money, no job and a few basics. The job centre is the place to begin.' }),
      ];
    },
  };

  function renderStep() {
    renderSteps();
    const body = $('step-body');
    const keepScroll = body.scrollTop;
    const active = document.activeElement;
    const focusId = active && active.tagName === 'INPUT' && body.contains(active) ? active.id : null;
    const caret = focusId ? [active.selectionStart, active.selectionEnd] : null;
    hideTip();
    body.replaceChildren(...views[STEPS[state.step].id]().filter(Boolean));
    body.scrollTop = STEPS[state.step].id === body.dataset.step ? keepScroll : 0;
    body.dataset.step = STEPS[state.step].id;
    $('back').textContent = state.step === 0 ? 'Cancel' : 'Back';
    $('next').textContent = state.busy ? 'Creating…' : state.step === STEPS.length - 1 ? 'Create my character' : 'Continue';
    $('next').disabled = state.busy;
    $('create-error').textContent = '';
    setHeader();
    renderCard();
    const again = focusId && document.getElementById(focusId);
    if (again) {
      again.focus();
      try { again.setSelectionRange(caret[0], caret[1]); } catch { /* not a text field */ }
    } else if (STEPS[state.step].id === 'identity' && !state.draft.firstname && !document.querySelector('.dd-list')) {
      const f = document.getElementById('f-firstname');
      if (f) f.focus();
    }
  }

  function heightCm(v) { return Math.round((state.draft && state.draft.male === false ? 166 : 178) + v * 0.14); }

  function ageOf(d) {
    if (!d.year || !d.month || !d.day) return null;
    const r = state.rules;
    return r.year - Number(d.year);
  }

  function colorOf(list, id, fallback) { const f = (list || []).find((x) => x.id === id); return (f && f.color) || fallback; }

  function figureSvg(d, mode) {
    const o = state.options || {}, a = d.appearance, b = d.body;
    const skin = colorOf(o.races, a.race, '#c9a184');
    const hair = colorOf(o.hairColors, a.hairColor, '#3b2717');
    const cloth = d.clothing.body ? '#3b4450' : '#2c333b';
    const female = !d.male;
    const w = 1 + b.weight / 400 + b.muscle / 600;
    const sh = (female ? 30 : 36) * w, hip = (female ? 30 : 27) * w, waist = (female ? 22 : 26) * w;
    const cx = 100;
    const shade = (hex, f) => {
      const n = parseInt(hex.slice(1), 16);
      const c = (x) => Math.max(0, Math.min(255, Math.round(x * f)));
      return `rgb(${c(n >> 16)},${c((n >> 8) & 255)},${c(n & 255)})`;
    };
    const longHair = /long|ponytail|dreads|midpart_mid/.test(a.hair || '');
    const beard = d.male && a.beard ? `<path d="M${cx - 15} 64 q15 26 30 0 q-4 14 -15 15 q-11 -1 -15 -15z" fill="${hair}" opacity="0.9"/>` : '';
    const body = mode === 'photo' ? '' : `
      <path d="M${cx - hip} 214 L${cx - 24} 372 L${cx - 6} 372 L${cx} 236 L${cx + 6} 372 L${cx + 24} 372 L${cx + hip} 214 Z" fill="${d.clothing.feet ? '#262b31' : '#2f3843'}"/>
      <rect x="${cx - 26}" y="366" width="22" height="10" rx="4" fill="#15181c"/><rect x="${cx + 4}" y="366" width="22" height="10" rx="4" fill="#15181c"/>
      <path d="M${cx - sh - 4} 104 q-10 50 -6 104 l11 0 q2 -46 9 -80 z" fill="${skin}"/>
      <path d="M${cx + sh + 4} 104 q10 50 6 104 l-11 0 q-2 -46 -9 -80 z" fill="${skin}"/>`;
    const torsoBottom = mode === 'photo' ? 240 : 220;
    return `<svg viewBox="0 0 200 ${mode === 'photo' ? 200 : 380}" xmlns="http://www.w3.org/2000/svg">
      ${body}
      <path d="M${cx - sh} 98 Q${cx - sh - 8} 104 ${cx - sh - 6} 130 L${cx - waist} 170 L${cx - hip} ${torsoBottom} L${cx + hip} ${torsoBottom} L${cx + waist} 170 L${cx + sh + 6} 130 Q${cx + sh + 8} 104 ${cx + sh} 98 Q${cx} 86 ${cx - sh} 98Z" fill="${cloth}"/>
      <path d="M${cx - 9} 76 h18 v18 q-9 8 -18 0z" fill="${shade(skin, 0.85)}"/>
      ${longHair ? `<path d="M${cx - 26} 40 q-4 50 4 66 h44 q8 -16 4 -66z" fill="${shade(hair, 0.85)}"/>` : ''}
      <ellipse cx="${cx}" cy="52" rx="${female ? 21 : 22}" ry="27" fill="${skin}"/>
      ${beard}
      <path d="M${cx - 23} 50 q0 -30 23 -30 q23 0 23 30 q-6 -14 -23 -14 q-17 0 -23 14z" fill="${hair}"/>
      <circle cx="${cx - 8}" cy="52" r="2.2" fill="${shade(colorOf(o.eyeColors, a.eyeColor, '#4a3420'), 1)}"/>
      <circle cx="${cx + 8}" cy="52" r="2.2" fill="${shade(colorOf(o.eyeColors, a.eyeColor, '#4a3420'), 1)}"/>
    </svg>`;
  }

  function renderCard() {
    const d = state.draft;
    if (!d || state.view !== 'create') return;
    const card = $('idcard');
    const age = ageOf(d);
    const months = ['JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN', 'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC'];
    const dob = d.year && d.month && d.day ? `${String(d.day).padStart(2, '0')} ${months[d.month - 1]} ${d.year}` : '';
    const f = (label, value, wide) => el('div', { class: `id-f${wide ? ' wide' : ''}` },
      el('small', { text: label }), el('div', { class: value ? '' : 'empty', text: value || '—' }));
    const first = d.firstname.trim(), last = d.lastname.trim();
    const mrz = `ID<${(last || 'SURNAME').toUpperCase().replace(/[^A-Z]/g, '<')}<<${(first || 'GIVEN').toUpperCase().replace(/[^A-Z]/g, '<')}`.padEnd(44, '<').slice(0, 44);
    const photo = el('div', { class: 'id-photo' });
    photo.innerHTML = figureSvg(d, 'photo');
    card.replaceChildren(
      el('div', { class: 'id-head' }, el('b', { text: 'Citizen ID' }), el('span', { text: state.server || 'Outpost Roleplay' })),
      el('div', { class: 'id-body' }, photo,
        el('div', { class: 'id-fields' },
          f('Last name', last, true), f('First name', first, true),
          f('Date of birth', dob, true),
          f('Sex', d.male ? 'M' : 'F'), f('Age', age != null ? String(age) : ''),
          f('Height', `${heightCm(d.body.height)} cm`), f('Slot', String(d.slot)))),
      el('div', { class: 'id-foot' },
        el('div', { class: 'id-sign', text: first || last ? `${first} ${last}`.trim() : '' }),
        el('div', { class: 'id-no', text: `No. ${String(d.slot).padStart(2, '0')}-${String(state.rules.year).slice(2)}` })),
      el('div', { class: 'id-mrz', text: mrz }));
    if (!state.liveModel) $('figure').innerHTML = figureSvg(d, 'full');
    const fig = $('figure').firstElementChild;
    if (fig) fig.style.transform = `scale(${0.93 + (d.body.height + 100) / 2800})`;
  }

  async function next() {
    if (state.busy || !validateStep()) return;
    if (state.step < STEPS.length - 1) {
      state.step++;
      state.reached = Math.max(state.reached, state.step);
      renderStep();
      return;
    }
    const d = state.draft;
    state.busy = true;
    renderStep();
    const r = await post('create', {
      slot: d.slot, firstname: d.firstname.trim(), lastname: d.lastname.trim(),
      dob: `${d.year}-${String(d.month).padStart(2, '0')}-${String(d.day).padStart(2, '0')}`,
      male: d.male, appearance: d.appearance, body: d.body, clothing: d.clothing,
      kit: d.kit,
    });
    state.busy = false;
    if (r && r.ok === false) {
      const kitAt = STEPS.findIndex((x) => x.id === 'kit');
      if (r.field === 'kit' && kitAt >= 0) {
        state.step = kitAt;
        errors.kit = r.error ? r.error[0].toUpperCase() + r.error.slice(1) : 'Choose one pack';
        renderStep();
      } else if (r.field === 'name' || r.field === 'dob') {
        state.step = 0;
        if (r.field === 'name') errors.firstname = r.error; else errors.dob = r.error;
        renderStep();
      } else {
        renderStep();
        $('create-error').textContent = r.error || 'Not created.';
      }
    }
  }

  function back() {
    if (state.busy) return;
    if (state.step > 0) { state.step--; renderStep(); return; }
    state.draft = null;
    for (const k of Object.keys(errors)) delete errors[k];
    show('select');
    renderSlots();
    post('cancelCreate', {});
  }

  const list = (v) => (Array.isArray(v) ? v : v && typeof v === 'object' ? Object.values(v) : []);

  function open(m) {
    state.server = m.server || state.server;
    state.maxSlots = m.maxSlots || 3;
    state.slots = list(m.slots);
    if (m.options) {
      for (const k of Object.keys(m.options)) if (k !== 'outfits') m.options[k] = list(m.options[k]);
      if (m.options.outfits) for (const k of Object.keys(m.options.outfits)) m.options.outfits[k] = list(m.options.outfits[k]);
    }
    state.options = m.options || state.options;
    if (m.liveModel !== undefined) state.liveModel = !!m.liveModel;
    Object.assign(state.rules, m.rules || {});
    state.kits = null;
    if (m.kits && m.kits.packs) {
      const packs = list(m.kits.packs).map((p) => ({ ...p, suits: list(p.suits), items: list(p.items) })).filter((p) => p.items.length);
      if (packs.length) state.kits = { packs, claimed: (m.kits.claimed && typeof m.kits.claimed === 'object') ? m.kits.claimed : {} };
    }
    STEPS = state.kits ? [...BASE_STEPS.slice(0, -1), KIT_STEP, BASE_STEPS[BASE_STEPS.length - 1]] : BASE_STEPS;
    const playable = state.slots.filter((s) => !s.empty);
    state.selected = m.selected ?? (playable.length ? playable.sort((a, b) => (b.lastPlayed || 0) - (a.lastPlayed || 0))[0].slot : null);
    $('app').hidden = false;
    show('select');
    renderSlots();
    requestAnimationFrame(() => requestAnimationFrame(() => post('shown', {})));
    if (m.create) { startCreate(m.create); return; }
    if (state.selected) post('selectSlot', { slot: state.selected });
  }

  function onMessage(m) {
    if (!m || typeof m !== 'object') return;
    if (m.action === 'open') open(m);
    else if (m.action === 'close') { $('app').hidden = true; hideTip(); document.querySelector('.orp-modal-backdrop')?.remove(); }
    else if (m.action === 'slots') { state.slots = list(m.slots); if (state.view === 'select') renderSlots(); }
    else if (m.action === 'error') { if (state.view === 'create') $('create-error').textContent = m.message || ''; else showSelectError(m.message); }
  }

  window.addEventListener('message', (e) => onMessage(e.data));
  $('play').addEventListener('click', play);
  $('next').addEventListener('click', next);
  $('back').addEventListener('click', back);
  document.addEventListener('keydown', (e) => {
    if (e.key === 'Escape' && !$('app').hidden && !document.querySelector('.orp-modal-backdrop')) {
      e.preventDefault();
      post('escape', {});
      return;
    }
    if (state.view !== 'select' || document.querySelector('.orp-modal-backdrop')) return;
    if (e.key !== 'ArrowDown' && e.key !== 'ArrowUp') return;
    const filled = state.slots.filter((s) => !s.empty).map((s) => s.slot).sort();
    if (!filled.length) return;
    e.preventDefault();
    const i = filled.indexOf(state.selected);
    select(filled[(i + (e.key === 'ArrowDown' ? 1 : filled.length - 1)) % filled.length] ?? filled[0]);
  });

  let drag = null;
  const stage = $('stage');
  stage.addEventListener('pointerdown', (e) => { drag = e.clientX; stage.setPointerCapture(e.pointerId); $('stage-hint').hidden = true; });
  stage.addEventListener('pointermove', (e) => {
    if (drag === null) return;
    const dx = e.clientX - drag;
    if (Math.abs(dx) < 3) return;
    drag = e.clientX;
    post('rotate', { delta: dx * 0.6 });
  });
  stage.addEventListener('pointerup', () => { drag = null; });
  stage.addEventListener('wheel', (e) => post('zoom', { delta: Math.sign(e.deltaY) }), { passive: true });

  window.ORP_CHARACTERS = { open, startCreate, onMessage };
  if (!preview) post('ready', {});
})();
