(() => {
  const resource = typeof GetParentResourceName === 'function' ? GetParentResourceName() : 'orp-railways';
  const $ = (id) => document.getElementById(id);
  const root = $('root');
  const content = $('content');
  const statusBadge = $('statusBadge');
  const dispatchTabBtn = $('dispatchTabBtn');

  let state = null;
  let currentTab = 'contracts';

  const post = (name, data) => fetch(`https://${resource}/${name}`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(data || {}),
  }).catch(() => {});

  const act = (action, data) => post('action', { action, data: data || {} });
  const arr = (v) => Array.isArray(v) ? v : (v && typeof v === 'object' ? Object.values(v) : []);
  const money = (n) => `${(state && state.currency) || '$'}${Math.floor(Number(n) || 0)}`;

  const el = (tag, props, children) => {
    const node = document.createElement(tag);
    Object.entries(props || {}).forEach(([k, v]) => {
      if (v === undefined || v === null) return;
      if (k === 'class') node.className = v;
      else if (k === 'text') node.textContent = v;
      else if (k.startsWith('on')) node[k] = v;
      else node.setAttribute(k, String(v));
    });
    (children || []).forEach((c) => {
      if (c) node.appendChild(typeof c === 'string' ? document.createTextNode(c) : c);
    });
    return node;
  };

  const statBar = (label, valueText, pct) => {
    const p = Math.max(0, Math.min(100, Number(pct) || 0));
    const tone = p <= 20 ? 'danger' : (p <= 45 ? 'warn' : '');
    const fill = el('div', { class: `bar-fill ${tone}` });
    fill.style.width = `${p}%`;
    return el('div', { class: 'orp-stat' }, [
      el('span', { class: 'k', text: label }),
      el('span', { class: 'v', text: valueText }),
      el('div', { class: 'bar' }, [fill]),
    ]);
  };

  const timeLeftLabel = (dueAt) => {
    if (!dueAt || !state || !state.now) return '';
    const diff = Math.floor(Number(dueAt) - Number(state.now));
    if (diff <= 0) return ' | LATE';
    const m = Math.floor(diff / 60);
    const s = diff % 60;
    return ` | ${m}m ${String(s).padStart(2, '0')}s left`;
  };

  function setTab(tab) {
    currentTab = tab;
    document.querySelectorAll('#tabs button').forEach((b) => {
      b.setAttribute('aria-pressed', String(b.dataset.tab === tab));
    });
    render();
  }

  function renderContracts() {
    const frag = document.createDocumentFragment();
    const ac = state.activeContract;
    const ar = state.activeRoute;
    const p = state.player || {};
    const prices = state.prices || {};

    if (ac) {
      frag.appendChild(el('div', { class: 'active-banner' }, [
        el('div', { class: 'row-main' }, [
          el('div', { class: 'row-title', text: `Active Freight #${ac.id}: ${ac.cargoLabel} x${ac.units}` }),
          el('div', { class: 'row-sub', text: `${ac.originLabel} -> ${ac.destinationLabel} | Train #${ac.trainId} | Base ${money(ac.pay)}${timeLeftLabel(ac.dueAt)}` }),
        ]),
        el('div', { class: 'row-actions' }, [
          el('button', { class: 'orp-btn orp-btn-solid btn-sm', type: 'button', text: 'Deliver', onclick: () => act('deliver') }),
          el('button', { class: 'orp-btn orp-btn-danger btn-sm', type: 'button', text: 'Cancel', onclick: () => act('cancelContract', { contractId: ac.id }) }),
        ]),
      ]));
    } else if (ar) {
      const nextStop = ar.stations && ar.stations[ar.legIndex - 1] ? ar.stations[ar.legIndex - 1] : '?';
      frag.appendChild(el('div', { class: 'active-banner' }, [
        el('div', { class: 'row-main' }, [
          el('div', { class: 'row-title', text: `Active ${ar.kind === 'passenger' ? 'Passenger' : 'Freight'} Route: ${ar.label}` }),
          el('div', { class: 'row-sub', text: `Stop ${ar.legIndex}/${(ar.stations || []).length} (${nextStop}) | Train #${ar.trainId}${timeLeftLabel(ar.legDueAt)}` }),
        ]),
        el('div', { class: 'row-actions' }, [
          el('button', { class: 'orp-btn orp-btn-solid btn-sm', type: 'button', text: 'Check-In Stop', onclick: () => act('deliver') }),
          el('button', { class: 'orp-btn orp-btn-danger btn-sm', type: 'button', text: 'Cancel', onclick: () => act('cancelRoute') }),
        ]),
      ]));
    }

    const ticketBtn = el('button', {
      class: 'orp-btn orp-btn-primary btn-sm',
      type: 'button',
      text: p.ticketMinutesLeft > 0 ? `Ticket Active (${p.ticketMinutesLeft}m)` : `Buy Rail Ticket (${money(prices.ticketPrice || 75)})`,
      onclick: () => act('buyTicket'),
    });
    if (p.ticketMinutesLeft > 0) ticketBtn.disabled = true;

    frag.appendChild(el('section', { class: 'card' }, [
      el('div', { class: 'row' }, [
        el('div', { class: 'row-main' }, [
          el('div', { class: 'row-title', text: 'Passenger Service & Co-Op Escort' }),
          el('div', { class: 'row-sub', text: 'Passengers ride coaches/railbuses with F. Gunners on armed wagons & caboose crew automatically earn escort shares on arrival.' }),
        ]),
        el('div', { class: 'row-actions' }, [
          p.streakBonusPct > 0 ? el('span', { class: 'badge ok', text: `Streak +${p.streakBonusPct}%` }) : null,
          ticketBtn,
        ]),
      ]),
    ]));

    const openContracts = arr(state.contracts).filter((c) => c.status === 'open');
    const contractsCard = el('section', { class: 'card' }, [
      el('div', { class: 'card-head' }, [
        el('span', { class: 'orp-section', text: 'Freight & Convoy Contracts' }),
        el('span', { class: 'orp-hint', text: `${openContracts.length} open` }),
      ]),
    ]);

    if (openContracts.length === 0) {
      contractsCard.appendChild(el('div', { class: 'empty', text: 'No open freight contracts right now.' }));
    } else {
      openContracts.forEach((c) => {
        const acceptBtn = el('button', {
          class: 'orp-btn orp-btn-primary btn-sm',
          type: 'button',
          text: 'Accept',
          onclick: () => act('acceptContract', { contractId: c.id }),
        });
        if (!p.onDuty || ac || ar) acceptBtn.disabled = true;
        const badges = [];
        if (c.requiredWagon === 'armed') {
          badges.push(el('span', { class: 'badge danger', text: 'ARMED ESCORT REQ' }));
        } else if (c.preferredWagon) {
          badges.push(el('span', { class: 'badge warn', text: `${String(c.preferredWagon).toUpperCase()} +20%` }));
        }
        badges.push(el('span', { class: 'badge ok', text: money(c.pay) }));
        badges.push(acceptBtn);

        contractsCard.appendChild(el('div', { class: 'row' }, [
          el('div', { class: 'row-main' }, [
            el('div', { class: 'row-title', text: `${c.cargoLabel} x${c.units} (${Math.floor(c.weightKg || 0)} kg)` }),
            el('div', { class: 'row-sub', text: `${c.originLabel} -> ${c.destinationLabel} | ${Math.floor((c.distance || 0) / 100) / 10} km | ${c.issuer}` }),
          ]),
          el('div', { class: 'row-actions' }, badges),
        ]));
      });
    }

    const routesCard = el('section', { class: 'card' }, [
      el('div', { class: 'card-head' }, [
        el('span', { class: 'orp-section', text: 'Scheduled Routes' }),
        el('span', { class: 'orp-hint', text: 'Freight & Passenger timetables' }),
      ]),
    ]);

    arr(state.routes).forEach((r) => {
      const startBtn = el('button', {
        class: 'orp-btn orp-btn-primary btn-sm',
        type: 'button',
        text: 'Start Route',
        onclick: () => act('startRoute', { routeId: r.id }),
      });
      if (!p.onDuty || ac || ar) startBtn.disabled = true;
      const isPax = r.kind === 'passenger';
      routesCard.appendChild(el('div', { class: 'row' }, [
        el('div', { class: 'row-main' }, [
          el('div', { class: 'row-title', text: r.label }),
          el('div', { class: 'row-sub', text: `${(r.stations || []).join(' -> ')} | +${r.onTimeBonusPercent || 25}% on-time` }),
        ]),
        el('div', { class: 'row-actions' }, [
          el('span', { class: `badge ${isPax ? 'ok' : ''}`, text: isPax ? 'PASSENGER' : 'FREIGHT' }),
          el('span', { class: 'badge', text: `${money(r.basePay)}+` }),
          startBtn,
        ]),
      ]));
    });

    frag.appendChild(el('div', { class: 'grid-2' }, [contractsCard, routesCard]));
    return frag;
  }

  function renderDepot() {
    const frag = document.createDocumentFragment();
    const p = state.player;
    const prices = state.prices || {};
    const catalog = state.catalog || {};
    const locos = arr(catalog.locomotives);
    const wagons = arr(catalog.wagons);

    const serviceCard = el('section', { class: 'card' }, [
      el('div', { class: 'card-head' }, [
        el('span', { class: 'orp-section', text: 'Locomotive Service' }),
        el('span', { class: 'orp-hint', text: p.nearestTrainId ? `Nearest Train #${p.nearestTrainId}` : 'No locomotive nearby' }),
      ]),
      el('div', { class: 'row' }, [
        el('div', { class: 'row-main' }, [
          el('div', { class: 'row-title', text: 'Refuel & Maintenance Bay' }),
          el('div', { class: 'row-sub', text: `Fuel: ${money(prices.fuelPerUnit || 2)}/unit | Maintenance: ${money(prices.repairPerPct || 35)} per 1% wear` }),
        ]),
        el('div', { class: 'row-actions' }, [
          (() => {
            const b = el('button', { class: 'orp-btn orp-btn-primary btn-sm', type: 'button', text: 'Refuel (+250)', onclick: () => act('refuel', { trainId: p.nearestTrainId, units: 250 }) });
            if (!p.nearestTrainId) b.disabled = true;
            return b;
          })(),
          (() => {
            const b = el('button', { class: 'orp-btn btn-sm', type: 'button', text: 'Top Up 100%', onclick: () => act('refuel', { trainId: p.nearestTrainId, units: 'full' }) });
            if (!p.nearestTrainId) b.disabled = true;
            return b;
          })(),
          (() => {
            const b = el('button', { class: 'orp-btn orp-btn-solid btn-sm', type: 'button', text: 'Repair 100%', onclick: () => act('repair', { trainId: p.nearestTrainId }) });
            if (!p.nearestTrainId) b.disabled = true;
            return b;
          })(),
        ]),
      ]),
    ]);
    frag.appendChild(serviceCard);

    const depotsCard = el('section', { class: 'card' }, [
      el('div', { class: 'card-head' }, [
        el('span', { class: 'orp-section', text: 'Rail Depots' }),
        el('span', { class: 'orp-hint', text: 'Rent or buy a slot to store rolling stock' }),
      ]),
    ]);

    arr(state.depots).forEach((d) => {
      const actions = [];
      if (d.mySlot) {
        if (d.mySlot.mode === 'rent') {
          actions.push(el('button', { class: 'orp-btn orp-btn-primary btn-sm', type: 'button', text: `Extend (${money(d.rentPrice)})`, onclick: () => act('rentDepot', { depotId: d.id }) }));
          actions.push(el('button', { class: 'orp-btn orp-btn-solid btn-sm', type: 'button', text: `Buy (${money(d.buyPrice)})`, onclick: () => act('buyDepot', { depotId: d.id }) }));
        }
        actions.push(el('button', { class: 'orp-btn orp-btn-danger btn-sm', type: 'button', text: d.mySlot.mode === 'buy' ? 'Sell' : 'Release', onclick: () => act('releaseDepot', { depotId: d.id }) }));
      } else {
        actions.push(el('button', { class: 'orp-btn orp-btn-primary btn-sm', type: 'button', text: `Rent ${d.rentHours}h (${money(d.rentPrice)})`, onclick: () => act('rentDepot', { depotId: d.id }) }));
        actions.push(el('button', { class: 'orp-btn orp-btn-solid btn-sm', type: 'button', text: `Buy (${money(d.buyPrice)})`, onclick: () => act('buyDepot', { depotId: d.id }) }));
      }
      depotsCard.appendChild(el('div', { class: 'row' }, [
        el('div', { class: 'row-main' }, [
          el('div', { class: 'row-title', text: d.label }),
          el('div', { class: 'row-sub', text: `Slots: ${d.usedSlots}/${d.slots}${d.mySlot ? ` | Your slot #${d.mySlot.index} (${d.mySlot.mode})` : ''}` }),
        ]),
        el('div', { class: 'row-actions' }, actions),
      ]));
    });

    const fleetCard = el('section', { class: 'card' }, [
      el('div', { class: 'card-head' }, [
        el('span', { class: 'orp-section', text: 'Owned Rolling Stock & Consist Builder' }),
        el('span', { class: 'orp-hint', text: `Max ${prices.maxCarts || 8} wagons per train` }),
      ]),
    ]);

    const ownedDepots = arr(state.depots).filter((d) => d.mySlot);
    if (ownedDepots.length > 0) {
      const depotSel = el('select', { class: 'orp-select' });
      ownedDepots.forEach((d) => depotSel.appendChild(el('option', { value: d.id, text: d.label })));

      const locoSel = el('select', { class: 'orp-select' });
      (locos.length ? locos : [{ type: 'shunter', label: 'Diesel Shunter', price: prices.shunter || 12000 }]).forEach((l) => {
        const req = l.minGrade > 0 ? ` [G${l.minGrade}+]` : '';
        locoSel.appendChild(el('option', { value: l.type, text: `${l.label} (${money(l.price)})${req}` }));
      });

      const wagonSel = el('select', { class: 'orp-select' });
      (wagons.length ? wagons : [{ type: 'minecart', label: 'Mine Cart', price: prices.minecart || 2500 }]).forEach((w) => {
        const req = w.escortPermit ? ' [Escort]' : (w.minGrade > 0 ? ` [G${w.minGrade}+]` : '');
        wagonSel.appendChild(el('option', { value: w.type, text: `${w.label} (${money(w.price)})${req}` }));
      });

      const cartSel = el('select', { class: 'orp-select' });
      for (let i = 0; i <= (prices.maxCarts || 8); i++) {
        cartSel.appendChild(el('option', { value: String(i), text: `${i} wagon${i === 1 ? '' : 's'}` }));
      }
      cartSel.value = '1';

      const nameInput = el('input', { class: 'orp-input', placeholder: 'Consist name (optional)', maxlength: '32' });
      const buyBtn = el('button', {
        class: 'orp-btn orp-btn-solid btn-sm',
        type: 'button',
        text: 'Buy Consist',
        onclick: () => act('buyConsist', {
          depotId: depotSel.value,
          locoType: locoSel.value,
          wagonType: wagonSel.value,
          carts: Number(cartSel.value),
          label: nameInput.value,
        }),
      });

      const updateBuyLabel = () => {
        const lObj = locos.find((x) => x.type === locoSel.value) || { price: prices.shunter || 12000 };
        const wObj = wagons.find((x) => x.type === wagonSel.value) || { price: prices.minecart || 2500 };
        const total = (Number(lObj.price) || 0) + Number(cartSel.value || 0) * (Number(wObj.price) || 0);
        buyBtn.textContent = `Buy (${money(total)})`;
      };
      locoSel.onchange = updateBuyLabel;
      wagonSel.onchange = updateBuyLabel;
      cartSel.onchange = updateBuyLabel;
      updateBuyLabel();

      fleetCard.appendChild(el('div', { class: 'form-inline' }, [depotSel, locoSel, wagonSel, cartSel, nameInput, buyBtn]));
    }

    const fleet = arr(state.fleet);
    if (fleet.length === 0) {
      fleetCard.appendChild(el('div', { class: 'empty', text: 'You own no locomotives yet. Rent or buy a depot slot first.' }));
    } else {
      fleet.forEach((u) => {
        const fuelPct = u.maxFuel > 0 ? Math.round((u.fuel / u.maxFuel) * 100) : 0;
        const rowActions = [];
        if (u.spawnedTrainId) {
          rowActions.push(el('span', { class: 'badge ok', text: `Out #${u.spawnedTrainId}` }));
          rowActions.push(el('button', { class: 'orp-btn orp-btn-danger btn-sm', type: 'button', text: 'Store', onclick: () => act('storeTrain', { fleetId: u.id }) }));
        } else {
          const addSel = el('select', { class: 'orp-select select-sm' });
          (wagons.length ? wagons : [{ type: 'minecart', label: 'Mine Cart', price: prices.minecart || 2500 }]).forEach((w) => {
            addSel.appendChild(el('option', { value: w.type, text: `${w.type} (${money(w.price)})` }));
          });
          rowActions.push(addSel);
          rowActions.push(el('button', { class: 'orp-btn btn-sm', type: 'button', text: '+Wagon', onclick: () => act('addWagon', { fleetId: u.id, wagonType: addSel.value }) }));
          rowActions.push(el('button', { class: 'orp-btn btn-sm', type: 'button', text: '-Last', onclick: () => act('removeWagon', { fleetId: u.id }) }));
          rowActions.push(el('button', { class: 'orp-btn orp-btn-solid btn-sm', type: 'button', text: 'Spawn', onclick: () => act('spawnTrain', { fleetId: u.id }) }));
          rowActions.push(el('button', { class: 'orp-btn orp-btn-danger btn-sm', type: 'button', text: 'Sell', onclick: () => act('sellConsist', { fleetId: u.id }) }));
        }
        fleetCard.appendChild(el('div', { class: 'card' }, [
          el('div', { class: 'card-head' }, [
            el('div', { class: 'row-main' }, [
              el('div', { class: 'row-title', text: u.label }),
              el('div', { class: 'row-sub', text: `Depot: ${u.depotId} | ${u.summary || `${u.carts} wagons`}` }),
            ]),
            el('div', { class: 'row-actions' }, rowActions),
          ]),
          el('div', { class: 'stat-bars' }, [
            statBar('Fuel', `${u.fuel}/${u.maxFuel}`, fuelPct),
            statBar('Condition', `${u.condition}%`, u.condition),
          ]),
        ]));
      });
    }

    frag.appendChild(el('div', { class: 'grid-2' }, [depotsCard, fleetCard]));
    return frag;
  }

  function renderLicences() {
    const p = state.player;
    const lic = state.licenses || {};
    const st = state.stats || {};
    const dutyBtn = el('button', {
      class: `orp-btn ${p.onDuty ? 'orp-btn-danger' : 'orp-btn-solid'} btn-sm`,
      type: 'button',
      text: p.onDuty ? 'Clock Off Duty' : 'Clock On Duty',
      onclick: () => act('toggleDuty'),
    });
    if (!p.isEmployee) dutyBtn.disabled = true;

    const drvBtn = el('button', {
      class: 'orp-btn orp-btn-primary btn-sm',
      type: 'button',
      text: p.hasDriverLicense ? 'Active' : `Purchase (${money(lic.driver && lic.driver.cost)})`,
      onclick: () => act('buyLicense', { which: 'driver' }),
    });
    if (p.hasDriverLicense) drvBtn.disabled = true;

    const escBtn = el('button', {
      class: 'orp-btn orp-btn-primary btn-sm',
      type: 'button',
      text: p.hasEscortLicense ? 'Active' : `Purchase (${money(lic.escort && lic.escort.cost)})`,
      onclick: () => act('buyLicense', { which: 'escort' }),
    });
    if (p.hasEscortLicense) escBtn.disabled = true;

    const dispBtn = el('button', {
      class: 'orp-btn orp-btn-primary btn-sm',
      type: 'button',
      text: p.hasDispatcherLicense ? 'Active' : `Purchase (${money(lic.dispatcher && lic.dispatcher.cost)})`,
      onclick: () => act('buyLicense', { which: 'dispatcher' }),
    });
    if (p.hasDispatcherLicense) dispBtn.disabled = true;

    const statTile = (k, v) => el('div', { class: 'stat-tile' }, [
      el('span', { class: 'stat-k', text: k }),
      el('span', { class: 'stat-v', text: String(v) }),
    ]);

    return el('div', { class: 'grid-2' }, [
      el('section', { class: 'card' }, [
        el('div', { class: 'card-head' }, [
          el('span', { class: 'orp-section', text: 'Employment & Career Stats' }),
          el('span', { class: `badge ${p.onDuty ? 'ok' : ''}`, text: p.onDuty ? 'On Duty' : 'Off Duty' }),
        ]),
        el('div', { class: 'row' }, [
          el('div', { class: 'row-main' }, [
            el('div', { class: 'row-title', text: `${p.jobLabel || p.job} (${p.gradeLabel || 'Grade ' + p.grade})` }),
            el('div', { class: 'row-sub', text: p.isEmployee ? 'Clock on duty to haul freight, run passenger routes, and earn crew/streak bonuses.' : 'Join Railways at the Job Centre to clock on duty.' }),
          ]),
          el('div', { class: 'row-actions' }, [dutyBtn]),
        ]),
        el('div', { class: 'career-grid' }, [
          statTile('Freight Delivered', st.deliveries || 0),
          statTile('Route Stops', st.routeStops || 0),
          statTile('On-Time Streak', `${st.onTimeStreak || 0} (+${p.streakBonusPct || 0}%)`),
          statTile('Best Streak', st.bestStreak || 0),
          statTile('Escort Runs', st.escortRuns || 0),
          statTile('Distance', `${st.totalKm || 0} km`),
          statTile('Total Earned', money(st.totalEarned || 0)),
        ]),
      ]),
      el('section', { class: 'card' }, [
        el('div', { class: 'card-head' }, [
          el('span', { class: 'orp-section', text: 'Railway Licences & Permits' }),
        ]),
        el('div', { class: 'row' }, [
          el('div', { class: 'row-main' }, [
            el('div', { class: 'row-title', text: (lic.driver && lic.driver.label) || 'Train driver licence' }),
            el('div', { class: 'row-sub', text: 'Required to spawn locomotives and haul freight or passenger contracts.' }),
          ]),
          el('div', { class: 'row-actions' }, [
            el('span', { class: `badge ${p.hasDriverLicense ? 'ok' : 'warn'}`, text: p.hasDriverLicense ? 'Held' : 'Missing' }),
            drvBtn,
          ]),
        ]),
        el('div', { class: 'row' }, [
          el('div', { class: 'row-main' }, [
            el('div', { class: 'row-title', text: (lic.escort && lic.escort.label) || 'Armored rail escort permit' }),
            el('div', { class: 'row-sub', text: `Allows buying Gun & Cannon wagons and hauling armed convoy contracts (min grade ${(lic.escort && lic.escort.minGrade) || 2}).` }),
          ]),
          el('div', { class: 'row-actions' }, [
            el('span', { class: `badge ${p.hasEscortLicense ? 'ok' : ''}`, text: p.hasEscortLicense ? 'Held' : 'Not Held' }),
            escBtn,
          ]),
        ]),
        el('div', { class: 'row' }, [
          el('div', { class: 'row-main' }, [
            el('div', { class: 'row-title', text: (lic.dispatcher && lic.dispatcher.label) || 'Rail dispatcher licence' }),
            el('div', { class: 'row-sub', text: `Grants remote switch, barrier, rerail, E-stop and dispatch console access (min grade ${(lic.dispatcher && lic.dispatcher.minGrade) || 2}).` }),
          ]),
          el('div', { class: 'row-actions' }, [
            el('span', { class: `badge ${p.hasDispatcherLicense ? 'ok' : ''}`, text: p.hasDispatcherLicense ? 'Held' : 'Not Held' }),
            dispBtn,
          ]),
        ]),
      ]),
    ]);
  }

  function renderDispatch() {
    const frag = document.createDocumentFragment();

    const alertInput = el('input', { class: 'orp-input', placeholder: 'Broadcast dispatch alert to all on-duty rail staff...', maxlength: '160' });
    const alertBtn = el('button', {
      class: 'orp-btn orp-btn-solid btn-sm',
      type: 'button',
      text: 'Send Alert',
      onclick: () => {
        if (alertInput.value.trim()) {
          act('sendAlert', { message: alertInput.value.trim() });
          alertInput.value = '';
        }
      },
    });

    frag.appendChild(el('section', { class: 'card' }, [
      el('div', { class: 'card-head' }, [
        el('span', { class: 'orp-section', text: 'Dispatch Broadcast' }),
        el('span', { class: 'orp-hint', text: 'Auto-refreshes every 2s while open' }),
      ]),
      el('div', { class: 'form-inline' }, [alertInput, alertBtn]),
    ]));

    const trains = arr(state.trains);
    const trainsCard = el('section', { class: 'card' }, [
      el('div', { class: 'card-head' }, [
        el('span', { class: 'orp-section', text: 'Active Trains & Crew' }),
        el('span', { class: 'orp-hint', text: `${trains.length} on network` }),
      ]),
    ]);
    if (trains.length === 0) {
      trainsCard.appendChild(el('div', { class: 'empty', text: 'No active trains on the network.' }));
    } else {
      trains.forEach((t) => {
        const crewBits = [];
        if (t.gunners > 0) crewBits.push(`${t.gunners} gunner${t.gunners === 1 ? '' : 's'}`);
        if (t.passengers > 0) crewBits.push(`${t.passengers} pax`);
        const crewTxt = crewBits.length ? ` | Crew: ${crewBits.join(', ')}` : '';
        const jobTxt = t.assignment ? ` | ${t.assignment}` : '';
        const actions = [
          el('span', { class: `badge ${t.derailed ? 'danger' : (t.condition <= 35 ? 'warn' : 'ok')}`, text: t.derailed ? 'DERAILED' : (t.speedKmh > 0 ? 'MOVING' : 'STOPPED') }),
        ];
        if (t.derailed) {
          actions.push(el('button', { class: 'orp-btn orp-btn-primary btn-sm', type: 'button', text: 'Rerail', onclick: () => act('rerailTrain', { trainId: t.id }) }));
        }
        if (t.speedKmh > 0) {
          actions.push(el('button', { class: 'orp-btn orp-btn-danger btn-sm', type: 'button', text: 'E-Stop', onclick: () => act('emergencyStop', { trainId: t.id }) }));
        }
        trainsCard.appendChild(el('div', { class: 'row' }, [
          el('div', { class: 'row-main' }, [
            el('div', { class: 'row-title', text: `Train #${t.id} (${t.summary || `${t.cars} cars`}) — ${t.driver || 'Unmanned'}` }),
            el('div', { class: 'row-sub', text: `${t.speedKmh} km/h | Fuel ${t.fuel}/${t.maxFuel} | Cond ${t.condition}% | Pos ${t.x}, ${t.z}${crewTxt}${jobTxt}` }),
          ]),
          el('div', { class: 'row-actions' }, actions),
        ]));
      });
    }
    frag.appendChild(trainsCard);

    const switches = arr(state.switches);
    const swCard = el('section', { class: 'card' }, [
      el('div', { class: 'card-head' }, [
        el('span', { class: 'orp-section', text: 'Track Switches' }),
        el('span', { class: 'orp-hint', text: `${switches.length} placed` }),
      ]),
    ]);
    if (switches.length === 0) {
      swCard.appendChild(el('div', { class: 'empty', text: 'No track switches placed on the network.' }));
    } else {
      switches.forEach((sw) => {
        swCard.appendChild(el('div', { class: 'row' }, [
          el('div', { class: 'row-main' }, [
            el('div', { class: 'row-title', text: `${sw.name} (#${sw.id})` }),
            el('div', { class: 'row-sub', text: `Branch ${sw.branch}/${sw.branches} | Pos ${sw.x}, ${sw.z}` }),
          ]),
          el('div', { class: 'row-actions' }, [
            el('button', { class: 'orp-btn orp-btn-primary btn-sm', type: 'button', text: 'Throw Switch', onclick: () => act('toggleSwitch', { pieceId: sw.id }) }),
          ]),
        ]));
      });
    }

    const barriers = arr(state.barriers);
    const barCard = el('section', { class: 'card' }, [
      el('div', { class: 'card-head' }, [
        el('span', { class: 'orp-section', text: 'Crossing Barriers' }),
        el('span', { class: 'orp-hint', text: `${barriers.length} tracked` }),
      ]),
    ]);
    if (barriers.length === 0) {
      barCard.appendChild(el('div', { class: 'empty', text: 'No crossing barriers registered yet.' }));
    } else {
      barriers.forEach((b) => {
        barCard.appendChild(el('div', { class: 'row' }, [
          el('div', { class: 'row-main' }, [
            el('div', { class: 'row-title', text: b.name }),
            el('div', { class: 'row-sub', text: `State: ${b.state}` }),
          ]),
          el('div', { class: 'row-actions' }, [
            el('span', { class: `badge ${b.closed ? 'danger' : 'ok'}`, text: b.closed ? 'CLOSED' : 'OPEN' }),
            el('button', { class: 'orp-btn orp-btn-primary btn-sm', type: 'button', text: b.closed ? 'Open' : 'Close', onclick: () => act('toggleBarrier', { key: b.key, closed: !b.closed }) }),
          ]),
        ]));
      });
    }

    frag.appendChild(el('div', { class: 'grid-2' }, [swCard, barCard]));
    return frag;
  }

  function render() {
    if (!state) return;
    const p = state.player || {};
    const st = state.stats || {};
    const streak = st.onTimeStreak > 0 ? ` | Streak ${st.onTimeStreak}` : '';
    statusBadge.textContent = `${p.name || ''} | ${p.onDuty ? 'ON DUTY' : 'OFF DUTY'}${streak}`;
    dispatchTabBtn.hidden = !p.isDispatcher;
    if (currentTab === 'dispatch' && !p.isDispatcher) currentTab = 'contracts';

    content.innerHTML = '';
    if (currentTab === 'contracts') content.appendChild(renderContracts());
    else if (currentTab === 'depot') content.appendChild(renderDepot());
    else if (currentTab === 'licences') content.appendChild(renderLicences());
    else if (currentTab === 'dispatch') content.appendChild(renderDispatch());
  }

  document.querySelectorAll('#tabs button').forEach((btn) => {
    btn.addEventListener('click', () => {
      setTab(btn.dataset.tab);
      act('refresh', { tab: btn.dataset.tab });
    });
  });

  $('refreshBtn').addEventListener('click', () => act('refresh', { tab: currentTab }));
  $('closeBtn').addEventListener('click', () => post('close'));

  const KEYNAMES = { lmenu: 'alt', rmenu: 'alt', lcontrol: 'control', rcontrol: 'control', lshift: 'shift', rshift: 'shift', return: 'enter', back: 'backspace', space: ' ', capital: 'capslock' };
  const keyName = (k) => { k = String(k || '').toLowerCase(); return KEYNAMES[k] || k; };
  let closeKeys = [];

  window.addEventListener('keydown', (e) => {
    if (root.hidden) return;
    const a = document.activeElement;
    const typing = !!a && (a.tagName === 'TEXTAREA' || (a.tagName === 'INPUT' && a.type !== 'checkbox'));
    const k = String(e.key || '').toLowerCase();
    if (e.key === 'Escape' || (!typing && !e.repeat && k && closeKeys.includes(k))) {
      e.preventDefault();
      post('close');
    }
  });

  window.addEventListener('message', (e) => {
    const msg = e.data;
    if (!msg || typeof msg !== 'object') return;
    if (msg.action === 'close') {
      root.hidden = true;
      return;
    }
    if (msg.action === 'show') {
      state = msg;
      closeKeys = (Array.isArray(msg.keys) ? msg.keys : Object.values(msg.keys || {})).map(keyName).filter(Boolean);
      const desired = msg.tab || currentTab;
      root.hidden = false;
      setTab(desired);
    }
  });
})();
