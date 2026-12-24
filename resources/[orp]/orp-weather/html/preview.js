// Static preview with the ORP HUD around the weather line. preview.html?event=1 adds a d8-weather event.
(() => {
  document.body.style.cssText = 'background:#000 url(../../orp-hud/html/preview-bg.webp) center/cover no-repeat; min-height:100vh;';
  const hud = (m) => window.ORP_HUD.onMessage(m);
  const wx = (m) => window.ORP_WEATHER.onMessage(m);
  const event = new URLSearchParams(location.search).has('event');

  hud({ action: 'config', vitals: true, compass: true, money: true, temperature: true, clock: 24, unit: 'C', low: 0.25, hideVanilla: true });
  hud({ action: 'hud', job: '', duty: null, cash: 1240, bank: 48210, black: 0 });
  hud({ action: 'stats', stats: { health: 84, maxHealth: 100, stamina: 61, maxStamina: 100, food: 22, maxFood: 100, water: 70, maxWater: 100, temperature: 71 } });
  hud({ action: 'location', location: { heading: 300, biome: 'snow', poi: 'Diersville Bank', day: 12, hour: 14, minute: 5 } });

  wx({ action: 'config', anchor: 'compass', offsetX: 0, offsetY: 0, unit: 'C', wind: 'm/s', shelter: true, events: true });
  wx({ action: 'show' });
  wx({ action: 'weather', precip: 'snow', fog: 0.3, cloud: 0.78, temp: 29, wind: 0.7, windDir: 225, sheltered: true, phenomena: {}, event: event ? { kind: 'blizzard_front', left: 340 } : false });
})();
