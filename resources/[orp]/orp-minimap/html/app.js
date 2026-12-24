(() => {
  const $ = (id) => document.getElementById(id);
  const DIRS = ['N', 'NE', 'E', 'SE', 'S', 'SW', 'W', 'NW'];
  // GetRadarVoxels codes: 1 solid, 2 door, 3 water, 4 foliage, 5 container or workstation
  const CELL = { 1: '#3a3a3e', 2: '#c62b2f', 3: '#2c5f96', 4: '#24362a', 5: '#a98530' };
  const WAYPOINT_ICON = 'ui_game_symbol_map_waypoint_set';
  const cfg = { width: 25, height: 20, offsetX: 0, offsetY: 0, followConditions: true, rotate: true, blips: true, waypoint: true };
  const st = { x: 0, z: 0, heading: 0, zoom: 1, voxels: null, waypoint: null, blips: [], conditions: 0, shown: false };
  // blocks.js: the blocks around the player, from what changed
  const blocks = window.Day8Blocks.create(() => {
    if (typeof GetParentResourceName !== 'function') return;
    fetch(`https://${GetParentResourceName()}/blocks`, { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: '{}' }).catch(() => {});
  });
  const icons = {};
  const pending = new Set();

  const root = $('mm');
  const canvas = $('mm-canvas');
  const ctx = canvas.getContext('2d');
  let W = 0;
  let H = 0;

  function fitCanvas() {
    const r = canvas.getBoundingClientRect();
    const dpr = window.devicePixelRatio || 1;
    W = r.width;
    H = r.height;
    canvas.width = Math.max(1, Math.round(W * dpr));
    canvas.height = Math.max(1, Math.round(H * dpr));
    ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
  }

  // orp-hud lists conditions from 1.4vh + 7.6rem up, rows of 2.06rem + 2px with 0.25rem between
  function base() {
    const n = cfg.followConditions ? st.conditions : 0;
    if (n <= 0) return '';
    return `calc(7.6rem + ${n} * (2.06rem + 2px) + ${n - 1} * 0.25rem + var(--gap))`;
  }

  function layout() {
    root.style.setProperty('--w', `${cfg.width}vh`);
    root.style.setProperty('--h', `${cfg.height}vh`);
    root.style.setProperty('--x', `${cfg.offsetX}vh`);
    root.style.setProperty('--y', `${cfg.offsetY}vh`);
    const b = base();
    if (b) root.style.setProperty('--base', b);
    else root.style.removeProperty('--base');
    root.hidden = !st.shown;
    if (st.shown) { fitCanvas(); draw(); }
  }

  function header() {
    const deg = Math.round(((st.heading % 360) + 360) % 360) % 360;
    $('mm-card').textContent = DIRS[Math.round(deg / 45) % 8];
    $('mm-deg').textContent = `${String(deg).padStart(3, '0')}°`;
    const ex = Math.round(st.x);
    const nz = Math.round(st.z);
    $('mm-coords').textContent = `${Math.abs(ex)} ${ex >= 0 ? 'E' : 'W'} · ${Math.abs(nz)} ${nz >= 0 ? 'N' : 'S'}`;
    $('mm-zoom').textContent = `${st.zoom.toFixed(1)}×`;
  }

  // World x/z to canvas pixels; +x east, +z north
  function project(wx, wz, scale, rot) {
    let rx = (wx - st.x) * scale;
    let ry = -(wz - st.z) * scale;
    if (cfg.rotate) {
      const c = Math.cos(rot);
      const s = Math.sin(rot);
      [rx, ry] = [rx * c - ry * s, rx * s + ry * c];
    }
    return [W / 2 + rx, H / 2 + ry];
  }

  // Where the ray from the centre towards (px, py) leaves the map, inset by pad
  function toEdge(px, py, pad) {
    const dx = px - W / 2;
    const dy = py - H / 2;
    const t = Math.min(Math.abs((W / 2 - pad) / (dx || 1e-6)), Math.abs((H / 2 - pad) / (dy || 1e-6)));
    return t >= 1 ? [px, py] : [W / 2 + dx * t, H / 2 + dy * t];
  }

  function inside(px, py, pad) { return px >= pad && px <= W - pad && py >= pad && py <= H - pad; }

  function draw() {
    if (!W || !H) return;
    const scale = (W / 48) * st.zoom;
    const rot = (-st.heading * Math.PI) / 180;

    ctx.clearRect(0, 0, W, H);
    ctx.fillStyle = '#0c0d0f';
    ctx.fillRect(0, 0, W, H);

    ctx.save();
    ctx.translate(W / 2, H / 2);
    if (cfg.rotate) ctx.rotate(rot);

    // Grid every 8 blocks, fixed to the world
    const step = 8 * scale;
    const span = Math.hypot(W, H) / 2 + step;
    const ox = -(((st.x % 8) + 8) % 8) * scale;
    const oy = (((st.z % 8) + 8) % 8) * scale;
    ctx.strokeStyle = 'rgba(255, 255, 255, 0.035)';
    ctx.lineWidth = 1;
    ctx.beginPath();
    for (let g = -Math.ceil(span / step) * step; g <= span; g += step) {
      ctx.moveTo(ox + g, -span); ctx.lineTo(ox + g, span);
      ctx.moveTo(-span, oy + g); ctx.lineTo(span, oy + g);
    }
    ctx.stroke();

    // Terrain: one flat slice at foot height, index (dz + r) * size + (dx + r)
    const v = st.voxels;
    const level = v && Array.isArray(v.levels) ? v.levels[0] : null;
    if (Array.isArray(level)) {
      const size = Number(v.size) || 0;
      const r = Math.floor(size / 2);
      const cx = Number(v.cx) - r;
      const cz = Number(v.cz) - r;
      const px = scale + 0.6;
      for (let i = 0; i < level.length; i++) {
        const color = CELL[level[i]];
        if (!color) continue;
        const col = i % size;
        const row = (i - col) / size;
        ctx.fillStyle = color;
        ctx.fillRect((cx + col - st.x) * scale, -(cz + row + 1 - st.z) * scale, px, px);
      }
    }
    ctx.restore();

    // Blips (AddBlip on the server), as on the ORP compass
    if (cfg.blips) {
      for (const b of st.blips) {
        const bx = Number(b.x);
        const bz = Number(b.z);
        if (!Number.isFinite(bx) || !Number.isFinite(bz)) continue;
        if (st.waypoint && b.icon === WAYPOINT_ICON) continue;
        const [x, y] = project(bx, bz, scale, rot);
        if (!inside(x, y, 6)) continue;
        const img = b.icon && icons[b.icon];
        if (img && img.complete && img.naturalWidth) {
          ctx.drawImage(img, x - 7, y - 7, 14, 14);
        } else {
          ctx.fillStyle = ORPMinimapColors.blipColor(b.color, '#e7e7e7');
          ctx.strokeStyle = 'rgba(0, 0, 0, 0.7)';
          ctx.beginPath(); ctx.arc(x, y, 3.5, 0, Math.PI * 2); ctx.fill(); ctx.stroke();
        }
      }
    }

    // Players and hostiles near you (from the terrain scan)
    if (v && Array.isArray(v.entities)) {
      for (const e of v.entities) {
        const [x, y] = project(Number(e.x), Number(e.z), scale, rot);
        if (!inside(x, y, 3)) continue;
        ctx.fillStyle = e.player ? '#5bb860' : '#d93a3a';
        ctx.strokeStyle = 'rgba(0, 0, 0, 0.7)';
        ctx.beginPath(); ctx.arc(x, y, e.player ? 3.5 : 2.5, 0, Math.PI * 2); ctx.fill(); ctx.stroke();
      }
    }

    // orp-map waypoint, held at the edge when off the map
    if (cfg.waypoint && st.waypoint) {
      const [x, y] = toEdge(...project(st.waypoint.x, st.waypoint.z, scale, rot), 8);
      ctx.fillStyle = '#e2393d';
      ctx.strokeStyle = 'rgba(0, 0, 0, 0.75)';
      ctx.beginPath();
      ctx.moveTo(x, y - 6); ctx.lineTo(x + 5, y); ctx.lineTo(x, y + 6); ctx.lineTo(x - 5, y);
      ctx.closePath(); ctx.fill(); ctx.stroke();
    }

    // North on the rim
    const [nx, ny] = toEdge(...project(st.x, st.z + 10000, scale, rot), 9);
    ctx.font = '700 11px "ORP Condensed", sans-serif';
    ctx.textAlign = 'center';
    ctx.textBaseline = 'middle';
    ctx.fillStyle = 'rgba(0, 0, 0, 0.6)';
    ctx.beginPath(); ctx.arc(nx, ny, 7, 0, Math.PI * 2); ctx.fill();
    ctx.fillStyle = '#e2393d';
    ctx.fillText('N', nx, ny + 0.5);

    // You, in the centre
    ctx.save();
    ctx.translate(W / 2, H / 2);
    if (!cfg.rotate) ctx.rotate((st.heading * Math.PI) / 180);
    ctx.fillStyle = '#e7e7e7';
    ctx.strokeStyle = '#0c0d0f';
    ctx.lineWidth = 1.5;
    ctx.beginPath();
    ctx.moveTo(0, -7); ctx.lineTo(5, 5); ctx.lineTo(0, 2.2); ctx.lineTo(-5, 5);
    ctx.closePath(); ctx.stroke(); ctx.fill();
    ctx.restore();
  }

  // In parts (orp-icons.js): an icon too big for one answer stays missing, the others still come.
  function fetchIcons(names) {
    if (typeof GetParentResourceName !== 'function' || !window.ORPIcons) return;
    const missing = names.filter((n) => n && !(n in icons) && !pending.has(n));
    if (!missing.length) return;
    for (const n of missing) pending.add(n);
    window.ORPIcons.request(null, missing, (map) => {
      for (const n of Object.keys(map)) {
        pending.delete(n);
        if (!map[n]) { icons[n] = null; continue; }
        const img = new Image();
        img.onload = draw;
        img.src = map[n];
        icons[n] = img;
      }
    }).then(() => { for (const n of missing) pending.delete(n); });
  }

  function pollBlips() {
    if (!cfg.blips || typeof GetParentResourceName !== 'function') return;
    fetch(`https://${GetParentResourceName()}/__day8_blips`, { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: '{}' })
      .then((r) => r.json())
      .then((d) => {
        const list = Array.isArray(d && d.blips) ? d.blips : [];
        // nothing else draws for a player who stands still: an icon that came, went or moved is drawn from here
        const changed = JSON.stringify(list) !== JSON.stringify(st.blips);
        st.blips = list;
        fetchIcons([...new Set(st.blips.map((b) => b.icon).filter(Boolean))]);
        if (changed && st.shown) draw();
      })
      .catch(() => {});
  }

  // The place and the blocks may come as two messages in one frame: one drawing for both.
  let drawSoon = false;
  function drawNext() {
    if (drawSoon) return;
    drawSoon = true;
    requestAnimationFrame(() => { drawSoon = false; header(); draw(); });
  }

  function onMessage(m) {
    if (!m || typeof m !== 'object') return;
    if (m.type === 'day8:place') {   // from Day8 itself (SetNuiPlace)
      st.x = Number(m.x) || 0;
      st.z = Number(m.z) || 0;
      st.heading = Number(m.heading) || 0;
      if (st.shown) drawNext();
      return;
    }
    switch (m.action) {
      case 'config':
        for (const k of Object.keys(cfg)) if (m[k] !== undefined) cfg[k] = m[k];
        if (Number.isFinite(Number(m.zoom))) st.zoom = Number(m.zoom);
        header();
        layout();
        break;
      case 'tick':
        if (m.x !== undefined) {   // with SetNuiPlace the place does not come along
          st.x = Number(m.x) || 0;
          st.z = Number(m.z) || 0;
          st.heading = Number(m.heading) || 0;
        }
        if (m.blocks) st.voxels = blocks.take(m.blocks, m.number) || st.voxels;
        else blocks.check(m.number);
        if (m.voxels && typeof m.voxels === 'object') st.voxels = m.voxels;   // Day8Core before 0.7.232
        if (m.x === undefined) { drawNext(); break; }
        header();
        draw();
        break;
      case 'zoom':
        st.zoom = Number(m.zoom) || 1;
        header();
        draw();
        break;
      case 'waypoint':
        st.waypoint = m.waypoint && Number.isFinite(Number(m.waypoint.x)) ? { x: Number(m.waypoint.x), z: Number(m.waypoint.z) } : null;
        draw();
        break;
      case 'blips':
        st.blips = Array.isArray(m.blips) ? m.blips : [];
        draw();
        break;
      case 'conditions': st.conditions = Number(m.count) || 0; layout(); break;
      case 'show': st.shown = true; layout(); break;
      case 'hide': st.shown = false; layout(); break;
    }
  }

  window.addEventListener('message', (e) => onMessage(e.data));
  window.addEventListener('resize', () => { if (st.shown) { fitCanvas(); draw(); } });
  window.ORP_MINIMAP = { onMessage };
  if (typeof GetParentResourceName === 'function') {
    fetch(`https://${GetParentResourceName()}/ready`, { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: '{}' }).catch(() => {});
    pollBlips();
    setInterval(pollBlips, 4000);
  }
})();
