(() => {
  const resource = typeof GetParentResourceName === 'function' ? GetParentResourceName() : 'orp-electrician';
  const root = document.getElementById('root');
  const content = document.getElementById('content');
  const statusBadge = document.getElementById('statusBadge');
  const tabsEl = document.getElementById('tabs');
  const customersTabBtn = document.getElementById('customersTabBtn');
  const dutyBtn = document.getElementById('dutyBtn');
  const refreshBtn = document.getElementById('refreshBtn');
  const closeBtn = document.getElementById('closeBtn');
  const craftBanner = document.getElementById('craftBanner');
  const craftText = document.getElementById('craftText');
  const craftFill = document.getElementById('craftFill');

  let state = null;
  let activeTab = 'grid';
  let craftTimer = null;
  // an order or an invoice is sent once until the server answered (a double click must not send two)
  let sending = false;

  // Lua sends an empty list as {}: every list from the server is read as a list
  const list = (v) => (Array.isArray(v) ? v : (v && typeof v === 'object' ? Object.values(v) : []));

  // The tablet's own key (PanelKey) as the page sees it: while the page has the keyboard the game does not see the key,
  // so the page closes on it too.
  const KEYNAMES = { lmenu: 'alt', rmenu: 'alt', lcontrol: 'control', rcontrol: 'control', lshift: 'shift', rshift: 'shift', return: 'enter', back: 'backspace', space: ' ', capital: 'capslock' };
  const keyName = (k) => { k = String(k || '').toLowerCase(); return KEYNAMES[k] || k; };
  let closeKey = '';

  function post(endpoint, body) {
    return fetch(`https://${resource}/${endpoint}`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json; charset=UTF-8' },
      body: JSON.stringify(body || {}),
    }).catch(() => {});
  }

  function sendAction(action, data) {
    post('action', { action, data: data || {} });
  }

  function esc(v) {
    return String(v == null ? '' : v)
      .replace(/&/g, '&amp;')
      .replace(/</g, '&lt;')
      .replace(/>/g, '&gt;')
      .replace(/"/g, '&quot;');
  }

  function money(n) {
    const cur = (state && state.currency) || '$';
    return cur + Math.floor(Number(n) || 0);
  }

  // tell: the player picked the tab, so the server learns which tab is shown (refreshes keep it)
  function setTab(tab, tell) {
    activeTab = tab;
    tabsEl.querySelectorAll('button[data-tab]').forEach((btn) => {
      btn.setAttribute('aria-pressed', btn.dataset.tab === activeTab ? 'true' : 'false');
    });
    render();
    if (tell) sendAction('tab', { tab });
  }

  function startCraftBar(label, ms) {
    if (craftTimer) clearInterval(craftTimer);
    craftBanner.hidden = false;
    craftText.textContent = `Crafting ${label}...`;
    craftFill.style.width = '0%';
    const started = Date.now();
    const total = Math.max(250, Number(ms) || 3000);
    craftTimer = setInterval(() => {
      const pct = Math.min(100, Math.floor(((Date.now() - started) / total) * 100));
      craftFill.style.width = pct + '%';
      if (pct >= 100) {
        clearInterval(craftTimer);
        craftTimer = null;
        setTimeout(() => { craftBanner.hidden = true; }, 350);
      }
    }, 60);
  }

  function renderGrid() {
    const g = state.grid || {};
    const p = g.plant || {};
    const pl = state.player || {};
    const fuelClass = p.fuelPercent <= 20 ? 'bad' : p.fuelPercent <= 45 ? 'warn' : 'ok';

    let html = '';
    if (!g.enabled) {
      html += `<div class="card"><div class="row-title">Grid Fallback Mode (${esc(g.mode || 'off')})</div>
        <div class="row-sub">Day8 A16 Power Grid is disabled on this server. Workshop, work orders, and customer records remain active.</div></div>`;
    }

    html += `<div class="stats-4">
      <div class="stat"><span class="stat-label">Plant Output</span><span class="stat-val">${esc(p.outputWatts || 0)} / ${esc(p.capacityWatts || 0)} W</span></div>
      <div class="stat"><span class="stat-label">Grid Demand</span><span class="stat-val">${esc(p.demandWatts || 0)} W</span></div>
      <div class="stat"><span class="stat-label">Substations</span><span class="stat-val">${esc(g.substationsOnline || 0)} / ${esc(g.substationsTotal || 0)} Online</span></div>
      <div class="stat"><span class="stat-label">Active Faults / Wind</span><span class="stat-val">${esc(g.activeFaults || 0)} / ${esc(g.windFeeds || 0)}</span></div>
    </div>`;

    html += `<section class="card">
      <div class="card-head">
        <span class="card-title">${esc(p.label || 'Municipal Power Plant')}</span>
        <span class="badge ${p.on ? 'badge-ok' : 'badge-bad'}">${p.on ? 'ONLINE' : 'SHUTDOWN'}</span>
      </div>
      <div class="row-sub">Fuel Reserves: ${esc(p.fuelPercent || 0)}% (${esc(Math.floor((p.storedWh || 0) / 1000))} / ${esc(Math.floor((p.capacityWh || 1) / 1000))} kWh)${p.shedding ? ' &mdash; BROWNOUT SHEDDING' : ''}</div>
      <div class="bar"><div class="bar-fill ${fuelClass}" style="width:${Math.min(100, p.fuelPercent || 0)}%"></div></div>
      <div class="row-actions">
        ${p.pos ? `<button class="orp-btn orp-btn-ghost" data-act="waypoint" data-x="${p.pos.x}" data-y="${p.pos.y}" data-z="${p.pos.z}" data-label="${esc(p.label)}">GPS</button>` : ''}
        ${pl.onDuty ? `<button class="orp-btn" data-act="refuelPlant">Refuel Plant</button>` : ''}
        ${pl.canControlGrid ? `<button class="orp-btn orp-btn-ghost" data-act="togglePlant" data-on="${p.on ? '0' : '1'}">${p.on ? 'Emergency Shutdown' : 'Start Plant'}</button>` : ''}
      </div>
    </section>`;

    html += `<section class="card"><div class="card-head"><span class="card-title">District Substations</span><span class="row-sub">Tripped: ${esc(g.trippedBreakers || 0)}</span></div>`;
    const subs = list(g.substations);
    if (!subs.length) {
      html += `<div class="empty">No substations configured.</div>`;
    } else {
      for (const s of subs) {
        const stBadge = s.tripped ? 'badge-bad' : s.online ? 'badge-ok' : 'badge-warn';
        const stText = s.tripped ? 'TRIPPED' : s.online ? 'ONLINE' : 'OFFLINE';
        const barCls = s.loadPercent >= 85 ? 'bad' : s.loadPercent >= 60 ? 'warn' : 'ok';
        html += `<div class="row">
          <div class="row-main">
            <div class="row-title">${esc(s.label)} <span class="badge ${stBadge}">${stText}</span></div>
            <div class="row-sub">${esc(s.district)} &bull; Load ${esc(s.loadPercent)}% (${esc(s.demandWatts)} / ${esc(s.rating)} W)${s.windFeeds ? ` &bull; Wind feeds: ${esc(s.windFeeds)}` : ''}</div>
            <div class="bar"><div class="bar-fill ${barCls}" style="width:${Math.min(100, s.loadPercent || 0)}%"></div></div>
          </div>
          <div class="row-actions">
            ${s.pos ? `<button class="orp-btn orp-btn-ghost" data-act="waypoint" data-x="${s.pos.x}" data-y="${s.pos.y}" data-z="${s.pos.z}" data-label="${esc(s.label)}">GPS</button>` : ''}
            ${pl.canControlGrid ? `<button class="orp-btn orp-btn-ghost" data-act="toggleSubstation" data-id="${esc(s.id)}" data-on="${s.online ? '0' : '1'}">${s.online ? 'Trip' : 'Reset / Energize'}</button>` : ''}
          </div>
        </div>`;
      }
    }
    html += `</section>`;
    return html;
  }

  function renderFaults() {
    const pl = state.player || {};
    const faults = list(state.faults);
    const orders = list(state.workOrders);
    const orderTypes = list(state.orderTypes);
    const mine = (x) => x.status === 'claimed' && x.claimedBy === pl.charId;   // already yours: nothing left to claim

    let html = `<div class="grid-2">`;

    html += `<section class="card"><div class="card-head"><span class="card-title">Live Grid Faults (${faults.length})</span></div>`;
    if (!faults.length) {
      html += `<div class="empty">All substations and feeders are operating normally.</div>`;
    } else {
      for (const f of faults) {
        html += `<div class="row">
          <div class="row-main">
            <div class="row-title">#${esc(f.id)} ${esc(f.label)} <span class="badge ${f.status === 'claimed' ? 'badge-warn' : 'badge-bad'}">${esc(f.status)}</span></div>
            <div class="row-sub">${esc(f.district)} &bull; Pay ${money(f.reward)}${f.repairItem ? ` &bull; Needs ${esc(f.repairItemCount)}x ${esc(f.repairItemLabel || f.repairItem)}` : ''}</div>
            <div class="row-sub">${esc(f.description)}${f.claimedName ? ` &bull; Assigned: ${esc(f.claimedName)}` : ''}</div>
          </div>
          <div class="row-actions">
            ${f.pos ? `<button class="orp-btn orp-btn-ghost" data-act="waypoint" data-x="${f.pos.x}" data-y="${f.pos.y}" data-z="${f.pos.z}" data-label="${esc(f.label)}">GPS</button>` : ''}
            ${pl.onDuty && !mine(f) ? `<button class="orp-btn orp-btn-ghost" data-act="claimFault" data-id="${esc(f.id)}">Claim</button>` : ''}
            ${pl.onDuty ? `<button class="orp-btn" data-act="repairFault" data-id="${esc(f.id)}">Repair</button>` : ''}
          </div>
        </div>`;
      }
    }
    html += `</section>`;

    html += `<section class="card"><div class="card-head"><span class="card-title">Citizen Work Orders (${orders.length})</span></div>`;
    if (!orders.length) {
      html += `<div class="empty">No open work orders.</div>`;
    } else {
      for (const o of orders) {
        const canCancel = o.requesterId === pl.charId || pl.canControlGrid;
        html += `<div class="row">
          <div class="row-main">
            <div class="row-title">#${esc(o.id)} ${esc(o.typeLabel)} <span class="badge ${o.status === 'claimed' ? 'badge-warn' : 'badge-ok'}">${esc(o.status)}</span></div>
            <div class="row-sub">Client: ${esc(o.requesterName)} &bull; Fee ${money(o.fee)}${o.claimedName ? ` &bull; Tech: ${esc(o.claimedName)}` : ''}</div>
            <div class="row-sub">${esc(o.notes)}</div>
          </div>
          <div class="row-actions">
            ${o.pos ? `<button class="orp-btn orp-btn-ghost" data-act="waypoint" data-x="${o.pos.x}" data-y="${o.pos.y}" data-z="${o.pos.z}" data-label="Order #${esc(o.id)}">GPS</button>` : ''}
            ${pl.onDuty && !mine(o) ? `<button class="orp-btn orp-btn-ghost" data-act="claimOrder" data-id="${esc(o.id)}">Claim</button>` : ''}
            ${pl.onDuty ? `<button class="orp-btn" data-act="completeOrder" data-id="${esc(o.id)}" data-fee="${esc(o.fee)}">Complete</button>` : ''}
            ${canCancel ? `<button class="orp-btn orp-btn-ghost" data-act="cancelOrder" data-id="${esc(o.id)}">Cancel</button>` : ''}
          </div>
        </div>`;
      }
    }
    html += `</section></div>`;

    html += `<section class="card">
      <div class="card-head"><span class="card-title">Submit Electrical Work Order</span></div>
      <div class="form-inline">
        <select class="field" id="orderType">${orderTypes.map((t) => `<option value="${esc(t.id)}" data-fee="${esc(t.suggestedFee)}">${esc(t.label)} (${money(t.suggestedFee)})</option>`).join('')}</select>
        <input class="field field-grow" id="orderNotes" type="text" maxlength="120" placeholder="Address, property name, or wiring notes">
        <input class="field field-sm" id="orderFee" type="number" min="0" max="15000" value="${orderTypes[0] ? esc(orderTypes[0].suggestedFee) : 350}">
        <button class="orp-btn" id="submitOrderBtn" type="button">Submit Order</button>
      </div>
    </section>`;

    return html;
  }

  function renderWorkshop() {
    const pl = state.player || {};
    const recipes = list(state.workshop);
    let html = `<section class="card">
      <div class="card-head">
        <span class="card-title">Electrical Workshop</span>
        <span class="row-sub">${pl.nearWorkshop ? 'At Workshop Bench' : 'Move to Navezgane Electrical Workshop to craft'}</span>
      </div>`;
    if (!recipes.length) {
      html += `<div class="empty">No workshop recipes configured.</div>`;
    } else {
      for (const r of recipes) {
        const ings = list(r.ingredients).map((i) =>
          `<span class="ing-pill ${i.have >= i.need ? 'ok' : 'miss'}">${esc(i.label || i.item)}: ${esc(i.have)}/${esc(i.need)}</span>`
        ).join('');
        html += `<div class="row">
          <div class="row-main">
            <div class="row-title">${esc(r.label)} (&times;${esc(r.count)}) <span class="badge ${r.unlocked ? 'badge-ok' : 'badge-muted'}">Grade ${esc(r.minGrade)}+</span> <span class="badge badge-muted">${esc(r.category)}</span></div>
            <div class="ing-list">${ings}</div>
          </div>
          <div class="row-actions">
            <button class="orp-btn" data-act="craft" data-id="${esc(r.id)}" ${r.canCraft ? '' : 'disabled'}>Craft</button>
          </div>
        </div>`;
      }
    }
    html += `</section>`;
    return html;
  }

  function renderCustomers() {
    const pl = state.player || {};
    const customers = list(state.customers);
    const tiers = list(state.breakerTiers);
    let html = `<section class="card">
      <div class="card-head"><span class="card-title">Property Connections, Breakers &amp; Meters (${customers.length})</span></div>`;
    if (!customers.length) {
      html += `<div class="empty">No metered properties available.</div>`;
    } else {
      for (const c of customers) {
        const stBadge = c.cut ? 'badge-bad' : c.connected ? 'badge-ok' : 'badge-warn';
        const stText = c.cut ? 'SHUT OFF' : c.connected ? 'CONNECTED' : 'DISCONNECTED';
        const tierOpts = tiers.map((t) =>
          `<option value="${esc(t.id)}" ${t.id === c.tier ? 'selected' : ''}>${esc(t.label)} (${esc(t.watts)}W)</option>`
        ).join('');
        html += `<div class="row">
          <div class="row-main">
            <div class="row-title">${esc(c.label)} <span class="badge ${stBadge}">${stText}</span></div>
            <div class="row-sub">Resident: ${esc(c.residentName)} &bull; Substation: ${esc(c.substationLabel)} &bull; Live: ${esc(c.watts)}W &bull; 24h: ${esc(c.dayKwh)} kWh &bull; Breaker: ${esc(c.tierLabel)} (${esc(c.tierWatts)}W)</div>
            ${pl.onDuty ? `<div class="form-inline" style="margin-top:0.35rem;">
              <select class="field" data-tier-for="${esc(c.id)}">${tierOpts}</select>
              ${pl.canControlProperty ? `<button class="orp-btn orp-btn-ghost" data-act="setBreakerTier" data-id="${esc(c.id)}">Set Tier</button>` : ''}
              <input class="field field-sm" type="number" min="1" max="15000" value="350" data-bill-amt="${esc(c.id)}" placeholder="Amount">
              <input class="field" type="text" maxlength="90" value="Electrical service" data-bill-rsn="${esc(c.id)}" placeholder="Reason">
              <button class="orp-btn orp-btn-ghost" data-act="billCustomer" data-id="${esc(c.id)}">Bill</button>
            </div>` : ''}
          </div>
          <div class="row-actions">
            ${c.pos ? `<button class="orp-btn orp-btn-ghost" data-act="waypoint" data-x="${c.pos.x}" data-y="${c.pos.y}" data-z="${c.pos.z}" data-label="${esc(c.label)}">GPS</button>` : ''}
            ${pl.canControlProperty ? `<button class="orp-btn orp-btn-ghost" data-act="setConnection" data-id="${esc(c.id)}" data-val="${c.connected ? '0' : '1'}">${c.connected ? 'Disconnect' : 'Connect'}</button>` : ''}
            ${pl.canControlProperty ? `<button class="orp-btn orp-btn-ghost" data-act="setShutoff" data-id="${esc(c.id)}" data-val="${c.cut ? '0' : '1'}">${c.cut ? 'Restore' : 'Shutoff'}</button>` : ''}
          </div>
        </div>`;
      }
    }
    html += `</section>`;
    return html;
  }

  // A form field by its id or its data attributes, to find it again after a render
  function fieldKey(el) {
    if (el.id) return el.id;
    const d = el.dataset || {};
    return Object.keys(d).map((k) => `${k}=${d[k]}`).join('&');
  }

  function render() {
    if (!state) return;
    // a refresh (every 5 s on the grid, a new fault on the faults tab) keeps what the player typed or picked, the
    // focus and the scroll position
    const typed = new Map();
    let focused = null;
    content.querySelectorAll('input, select').forEach((el) => {
      const k = fieldKey(el);
      if (!k) return;
      typed.set(k, el.value);
      if (el === document.activeElement) focused = k;
    });
    const scroll = content.scrollTop;
    renderTab();
    content.querySelectorAll('input, select').forEach((el) => {
      const k = fieldKey(el);
      if (k && typed.has(k)) el.value = typed.get(k);
      if (k && k === focused) el.focus();
    });
    content.scrollTop = scroll;
  }

  function renderTab() {
    const pl = state.player || {};
    statusBadge.textContent = pl.isElectrician
      ? `${pl.gradeLabel} (${pl.onDuty ? 'On Duty' : 'Off Duty'})`
      : 'Citizen Service Portal';
    dutyBtn.hidden = !pl.isElectrician;
    dutyBtn.textContent = pl.onDuty ? 'Clock Off' : 'Clock On';
    customersTabBtn.hidden = !pl.isElectrician && !list(state.customers).length;

    if (activeTab === 'grid') content.innerHTML = renderGrid();
    else if (activeTab === 'faults') content.innerHTML = renderFaults();
    else if (activeTab === 'workshop') content.innerHTML = renderWorkshop();
    else content.innerHTML = renderCustomers();
  }

  tabsEl.addEventListener('click', (e) => {
    const btn = e.target.closest('button[data-tab]');
    if (!btn) return;
    setTab(btn.dataset.tab, true);
  });

  dutyBtn.addEventListener('click', () => sendAction('toggleDuty'));
  refreshBtn.addEventListener('click', () => sendAction('refresh', { tab: activeTab }));
  closeBtn.addEventListener('click', () => post('close'));

  content.addEventListener('click', (e) => {
    const btn = e.target.closest('button[data-act], #submitOrderBtn');
    if (!btn) return;
    if (btn.id === 'submitOrderBtn') {
      if (sending) return;
      sending = true;
      const typeEl = document.getElementById('orderType');
      const notesEl = document.getElementById('orderNotes');
      const feeEl = document.getElementById('orderFee');
      sendAction('createOrder', {
        type: typeEl ? typeEl.value : 'install_panel',
        notes: notesEl ? notesEl.value : '',
        fee: feeEl ? Number(feeEl.value) : 350,
      });
      if (notesEl) notesEl.value = '';
      return;
    }
    const act = btn.dataset.act;
    if (act === 'waypoint') {
      sendAction('waypoint', {
        pos: { x: Number(btn.dataset.x), y: Number(btn.dataset.y), z: Number(btn.dataset.z) },
        label: btn.dataset.label,
      });
    } else if (act === 'refuelPlant') {
      sendAction('refuelPlant');
    } else if (act === 'togglePlant') {
      sendAction('togglePlant', { on: btn.dataset.on === '1' });
    } else if (act === 'toggleSubstation') {
      sendAction('toggleSubstation', { substationId: btn.dataset.id, on: btn.dataset.on === '1' });
    } else if (act === 'claimFault') {
      sendAction('claimFault', { faultId: Number(btn.dataset.id) });
    } else if (act === 'repairFault') {
      sendAction('repairFault', { faultId: Number(btn.dataset.id) });
    } else if (act === 'claimOrder') {
      sendAction('claimOrder', { orderId: Number(btn.dataset.id) });
    } else if (act === 'completeOrder') {
      sendAction('completeOrder', { orderId: Number(btn.dataset.id) });
    } else if (act === 'cancelOrder') {
      sendAction('cancelOrder', { orderId: Number(btn.dataset.id) });
    } else if (act === 'craft') {
      sendAction('craft', { recipeId: btn.dataset.id });
    } else if (act === 'setBreakerTier') {
      const sel = content.querySelector(`select[data-tier-for="${btn.dataset.id}"]`);
      if (sel) sendAction('setBreakerTier', { propId: btn.dataset.id, tier: sel.value });
    } else if (act === 'setConnection') {
      sendAction('setConnection', { propId: btn.dataset.id, connected: btn.dataset.val === '1' });
    } else if (act === 'setShutoff') {
      sendAction('setShutoff', { propId: btn.dataset.id, cut: btn.dataset.val === '1' });
    } else if (act === 'billCustomer') {
      if (sending) return;
      sending = true;
      const amtEl = content.querySelector(`input[data-bill-amt="${btn.dataset.id}"]`);
      const rsnEl = content.querySelector(`input[data-bill-rsn="${btn.dataset.id}"]`);
      sendAction('billCustomer', {
        propId: btn.dataset.id,
        amount: amtEl ? Number(amtEl.value) : 0,
        reason: rsnEl ? rsnEl.value : 'Electrical service',
      });
    }
  });

  content.addEventListener('change', (e) => {
    if (e.target && e.target.id === 'orderType') {
      const opt = e.target.selectedOptions && e.target.selectedOptions[0];
      const feeEl = document.getElementById('orderFee');
      if (opt && feeEl && opt.dataset.fee) feeEl.value = opt.dataset.fee;
    }
  });

  window.addEventListener('keydown', (e) => {
    if (root.hidden) return;
    const a = document.activeElement;
    const typing = !!a && (a.tagName === 'TEXTAREA' || (a.tagName === 'INPUT' && a.type !== 'checkbox'));
    if (e.key === 'Escape' || (closeKey && !typing && !e.repeat && String(e.key || '').toLowerCase() === closeKey)) {
      e.preventDefault();
      post('close');
    }
  });

  window.addEventListener('message', (event) => {
    const msg = event.data;
    if (!msg || typeof msg !== 'object') return;
    if (msg.action === 'show') {
      // a refresh keeps the tab the player looks at; an open shows the tab it was opened for
      const keepTab = msg.refresh === true && state !== null && !root.hidden;
      state = msg;
      sending = false;
      closeKey = keyName(msg.key);
      root.hidden = false;
      if (keepTab) render();
      else setTab(msg.tab || activeTab);
    } else if (msg.action === 'close') {
      root.hidden = true;
      state = null;
      sending = false;
    } else if (msg.action === 'craftProgress') {
      startCraftBar(msg.label, msg.ms);
    }
  });
})();
