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

  const resource = typeof GetParentResourceName === 'function' ? GetParentResourceName() : 'orp-admin';
  const FAV_KEY = 'orp_admin_favorites_v1';
  const REC_KEY = 'orp_admin_recent_v1';

  const STANDARD_CATEGORIES = [
    { id: 'Building', label: 'Building' },
    { id: 'Resources', label: 'Resources' },
    { id: 'Tools/Traps', label: 'Tools & Traps' },
    { id: 'Ammo/Weapons', label: 'Ammo & Weapons' },
    { id: 'Food/Cooking', label: 'Food & Drink' },
    { id: 'Science', label: 'Science & Meds' },
    { id: 'Books', label: 'Books' },
    { id: 'Mods', label: 'Mods' },
    { id: 'Decor/Miscellaneous', label: 'Decor & Misc' },
  ];

  const Q_NAMES = ['', 'Q1 Poor', 'Q2 Fair', 'Q3 Good', 'Q4 Fine', 'Q5 Superior', 'Q6 Master'];
  const moneyFmt = new Intl.NumberFormat('en-US', { style: 'currency', currency: 'USD', maximumFractionDigits: 0 });

  // A Lua list arrives as an array, but an empty one (or one with gaps) as an object.
  const list = (v) => (Array.isArray(v) ? v : (v && typeof v === 'object' ? Object.keys(v).sort((a, b) => a - b).map((k) => v[k]) : []));
  // The game's key names (CreativeKey, StaffKey) as the page sees them: the page closes on them too.
  const KEYNAMES = { lmenu: 'alt', rmenu: 'alt', lcontrol: 'control', rcontrol: 'control', lshift: 'shift', rshift: 'shift', return: 'enter', back: 'backspace', space: ' ', capital: 'capslock' };
  const keyName = (k) => { const s = String(k || '').toLowerCase(); return KEYNAMES[s] || s; };
  let closeKeys = [];

  function readStore(key) {
    try {
      const raw = localStorage.getItem(key);
      const parsed = raw ? JSON.parse(raw) : [];
      return Array.isArray(parsed) ? parsed.filter((x) => typeof x === 'string' && x) : [];
    } catch {
      return [];
    }
  }

  function writeStore(key, arr) {
    try {
      localStorage.setItem(key, JSON.stringify(arr));
    } catch {
      /* storage unavailable */
    }
  }

  const state = {
    open: false,
    tab: 'creative',
    selfId: 0,
    perms: { staff: false, admin: false, spawn: false },
    hasNativeCatalog: false,
    players: [],
    reports: [],
    jobs: [],
    weather: { available: false, presets: [] },
    selfSafe: false,
    config: { pageSize: 72, maxSpawnCount: 10000, defaultBanDuration: '7d' },

    category: 'all',
    dynamicGroups: [],
    search: '',
    filterType: 'all',
    includeDev: false,
    page: 0,
    total: 0,
    items: [],
    catalogSource: 'native',

    targetId: 0,
    amountMode: '1',
    amountValue: 1,
    quality: 1,

    favorites: readStore(FAV_KEY),
    recent: readStore(REC_KEY),
    playerSearch: '',
    modalConfirm: null,
  };

  const icons = {};
  let querySeq = 0;
  let searchTimer = null;
  let toastTimer = null;

  const POST_TIMEOUT_MS = 8000;
  const MAX_PARTS = 12;

  // Every callback answers within POST_TIMEOUT_MS, also when the game never replies.
  async function post(name, data = {}) {
    let timer = null;
    const timeout = new Promise((resolve) => {
      timer = setTimeout(() => resolve({ ok: false, error: 'timeout' }), POST_TIMEOUT_MS);
    });
    const call = (async () => {
      try {
        const r = await fetch(`https://${resource}/${name}`, {
          method: 'POST',
          headers: { 'Content-Type': 'application/json' },
          body: JSON.stringify(data),
        });
        if (!r.ok) return { ok: false, error: `http ${r.status}` };
        const j = await r.json().catch(() => ({ ok: true }));
        if (j && typeof j === 'object' && j.error && j.ok === undefined) j.ok = false;
        return j && typeof j === 'object' ? j : { ok: true };
      } catch {
        return { ok: false, error: 'unreachable' };
      }
    })();
    try {
      return await Promise.race([call, timeout]);
    } finally {
      clearTimeout(timer);
    }
  }

  function failText(res) {
    return res && res.error === 'timeout' ? 'The game did not answer in time.' : 'Request failed.';
  }

  async function staffAction(action, data) {
    const res = await post('staffAction', { action, data });
    if (!res || res.ok === false) showToast(failText(res), false);
    return res;
  }

  function showToast(message, ok = true) {
    if (!message) return;
    const t = $('toast');
    t.textContent = message;
    t.className = ok ? 'toast' : 'toast is-err';
    t.hidden = false;
    clearTimeout(toastTimer);
    toastTimer = setTimeout(() => { t.hidden = true; }, 3200);
  }

  // In parts (orp-icons.js): an icon too big for one answer stays missing, the others still come.
  function loadIcons(names) {
    const missing = [...new Set(names.filter((n) => n && !(n in icons)))];
    if (!missing.length || !window.ORPIcons) return;
    missing.forEach((n) => { icons[n] = null; });
    window.ORPIcons.request(post, missing, (map) => {
      Object.assign(icons, map);
      patchVisibleIcons();
    });
  }

  function patchVisibleIcons() {
    const boxes = document.querySelectorAll('.item-icon-box[data-icon]');
    boxes.forEach((box) => {
      const key = box.getAttribute('data-icon');
      const src = icons[key];
      if (src && !box.querySelector('img')) {
        box.innerHTML = '';
        const img = document.createElement('img');
        img.src = src;
        img.alt = '';
        box.append(img);
      }
    });
  }

  function glyphFor(label) {
    return (label || '?').replace(/[^A-Za-z0-9 ]/g, '').trim().split(/\s+/).slice(0, 2).map((w) => w[0] || '').join('').toUpperCase() || '?';
  }

  function isFavorite(itemName) {
    return state.favorites.includes(itemName);
  }

  function toggleFavorite(itemName) {
    const idx = state.favorites.indexOf(itemName);
    if (idx >= 0) state.favorites.splice(idx, 1);
    else state.favorites.unshift(itemName);
    writeStore(FAV_KEY, state.favorites);
    renderCategories();
    if (state.category === '__favorites') {
      fetchItems();
    } else {
      renderGrid();
    }
  }

  function recordRecent(itemName) {
    const next = [itemName, ...state.recent.filter((x) => x !== itemName)].slice(0, 60);
    state.recent = next;
    writeStore(REC_KEY, next);
    renderCategories();
  }

  function formatAgo(unix) {
    if (!unix) return '';
    const diff = Math.max(0, Math.floor(Date.now() / 1000 - unix));
    if (diff < 60) return `${diff}s ago`;
    if (diff < 3600) return `${Math.floor(diff / 60)}m ago`;
    if (diff < 86400) return `${Math.floor(diff / 3600)}h ago`;
    return `${Math.floor(diff / 86400)}d ago`;
  }

  function setTab(tab) {
    if (tab === 'creative' && !state.perms.spawn) tab = 'players';
    state.tab = tab;
    document.querySelectorAll('#topTabs button').forEach((b) => {
      b.setAttribute('aria-pressed', b.dataset.tab === tab ? 'true' : 'false');
    });
    $('viewCreative').hidden = tab !== 'creative';
    $('viewPlayers').hidden = tab !== 'players';
    $('viewReports').hidden = tab !== 'reports';
    $('viewTools').hidden = tab !== 'tools';
    hideTooltip();
    // No focus in the search box here: the key that opened the panel has to close it again.
    if (tab === 'players') {
      renderPlayers();
    } else if (tab === 'reports') {
      renderReports();
    } else if (tab === 'tools') {
      renderTools();
    }
  }

  function renderTopBar() {
    $('tabBtnCreative').hidden = !state.perms.spawn;
    $('tabBtnPlayers').hidden = !state.perms.staff;
    $('tabBtnReports').hidden = !state.perms.staff;
    $('tabBtnTools').hidden = !state.perms.staff;
    $('playersBadge').textContent = String(state.players.length);
    $('reportsBadge').textContent = String(state.reports.length);

    const pill = $('catalogPill');
    if (state.perms.spawn) {
      pill.hidden = false;
      pill.textContent = state.catalogSource === 'native' ? 'Live Catalog' : 'Fallback Catalog';
    } else {
      pill.hidden = true;
    }
  }

  function renderTargetSelect() {
    const sel = $('targetSelect');
    const prev = state.targetId;
    sel.innerHTML = '';
    sel.append(el('option', { value: '0', text: `Self (#${state.selfId || '?'})` }));
    let stillExists = prev === 0;
    for (const p of state.players) {
      if (p.source === state.selfId) continue;
      if (p.source === prev) stillExists = true;
      const label = `#${p.source} ${p.charName}${p.steamName && p.steamName !== p.charName ? ` (${p.steamName})` : ''}`;
      sel.append(el('option', { value: String(p.source), text: label }));
    }
    if (state.perms && state.perms.giveall) {
      sel.append(el('option', { value: '-1', text: 'Everyone in the game' }));
      if (prev === -1) stillExists = true;
    }
    state.targetId = stillExists ? prev : 0;
    sel.value = String(state.targetId);
  }

  function renderCategories() {
    const side = $('catSidebar');
    side.innerHTML = '';

    const addBtn = (id, label, count) => {
      const btn = el(
        'button',
        {
          type: 'button',
          class: `cat-btn${state.category === id ? ' is-active' : ''}`,
          onclick: () => {
            if (state.category === id) return;
            state.category = id;
            state.page = 0;
            renderCategories();
            fetchItems();
          },
        },
        el('span', { class: 'cat-name', text: label }),
        count !== undefined && count !== null ? el('span', { class: 'cat-count', text: String(count) }) : null
      );
      side.append(btn);
    };

    addBtn('all', 'All Items');
    addBtn('__favorites', '★ Favorites', state.favorites.length);
    addBtn('__recent', 'Recent', state.recent.length);

    side.append(el('div', { class: 'cat-divider', text: 'Categories' }));
    const stdLower = new Set(STANDARD_CATEGORIES.map((c) => c.id.toLowerCase()));
    const dynMap = new Map();
    for (const g of state.dynamicGroups) {
      dynMap.set(g.id.toLowerCase(), g);
    }

    for (const cat of STANDARD_CATEGORIES) {
      const match = dynMap.get(cat.id.toLowerCase());
      addBtn(cat.id, cat.label, match && match.count != null ? match.count : null);
    }

    const extras = state.dynamicGroups.filter((g) => !stdLower.has(g.id.toLowerCase()));
    if (extras.length > 0) {
      side.append(el('div', { class: 'cat-divider', text: 'Extra & Mod Groups' }));
      for (const g of extras) {
        addBtn(g.id, g.label, g.count != null ? g.count : null);
      }
    }
  }

  async function fetchGroups() {
    const res = await post('getGroups', {});
    if (res && res.ok) {
      state.dynamicGroups = list(res.groups);
      renderCategories();
    } else if (state.open) {
      showToast(`Categories: ${failText(res)}`, false);
    }
  }

  async function fetchItems() {
    if (!state.perms.spawn) return;
    const seq = ++querySeq;
    const limit = state.config.pageSize || 72;
    const payload = {
      search: state.search.trim(),
      group: (state.category === 'all' || state.category === '__favorites' || state.category === '__recent') ? '' : state.category,
      includeDev: state.includeDev,
      filterType: state.filterType,
      offset: state.page * limit,
      limit,
      favoritesOnly: state.category === '__favorites',
      favoriteIds: state.category === '__favorites' ? state.favorites : undefined,
      recentOnly: state.category === '__recent',
      recentIds: state.category === '__recent' ? state.recent : undefined,
    };

    // One page arrives in parts: each answer stays under the 128 KB message limit.
    let items = [];
    let res = null;
    for (let part = 0; part < MAX_PARTS && items.length < limit; part += 1) {
      const r = await post('queryItems', { ...payload, offset: payload.offset + items.length, limit: limit - items.length });
      if (seq !== querySeq) return;
      if (!r || !r.ok) {
        if (!res) res = r;
        break;
      }
      res = r;
      const got = Array.isArray(r.items) ? r.items : [];
      items = items.concat(got);
      if (!r.more || !got.length) break;
    }
    if (!res || !res.ok) {
      state.items = [];
      state.total = 0;
      renderGrid();
      if (state.open) showToast(`Catalog: ${failText(res)}`, false);
      return;
    }
    if (res.source === 'native' || res.source === 'fallback') {
      state.catalogSource = res.source;
      renderTopBar();
    }
    state.items = items;
    state.total = Number(res.total) || state.items.length;
    renderGrid();
    loadIcons(state.items.map((it) => it.icon || it.name));
  }

  function effectiveSpawnCount(item, shiftKey) {
    const stack = Math.max(1, Number(item.stack) || 1);
    const maxAllowed = state.config.maxSpawnCount || 10000;
    if (shiftKey || state.amountMode === 'stack') {
      return Math.min(maxAllowed, stack);
    }
    return Math.max(1, Math.min(maxAllowed, Number(state.amountValue) || 1));
  }

  function spawnItem(item, shiftKey) {
    const count = effectiveSpawnCount(item, shiftKey);
    const quality = item.quality ? state.quality : 0;
    recordRecent(item.name);
    post('spawnItem', {
      target: state.targetId,
      item: item.name,
      count,
      quality,
    }).then((res) => {
      if (!res || res.ok === false) showToast(failText(res), false);
    });
  }

  function renderGrid() {
    const grid = $('itemGrid');
    const empty = $('gridEmpty');
    grid.innerHTML = '';

    if (!state.items.length) {
      empty.hidden = false;
      empty.textContent = state.category === '__favorites'
        ? 'No favorite items yet. Click the star on any item to pin it.'
        : state.category === '__recent'
          ? 'No recently spawned items yet.'
          : 'No items match your current filter.';
    } else {
      empty.hidden = true;
      for (const item of state.items) {
        const iconKey = item.icon || item.name;
        const iconSrc = icons[iconKey];
        const iconBox = el('div', { class: 'item-icon-box', 'data-icon': iconKey });
        if (iconSrc) {
          iconBox.append(el('img', { src: iconSrc, alt: '' }));
        } else {
          iconBox.append(el('div', { class: 'item-fallback-glyph', text: glyphFor(item.label) }));
        }

        const fav = isFavorite(item.name);
        const favBtn = el('button', {
          type: 'button',
          class: `fav-btn${fav ? ' is-fav' : ''}`,
          text: fav ? '★' : '☆',
          title: fav ? 'Remove favorite' : 'Add favorite',
          onclick: (e) => {
            e.stopPropagation();
            toggleFavorite(item.name);
          },
        });

        const tags = el('div', { class: 'item-meta-row' });
        if (item.isBlock) tags.append(el('span', { class: 'mini-tag is-block', text: 'BLK' }));
        if (item.isDev) tags.append(el('span', { class: 'mini-tag is-dev', text: 'DEV' }));

        const cardAttrs = {
          class: 'orp-slot item-card',
          onclick: (e) => spawnItem(item, e.shiftKey),
          onmouseenter: (e) => showTooltip(item, e),
          onmousemove: (e) => positionTooltip(e),
          onmouseleave: () => hideTooltip(),
        };
        if (item.quality) cardAttrs['data-q'] = String(state.quality);

        const card = el(
          'div',
          cardAttrs,
          tags,
          favBtn,
          iconBox,
          el('div', { class: 'item-label', text: item.label || item.name }),
          el('span', { class: 'item-stack', text: `×${item.stack || 1}` })
        );
        grid.append(card);
      }
    }

    const limit = state.config.pageSize || 72;
    const totalPages = Math.max(1, Math.ceil(state.total / limit));
    if (state.page >= totalPages) state.page = totalPages - 1;
    $('pagerInfo').textContent = `${state.total.toLocaleString()} item${state.total === 1 ? '' : 's'}`;
    $('pageLabel').textContent = `Page ${state.page + 1} / ${totalPages}`;
    $('prevPageBtn').disabled = state.page <= 0;
    $('nextPageBtn').disabled = state.page + 1 >= totalPages;
  }

  function showTooltip(item, e) {
    const tt = $('itemTooltip');
    tt.innerHTML = '';
    tt.append(el('div', { class: 'tt-name', text: item.label || item.name }));
    tt.append(el('div', { class: 'tt-id', text: item.name }));

    const grid = el('div', { class: 'tt-grid' });
    const row = (k, v) => {
      grid.append(el('span', { class: 'tt-k', text: k }), el('span', { class: 'tt-v', text: v }));
    };
    row('Stack', String(item.stack || 1));
    row('Type', `${item.isBlock ? 'Block' : 'Item'}${item.isDev ? ' (Dev)' : ''}`);
    row('Quality', item.quality ? `Supports Q1–Q6 (selected ${Q_NAMES[state.quality]})` : 'No quality');
    if (Array.isArray(item.groups) && item.groups.length) {
      row('Groups', item.groups.join(', '));
    }
    if (item.value > 0) {
      row('Value', String(item.value));
    }
    tt.append(grid);

    if (item.description) {
      tt.append(el('div', { class: 'tt-desc', text: item.description.slice(0, 220) }));
    }
    const clickCount = effectiveSpawnCount(item, false);
    tt.append(el('div', {
      class: 'tt-hint',
      text: `Click: spawn ×${clickCount}  ·  Shift+Click: full stack (×${item.stack || 1})`,
    }));

    tt.hidden = false;
    positionTooltip(e);
  }

  function positionTooltip(e) {
    const tt = $('itemTooltip');
    if (tt.hidden) return;
    const pad = 14;
    const rect = tt.getBoundingClientRect();
    let x = e.clientX + pad;
    let y = e.clientY + pad;
    if (x + rect.width > window.innerWidth - 10) x = e.clientX - rect.width - pad;
    if (y + rect.height > window.innerHeight - 10) y = e.clientY - rect.height - pad;
    tt.style.left = `${Math.max(8, x)}px`;
    tt.style.top = `${Math.max(8, y)}px`;
  }

  function hideTooltip() {
    $('itemTooltip').hidden = true;
  }

  function modalOpen() {
    return !$('modalBackdrop').hidden;
  }

  // A modal is only shown with a title, a body and a confirm handler; never empty.
  function openModal(title, bodyNodes, onConfirm, confirmLabel = 'Confirm', danger = false) {
    const nodes = (Array.isArray(bodyNodes) ? bodyNodes : []).filter(Boolean);
    if (!state.open || !title || !nodes.length || typeof onConfirm !== 'function') {
      closeModal();
      return;
    }
    $('modalTitle').textContent = title;
    const body = $('modalBody');
    body.innerHTML = '';
    for (const n of nodes) body.append(n);
    const btn = $('modalConfirmBtn');
    btn.textContent = confirmLabel;
    btn.className = danger ? 'orp-btn orp-btn-danger' : 'orp-btn orp-btn-solid';
    btn.disabled = false;
    state.modalConfirm = onConfirm;
    $('modalBackdrop').hidden = false;
  }

  function closeModal() {
    $('modalBackdrop').hidden = true;
    $('modalBody').innerHTML = '';
    $('modalTitle').textContent = '';
    $('modalConfirmBtn').disabled = false;
    state.modalConfirm = null;
  }

  function renderPlayers() {
    const list = $('playersList');
    const q = state.playerSearch.trim().toLowerCase();
    const filtered = state.players.filter((p) => {
      if (!q) return true;
      return String(p.source).includes(q)
        || (p.charName || '').toLowerCase().includes(q)
        || (p.steamName || '').toLowerCase().includes(q)
        || (p.jobLabel || '').toLowerCase().includes(q);
    });
    $('playerCountLabel').textContent = `${filtered.length} / ${state.players.length} online`;
    list.innerHTML = '';

    if (!filtered.length) {
      list.append(el('div', { class: 'empty-state', text: 'No matching online players.' }));
      return;
    }

    for (const p of filtered) {
      const actions = [];
      if (state.perms.spawn) {
        actions.push(el('button', {
          type: 'button',
          class: 'orp-btn orp-btn-primary btn-sm',
          text: 'Spawn Item',
          onclick: () => {
            state.targetId = p.source === state.selfId ? 0 : p.source;
            renderTargetSelect();
            setTab('creative');
          },
        }));
      }
      if (p.source !== state.selfId) {
        actions.push(el('button', {
          type: 'button',
          class: 'orp-btn btn-sm',
          text: 'TP To',
          onclick: () => staffAction('teleportTo', { target: p.source }),
        }));
        actions.push(el('button', {
          type: 'button',
          class: 'orp-btn btn-sm',
          text: 'Bring',
          onclick: () => staffAction('bring', { target: p.source }),
        }));
      }
      actions.push(el('button', {
        type: 'button',
        class: 'orp-btn btn-sm',
        text: 'Heal',
        onclick: () => staffAction('heal', { target: p.source }),
      }));
      if (state.perms.admin) {
        actions.push(el('button', {
          type: 'button',
          class: 'orp-btn btn-sm',
          text: 'Give Money',
          onclick: () => promptGiveMoney(p),
        }));
        actions.push(el('button', {
          type: 'button',
          class: 'orp-btn btn-sm',
          text: 'Set Job',
          onclick: () => promptSetJob(p),
        }));
      }
      if (p.source !== state.selfId) {
        actions.push(el('button', {
          type: 'button',
          class: 'orp-btn orp-btn-danger btn-sm',
          text: 'Kick',
          onclick: () => promptKick(p),
        }));
        if (state.perms.admin) {
          actions.push(el('button', {
            type: 'button',
            class: 'orp-btn orp-btn-danger btn-sm',
            text: 'Ban',
            onclick: () => promptBan(p),
          }));
        }
      }

      const sub = [
        p.steamName && p.steamName !== p.charName ? `Steam: ${p.steamName}` : null,
        `Job: ${p.jobLabel || 'Unemployed'}${p.gradeLabel ? ` (${p.gradeLabel})` : ''}`,
        `Cash: ${moneyFmt.format(p.cash || 0)}`,
        `Bank: ${moneyFmt.format(p.bank || 0)}`,
      ].filter(Boolean).join('  ·  ');

      list.append(el(
        'div',
        { class: 'row-card' },
        el(
          'div',
          { class: 'row-info' },
          el(
            'div',
            { class: 'row-title' },
            el('span', { class: 'pill', text: `#${p.source}` }),
            el('span', { text: p.charName || p.steamName }),
            p.isStaff ? el('span', { class: 'pill accent', text: 'Staff' }) : null
          ),
          el('div', { class: 'row-sub', text: sub })
        ),
        el('div', { class: 'row-actions' }, actions)
      ));
    }
  }

  function promptGiveMoney(p) {
    const accSel = el('select', { class: 'orp-select' },
      el('option', { value: 'cash', text: 'Cash' }),
      el('option', { value: 'bank', text: 'Bank' })
    );
    const amtIn = el('input', { type: 'number', class: 'orp-input', min: '1', max: '10000000', value: '500' });
    openModal(`Give Money — ${p.charName} (#${p.source})`, [
      el('div', {}, el('label', { class: 'orp-label', text: 'Account' }), accSel),
      el('div', {}, el('label', { class: 'orp-label', text: 'Amount ($)' }), amtIn),
    ], () => {
      const amount = Math.floor(Number(amtIn.value) || 0);
      if (amount < 1) return showToast('Enter a valid amount.', false);
      staffAction('giveMoney', { target: p.source, account: accSel.value, amount });
      closeModal();
    }, 'Give Money');
    setTimeout(() => amtIn.focus(), 20);
  }

  function promptSetJob(p) {
    const jobSel = el('select', { class: 'orp-select' });
    const gradeSel = el('select', { class: 'orp-select' });
    const jobs = state.jobs.length ? state.jobs : [{ id: 'unemployed', label: 'Unemployed', grades: [{ grade: 0, label: 'Citizen' }] }];
    for (const j of jobs) {
      jobSel.append(el('option', { value: j.id, text: `${j.label} (${j.id})` }));
    }
    const fillGrades = () => {
      gradeSel.innerHTML = '';
      const chosen = jobs.find((j) => j.id === jobSel.value) || jobs[0];
      const gs = chosen && chosen.grades && chosen.grades.length ? chosen.grades : [{ grade: 0, label: 'Grade 0' }];
      for (const g of gs) {
        gradeSel.append(el('option', { value: String(g.grade), text: `${g.grade} — ${g.label}` }));
      }
    };
    jobSel.value = jobs.some((j) => j.id === p.job) ? p.job : jobs[0].id;
    fillGrades();
    jobSel.addEventListener('change', fillGrades);

    openModal(`Set Job — ${p.charName} (#${p.source})`, [
      el('div', {}, el('label', { class: 'orp-label', text: 'Job' }), jobSel),
      el('div', {}, el('label', { class: 'orp-label', text: 'Grade' }), gradeSel),
    ], () => {
      staffAction('setJob', { target: p.source, job: jobSel.value, grade: Number(gradeSel.value) || 0 });
      closeModal();
    }, 'Set Job');
  }

  function promptKick(p) {
    const reasonIn = el('input', { type: 'text', class: 'orp-input', maxlength: '200', placeholder: 'Reason for kick...' });
    openModal(`Kick ${p.charName} (#${p.source})`, [
      el('div', {}, el('label', { class: 'orp-label', text: 'Reason' }), reasonIn),
    ], () => {
      staffAction('kick', { target: p.source, reason: reasonIn.value.trim() });
      closeModal();
    }, 'Kick Player', true);
    setTimeout(() => reasonIn.focus(), 20);
  }

  function promptBan(p) {
    const durSel = el('select', { class: 'orp-select' },
      el('option', { value: '30m', text: '30 minutes' }),
      el('option', { value: '12h', text: '12 hours' }),
      el('option', { value: '1d', text: '1 day' }),
      el('option', { value: '7d', text: '7 days' }),
      el('option', { value: '30d', text: '30 days' }),
      el('option', { value: 'permanent', text: 'Permanent' })
    );
    durSel.value = state.config.defaultBanDuration || '7d';
    const reasonIn = el('input', { type: 'text', class: 'orp-input', maxlength: '200', placeholder: 'Required ban reason...' });
    openModal(`Ban ${p.charName} (#${p.source})`, [
      el('div', {}, el('label', { class: 'orp-label', text: 'Duration' }), durSel),
      el('div', {}, el('label', { class: 'orp-label', text: 'Reason' }), reasonIn),
    ], () => {
      const reason = reasonIn.value.trim();
      if (!reason) return showToast('Ban reason is required.', false);
      staffAction('ban', { target: p.source, duration: durSel.value, reason });
      closeModal();
    }, 'Ban Player', true);
    setTimeout(() => reasonIn.focus(), 20);
  }

  function renderReports() {
    const list = $('reportsList');
    $('reportCountLabel').textContent = `${state.reports.length} open`;
    list.innerHTML = '';

    if (!state.reports.length) {
      list.append(el('div', { class: 'empty-state', text: 'No open player reports.' }));
      return;
    }

    for (const r of state.reports) {
      const actions = [
        el('button', {
          type: 'button',
          class: 'orp-btn btn-sm',
          text: r.claimedName ? 'Re-Claim' : 'Claim',
          onclick: () => staffAction('claimReport', { reportId: r.id }),
        }),
      ];
      if (r.online) {
        actions.push(el('button', {
          type: 'button',
          class: 'orp-btn btn-sm',
          text: 'TP to Reporter',
          onclick: () => staffAction('tpReport', { reportId: r.id }),
        }));
      }
      actions.push(el('button', {
        type: 'button',
        class: 'orp-btn orp-btn-primary btn-sm',
        text: 'Resolve',
        onclick: () => promptResolveReport(r),
      }));

      list.append(el(
        'div',
        { class: 'row-card' },
        el(
          'div',
          { class: 'row-info' },
          el(
            'div',
            { class: 'row-title' },
            el('span', { class: 'pill accent', text: `#${r.id}` }),
            el('span', { text: `${r.name} (id ${r.source})` }),
            el('span', { class: `pill ${r.online ? 'ok' : ''}`, text: r.online ? 'Online' : 'Offline' }),
            r.claimedName ? el('span', { class: 'pill warn', text: `Claimed: ${r.claimedName}` }) : null,
            r.time ? el('span', { class: 'orp-hint', text: formatAgo(r.time) }) : null
          ),
          el('div', { class: 'report-text', text: r.text })
        ),
        el('div', { class: 'row-actions' }, actions)
      ));
    }
  }

  function promptResolveReport(r) {
    const noteIn = el('input', { type: 'text', class: 'orp-input', maxlength: '200', placeholder: 'Optional note sent to reporter...' });
    openModal(`Resolve Report #${r.id}`, [
      el('div', { class: 'orp-hint', text: `${r.name}: ${r.text}` }),
      el('div', {}, el('label', { class: 'orp-label', text: 'Closing Note (optional)' }), noteIn),
    ], () => {
      staffAction('resolveReport', { reportId: r.id, note: noteIn.value.trim() });
      closeModal();
    }, 'Resolve Report');
    setTimeout(() => noteIn.focus(), 20);
  }

  function renderTools() {
    const status = $('safeStatus');
    const toggleBtn = $('safeToggleBtn');
    status.textContent = state.selfSafe ? 'Active (Safe / God)' : 'Disabled';
    status.className = `status-pill${state.selfSafe ? ' is-on' : ''}`;
    toggleBtn.textContent = state.selfSafe ? 'Disable Safe Mode' : 'Enable Safe Mode';

    const wAvail = state.weather && state.weather.available === true && state.perms.admin;
    $('weatherHint').textContent = state.weather && state.weather.available
      ? (state.perms.admin ? 'Select a weather preset via d8-weather.' : 'Admin permission required to change weather.')
      : 'd8-weather resource is not running on this server.';
    $('weatherResetBtn').disabled = !wAvail;

    const wGrid = $('weatherGrid');
    wGrid.innerHTML = '';
    for (const preset of list(state.weather && state.weather.presets)) {
      const label = preset.charAt(0).toUpperCase() + preset.slice(1);
      wGrid.append(el('button', {
        type: 'button',
        class: 'orp-btn btn-sm',
        text: label,
        disabled: !wAvail,
        onclick: () => staffAction('setWeather', { preset }),
      }));
    }
  }

  function applyState(payload, switchTab) {
    if (payload.selfId !== undefined) state.selfId = payload.selfId;
    if (payload.perms) state.perms = payload.perms;
    if (payload.hasNativeCatalog !== undefined) {
      state.hasNativeCatalog = payload.hasNativeCatalog;
      state.catalogSource = payload.hasNativeCatalog ? 'native' : 'fallback';
    }
    if (payload.players !== undefined) state.players = list(payload.players);
    if (payload.reports !== undefined) state.reports = list(payload.reports);
    if (payload.jobs !== undefined) state.jobs = list(payload.jobs);
    if (payload.weather) state.weather = { available: payload.weather.available === true, presets: list(payload.weather.presets) };
    if (payload.selfSafe !== undefined) state.selfSafe = payload.selfSafe === true;
    if (payload.config) Object.assign(state.config, payload.config);

    $('amountInput').max = String(state.config.maxSpawnCount || 10000);
    renderTopBar();
    renderTargetSelect();
    if (switchTab) {
      setTab(payload.tab || (state.perms.spawn ? 'creative' : 'players'));
    } else if (state.tab === 'players') {
      renderPlayers();
    } else if (state.tab === 'reports') {
      renderReports();
    } else if (state.tab === 'tools') {
      renderTools();
    }
  }

  // Hides the page first, then releases NUI focus (asked twice if the first answer fails).
  async function closeAll() {
    hideTooltip();
    closeModal();
    state.open = false;
    $('root').hidden = true;
    const res = await post('close', {});
    if (!res || res.ok === false) post('close', {});
  }

  $('topTabs').addEventListener('click', (e) => {
    const btn = e.target.closest('button[data-tab]');
    if (!btn || btn.hidden) return;
    setTab(btn.dataset.tab);
  });

  $('refreshBtn').addEventListener('click', () => {
    post('refresh', {});
    if (state.tab === 'creative') {
      fetchGroups();
      fetchItems();
    }
  });
  $('closeBtn').addEventListener('click', closeAll);

  $('itemSearch').addEventListener('input', (e) => {
    state.search = e.target.value;
    $('searchClear').hidden = state.search.length === 0;
    state.page = 0;
    clearTimeout(searchTimer);
    searchTimer = setTimeout(fetchItems, 120);
  });

  $('searchClear').addEventListener('click', () => {
    state.search = '';
    $('itemSearch').value = '';
    $('searchClear').hidden = true;
    state.page = 0;
    fetchItems();
    $('itemSearch').focus();
  });

  $('typeFilter').addEventListener('click', (e) => {
    const btn = e.target.closest('button[data-type]');
    if (!btn) return;
    state.filterType = btn.dataset.type;
    state.page = 0;
    document.querySelectorAll('#typeFilter button').forEach((b) => {
      b.setAttribute('aria-pressed', b === btn ? 'true' : 'false');
    });
    fetchItems();
  });

  $('devToggle').addEventListener('click', () => {
    state.includeDev = !state.includeDev;
    $('devToggle').setAttribute('aria-pressed', state.includeDev ? 'true' : 'false');
    state.page = 0;
    fetchItems();
  });

  $('targetSelect').addEventListener('change', (e) => {
    state.targetId = Number(e.target.value) || 0;
  });

  $('quickAmounts').addEventListener('click', (e) => {
    const btn = e.target.closest('button[data-amt]');
    if (!btn) return;
    const mode = btn.dataset.amt;
    state.amountMode = mode;
    document.querySelectorAll('#quickAmounts button').forEach((b) => {
      b.setAttribute('aria-pressed', b === btn ? 'true' : 'false');
    });
    if (mode !== 'stack') {
      state.amountValue = Number(mode) || 1;
      $('amountInput').value = String(state.amountValue);
    }
  });

  $('amountInput').addEventListener('input', (e) => {
    const v = Math.max(1, Math.min(state.config.maxSpawnCount || 10000, Math.floor(Number(e.target.value) || 1)));
    state.amountValue = v;
    state.amountMode = 'custom';
    document.querySelectorAll('#quickAmounts button').forEach((b) => {
      b.setAttribute('aria-pressed', b.dataset.amt === String(v) ? 'true' : 'false');
    });
  });

  $('qualityPills').addEventListener('click', (e) => {
    const btn = e.target.closest('button[data-q]');
    if (!btn) return;
    state.quality = Math.max(1, Math.min(6, Number(btn.dataset.q) || 1));
    document.querySelectorAll('#qualityPills button').forEach((b) => {
      b.setAttribute('aria-pressed', b === btn ? 'true' : 'false');
    });
    renderGrid();
  });

  $('prevPageBtn').addEventListener('click', () => {
    if (state.page <= 0) return;
    state.page -= 1;
    $('gridWrap').scrollTop = 0;
    fetchItems();
  });

  $('nextPageBtn').addEventListener('click', () => {
    const limit = state.config.pageSize || 72;
    const totalPages = Math.max(1, Math.ceil(state.total / limit));
    if (state.page + 1 >= totalPages) return;
    state.page += 1;
    $('gridWrap').scrollTop = 0;
    fetchItems();
  });

  $('playerSearch').addEventListener('input', (e) => {
    state.playerSearch = e.target.value;
    renderPlayers();
  });

  $('announceBtn').addEventListener('click', () => {
    const input = $('announceInput');
    const text = input.value.trim();
    if (!text) return showToast('Enter an announcement message.', false);
    staffAction('announce', { text });
    input.value = '';
  });

  $('announceInput').addEventListener('keydown', (e) => {
    if (e.key === 'Enter') $('announceBtn').click();
  });

  $('safeToggleBtn').addEventListener('click', () => {
    staffAction('toggleSafe', { on: !state.selfSafe });
  });

  $('weatherResetBtn').addEventListener('click', () => {
    staffAction('setWeather', { preset: 'auto' });
  });

  $('modalCloseBtn').addEventListener('click', closeModal);
  $('modalCancelBtn').addEventListener('click', closeModal);
  $('modalConfirmBtn').addEventListener('click', () => {
    const fn = state.modalConfirm;
    if (typeof fn !== 'function') {
      closeModal();
      return;
    }
    try {
      fn();
    } catch {
      closeModal();
      showToast('Action failed.', false);
    }
  });
  $('modalBackdrop').addEventListener('click', (e) => {
    if (e.target === $('modalBackdrop')) closeModal();
  });

  // Esc closes an open modal first, then the panel (which releases NUI focus). The keys that open the panel close it
  // as well, but not while typing or with a modal open.
  window.addEventListener('keydown', (e) => {
    if (e.key === 'Escape') {
      if (modalOpen()) {
        e.preventDefault();
        closeModal();
        return;
      }
      if (!state.open) return;
      e.preventDefault();
      closeAll();
      return;
    }
    if (!state.open || e.repeat || modalOpen()) return;
    const a = document.activeElement;
    const typing = a && (a.tagName === 'TEXTAREA' || (a.tagName === 'INPUT' && !['button', 'checkbox', 'radio'].includes(a.type)));
    if (!typing && closeKeys.includes(keyName(e.key))) {
      e.preventDefault();
      closeAll();
    }
  });

  window.addEventListener('message', (e) => {
    const msg = e.data;
    if (!msg || typeof msg !== 'object') return;
    if (msg.action === 'open') {
      closeModal();
      closeKeys = list(msg.keys).map(keyName);
      state.open = true;
      $('root').hidden = false;
      applyState(msg, true);
      if (state.perms.spawn) {
        renderCategories();
        fetchGroups();
        fetchItems();
      }
    } else if (msg.action === 'state') {
      applyState(msg, false);
    } else if (msg.action === 'reports') {
      state.reports = list(msg.reports);
      renderTopBar();
      if (state.tab === 'reports') renderReports();
    } else if (msg.action === 'close') {
      hideTooltip();
      closeModal();
      state.open = false;
      $('root').hidden = true;
    } else if (msg.action === 'toast') {
      showToast(msg.message, msg.ok !== false);
    } else if (msg.action === 'fallbackReady') {
      if (state.open && state.perms.spawn) {
        fetchGroups();
        fetchItems();
      }
    }
  });
})();
