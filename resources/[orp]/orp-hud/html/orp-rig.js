/* orp-ui: the wear and tear on the main window's device (tape, a sticker, dried blood, the serial label).
   It draws in a layer above the page that follows the window, so the page's own layout never changes and the
   window's overflow never cuts it off. Every resource gets its own fixed arrangement (from its name). */
(function () {
  'use strict';
  if (window.__orpRig) return;
  window.__orpRig = true;

  const res = (typeof GetParentResourceName === 'function' && GetParentResourceName()) || 'orp';
  let seed = 0;
  for (const ch of res) seed = (seed * 31 + ch.charCodeAt(0)) >>> 0;
  const rnd = () => { seed = (seed * 1664525 + 1013904223) >>> 0; return seed / 4294967296; };
  const pick = (a) => a[Math.floor(rnd() * a.length)];

  const style = document.createElement('style');
  style.textContent = `
    .orp-wear { position: fixed; left: 0; top: 0; pointer-events: none; z-index: 2147483000; display: none; }
    .orp-wear > * { position: absolute; }
    .orp-wear .tape { background: url("tape.png") center / 100% 100%; filter: drop-shadow(0 3px 3px rgba(0,0,0,.55)) brightness(.92); }
    .orp-wear .blood { background: url("blood.png") center / contain no-repeat; opacity: .88; }
    .orp-wear .sticker { padding: .45rem .7rem .4rem; background: #d8cfb6; color: #2a2620; font: 700 .62rem/1.25 var(--orp-mono, monospace);
      letter-spacing: .08em; text-transform: uppercase; box-shadow: 0 2px 3px rgba(0,0,0,.5);
      clip-path: polygon(0 0, 100% 0, 100% 74%, 86% 100%, 0 100%); }
    .orp-wear .sticker b { display: block; font-size: .85rem; letter-spacing: .03em; }
    .orp-wear .serial { font: 600 .62rem var(--orp-mono, monospace); letter-spacing: .32em; color: #4c4a45; text-shadow: 0 1px 0 rgba(255,255,255,.06); white-space: nowrap; }
  `;
  document.head.appendChild(style);

  const stickers = [
    ['Property of', 'Outpost council', 'do not remove'],
    ['Checked', 'Depot 4 · stores', 'return after shift'],
    ['Field unit', 'Signal corps', 'not for trade'],
  ];
  const serial = 'ORP-T' + (1 + Math.floor(rnd() * 9)) + ' · ' + res.replace(/^orp-/, '').toUpperCase() + ' · SN ' +
    String(Math.floor(rnd() * 9000) + 1000) + '-' + String(Math.floor(rnd() * 90) + 10);

  // one arrangement per resource: where the tape, the sticker and the blood go (fractions of the window)
  const plan = {
    tapeA: { corner: pick(['tl', 'tr']), angle: 30 + rnd() * 20 },
    tapeB: { side: pick(['r', 'l', 'b']), at: 0.55 + rnd() * 0.3 },
    sticker: { at: 0.55 + rnd() * 0.25, tilt: -4 + rnd() * 8, text: pick(stickers) },
    blood: rnd() < 0.75 ? { corner: pick(['bl', 'br']), tilt: -14 + rnd() * 20 } : null,
  };

  const rigs = new Map();   // element -> layer

  function build(el) {
    const layer = document.createElement('div');
    layer.className = 'orp-wear';
    const a = document.createElement('i'); a.className = 'tape';
    const b = document.createElement('i'); b.className = 'tape';
    const st = document.createElement('div'); st.className = 'sticker';
    st.innerHTML = plan.sticker.text[0] + '<b>' + plan.sticker.text[1] + '</b>' + plan.sticker.text[2];
    const se = document.createElement('div'); se.className = 'serial'; se.textContent = serial;
    layer.append(a, b, st, se);
    let bl = null;
    if (plan.blood) { bl = document.createElement('i'); bl.className = 'blood'; layer.prepend(bl); }
    document.body.appendChild(layer);
    return { layer, a, b, st, se, bl, w: -1, h: -1 };
  }

  function place(r, rect) {
    const L = r.layer;
    L.style.transform = `translate(${rect.left}px, ${rect.top}px)`;
    if (r.w === rect.width && r.h === rect.height) return;
    r.w = rect.width; r.h = rect.height;
    L.style.width = rect.width + 'px'; L.style.height = rect.height + 'px';
    const W = rect.width, H = rect.height, rem = parseFloat(getComputedStyle(document.documentElement).fontSize) || 16;
    const bez = 1.5 * rem;
    // tape A across a top corner
    const ta = Math.min(220, W * 0.18), th = ta * 0.26;
    const left = plan.tapeA.corner === 'tl';
    Object.assign(r.a.style, { width: ta + 'px', height: th + 'px', top: (-th * 0.55) + 'px',
      left: left ? (-ta * 0.5) + 'px' : (W - ta * 0.5) + 'px',
      transform: `rotate(${left ? -plan.tapeA.angle : plan.tapeA.angle}deg)` });
    // tape B on the bezel of one side
    const tb = Math.min(170, W * 0.14), tbh = tb * 0.3;
    if (plan.tapeB.side === 'b') Object.assign(r.b.style, { width: tb + 'px', height: tbh + 'px', left: (W * plan.tapeB.at - tb / 2) + 'px', top: (H - bez * 0.8) + 'px', transform: 'rotate(4deg)' });
    else Object.assign(r.b.style, { width: tb + 'px', height: tbh + 'px', top: (H * plan.tapeB.at) + 'px',
      left: plan.tapeB.side === 'r' ? (W - tb / 2 - bez * 0.3) + 'px' : (-tb / 2 + bez * 0.3) + 'px', transform: 'rotate(86deg)' });
    // the sticker sits on the bottom bezel, half over the edge
    Object.assign(r.st.style, { left: (W * plan.sticker.at) + 'px', top: (H - bez * 0.9) + 'px', transform: `rotate(${plan.sticker.tilt}deg)` });
    r.st.style.display = W < 520 ? 'none' : '';
    Object.assign(r.se.style, { left: (bez * 2.6) + 'px', top: (H - bez * 0.72) + 'px' });
    if (r.bl) r.bl.style.display = W < 480 ? 'none' : '';
    if (r.bl) {
      const bw = Math.min(340, W * 0.26), bh = bw * 0.7;
      Object.assign(r.bl.style, { width: bw + 'px', height: bh + 'px', top: (H - bh * 0.55) + 'px',
        left: plan.blood.corner === 'bl' ? (-bw * 0.12) + 'px' : (W - bw * 0.88) + 'px', transform: `rotate(${plan.blood.tilt}deg)` });
    }
  }

  function visible(el) {
    if (!el.isConnected || el.offsetParent === null && getComputedStyle(el).position !== 'fixed') return false;
    const cs = getComputedStyle(el);
    return cs.visibility !== 'hidden' && cs.display !== 'none' && parseFloat(cs.opacity) > 0.05;
  }

  function tick() {
    for (const el of document.querySelectorAll('main.orp-panel, .orp-rig')) {
      if (el.classList.contains('orp-rig-off')) continue;
      if (!rigs.has(el)) { rigs.set(el, build(el)); sizes.observe(el); }
    }
    for (const [el, r] of rigs) {
      if (!el.isConnected) { sizes.unobserve(el); r.layer.remove(); rigs.delete(el); continue; }
      const rect = el.getBoundingClientRect();
      const show = visible(el) && rect.width > 200 && rect.height > 160;
      r.layer.style.display = show ? 'block' : 'none';
      if (show) place(r, rect);
    }
  }

  // No loop per frame: the layers are placed again only when something can have moved a window - a change in the
  // page (an element added or removed, a class or style changed), a resize, a scroll, or a CSS transition or
  // animation (followed frame by frame while it runs). With nothing changing, the page does no work and paints nothing.
  let queued = false, until = 0, moving = 0, quietSince = 0;
  function frame(now) {
    queued = false;
    tick();
    if (moving > 0 && now - quietSince > 3000) moving = 0;   // a transition that never reported its end
    if (moving > 0 || now < until) { queued = true; requestAnimationFrame(frame); }
  }
  function wake(ms) {
    until = Math.max(until, performance.now() + (ms || 0));
    if (!queued) { queued = true; requestAnimationFrame(frame); }
  }
  const ours = (n) => n.nodeType === 1 && (n.classList.contains('orp-wear') || n.closest && n.closest('.orp-wear'));
  const changes = new MutationObserver((list) => {
    for (const m of list) {
      if (ours(m.target)) continue;
      if (m.type === 'childList' && [...m.addedNodes, ...m.removedNodes].every(ours)) continue;
      wake(50);   // the next frames, while the layout settles
      return;
    }
  });
  const sizes = new ResizeObserver(() => wake());
  const motion = (e) => { if (ours(e.target)) return; moving++; quietSince = performance.now(); wake(); };
  const rest = (e) => { if (ours(e.target)) return; if (moving > 0) moving--; quietSince = performance.now(); wake(50); };
  function start() {
    changes.observe(document.documentElement, { childList: true, subtree: true, attributes: true, attributeFilter: ['class', 'style', 'hidden', 'open'] });
    window.addEventListener('resize', () => wake(50));
    document.addEventListener('scroll', () => wake(), true);
    document.addEventListener('transitionrun', motion, true);
    document.addEventListener('transitionend', rest, true);
    document.addEventListener('transitioncancel', rest, true);
    document.addEventListener('animationstart', (e) => { if (!ours(e.target)) wake(1500); }, true);
    document.addEventListener('animationend', (e) => { if (!ours(e.target)) wake(50); }, true);
    wake(50);
  }
  if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', start);
  else start();
})();
