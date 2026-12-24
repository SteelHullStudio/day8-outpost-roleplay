// orp-minimap: the colour of a blip's dot when its icon does not load (also loaded by tests/colors_test.js with node).
(function (root) {
  // Day8 gives blip colours as [r, g, b] from 0 to 1. AddBlip may have had them from 0 to 255, or as { r, g, b };
  // a CSS colour passes through. Without a colour: the fallback.
  function blipColor(c, fallback) {
    if (c && typeof c === 'object' && !Array.isArray(c)) c = [c.r, c.g, c.b];
    if (Array.isArray(c) && c.length >= 3) {
      const rgb = c.slice(0, 3).map(Number);
      if (rgb.every(Number.isFinite)) {
        const k = rgb.some((v) => v > 1) ? 1 : 255;
        return `rgb(${rgb.map((v) => Math.max(0, Math.min(255, Math.round(v * k)))).join(',')})`;
      }
    }
    if (typeof c === 'string' && c !== '') return c;
    return fallback;
  }

  const api = { blipColor };
  if (typeof module !== 'undefined' && module.exports) module.exports = api;
  else root.ORPMinimapColors = api;
})(typeof window !== 'undefined' ? window : this);
