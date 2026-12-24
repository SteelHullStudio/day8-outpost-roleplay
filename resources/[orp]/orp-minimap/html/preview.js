// Static preview with the ORP HUD beside the map. preview.html?conditions=2 lists two injuries in orp-hud.
(() => {
  document.body.style.cssText = 'background:#000 url(../../orp-hud/html/preview-bg.webp) center/cover no-repeat; min-height:100vh;';
  const hud = (m) => window.ORP_HUD.onMessage(m);
  const map = (m) => window.ORP_MINIMAP.onMessage(m);
  const n = Number(new URLSearchParams(location.search).get('conditions')) || 0;

  hud({ action: 'config', vitals: true, compass: true, money: true, temperature: true, clock: 24, unit: 'C', low: 0.25, hideVanilla: true });
  hud({ action: 'hud', job: '', duty: null, cash: 1240, bank: 48210, black: 0 });
  hud({ action: 'stats', stats: { health: 84, maxHealth: 100, stamina: 61, maxStamina: 100, food: 22, maxFood: 100, water: 70, maxWater: 100, temperature: 71 } });
  hud({ action: 'location', location: { heading: 300, biome: 'pine_forest', poi: 'Diersville Bank', day: 12, hour: 14, minute: 5 } });
  const list = [
    { label: 'Sprained Leg', kind: 'injury', left: 240 },
    { label: 'Infection', kind: 'illness', stage: 1, maxStage: 3, left: 900 },
    { label: 'Bleeding', kind: 'injury', treated: true },
  ].slice(0, n);
  hud({ action: 'conditions', list });

  // A made-up block around the player: houses with doors, a pond, trees, a crate
  const R = 28, S = R * 2 + 1, cx = 1204, cz = 873;
  const level = new Array(S * S).fill(0);
  const set = (dx, dz, v) => { const c = dx + R, r = dz + R; if (c >= 0 && c < S && r >= 0 && r < S) level[r * S + c] = v; };
  const house = (x0, z0, w, d, door) => {
    for (let x = x0; x < x0 + w; x++) { set(x, z0, 1); set(x, z0 + d - 1, 1); }
    for (let z = z0; z < z0 + d; z++) { set(x0, z, 1); set(x0 + w - 1, z, 1); }
    set(door[0], door[1], 2);
  };
  house(4, 3, 9, 7, [8, 3]);
  house(-14, 6, 7, 8, [-8, 9]);
  house(-6, -16, 12, 6, [0, -11]);
  for (let x = 14; x < 22; x++) for (let z = -12; z < -6; z++) if ((x - 18) ** 2 + (z + 9) ** 2 < 12) set(x, z, 3);
  for (let i = 0; i < 70; i++) set(((i * 37) % S) - R, ((i * 61) % S) - R, 4);
  set(6, 6, 5);
  for (let x = -R; x <= R; x++) set(x, -2, 0);
  const voxels = { cx, cz, size: S, radius: R, levels: [level], entities: [{ x: cx - 9, z: cz + 4, player: true }] };

  map({ action: 'config', width: 25, height: 20, offsetX: 0, offsetY: 0, followConditions: true, rotate: true, blips: true, waypoint: true, zoom: 1 });
  map({ action: 'conditions', count: n });
  map({ action: 'blips', blips: [{ x: cx + 10, z: cz - 12, color: [61, 134, 217] }, { x: cx - 16, z: cz + 14, color: [224, 178, 58] }] });
  map({ action: 'waypoint', waypoint: { x: cx + 300, z: cz + 120 } });
  map({ action: 'show' });

  let h = 300, step = 0;
  const tick = () => map({ action: 'tick', x: cx + 0.4, z: cz + 0.6, heading: h, voxels });
  tick();
  const spin = setInterval(() => {
    h = (h + 3) % 360;
    tick();
    hud({ action: 'location', location: { heading: h, biome: 'pine_forest', poi: 'Diersville Bank', day: 12, hour: 14, minute: 5 } });
    if (++step > 40) clearInterval(spin);
  }, 100);
})();
