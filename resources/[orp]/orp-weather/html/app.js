(() => {
  const $ = (id) => document.getElementById(id);
  const DIRS = ['N', 'NE', 'E', 'SE', 'S', 'SW', 'W', 'NW'];
  const LABELS = {
    none: 'Clear', rain: 'Rain', storm: 'Thunderstorm', snow: 'Snowfall', blizzard: 'Blizzard',
    hail: 'Hailstorm', acid: 'Acid Rain', ashfall: 'Ashfall', sandstorm: 'Sandstorm',
    fog: 'Fog', cloudy: 'Overcast',
  };
  const CLOUD = '<path d="M7 18h10a4 4 0 0 0 .6-7.95A6 6 0 0 0 6.2 9.1 4.5 4.5 0 0 0 7 18z"/>';
  const ICONS = {
    none: ['#e0b23a', '<circle cx="12" cy="12" r="4"/><path d="M12 2v2M12 20v2M4.9 4.9l1.4 1.4M17.7 17.7l1.4 1.4M2 12h2M20 12h2M4.9 19.1l1.4-1.4M17.7 6.3l1.4-1.4"/>'],
    cloudy: ['#a2a2a2', CLOUD],
    fog: ['#a2a2a2', '<path d="M4 9h16M3 13h18M5 17h14"/>'],
    rain: ['#3d86d9', '<path d="M7 14h10a4 4 0 0 0 .6-7.95A6 6 0 0 0 6.2 5.1 4.5 4.5 0 0 0 7 14z"/><path d="M8 17l-1 3M12 17l-1 3M16 17l-1 3"/>'],
    storm: ['#e0b23a', '<path d="M7 14h10a4 4 0 0 0 .6-7.95A6 6 0 0 0 6.2 5.1 4.5 4.5 0 0 0 7 14z"/><path d="M12.5 14l-2 4h3l-2 4"/>'],
    snow: ['#cfe3f5', '<path d="M12 2v20M4 7l16 10M4 17L20 7"/>'],
    ash: ['#a2a2a2', '<path d="M7 14h10a4 4 0 0 0 .6-7.95A6 6 0 0 0 6.2 5.1 4.5 4.5 0 0 0 7 14z"/><path d="M8 18h.01M12 20h.01M16 18h.01"/>'],
    sand: ['#d9a35a', '<path d="M3 8h11a3 3 0 1 0-3-3M3 12h15a3 3 0 1 1-3 3M3 16h7"/>'],
  };
  const ICON_OF = { blizzard: 'snow', hail: 'storm', acid: 'rain', ashfall: 'ash', sandstorm: 'sand' };
  const PHENOMENA = { aurora: 'Aurora', rainbow: 'Rainbow', mirage: 'Mirage' };
  const cfg = { anchor: 'compass', offsetX: 0, offsetY: 0, unit: 'C', wind: 'm/s', shelter: true, events: true };
  const show = { ready: false, data: false };
  let lastIcon = null;

  function layout() {
    const el = $('wx');
    el.classList.toggle('top', cfg.anchor === 'top');
    el.style.setProperty('--x', `${cfg.offsetX}vh`);
    el.style.setProperty('--y', `${cfg.offsetY}vh`);
    el.hidden = !(show.ready && show.data);
  }

  function condition(m) {
    let key = LABELS[m.precip] ? m.precip : 'none';
    if (key === 'none' && Number(m.fog) >= 0.6) key = 'fog';
    else if (key === 'none' && Number(m.cloud) >= 0.7) key = 'cloudy';
    return key;
  }

  function temperature(f) {
    const node = $('wx-temp');
    if (!Number.isFinite(f)) { node.textContent = ''; return; }
    const v = cfg.unit === 'F' ? f : (f - 32) * 5 / 9;
    node.textContent = `${Math.round(v)}°${cfg.unit === 'F' ? 'F' : 'C'}`;
    node.classList.toggle('cold', f < 45);
    node.classList.toggle('hot', f > 95);
  }

  function wind(speed, dir) {
    const node = $('wx-wind');
    const on = Boolean(cfg.wind) && Number.isFinite(speed);
    node.hidden = !on;
    $('wx-wind-sep').hidden = !on;
    if (!on) return;
    let v = speed;
    let unit = 'm/s';
    if (cfg.wind === 'km/h') { v = speed * 3.6; unit = 'km/h'; }
    else if (cfg.wind === 'mph') { v = speed * 2.237; unit = 'mph'; }
    const d = DIRS[Math.round((((dir % 360) + 360) % 360) / 45) % 8];
    node.textContent = `${v < 10 ? v.toFixed(1) : Math.round(v)} ${unit} ${d}`;
  }

  function weather(m) {
    const key = condition(m);
    const icon = ICON_OF[key] || key;
    if (icon !== lastIcon) {
      const [color, svg] = ICONS[icon] || ICONS.none;
      $('wx-icon').style.setProperty('--c', color);
      $('wx-icon').innerHTML = `<svg viewBox="0 0 24 24">${svg}</svg>`;
      lastIcon = icon;
    }
    const extra = Object.keys(PHENOMENA).filter((k) => m.phenomena && m.phenomena[k]).map((k) => PHENOMENA[k]);
    $('wx-cond').textContent = [LABELS[key], ...extra].join(' · ');
    temperature(Number(m.temp));
    wind(Number(m.wind), Number(m.windDir) || 0);

    $('wx-shelter').hidden = !cfg.shelter;
    $('wx-shelter-sep').hidden = !cfg.shelter;
    $('wx-shelter').textContent = m.sheltered ? 'Sheltered' : 'Exposed';
    $('wx-shelter').classList.toggle('on', Boolean(m.sheltered));

    const ev = cfg.events && m.event && m.event.kind;
    $('wx-alert').hidden = !ev;
    if (ev) {
      const left = Number(m.event.left);
      const time = Number.isFinite(left) && left > 0 ? ` · ${left >= 60 ? `${Math.floor(left / 60)} min` : `${Math.round(left)} s`}` : '';
      $('wx-alert-text').textContent = `${String(m.event.kind).replace(/_/g, ' ')}${time}`;
    }
    show.data = true;
    layout();
  }

  function onMessage(m) {
    if (!m || typeof m !== 'object') return;
    switch (m.action) {
      case 'config':
        for (const k of Object.keys(cfg)) if (m[k] !== undefined) cfg[k] = m[k];
        layout();
        break;
      case 'weather': weather(m); break;
      case 'show': show.ready = true; layout(); break;
      case 'hide': show.ready = false; layout(); break;
    }
  }

  window.addEventListener('message', (e) => onMessage(e.data));
  window.ORP_WEATHER = { onMessage };
  if (typeof GetParentResourceName === 'function') {
    fetch(`https://${GetParentResourceName()}/ready`, { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: '{}' }).catch(() => {});
  }
})();
