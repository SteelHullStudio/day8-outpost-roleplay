(() => {
  const $ = (id) => document.getElementById(id);
  const money = new Intl.NumberFormat('en-US', { style: 'currency', currency: 'USD', maximumFractionDigits: 0 });
  const LABEL = { cash: 'cash', bank: 'bank', black: 'black' };
  const BIOMES = { pine_forest: 'Pine Forest', burnt_forest: 'Burnt Forest', desert: 'Desert', snow: 'Snow', wasteland: 'Wasteland' };
  const current = { cash: null, bank: null, black: null };
  const flash = {};
  const cfg = { vitals: false, compass: false, money: true, temperature: true, clock: 24, unit: 'C', low: 0.25 };
  const show = { hud: true, money: false };

  function layout() {
    $('root').hidden = !show.hud;
    $('hud').hidden = !(cfg.money && show.money);
    $('vitals').hidden = !(cfg.vitals && show.vitals);
    $('compass').hidden = !(cfg.compass && show.compass);
  }

  /* Money and job */
  function setValue(account, value) {
    const node = $(account);
    if (!node || typeof value !== 'number') return;
    const before = current[account];
    current[account] = value;
    node.textContent = money.format(value);
    if (account === 'black') $('row-black').hidden = value <= 0;
    if (before === null || before === value) return;
    node.classList.remove('up', 'down');
    node.classList.add(value > before ? 'up' : 'down');
    clearTimeout(flash[account]);
    flash[account] = setTimeout(() => node.classList.remove('up', 'down'), 1600);
  }

  function delta(account, amount) {
    if (!amount) return;
    const box = $('deltas');
    const d = document.createElement('div');
    d.className = `delta ${amount > 0 ? 'up' : 'down'}`;
    d.textContent = `${amount > 0 ? '+' : '−'}${money.format(Math.abs(amount))} ${LABEL[account] || ''}`.trim();
    box.prepend(d);
    while (box.children.length > 4) box.lastElementChild.remove();
    setTimeout(() => d.remove(), 3300);
  }

  function update(m) {
    if (m.job !== undefined) $('job').textContent = [m.job, m.grade].filter(Boolean).join(' · ') || 'Unemployed';
    if (m.duty !== undefined) {
      $('duty').hidden = m.duty !== true && m.duty !== false;
      $('duty').classList.toggle('on', m.duty === true);
      $('duty').title = m.duty ? 'On duty' : 'Off duty';
    }
    for (const k of ['cash', 'bank', 'black']) if (m[k] !== undefined) setValue(k, m[k]);
  }

  /* Vitals */
  function stats(s) {
    if (!s || typeof s !== 'object') return;
    for (const node of document.querySelectorAll('.vital')) {
      const key = node.dataset.stat;
      const value = Number(s[key]);
      if (!Number.isFinite(value)) continue;
      const max = Number(s['max' + key[0].toUpperCase() + key.slice(1)]) || 100;
      const share = Math.max(0, Math.min(1, value / max));
      node.querySelector('.bar i').style.setProperty('--fill', `${(share * 100).toFixed(1)}%`);
      node.querySelector('.num').textContent = Math.round(value);
      node.classList.toggle('low', share < cfg.low);
    }
    if (s.temperature !== undefined) temperature(s.temperature);
    show.vitals = true;
    layout();
  }

  /* Compass */
  const DEG = 3.4;
  let unwrapped = null;
  function buildStrip() {
    const names = { 0: 'N', 45: 'NE', 90: 'E', 135: 'SE', 180: 'S', 225: 'SW', 270: 'W', 315: 'NW' };
    const strip = $('strip');
    const parts = [];
    for (let a = -540; a <= 540; a += 15) {
      const n = ((a % 360) + 360) % 360;
      const x = (a * DEG).toFixed(1);
      if (names[n] !== undefined) {
        const cls = ['lbl', n % 90 === 0 ? 'card' : '', n === 0 ? 'north' : ''].filter(Boolean).join(' ');
        parts.push(`<span class="${cls}" style="left:${x}px">${names[n]}</span>`);
      } else {
        parts.push(`<span class="tick${n % 45 === 0 ? ' mid' : ''}" style="left:${x}px"></span>`);
      }
    }
    strip.innerHTML = parts.join('');
    const px = parseFloat(getComputedStyle(document.documentElement).fontSize) || 14;
    strip.dataset.scale = String(px / 14);
  }

  function heading(h) {
    if (!Number.isFinite(h)) return;
    h = ((h % 360) + 360) % 360;
    if (unwrapped === null) unwrapped = h;
    else {
      let d = h - (((unwrapped % 360) + 360) % 360);
      if (d > 180) d -= 360;
      if (d < -180) d += 360;
      unwrapped += d;
      if (Math.abs(unwrapped) > 360) {
        const strip = $('strip');
        strip.style.transition = 'none';
        unwrapped = h;
        strip.style.transform = `translateX(${(-unwrapped * DEG).toFixed(1)}px)`;
        void strip.offsetWidth;
        strip.style.transition = '';
        return;
      }
    }
    $('strip').style.transform = `translateX(${(-unwrapped * DEG).toFixed(1)}px)`;
  }

  function clock(day, hour, minute) {
    if (!Number.isFinite(hour)) return '';
    const mm = String(minute || 0).padStart(2, '0');
    let t;
    if (cfg.clock === 12) t = `${((hour + 11) % 12) + 1}:${mm} ${hour < 12 ? 'AM' : 'PM'}`;
    else t = `${String(hour).padStart(2, '0')}:${mm}`;
    return Number.isFinite(day) ? `Day ${day} · ${t}` : t;
  }

  function temperature(f) {
    const node = $('temp');
    if (!cfg.temperature || !Number.isFinite(Number(f))) { node.hidden = true; return; }
    f = Number(f);
    const v = cfg.unit === 'F' ? f : (f - 32) * 5 / 9;
    node.textContent = `${Math.round(v)}°${cfg.unit === 'F' ? 'F' : 'C'}`;
    node.classList.toggle('cold', f < 45);
    node.classList.toggle('hot', f > 95);
    node.hidden = false;
  }

  let currentHeading = null;
  let playerPos = null;
  let blips = [];
  // Day8 gives blip colours as [r, g, b] from 0 to 1 (AddBlip's 0..255 are turned into that): drawn as they came, the
  // compass dots were nearly black. 0..255 and { r, g, b } still work.
  function blipColor(c) {
    if (c && typeof c === 'object' && !Array.isArray(c)) c = [c.r, c.g, c.b];
    if (!Array.isArray(c) || c.length < 3) return '';
    const rgb = c.slice(0, 3).map(Number);
    if (!rgb.every(Number.isFinite)) return '';
    const k = rgb.some((v) => v > 1) ? 1 : 255;
    return `rgb(${rgb.map((v) => Math.max(0, Math.min(255, Math.round(v * k)))).join(',')})`;
  }

  const iconCache = {};
  const iconPending = new Set();

  // In parts (orp-icons.js): an icon too big for one answer stays missing, the others still come.
  function fetchIcons(names) {
    if (typeof GetParentResourceName !== 'function' || !window.ORPIcons) return;
    const missing = names.filter((n) => n && !(n in iconCache) && !iconPending.has(n));
    if (!missing.length) return;
    for (const n of missing) iconPending.add(n);
    window.ORPIcons.request(null, missing, (map) => {
      for (const n of Object.keys(map)) {
        iconPending.delete(n);
        iconCache[n] = map[n] || '';
      }
      renderBlips();
      renderConditions();
    }).then(() => { for (const n of missing) iconPending.delete(n); });
  }

  function pollBlips() {
    if (typeof GetParentResourceName !== 'function') return;
    fetch(`https://${GetParentResourceName()}/__day8_blips`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: '{}',
    })
      .then((r) => r.json())
      .then((d) => {
        blips = Array.isArray(d && d.blips) ? d.blips : [];
        const icons = [...new Set(blips.map((b) => b.icon).filter(Boolean))];
        if (icons.length) fetchIcons(icons);
        renderBlips();
      })
      .catch(() => {});
  }

  function renderBlips() {
    const box = $('blips');
    if (!box || !playerPos || currentHeading === null || !blips.length) {
      if (box) box.innerHTML = '';
      return;
    }
    const visible = [];
    for (const b of blips) {
      const dx = Number(b.x) - playerPos.x;
      const dz = Number(b.z) - playerPos.z;
      const dist = Math.hypot(dx, dz);
      if (!Number.isFinite(dist) || dist > 900) continue;
      const bearing = ((Math.atan2(dx, dz) * 180) / Math.PI + 360) % 360;
      let d = bearing - currentHeading;
      if (d > 180) d -= 360;
      if (d < -180) d += 360;
      if (Math.abs(d) > 68) continue;
      visible.push({ b, d, dist });
    }
    visible.sort((a, b) => a.dist - b.dist);
    const max = Math.min(visible.length, 12);
    const out = [];
    for (let i = 0; i < max; i++) {
      const { b, d, dist } = visible[i];
      const offset = (d * DEG).toFixed(1);
      const src = b.icon ? iconCache[b.icon] : '';
      const color = blipColor(b.color);
      const iconHtml = src
        ? `<img src="${src}" alt="">`
        : `<span class="dot"${color ? ` style="background:${color}"` : ''}></span>`;
      const distHtml = dist < 250 ? `<span class="dist">${Math.round(dist)}m</span>` : '';
      out.push(`<span class="cblip" style="left:calc(50% + ${offset}px)">${iconHtml}${distHtml}</span>`);
    }
    box.innerHTML = out.join('');
  }

  function location(l) {
    if (!l || typeof l !== 'object') return;
    const h = Number(l.heading);
    if (Number.isFinite(h)) {
      currentHeading = ((h % 360) + 360) % 360;
      heading(h);
    }
    const at = l.pos && l.x === undefined ? l.pos : l;
    if (Number.isFinite(Number(at.x)) && Number.isFinite(Number(at.z))) {
      playerPos = { x: Number(at.x), z: Number(at.z) };
    }
    renderBlips();
    const biome = BIOMES[l.biome] || l.biome || '';
    $('place').textContent = [l.poi, biome].filter(Boolean).join(' · ') || 'Wilderness';
    $('clock').textContent = clock(Number(l.day), Number(l.hour), Number(l.minute));
    show.compass = true;
    layout();
  }

  /* Injuries and illnesses (orp-health, orp-hygiene) and the game's own buffs that take health (client GameBuffs) */
  let conditionList = [];
  function esc(s) { return String(s == null ? '' : s).replace(/[&<>"']/g, (c) => `&#${c.charCodeAt(0)};`); }
  function duration(s) {
    if (!Number.isFinite(s) || s <= 0) return '';
    const m = Math.floor(s / 60);
    return m > 0 ? `${m}m` : `${Math.ceil(s)}s`;
  }
  function renderConditions() {
    const box = $('conditions');
    box.hidden = conditionList.length === 0;
    box.innerHTML = conditionList.map((c) => {
      const src = c.icon ? iconCache[c.icon] : '';
      const icon = src ? `<img src="${src}" alt="">` : '<span class="ph"></span>';
      const stage = c.stage ? ` ${c.stage}${c.maxStage ? '/' + c.maxStage : ''}` : '';
      const meta = c.treated ? 'treated' : duration(Number(c.left));
      const kind = c.kind === 'illness' ? 'illness' : 'injury';
      const hurts = c.hurts && !c.treated ? ' hurts' : '';
      return `<div class="condition ${kind}${c.treated ? ' treated' : ''}${hurts}">${icon}<span class="name">${esc(c.label)}${esc(stage)}</span><span class="meta">${esc(meta)}</span></div>`;
    }).join('');
  }
  /* A game buff comes once, with the seconds it has left (counts): the page does the rest, and touches a line only
     when its text changes. The timer runs only while a line counts down. */
  let countTimer = 0;
  function countDown() {
    const lines = $('conditions').children;
    conditionList.forEach((c, i) => {
      if (!c.until) return;
      c.left = Math.max(0, (c.until - Date.now()) / 1000);
      const meta = lines[i] && lines[i].querySelector('.meta');
      const text = c.treated ? 'treated' : duration(c.left);
      if (meta && meta.textContent !== text) meta.textContent = text;
    });
  }
  function conditions(list) {
    conditionList = Array.isArray(list) ? list : (list && typeof list === 'object' ? Object.values(list) : []);
    for (const c of conditionList) if (c.counts && Number(c.left) > 0) c.until = Date.now() + Number(c.left) * 1000;
    const counts = conditionList.some((c) => c.until);
    if (counts && !countTimer) countTimer = setInterval(countDown, 1000);
    if (!counts && countTimer) { clearInterval(countTimer); countTimer = 0; }
    fetchIcons(conditionList.map((c) => c.icon));
    renderConditions();
  }

  /* Voice (orp-voice): how far you are heard, the radio, talking. Set only when it changed, never animated: every
     frame the page paints costs the engine CPU. */
  let voiceKey = 'hidden';
  function voice(v) {
    const shown = !!(v && v.shown);
    const key = shown ? [v.on, v.silenced, v.range, v.metres, v.talking, v.onRadio, v.radio].join('|') : 'hidden';
    if (key === voiceKey) return;
    voiceKey = key;
    const box = $('voice');
    box.hidden = !shown;
    if (!shown) return;
    const metres = Number(v.metres);
    $('voice-range').textContent = `${v.range || 'Normal'}${Number.isFinite(metres) && metres > 0 ? ` ${Math.round(metres)} m` : ''}`;
    $('voice-radio').textContent = v.radio || '';
    $('voice-radio').hidden = !v.radio;
    box.classList.toggle('off', v.on === false);
    box.classList.toggle('silenced', v.silenced === true);
    box.classList.toggle('on-radio', v.talking === true && v.onRadio === true);
    box.classList.toggle('talking', v.talking === true && v.onRadio !== true);
    box.title = v.silenced ? 'Silenced' : (v.on === false ? 'Microphone off: pause menu, Voice' : '');
  }

  function config(m) {
    for (const k of Object.keys(cfg)) if (m[k] !== undefined) cfg[k] = m[k];
    document.body.classList.toggle('vanilla', m.hideVanilla === false);
    layout();
  }

  function onMessage(m) {
    if (!m || typeof m !== 'object') return;
    if (m.type === 'day8:location') { location(m.location); return; }
    if (m.type === 'day8:stats') { stats(m.stats); return; }
    switch (m.action) {
      case 'config': config(m); break;
      case 'hud': update(m); show.money = true; layout(); break;
      case 'money': delta(m.account, m.delta); setValue(m.account, m.balance); break;
      case 'stats': stats(m.stats); break;
      case 'location': location(m.location); break;
      case 'conditions': conditions(m.list); break;
      case 'voice': voice(m.voice); break;
      case 'show': show.hud = true; layout(); break;
      case 'hide': show.hud = false; layout(); break;
    }
  }

  buildStrip();
  layout();
  window.addEventListener('message', (e) => onMessage(e.data));
  window.ORP_HUD = { onMessage };
  if (typeof GetParentResourceName === 'function') {
    fetch(`https://${GetParentResourceName()}/ready`, { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: '{}' }).catch(() => {});
    pollBlips();
    setInterval(pollBlips, 4000);
  }
})();
