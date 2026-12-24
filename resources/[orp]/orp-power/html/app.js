(() => {
  const resource = typeof GetParentResourceName === 'function' ? GetParentResourceName() : 'orp-power';
  const $ = (id) => document.getElementById(id);
  const root = $('root');
  let state = null;
  // The panel's own key (Config.Key) as the page sees it: while the panel has the keyboard the game does not see the key,
  // so the page closes on it too.
  const KEYNAMES = { lmenu: 'alt', rmenu: 'alt', lcontrol: 'control', rcontrol: 'control', lshift: 'shift', rshift: 'shift', return: 'enter', back: 'backspace', space: ' ', capital: 'capslock' };
  const keyName = (k) => { k = String(k || '').toLowerCase(); return KEYNAMES[k] || k; };
  let closeKey = '';

  const post = (name, data) => fetch(`https://${resource}/${name}`, {
    method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(data || {}),
  }).catch(() => {});
  const act = (action, data) => post('action', { action, data: data || {} });
  const list = (v) => Array.isArray(v) ? v : (v && typeof v === 'object' ? Object.values(v) : []);

  const el = (tag, props, children) => {
    const e = document.createElement(tag);
    Object.entries(props || {}).forEach(([k, v]) => {
      if (k === 'class') e.className = v; else if (k === 'text') e.textContent = v; else if (k.startsWith('on')) e[k] = v; else e.setAttribute(k, v);
    });
    (children || []).forEach((c) => c && e.appendChild(c));
    return e;
  };

  const TIMERS = [
    ['', 'No timer'], ['dusk|dawn', 'Dusk to dawn'], ['18:00|23:00', '18:00 to 23:00'], ['18:00|06:00', '18:00 to 06:00'],
    ['06:00|22:00', '06:00 to 22:00'], ['08:00|18:00', '08:00 to 18:00'],
  ];

  const timerValue = (t) => (t && t.on && t.off ? `${t.on}|${t.off}` : '');

  function circuitRow(c, edit) {
    const name = el('input', { class: 'orp-input', value: c.name, maxlength: '28', 'aria-label': 'Circuit name' });
    name.disabled = !edit;
    name.onchange = () => act('renameCircuit', { id: c.id, name: name.value });
    const toggle = el('button', { class: 'switch' + (c.on ? ' on' : ''), type: 'button', 'aria-pressed': String(!!c.on), title: c.on ? 'Switch off' : 'Switch on' });
    toggle.disabled = !edit;
    toggle.onclick = () => act('toggle', { id: c.id });
    const del = el('button', { class: 'orp-btn orp-btn-danger icon-btn', type: 'button', title: 'Remove this circuit', text: '×' });
    del.onclick = () => act('deleteCircuit', { id: c.id });

    const timer = el('select', { class: 'orp-select', 'aria-label': 'Timer' });
    const current = timerValue(c.timer);
    const options = TIMERS.some(([v]) => v === current) ? TIMERS : TIMERS.concat([[current, current.replace('|', ' to ')]]);
    options.forEach(([v, label]) => {
      const o = el('option', { value: v, text: label });
      if (v === current) o.selected = true;
      timer.appendChild(o);
    });
    timer.disabled = !edit;
    timer.onchange = () => {
      const [on, off] = timer.value.split('|');
      act('timer', timer.value ? { id: c.id, on, off } : { id: c.id });
    };

    const count = `${c.lamps} lamp${c.lamps === 1 ? '' : 's'}, ${c.switches} switch${c.switches === 1 ? '' : 'es'}`;
    return el('div', { class: 'circuit' + (c.on ? ' on' : '') }, [
      el('div', { class: 'circuit-top' }, [toggle, name, del]),
      el('div', { class: 'circuit-meta' }, [el('span', { class: 'count', text: count }), timer]),
    ]);
  }

  function nodeRow(n, circuits, edit) {
    const pick = el('select', { class: 'orp-select', 'aria-label': 'Circuit' });
    pick.appendChild(el('option', { value: '', text: n.elsewhere ? 'On another panel' : 'Not on a circuit' }));
    circuits.forEach((c) => {
      const o = el('option', { value: c.id, text: c.name });
      if (n.circuit === c.id) o.selected = true;
      pick.appendChild(o);
    });
    pick.disabled = !edit || n.elsewhere || circuits.length === 0;
    pick.onchange = () => (pick.value ? act('assign', { id: pick.value, node: n.key }) : act('unassign', { node: n.key }));

    const isSwitch = n.kind === 'switch';
    const sub = isSwitch ? `${n.distance} m` : `${n.watts} W, ${n.distance} m`;
    const row = el('div', { class: 'node' + (n.powered && !isSwitch ? ' lit' : '') + (n.elsewhere ? ' elsewhere' : '') + (n.key === state.focus ? ' focus' : '') }, [
      el('span', { class: 'glyph', text: isSwitch ? '⏻' : '●' }),
      el('span', { class: 'label' }, [document.createTextNode(n.label), el('span', { class: 'sub', text: sub })]),
      pick,
    ]);
    row.onmouseenter = () => post('hover', { x: n.x, y: n.y, z: n.z });
    row.onmouseleave = () => post('hover', {});
    return row;
  }

  function render() {
    const s = state;
    const circuits = list(s.circuits);
    const nearby = list(s.nearby);
    const edit = !!s.canEdit;
    root.classList.toggle('readonly', !edit);
    $('title').textContent = s.name || 'Electrical panel';
    $('live').textContent = s.live ? 'Live' : 'No power';
    $('live').style.color = s.live ? 'var(--orp-ok)' : 'var(--orp-danger)';
    if (document.activeElement !== $('name')) $('name').value = s.name || '';
    $('name').disabled = !edit;
    $('wires').checked = !!s.hideWires;
    $('wires').disabled = !edit;

    const cl = $('circuits');
    const focused = document.activeElement && cl.contains(document.activeElement);
    if (!focused) {
      cl.textContent = '';
      if (circuits.length === 0) cl.appendChild(el('div', { class: 'empty', text: edit ? 'No circuits yet. Add one below, then put lamps and switches on it.' : 'No circuits on this panel.' }));
      circuits.forEach((c) => cl.appendChild(circuitRow(c, edit)));
    }
    $('circuitCount').textContent = `${circuits.length} of ${s.limits ? s.limits.circuits : 8}`;

    const nl = $('nearby');
    nl.textContent = '';
    if (nearby.length === 0) nl.appendChild(el('div', { class: 'empty', text: `No lamps or switches within ${s.limits ? s.limits.radius : 14} m.` }));
    nearby.forEach((n) => nl.appendChild(nodeRow(n, circuits, edit)));
    // opened from a lamp or switch with the wire tool: that one is marked, and in view when the panel opens
    const mark = nl.querySelector('.node.focus');
    if (mark && !s.refresh) mark.scrollIntoView({ block: 'nearest' });
    $('nearCount').textContent = `${nearby.length} within ${s.limits ? s.limits.radius : 14} m`;

    const m = s.meter;
    const meter = $('meter');
    meter.hidden = !m;
    if (m) {
      meter.textContent = '';
      const part = (label, value) => el('span', {}, [document.createTextNode(label + ' '), el('b', { text: value })]);
      meter.appendChild(part(m.property + ':', `${m.watts} W now`));
      meter.appendChild(part('Since the last bill', `${m.kwh} kWh ($${m.cost})`));
      meter.appendChild(part('Last 24 hours', `${m.day} kWh`));
      meter.appendChild(part('Price', `$${m.price} per kWh`));
      if (m.cut) meter.appendChild(el('span', { class: 'warn', text: 'Cut off: /powerbill pays what is open' }));
      else if (m.arrears > 0) meter.appendChild(el('span', { class: 'warn', text: `${m.arrears} of ${m.maxArrears} bills unpaid` }));
    }
  }

  function show(data) {
    state = data;
    closeKey = keyName(data.closeKey);
    root.hidden = false;
    render();
  }

  function close() {
    root.hidden = true;
    state = null;
    post('hover', {});
    post('close');
  }

  window.addEventListener('message', (e) => {
    const d = e.data || {};
    if (d.action === 'show') show(d);
    else if (d.action === 'close') { root.hidden = true; state = null; }
  });
  document.addEventListener('keydown', (e) => {
    if (root.hidden) return;
    const a = document.activeElement;
    const typing = !!a && (a.tagName === 'TEXTAREA' || (a.tagName === 'INPUT' && a.type !== 'checkbox'));
    if (e.key === 'Escape' || (closeKey && !typing && !e.repeat && String(e.key || '').toLowerCase() === closeKey)) { e.preventDefault(); close(); }
  });
  $('close').onclick = close;
  $('name').onchange = () => act('rename', { name: $('name').value });
  $('wires').onchange = () => act('wires', { hidden: $('wires').checked });
  $('add').onsubmit = (e) => {
    e.preventDefault();
    act('newCircuit', { name: $('newName').value });
    $('newName').value = '';
  };

  if (location.search.includes('preview')) {
    show({
      name: 'Bungalow, Bank Street', live: true, canEdit: true, hideWires: true, limits: { circuits: 8, perCircuit: 24, radius: 14 },
      circuits: [
        { id: 'c1', name: 'Living room', on: true, lamps: 4, switches: 2, timer: null },
        { id: 'c2', name: 'Porch', on: false, lamps: 2, switches: 0, timer: { on: 'dusk', off: 'dawn' } },
      ],
      nearby: [
        { key: 'a', x: 0, y: 0, z: 0, kind: 'lamp', label: 'Ceiling light 01', watts: 5, powered: true, distance: 2.4, circuit: 'c1' },
        { key: 'b', x: 0, y: 0, z: 0, kind: 'lamp', label: 'Ceiling light 01', watts: 5, powered: true, distance: 3.1, circuit: 'c1' },
        { key: 'c', x: 0, y: 0, z: 0, kind: 'switch', label: 'Switch', watts: 1, powered: false, distance: 4.0, circuit: 'c1' },
        { key: 'd', x: 0, y: 0, z: 0, kind: 'lamp', label: 'Porch light 04 brass', watts: 5, powered: false, distance: 6.8, circuit: 'c2' },
        { key: 'e', x: 0, y: 0, z: 0, kind: 'lamp', label: 'Spotlight', watts: 20, powered: false, distance: 9.2 },
        { key: 'f', x: 0, y: 0, z: 0, kind: 'lamp', label: 'Ceiling light 02', watts: 5, powered: false, distance: 12.5, elsewhere: true },
      ],
      meter: { property: 'Bungalow, Bank Street', watts: 20, kwh: 0.42, cost: 11, day: 0.38, price: 25, arrears: 1, maxArrears: 3, cut: false },
    });
  }
})();
