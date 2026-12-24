(() => {
  const resource = typeof GetParentResourceName === 'function' ? GetParentResourceName() : 'orp-casino';
  const $ = (id) => document.getElementById(id);

  const root = $('root');
  const stage = $('stage');
  const toastBar = $('toastBar');
  const railWins = $('railWins');
  const cashierModal = $('cashierModal');

  const WHEEL_ORDER = [
    0, 32, 15, 19, 4, 21, 2, 25, 17, 34, 6, 27, 13, 36, 11, 30, 8, 23, 10,
    5, 24, 16, 33, 1, 20, 14, 31, 9, 22, 18, 29, 7, 28, 12, 35, 3, 26,
  ];
  const RED_NUMS = new Set([1, 3, 5, 7, 9, 12, 14, 16, 18, 19, 21, 23, 25, 27, 30, 32, 34, 36]);

  const SUIT_SYMBOL = { S: '\u2660', H: '\u2665', D: '\u2666', C: '\u2663' };
  const RED_SUITS = new Set(['H', 'D']);

  const SLOT_META = {
    vault: { label: 'Outpost Vault', mult: 'JACKPOT' },
    wild: { label: 'Rad Wild', mult: '50x' },
    duke: { label: 'Duke Coin', mult: '25x' },
    wrench: { label: 'Salvage Wrench', mult: '15x' },
    scatter: { label: 'Supply Drop', mult: '12x + FS' },
    medkit: { label: 'First Aid Kit', mult: '10x' },
    ammo: { label: '7.62 Ammo', mult: '6x' },
    scrap: { label: 'Scrap Metal', mult: '4x' },
  };

  const POKER_ROWS = [
    ['royal_flush', 'Royal Flush'],
    ['straight_flush', 'Straight Flush'],
    ['four_of_a_kind', 'Four of a Kind'],
    ['full_house', 'Full House'],
    ['flush', 'Flush'],
    ['straight', 'Straight'],
    ['three_of_a_kind', 'Three of a Kind'],
    ['two_pair', 'Two Pair'],
    ['jacks_or_better', 'Jacks or Better'],
  ];

  const DIE_PIPS = {
    1: [4],
    2: [0, 8],
    3: [0, 4, 8],
    4: [0, 2, 6, 8],
    5: [0, 2, 4, 6, 8],
    6: [0, 2, 3, 5, 6, 8],
  };

  let state = null;
  let currentTab = 'lobby';
  let muted = false;
  let toastTimer = null;

  let cashierMode = 'buy';
  let cashierAcct = 'cash';

  let bjBet = 100;
  let slotsBet = 50;
  let slotsReels = ['vault', 'wild', 'duke'];
  let slotsSpinning = false;
  let slotsLastMsg = 'Spin the reels to chase the shared progressive jackpot!';
  let pokerBet = 50;
  let pokerHolds = [false, false, false, false, false];
  let crapsBet = 50;
  let crapsRolling = false;
  let vaultBet = 100;

  let roulChip = 50;
  let roulBets = [];
  let roulLastBets = [];
  let roulRotation = 0;
  let roulSpinning = false;
  let roulLastResult = null;

  const Sfx = (() => {
    let ctx = null;
    function getCtx() {
      if (muted) return null;
      if (!ctx) {
        const AC = window.AudioContext || window.webkitAudioContext;
        if (!AC) return null;
        try { ctx = new AC(); } catch (_) { return null; }
      }
      if (ctx.state === 'suspended') ctx.resume().catch(() => {});
      return ctx;
    }
    function tone(freq, dur, type, vol, delay) {
      const c = getCtx();
      if (!c) return;
      const now = c.currentTime + (delay || 0);
      const osc = c.createOscillator();
      const gain = c.createGain();
      osc.type = type || 'triangle';
      osc.frequency.setValueAtTime(freq, now);
      gain.gain.setValueAtTime(vol || 0.05, now);
      gain.gain.exponentialRampToValueAtTime(0.0001, now + dur);
      osc.connect(gain);
      gain.connect(c.destination);
      osc.start(now);
      osc.stop(now + dur);
    }
    return {
      click: () => tone(520, 0.04, 'square', 0.025),
      chip: () => { tone(980, 0.045, 'triangle', 0.04); tone(1420, 0.035, 'sine', 0.03, 0.03); },
      card: () => tone(310, 0.055, 'sawtooth', 0.02),
      spin: () => { tone(260, 0.08, 'triangle', 0.03); tone(340, 0.08, 'triangle', 0.03, 0.07); },
      win: () => { tone(523, 0.11, 'triangle', 0.05); tone(659, 0.11, 'triangle', 0.05, 0.09); tone(784, 0.18, 'triangle', 0.05, 0.18); },
      bigwin: () => {
        [523, 659, 784, 1046].forEach((f, i) => tone(f, 0.16, 'triangle', 0.06, i * 0.09));
      },
      lose: () => { tone(220, 0.14, 'sawtooth', 0.035); tone(165, 0.18, 'sawtooth', 0.035, 0.12); },
    };
  })();

  const post = (name, data) => fetch(`https://${resource}/${name}`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(data || {}),
  }).catch(() => {});

  // one request per game (and one at the cashier) until its answer is back: a double click must not hit, pick or buy
  // twice; an answer that never comes frees it after 5 seconds
  const pending = {};
  const busy = (key) => {
    if (pending[key]) return true;
    pending[key] = setTimeout(() => { pending[key] = null; }, 5000);
    return false;
  };
  const done = (key) => {
    if (pending[key]) clearTimeout(pending[key]);
    pending[key] = null;
  };
  const sendGame = (game, subAction, data) => {
    if (busy(game)) return false;
    post('gameAction', { game, subAction, data: data || {} });
    return true;
  };
  const arr = (v) => (Array.isArray(v) ? v : (v && typeof v === 'object' ? Object.values(v) : []));
  const numFmt = (n) => Math.floor(Number(n) || 0).toLocaleString('en-US');
  const moneyFmt = (n) => `${(state && state.currency) || '$'}${numFmt(n)}`;

  function el(tag, props, children) {
    const node = document.createElement(tag);
    Object.entries(props || {}).forEach(([k, v]) => {
      if (v === undefined || v === null) return;
      if (k === 'class') node.className = v;
      else if (k === 'text') node.textContent = v;
      else if (k === 'html') node.innerHTML = v;
      else if (k.startsWith('on')) node[k] = v;
      else if (k === 'disabled') node.disabled = Boolean(v);
      else node.setAttribute(k, String(v));
    });
    (children || []).forEach((c) => {
      if (c) node.appendChild(typeof c === 'string' ? document.createTextNode(c) : c);
    });
    return node;
  }

  function showToast(msg, ok) {
    if (!msg) return;
    toastBar.textContent = msg;
    toastBar.className = `toast-bar ${ok === false ? 'err' : 'ok'}`;
    toastBar.hidden = false;
    if (toastTimer) clearTimeout(toastTimer);
    toastTimer = setTimeout(() => { toastBar.hidden = true; }, 4200);
  }

  function updateHeader() {
    if (!state) return;
    $('casinoTitle').textContent = (state.casinoName || 'Outpost Grand Casino').toUpperCase();
    $('jackpotVal').textContent = `${numFmt(state.jackpot)} CHIPS`;
    const b = state.balances || {};
    $('balChips').textContent = numFmt(b.chips);
    $('balCash').textContent = moneyFmt(b.cash);
    $('balBank').textContent = moneyFmt(b.bank);
    renderRecentWins();
  }

  function renderRecentWins() {
    railWins.innerHTML = '';
    const wins = arr(state && state.recentWins);
    if (wins.length === 0) {
      railWins.appendChild(el('div', { class: 'orp-hint', text: 'No big wins recorded yet.' }));
      return;
    }
    wins.slice(0, 12).forEach((w) => {
      railWins.appendChild(el('div', { class: `win-row ${w.jackpot ? 'is-jp' : ''}` }, [
        el('div', { class: 'win-row-top' }, [
          el('span', { text: w.player || 'Player' }),
          el('span', { class: 'win-row-amt', text: `+${numFmt(w.payout)}` }),
        ]),
        el('div', { class: 'win-row-sub', text: `${w.game || 'Casino'} • ${w.label || 'Win'} (${w.time || ''})` }),
      ]));
    });
  }

  function setTab(tab) {
    currentTab = tab || 'lobby';
    document.querySelectorAll('#navMenu button').forEach((b) => {
      b.setAttribute('aria-pressed', String(b.dataset.tab === currentTab));
    });
    renderStage();
  }

  function renderCard(card, opts) {
    const o = opts || {};
    if (!card || card.hidden) {
      return el('div', { class: 'card-tile back' }, [el('span', { text: 'ORP' })]);
    }
    const isRed = RED_SUITS.has(card.s);
    const sym = SUIT_SYMBOL[card.s] || '?';
    const cls = `card-tile ${isRed ? 'red' : ''} ${o.clickable ? 'clickable' : ''} ${o.held ? 'held' : ''}`;
    const children = [];
    if (o.held) children.push(el('span', { class: 'hold-tag', text: 'HOLD' }));
    children.push(el('div', { class: 'c-corner', text: `${card.r}${sym}` }));
    children.push(el('div', { class: 'c-center', text: sym }));
    children.push(el('div', { class: 'c-corner', style: 'text-align:right', text: `${card.r}${sym}` }));
    return el('div', { class: cls, onclick: o.onclick }, children);
  }

  function slotSvg(id) {
    const map = {
      vault: '<svg class="reel-icon" viewBox="0 0 64 64"><rect x="8" y="8" width="48" height="48" rx="6" fill="#2c2416" stroke="#e0b23a" stroke-width="4"/><circle cx="32" cy="32" r="14" fill="none" stroke="#e0b23a" stroke-width="3"/><line x1="32" y1="18" x2="32" y2="46" stroke="#e0b23a" stroke-width="3"/><line x1="18" y1="32" x2="46" y2="32" stroke="#e0b23a" stroke-width="3"/><circle cx="32" cy="32" r="4" fill="#fff3c4"/></svg>',
      wild: '<svg class="reel-icon" viewBox="0 0 64 64"><circle cx="32" cy="32" r="24" fill="#2b1e10" stroke="#e3561a" stroke-width="4"/><polygon points="32,12 38,28 54,28 41,38 46,52 32,43 18,52 23,38 10,28 26,28" fill="#e0b23a"/></svg>',
      scatter: '<svg class="reel-icon" viewBox="0 0 64 64"><path d="M12 24 C16 10, 48 10, 52 24 Z" fill="#c62b2f" stroke="#e7e7e7" stroke-width="2"/><line x1="16" y1="24" x2="26" y2="38" stroke="#a2a2a2" stroke-width="2"/><line x1="48" y1="24" x2="38" y2="38" stroke="#a2a2a2" stroke-width="2"/><rect x="22" y="38" width="20" height="16" rx="2" fill="#3d86d9" stroke="#e7e7e7" stroke-width="2"/></svg>',
      duke: '<svg class="reel-icon" viewBox="0 0 64 64"><circle cx="32" cy="32" r="23" fill="#d4a12a" stroke="#fff3c4" stroke-width="3"/><circle cx="32" cy="32" r="16" fill="none" stroke="#6b4e0d" stroke-width="2"/><text x="32" y="39" text-anchor="middle" font-size="22" font-weight="700" fill="#2b1e06">D</text></svg>',
      wrench: '<svg class="reel-icon" viewBox="0 0 64 64"><path d="M44 12 a10 10 0 0 0 -12 12 L14 42 a5 5 0 0 0 7 7 L39 31 a10 10 0 0 0 12 -12 l-6 6 -6 -6 6 -7 z" fill="#b8c2cc" stroke="#454d54" stroke-width="2"/></svg>',
      medkit: '<svg class="reel-icon" viewBox="0 0 64 64"><rect x="10" y="16" width="44" height="36" rx="4" fill="#e7e7e7" stroke="#c62b2f" stroke-width="3"/><rect x="24" y="10" width="16" height="6" rx="2" fill="#c62b2f"/><rect x="28" y="24" width="8" height="20" fill="#c62b2f"/><rect x="22" y="30" width="20" height="8" fill="#c62b2f"/></svg>',
      ammo: '<svg class="reel-icon" viewBox="0 0 64 64"><rect x="12" y="20" width="40" height="30" rx="3" fill="#3b4d32" stroke="#8aa876" stroke-width="3"/><rect x="18" y="14" width="28" height="6" fill="#556b47"/><rect x="20" y="28" width="24" height="14" fill="#d4a12a"/></svg>',
      scrap: '<svg class="reel-icon" viewBox="0 0 64 64"><polygon points="16,48 24,16 48,22 44,50" fill="#6f757a" stroke="#a2a8ad" stroke-width="3"/><circle cx="32" cy="34" r="6" fill="#1a1a1c"/></svg>',
    };
    return map[id] || map.scrap;
  }

  function renderLobby() {
    const frag = document.createDocumentFragment();
    const b = state.balances || {};

    frag.appendChild(el('div', { class: 'lobby-hero' }, [
      el('div', { class: 'card-box' }, [
        el('div', { class: 'orp-eyebrow', text: `Welcome, ${state.playerName || 'Guest'}` }),
        el('h2', { class: 'orp-title', text: state.casinoName || 'Outpost Grand Casino' }),
        el('p', { class: 'orp-subtitle', text: 'All six games run 100% server-authoritative. Buy chips at the cashier with Cash or Bank, and cash out anytime.' }),
        el('div', { style: 'display:flex;gap:0.5rem;margin-top:0.8rem' }, [
          el('button', { class: 'orp-btn orp-btn-solid btn-sm', type: 'button', text: 'Open Cashier', onclick: () => openCashier('buy') }),
          el('button', { class: 'orp-btn orp-btn-primary btn-sm', type: 'button', text: 'Cash Out Chips', onclick: () => openCashier('cashout') }),
        ]),
      ]),
      el('div', { class: 'card-box', style: 'border-top:2px solid var(--orp-warn)' }, [
        el('div', { class: 'orp-eyebrow', text: 'Shared Server Progressive Jackpot' }),
        el('div', { style: 'font-size:2rem;font-weight:700;color:var(--orp-warn);margin:0.25rem 0;font-variant-numeric:tabular-nums', text: `${numFmt(state.jackpot)} CHIPS` }),
        el('div', { class: 'orp-hint', text: 'Grows on every Outpost Slots spin and Vault run. Win 100% on Triple Vault (Slots) or 15% bonus share on a 5-Tumbler Vault crack.' }),
        el('div', { style: 'margin-top:0.55rem;font-size:max(12px, 0.88rem);color:var(--orp-muted)', text: `Your Chips: ${numFmt(b.chips)} | Rate: ${moneyFmt(state.chipRate)} / chip` }),
      ]),
    ]));

    const cards = [
      { tab: 'blackjack', title: 'Blackjack', tag: '6-Deck • 3:2', desc: 'Hit, Stand, Double Down, and Split against a dealer standing on all 17s.' },
      { tab: 'roulette', title: 'European Roulette', tag: 'Single Zero • 35:1', desc: 'Multi-bet board supporting Straight, Split, Street, Corner, Dozens, Columns & Outside.' },
      { tab: 'slots', title: 'Outpost Slots', tag: 'Progressive JP', desc: '3-reel wasteland slots with Rad Wilds, Supply Drop Free Spins, and the live server jackpot.' },
      { tab: 'poker', title: '5-Card Draw Poker', tag: 'Jacks or Better', desc: 'Deal 5 cards, lock your holds, draw replacements, chase up to a 250x Royal Flush.' },
      { tab: 'craps', title: 'Craps', tag: 'Pass • Come • Field', desc: 'Classic 2-dice table with Come-Out 7/11 wins, Point phase, Come points, and Field.' },
      { tab: 'vault', title: 'The Vault', tag: 'Up to 8.5x + JP', desc: 'Crack 5 security tumblers in sequence. Cash out early or push for the full vault payout.' },
    ];

    const grid = el('div', { class: 'lobby-grid' });
    cards.forEach((c) => {
      grid.appendChild(el('div', { class: 'game-card' }, [
        el('div', {}, [
          el('div', { class: 'game-card-meta' }, [
            el('span', { text: c.tag }),
          ]),
          el('h3', { text: c.title }),
          el('p', { text: c.desc }),
        ]),
        el('button', {
          class: 'orp-btn orp-btn-primary btn-sm',
          type: 'button',
          text: `Play ${c.title}`,
          onclick: () => { Sfx.click(); setTab(c.tab); },
        }),
      ]));
    });
    frag.appendChild(grid);
    return frag;
  }

  function renderBlackjack() {
    const g = state.games.blackjack || {};
    const frag = document.createDocumentFragment();
    const playing = g.phase === 'player';

    frag.appendChild(el('div', { class: 'game-header' }, [
      el('div', {}, [
        el('div', { class: 'orp-section', text: 'Blackjack • 6-Deck Shoe' }),
        el('div', { class: 'orp-hint', text: `Limits: ${numFmt(g.minBet)} - ${numFmt(g.maxBet)} chips | Natural pays 3:2 | Dealer stands on 17` }),
      ]),
    ]));
    frag.appendChild(el('div', { class: 'game-msg', text: g.message || 'Place your bet to deal.' }));

    const felt = el('div', { class: 'felt-surface' });
    const dealerBox = el('div', {}, [
      el('div', { class: 'hand-meta' }, [
        el('span', { text: 'DEALER' }),
        el('span', { text: g.dealer && g.dealer.length ? `Total: ${g.dealerTotal}` : '' }),
      ]),
      el('div', { class: 'cards-row' }, arr(g.dealer).map((c) => renderCard(c))),
    ]);
    felt.appendChild(dealerBox);

    const handsWrap = el('div', { class: 'bj-hands' });
    const hands = arr(g.hands);
    if (hands.length === 0) {
      handsWrap.appendChild(el('div', { class: 'bj-hand' }, [
        el('div', { class: 'hand-meta' }, [el('span', { text: 'YOUR HAND' })]),
        el('div', { class: 'cards-row' }, [el('span', { class: 'orp-hint', text: 'Set a bet below and click Deal.' })]),
      ]));
    } else {
      hands.forEach((h, idx) => {
        const isAct = playing && (idx + 1) === g.activeHand;
        const label = hands.length > 1 ? `HAND ${idx + 1}` : 'YOUR HAND';
        const pillCls = `status-pill ${h.status || ''}`;
        handsWrap.appendChild(el('div', { class: `bj-hand ${isAct ? 'is-active' : ''}` }, [
          el('div', { class: 'hand-meta' }, [
            el('span', { text: `${label} (${numFmt(h.bet)} chips)` }),
            el('span', {}, [
              el('span', { text: `Total: ${h.total}${h.soft ? ' (soft)' : ''} ` }),
              h.status && h.status !== 'playing' ? el('span', { class: pillCls, text: h.status }) : null,
            ]),
          ]),
          el('div', { class: 'cards-row' }, arr(h.cards).map((c) => renderCard(c))),
        ]));
      });
    }
    felt.appendChild(handsWrap);
    frag.appendChild(felt);

    const betInput = el('input', {
      class: 'orp-input bet-input',
      type: 'number',
      min: g.minBet || 25,
      max: g.maxBet || 5000,
      value: bjBet,
      disabled: playing,
      oninput: (e) => { bjBet = Math.max(1, parseInt(e.target.value, 10) || 0); },
    });

    const controls = el('div', { class: 'controls-bar' }, [
      el('span', { class: 'orp-label', style: 'margin:0', text: 'Bet' }),
      betInput,
      ...[25, 100, 500, 1000].map((v) => el('button', {
        class: 'orp-chip',
        type: 'button',
        text: numFmt(v),
        disabled: playing,
        onclick: () => { bjBet = v; betInput.value = v; Sfx.chip(); },
      })),
      el('div', { style: 'flex:1' }),
      !playing
        ? el('button', {
          class: 'orp-btn orp-btn-solid',
          type: 'button',
          text: 'Deal',
          onclick: () => { Sfx.card(); sendGame('blackjack', 'deal', { bet: bjBet }); },
        })
        : null,
      playing ? el('button', { class: 'orp-btn orp-btn-solid', type: 'button', text: 'Hit', onclick: () => { Sfx.card(); sendGame('blackjack', 'hit'); } }) : null,
      playing ? el('button', { class: 'orp-btn orp-btn-primary', type: 'button', text: 'Stand', onclick: () => { Sfx.click(); sendGame('blackjack', 'stand'); } }) : null,
      playing ? el('button', { class: 'orp-btn', type: 'button', text: 'Double', disabled: !g.canDouble, onclick: () => { Sfx.chip(); sendGame('blackjack', 'double'); } }) : null,
      playing ? el('button', { class: 'orp-btn', type: 'button', text: 'Split', disabled: !g.canSplit, onclick: () => { Sfx.chip(); sendGame('blackjack', 'split'); } }) : null,
    ]);
    frag.appendChild(controls);
    return frag;
  }

  function buildWheelSvg() {
    const n = WHEEL_ORDER.length;
    const step = 360 / n;
    let slices = '';
    for (let i = 0; i < n; i++) {
      const num = WHEEL_ORDER[i];
      const a0 = (i * step - 90 - step / 2) * (Math.PI / 180);
      const a1 = ((i + 1) * step - 90 - step / 2) * (Math.PI / 180);
      const x0 = 100 + 95 * Math.cos(a0);
      const y0 = 100 + 95 * Math.sin(a0);
      const x1 = 100 + 95 * Math.cos(a1);
      const y1 = 100 + 95 * Math.sin(a1);
      const fill = num === 0 ? '#246b29' : (RED_NUMS.has(num) ? '#a82226' : '#18181b');
      slices += `<path d="M100,100 L${x0.toFixed(1)},${y0.toFixed(1)} A95,95 0 0,1 ${x1.toFixed(1)},${y1.toFixed(1)} Z" fill="${fill}" stroke="#d4a12a" stroke-width="0.6"/>`;
      const mid = (i * step - 90) * (Math.PI / 180);
      const tx = 100 + 78 * Math.cos(mid);
      const ty = 100 + 78 * Math.sin(mid);
      const deg = i * step;
      slices += `<text x="${tx.toFixed(1)}" y="${ty.toFixed(1)}" fill="#f5f5f5" font-size="6.4" font-weight="700" text-anchor="middle" dominant-baseline="central" transform="rotate(${deg.toFixed(1)},${tx.toFixed(1)},${ty.toFixed(1)})">${num}</text>`;
    }
    return `<svg class="wheel-svg" id="roulWheelSvg" viewBox="0 0 200 200" style="transform:rotate(${roulRotation}deg)">${slices}<circle cx="100" cy="100" r="56" fill="#17171a" stroke="#e0b23a" stroke-width="3"/><circle cx="100" cy="100" r="14" fill="#e0b23a"/></svg>`;
  }

  function roulBetKey(b) {
    if (b.numbers) return `${b.type}:${b.numbers.join(',')}`;
    if (b.value !== undefined) return `${b.type}:${b.value}`;
    return b.type;
  }

  function addRoulBet(betSpec) {
    if (roulSpinning) return;
    Sfx.chip();
    const key = roulBetKey(betSpec);
    const existing = roulBets.find((b) => roulBetKey(b) === key);
    if (existing) {
      existing.amount += roulChip;
    } else {
      roulBets.push({ ...betSpec, amount: roulChip });
    }
    renderStage();
  }

  function roulAmountFor(betSpec) {
    const key = roulBetKey(betSpec);
    const found = roulBets.find((b) => roulBetKey(b) === key);
    return found ? found.amount : 0;
  }

  function renderRoulette() {
    const g = state.games.roulette || {};
    const frag = document.createDocumentFragment();
    const totalBet = roulBets.reduce((s, b) => s + b.amount, 0);

    frag.appendChild(el('div', { class: 'game-header' }, [
      el('div', {}, [
        el('div', { class: 'orp-section', text: 'European Roulette • Single Zero (0-36)' }),
        el('div', { class: 'orp-hint', text: `Straight 35:1 | Split 17:1 | Street 11:1 | Corner 8:1 | Dozen/Col 2:1 | Outside 1:1 | Max board: ${numFmt(g.maxTotalBet)}` }),
      ]),
    ]));

    const layout = el('div', { class: 'roul-layout' });

    const wheelPanel = el('div', { class: 'card-box wheel-panel' }, [
      el('div', { class: 'wheel-box' }, [
        el('div', { class: 'wheel-pointer' }),
        el('div', { html: buildWheelSvg(), style: 'width:100%;height:100%' }),
      ]),
      el('div', {
        class: `wheel-result ${roulLastResult ? roulLastResult.color : ''}`,
        text: roulLastResult ? `${roulLastResult.number} ${roulLastResult.color.toUpperCase()}` : 'READY TO SPIN',
      }),
      el('div', { class: 'roul-history' }, arr(g.history).slice(0, 12).map((h) => el('span', { class: `roul-dot ${h.color}`, text: String(h.number) }))),
    ]);
    layout.appendChild(wheelPanel);

    const boardWrap = el('div', { class: 'felt-surface roul-board' });
    const mainGrid = el('div', { class: 'roul-main-grid' });

    const makeCell = (label, cls, spec) => {
      const amt = roulAmountFor(spec);
      const kids = [label];
      if (amt > 0) kids.push(el('span', { class: 'roul-chip-badge', text: amt >= 1000 ? `${(amt / 1000).toFixed(1)}k` : String(amt) }));
      return el('button', { class: `roul-cell ${cls}`, type: 'button', onclick: () => addRoulBet(spec) }, kids);
    };

    mainGrid.appendChild(makeCell('0', 'zero', { type: 'straight', value: 0 }));

    for (let row = 0; row < 3; row++) {
      const numBase = 3 - row;
      for (let col = 0; col < 12; col++) {
        const n = col * 3 + numBase;
        const c = RED_NUMS.has(n) ? 'red' : 'black';
        mainGrid.appendChild(makeCell(String(n), c, { type: 'straight', value: n }));
      }
      const colId = numBase;
      mainGrid.appendChild(makeCell('2:1', 'outside', { type: 'column', value: colId }));
    }
    boardWrap.appendChild(mainGrid);

    const dozens = el('div', { class: 'roul-dozens' }, [
      makeCell('1st 12 (1-12)', 'outside', { type: 'dozen', value: 1 }),
      makeCell('2nd 12 (13-24)', 'outside', { type: 'dozen', value: 2 }),
      makeCell('3rd 12 (25-36)', 'outside', { type: 'dozen', value: 3 }),
    ]);
    boardWrap.appendChild(dozens);

    const evens = el('div', { class: 'roul-even-row' }, [
      makeCell('1-18', 'outside', { type: 'low' }),
      makeCell('EVEN', 'outside', { type: 'even' }),
      makeCell('RED', 'red', { type: 'red' }),
      makeCell('BLACK', 'black', { type: 'black' }),
      makeCell('ODD', 'outside', { type: 'odd' }),
      makeCell('19-36', 'outside', { type: 'high' }),
    ]);
    boardWrap.appendChild(evens);

    const specials = el('div', { class: 'roul-special-row' }, [
      el('span', { class: 'orp-hint', style: 'align-self:center;margin-right:0.25rem', text: 'Inside Quick Bets:' }),
      ...[
        { label: 'Split 0/2', spec: { type: 'split', numbers: [0, 2] } },
        { label: 'Split 17/20', spec: { type: 'split', numbers: [17, 20] } },
        { label: 'Street 1-3', spec: { type: 'street', value: 1 } },
        { label: 'Street 16-18', spec: { type: 'street', value: 6 } },
        { label: 'Corner 1/2/4/5', spec: { type: 'corner', numbers: [1, 2, 4, 5] } },
        { label: 'Corner 32/33/35/36', spec: { type: 'corner', numbers: [32, 33, 35, 36] } },
      ].map((q) => {
        const amt = roulAmountFor(q.spec);
        return el('button', {
          class: 'orp-chip',
          type: 'button',
          text: amt > 0 ? `${q.label} (${amt})` : q.label,
          onclick: () => addRoulBet(q.spec),
        });
      }),
    ]);
    boardWrap.appendChild(specials);
    layout.appendChild(boardWrap);
    frag.appendChild(layout);

    const controls = el('div', { class: 'controls-bar' }, [
      el('span', { class: 'orp-label', style: 'margin:0', text: 'Chip' }),
      ...[10, 25, 50, 100, 500].map((v) => el('button', {
        class: 'orp-chip',
        type: 'button',
        'aria-pressed': String(roulChip === v),
        text: numFmt(v),
        onclick: () => { roulChip = v; Sfx.chip(); renderStage(); },
      })),
      el('span', { style: 'margin-left:0.5rem;font-weight:700;color:var(--orp-warn)', text: `Board: ${numFmt(totalBet)} chips` }),
      el('div', { style: 'flex:1' }),
      el('button', {
        class: 'orp-btn orp-btn-ghost btn-sm',
        type: 'button',
        text: 'Rebet',
        disabled: roulSpinning || roulLastBets.length === 0,
        onclick: () => { roulBets = roulLastBets.map((b) => ({ ...b })); Sfx.chip(); renderStage(); },
      }),
      el('button', {
        class: 'orp-btn orp-btn-danger btn-sm',
        type: 'button',
        text: 'Clear',
        disabled: roulSpinning || roulBets.length === 0,
        onclick: () => { roulBets = []; Sfx.click(); renderStage(); },
      }),
      el('button', {
        class: 'orp-btn orp-btn-solid',
        type: 'button',
        text: roulSpinning ? 'Spinning...' : 'Spin Wheel',
        disabled: roulSpinning || roulBets.length === 0,
        onclick: () => {
          if (!sendGame('roulette', 'spin', { bets: roulBets })) return;
          roulSpinning = true;
          roulLastBets = roulBets.map((b) => ({ ...b }));
          Sfx.spin();
          renderStage();
        },
      }),
    ]);
    frag.appendChild(controls);
    return frag;
  }

  function renderSlots() {
    const g = state.games.slots || {};
    const frag = document.createDocumentFragment();
    const hasFree = (g.freeSpins || 0) > 0;

    frag.appendChild(el('div', { class: 'game-header' }, [
      el('div', {}, [
        el('div', { class: 'orp-section', text: 'Outpost Slots • 3-Reel Progressive' }),
        el('div', { class: 'orp-hint', text: `Bet ${numFmt(g.jackpotFullMinBet || 50)}+ chips for 100% Progressive Jackpot on Triple Vault (20% under).` }),
      ]),
      el('span', { class: 'jackpot-pill' }, [
        el('span', { class: 'jp-label', text: 'PROGRESSIVE' }),
        el('span', { class: 'jp-val', text: `${numFmt(state.jackpot)} CHIPS` }),
      ]),
    ]));

    frag.appendChild(el('div', { class: 'game-msg', text: slotsLastMsg }));

    const cabinet = el('div', { class: 'slots-cabinet' });
    const left = el('div', {}, [
      el('div', { class: 'reels-frame' }, slotsReels.map((sym) => el('div', { class: `reel-window ${slotsSpinning ? 'spinning' : ''}` }, [
        el('div', { html: slotSvg(sym) }),
        el('div', { class: 'reel-label', text: (SLOT_META[sym] && SLOT_META[sym].label) || sym }),
      ]))),
    ]);

    const betInput = el('input', {
      class: 'orp-input bet-input',
      type: 'number',
      min: g.minBet || 10,
      max: g.maxBet || 1000,
      value: slotsBet,
      disabled: slotsSpinning || hasFree,
      oninput: (e) => { slotsBet = Math.max(1, parseInt(e.target.value, 10) || 0); },
    });

    left.appendChild(el('div', { class: 'controls-bar' }, [
      el('span', { class: 'orp-label', style: 'margin:0', text: 'Bet' }),
      betInput,
      ...[10, 50, 100, 500].map((v) => el('button', {
        class: 'orp-chip',
        type: 'button',
        text: numFmt(v),
        disabled: slotsSpinning || hasFree,
        onclick: () => { slotsBet = v; betInput.value = v; Sfx.chip(); },
      })),
      el('div', { style: 'flex:1' }),
      el('button', {
        class: 'orp-btn orp-btn-solid',
        type: 'button',
        text: slotsSpinning ? 'Spinning...' : (hasFree ? `Free Spin (${g.freeSpins})` : 'Spin'),
        disabled: slotsSpinning,
        onclick: () => {
          if (!sendGame('slots', 'spin', { bet: slotsBet })) return;
          slotsSpinning = true;
          Sfx.spin();
          renderStage();
        },
      }),
    ]));

    const payList = el('div', { class: 'card-box paytable-list' }, [
      el('div', { class: 'orp-section', style: 'margin-bottom:0.35rem', text: 'Paytable' }),
      ...Object.entries(SLOT_META).map(([id, m]) => el('div', { class: 'pay-row' }, [
        el('span', { text: `3x ${m.label}` }),
        el('span', { class: 'pay-mult', text: m.mult }),
      ])),
      el('div', { class: 'pay-row' }, [el('span', { text: '2x Supply Drop' }), el('span', { class: 'pay-mult', text: '2x + 1 FS' })]),
      el('div', { class: 'pay-row' }, [el('span', { text: '2x Rad Wild / Vault' }), el('span', { class: 'pay-mult', text: '5x / 3x' })]),
      el('div', { class: 'pay-row' }, [el('span', { text: '2x Duke / Scrap' }), el('span', { class: 'pay-mult', text: '2x / 1.5x' })]),
    ]);

    cabinet.appendChild(left);
    cabinet.appendChild(payList);
    frag.appendChild(cabinet);
    return frag;
  }

  function renderPoker() {
    const g = state.games.poker || {};
    const frag = document.createDocumentFragment();
    const inDraw = g.phase === 'draw';
    const pt = g.paytable || {};

    frag.appendChild(el('div', { class: 'game-header' }, [
      el('div', {}, [
        el('div', { class: 'orp-section', text: '5-Card Draw Poker • Jacks or Better' }),
        el('div', { class: 'orp-hint', text: `Limits: ${numFmt(g.minBet)} - ${numFmt(g.maxBet)} chips | Click cards to toggle HOLD before drawing.` }),
      ]),
    ]));
    frag.appendChild(el('div', { class: 'game-msg', text: g.message || 'Place a bet and Deal.' }));

    const layout = el('div', { class: 'poker-layout' });
    const left = el('div', { class: 'felt-surface' });

    const cards = arr(g.hand);
    const cardsGrid = el('div', { class: 'poker-cards' });
    for (let i = 0; i < 5; i++) {
      const card = cards[i] || { hidden: true };
      cardsGrid.appendChild(renderCard(card, {
        clickable: inDraw,
        held: inDraw && pokerHolds[i],
        onclick: inDraw ? () => {
          pokerHolds[i] = !pokerHolds[i];
          Sfx.click();
          renderStage();
        } : null,
      }));
    }
    left.appendChild(cardsGrid);

    const betInput = el('input', {
      class: 'orp-input bet-input',
      type: 'number',
      min: g.minBet || 25,
      max: g.maxBet || 2500,
      value: pokerBet,
      disabled: inDraw,
      oninput: (e) => { pokerBet = Math.max(1, parseInt(e.target.value, 10) || 0); },
    });

    left.appendChild(el('div', { class: 'controls-bar' }, [
      el('span', { class: 'orp-label', style: 'margin:0', text: 'Bet' }),
      betInput,
      ...[25, 100, 500, 1000].map((v) => el('button', {
        class: 'orp-chip',
        type: 'button',
        text: numFmt(v),
        disabled: inDraw,
        onclick: () => { pokerBet = v; betInput.value = v; Sfx.chip(); },
      })),
      el('div', { style: 'flex:1' }),
      !inDraw
        ? el('button', {
          class: 'orp-btn orp-btn-solid',
          type: 'button',
          text: 'Deal 5 Cards',
          onclick: () => {
            pokerHolds = [false, false, false, false, false];
            Sfx.card();
            sendGame('poker', 'deal', { bet: pokerBet });
          },
        })
        : el('button', {
          class: 'orp-btn orp-btn-solid',
          type: 'button',
          text: 'Draw Replacements',
          onclick: () => {
            Sfx.card();
            sendGame('poker', 'draw', { holds: pokerHolds });
          },
        }),
    ]));

    const payBox = el('div', { class: 'card-box paytable-list' }, [
      el('div', { class: 'orp-section', style: 'margin-bottom:0.35rem', text: 'Jacks or Better Paytable' }),
      ...POKER_ROWS.map(([key, label]) => el('div', { class: `pay-row ${g.rank === key ? 'is-hit' : ''}` }, [
        el('span', { text: label }),
        el('span', { class: 'pay-mult', text: `${pt[key] || 0}x` }),
      ])),
    ]);

    layout.appendChild(left);
    layout.appendChild(payBox);
    frag.appendChild(layout);
    return frag;
  }

  function renderDie(val, rolling) {
    const pips = new Set(DIE_PIPS[val] || []);
    const cells = [];
    for (let i = 0; i < 9; i++) {
      cells.push(el('span', { class: `pip ${pips.has(i) ? 'on' : ''}` }));
    }
    return el('div', { class: `die ${rolling ? 'rolling' : ''}` }, cells);
  }

  function renderCraps() {
    const g = state.games.craps || {};
    const b = g.bets || {};
    const dice = arr(g.lastDice);
    const hasPoint = g.point !== null && g.point !== undefined;
    const frag = document.createDocumentFragment();

    frag.appendChild(el('div', { class: 'game-header' }, [
      el('div', {}, [
        el('div', { class: 'orp-section', text: 'Craps • Pass, Don\'t Pass, Come & Field' }),
        el('div', { class: 'orp-hint', text: 'Come-out: 7/11 wins Pass, 2/3/12 craps out. Point phase: hit Point before 7. Field pays 1:1 (2 pays 2:1, 12 pays 3:1).' }),
      ]),
    ]));
    frag.appendChild(el('div', { class: 'game-msg', text: g.message || 'Place a bet and roll.' }));

    const felt = el('div', { class: 'felt-surface' });
    felt.appendChild(el('div', { class: 'craps-top' }, [
      el('div', { class: 'dice-tray' }, [
        renderDie(dice[0] || 1, crapsRolling),
        renderDie(dice[1] || 1, crapsRolling),
        el('div', {}, [
          el('div', { class: 'orp-eyebrow', text: 'Last Roll' }),
          el('div', { style: 'font-size:1.4rem;font-weight:700', text: g.lastSum ? String(g.lastSum) : '--' }),
        ]),
      ]),
      el('div', { style: 'display:flex;align-items:center;gap:0.75rem' }, [
        el('div', { style: 'text-align:right' }, [
          el('div', { class: 'orp-eyebrow', text: hasPoint ? 'Point Phase' : 'Come-Out Roll' }),
          el('div', { class: 'orp-hint', text: `Total on table: ${numFmt(g.totalBet)} chips` }),
        ]),
        el('div', { class: `puck ${hasPoint ? 'on' : ''}`, text: hasPoint ? `ON ${g.point}` : 'OFF' }),
      ]),
    ]));

    const zones = el('div', { class: 'craps-zones' }, [
      el('button', {
        class: 'craps-zone',
        type: 'button',
        disabled: hasPoint || crapsRolling,
        onclick: () => { Sfx.chip(); sendGame('craps', 'bet', { kind: 'pass', amount: crapsBet }); },
      }, [
        el('div', {}, [el('div', { style: 'font-weight:700', text: 'PASS LINE (1:1)' }), el('div', { class: 'orp-hint', text: 'Come-out only' })]),
        el('span', { class: 'pay-mult', text: `${numFmt(b.pass)} chips` }),
      ]),
      el('button', {
        class: 'craps-zone',
        type: 'button',
        disabled: hasPoint || crapsRolling,
        onclick: () => { Sfx.chip(); sendGame('craps', 'bet', { kind: 'dontPass', amount: crapsBet }); },
      }, [
        el('div', {}, [el('div', { style: 'font-weight:700', text: 'DON\'T PASS (1:1)' }), el('div', { class: 'orp-hint', text: 'Come-out only' })]),
        el('span', { class: 'pay-mult', text: `${numFmt(b.dontPass)} chips` }),
      ]),
      el('button', {
        class: 'craps-zone',
        type: 'button',
        disabled: !hasPoint || crapsRolling,
        onclick: () => { Sfx.chip(); sendGame('craps', 'bet', { kind: 'come', amount: crapsBet }); },
      }, [
        el('div', {}, [el('div', { style: 'font-weight:700', text: 'COME BET (1:1)' }), el('div', { class: 'orp-hint', text: 'Point phase only' })]),
        el('span', { class: 'pay-mult', text: `${numFmt(b.come)} chips` }),
      ]),
      el('button', {
        class: 'craps-zone',
        type: 'button',
        disabled: crapsRolling,
        onclick: () => { Sfx.chip(); sendGame('craps', 'bet', { kind: 'field', amount: crapsBet }); },
      }, [
        el('div', {}, [el('div', { style: 'font-weight:700', text: 'FIELD (2,3,4,9,10,11,12)' }), el('div', { class: 'orp-hint', text: 'One-roll bet' })]),
        el('span', { class: 'pay-mult', text: `${numFmt(b.field)} chips` }),
      ]),
    ]);
    felt.appendChild(zones);

    const comePts = arr(g.comePoints);
    if (comePts.length > 0) {
      felt.appendChild(el('div', { style: 'margin-top:0.6rem;display:flex;gap:0.4rem;flex-wrap:wrap;align-items:center' }, [
        el('span', { class: 'orp-hint', text: 'Active Come Points:' }),
        ...comePts.map((cp) => el('span', { class: 'status-pill push', text: `#${cp.point}: ${numFmt(cp.amount)}` })),
      ]));
    }
    frag.appendChild(felt);

    const betInput = el('input', {
      class: 'orp-input bet-input',
      type: 'number',
      min: g.minBet || 25,
      max: g.maxBet || 5000,
      value: crapsBet,
      oninput: (e) => { crapsBet = Math.max(1, parseInt(e.target.value, 10) || 0); },
    });

    frag.appendChild(el('div', { class: 'controls-bar' }, [
      el('span', { class: 'orp-label', style: 'margin:0', text: 'Wager' }),
      betInput,
      ...[25, 100, 500, 1000].map((v) => el('button', {
        class: 'orp-chip',
        type: 'button',
        text: numFmt(v),
        onclick: () => { crapsBet = v; betInput.value = v; Sfx.chip(); },
      })),
      el('div', { style: 'flex:1' }),
      el('button', {
        class: 'orp-btn orp-btn-danger btn-sm',
        type: 'button',
        text: 'Clear Removable',
        disabled: crapsRolling,
        onclick: () => { Sfx.click(); sendGame('craps', 'clear'); },
      }),
      el('button', {
        class: 'orp-btn orp-btn-solid',
        type: 'button',
        text: crapsRolling ? 'Rolling...' : 'Roll Dice',
        disabled: crapsRolling || (g.totalBet || 0) <= 0,
        onclick: () => {
          if (!sendGame('craps', 'roll')) return;
          crapsRolling = true;
          Sfx.spin();
          renderStage();
        },
      }),
    ]));
    return frag;
  }

  function renderVault() {
    const g = state.games.vault || {};
    const cracking = g.phase === 'cracking';
    const mults = arr(g.multipliers);
    const dials = g.dialsPerTumbler || 4;
    const frag = document.createDocumentFragment();

    frag.appendChild(el('div', { class: 'game-header' }, [
      el('div', {}, [
        el('div', { class: 'orp-section', text: 'The Vault • Progressive Lock-Crack' }),
        el('div', { class: 'orp-hint', text: `Crack all ${g.maxStages || 5} tumblers for ${mults[mults.length - 1] || 8.5}x + ${g.jackpotSharePercent || 15}% Progressive Jackpot bonus (bet ${numFmt(g.jackpotMinBet || 250)}+).` }),
      ]),
    ]));
    frag.appendChild(el('div', { class: 'game-msg', text: g.message || 'Set your stake and start cracking.' }));

    const grid = el('div', { class: 'vault-grid' });

    const ladder = el('div', { class: 'card-box tumbler-ladder' });
    mults.forEach((m, i) => {
      const stageNum = i + 1;
      let cls = 'tumbler-step';
      if (stageNum <= (g.stage || 0)) cls += ' cleared';
      else if (g.tripped && stageNum === (g.stage || 0) + 1) cls += ' tripped';
      else if (cracking && stageNum === (g.stage || 0) + 1) cls += ' current';
      const val = cracking && g.bet ? ` (${numFmt(Math.floor(g.bet * m))})` : '';
      ladder.appendChild(el('div', { class: cls }, [
        el('span', { text: `Tumbler ${stageNum}${stageNum === mults.length ? ' (VAULT)' : ''}` }),
        el('span', { class: 'pay-mult', text: `${Number(m).toFixed(2)}x${val}` }),
      ]));
    });
    grid.appendChild(ladder);

    const terminal = el('div', { class: 'card-box' }, [
      el('div', { class: 'orp-eyebrow', text: cracking ? `Armed Tumbler ${(g.stage || 0) + 1} / ${g.maxStages || 5}` : 'Vault Lock Terminal' }),
      el('div', {
        style: 'font-size:1.55rem;font-weight:700;color:var(--orp-warn);margin:0.2rem 0',
        text: cracking ? `Current Haul: ${numFmt(g.potentialPayout)} chips` : `Jackpot Share Pool: ${numFmt(Math.floor((state.jackpot || 0) * (g.jackpotSharePercent || 15) / 100))} chips`,
      }),
      el('div', { class: 'dial-grid' }, Array.from({ length: dials }, (_, idx) => {
        const dialNum = idx + 1;
        return el('button', {
          class: 'dial-btn',
          type: 'button',
          disabled: !cracking,
          onclick: () => { Sfx.click(); sendGame('vault', 'pick', { dial: dialNum }); },
        }, [
          el('span', { text: `DIAL 0${dialNum}` }),
          el('span', { class: 'orp-hint', text: 'Turn Tumbler' }),
        ]);
      })),
    ]);
    grid.appendChild(terminal);
    frag.appendChild(grid);

    const betInput = el('input', {
      class: 'orp-input bet-input',
      type: 'number',
      min: g.minBet || 50,
      max: g.maxBet || 5000,
      value: vaultBet,
      disabled: cracking,
      oninput: (e) => { vaultBet = Math.max(1, parseInt(e.target.value, 10) || 0); },
    });

    frag.appendChild(el('div', { class: 'controls-bar' }, [
      el('span', { class: 'orp-label', style: 'margin:0', text: 'Stake' }),
      betInput,
      ...[50, 250, 1000, 2500].map((v) => el('button', {
        class: 'orp-chip',
        type: 'button',
        text: numFmt(v),
        disabled: cracking,
        onclick: () => { vaultBet = v; betInput.value = v; Sfx.chip(); },
      })),
      el('div', { style: 'flex:1' }),
      !cracking
        ? el('button', {
          class: 'orp-btn orp-btn-solid',
          type: 'button',
          text: 'Start Cracking',
          onclick: () => { Sfx.chip(); sendGame('vault', 'start', { bet: vaultBet }); },
        })
        : el('button', {
          class: 'orp-btn orp-btn-solid',
          type: 'button',
          text: `Cash Out (${numFmt(g.potentialPayout)})`,
          disabled: (g.stage || 0) < 1,
          onclick: () => { Sfx.win(); sendGame('vault', 'cashout'); },
        }),
    ]));
    return frag;
  }

  function renderStage() {
    if (!state) return;
    stage.innerHTML = '';
    if (currentTab === 'lobby') stage.appendChild(renderLobby());
    else if (currentTab === 'blackjack') stage.appendChild(renderBlackjack());
    else if (currentTab === 'roulette') stage.appendChild(renderRoulette());
    else if (currentTab === 'slots') stage.appendChild(renderSlots());
    else if (currentTab === 'poker') stage.appendChild(renderPoker());
    else if (currentTab === 'craps') stage.appendChild(renderCraps());
    else if (currentTab === 'vault') stage.appendChild(renderVault());
  }

  function updateCashierSummary() {
    if (!state) return;
    const amt = Math.max(0, parseInt($('cashierAmount').value, 10) || 0);
    const rate = state.chipRate || 1;
    const feePct = state.cashoutFeePercent || 0;
    const gross = Math.floor(amt * rate);
    if (cashierMode === 'buy') {
      $('cashierSummary').textContent = `Cost: ${moneyFmt(gross)} from ${cashierAcct.toUpperCase()} -> Receive ${numFmt(amt)} chips.`;
    } else {
      const fee = Math.floor(gross * feePct / 100);
      const net = Math.max(0, gross - fee);
      $('cashierSummary').textContent = `Cash out ${numFmt(amt)} chips -> Receive ${moneyFmt(net)} to ${cashierAcct.toUpperCase()}${fee > 0 ? ` (${feePct}% fee: ${moneyFmt(fee)})` : ' (no fee)'}.`;
    }
    $('cashierError').textContent = '';
  }

  function openCashier(mode) {
    cashierMode = mode === 'cashout' ? 'cashout' : 'buy';
    document.querySelectorAll('#cashierModeTabs button').forEach((b) => {
      b.setAttribute('aria-pressed', String(b.dataset.mode === cashierMode));
    });
    updateCashierSummary();
    cashierModal.hidden = false;
  }

  function closeCashier() {
    cashierModal.hidden = true;
  }

  function handleResult(msg) {
    if (!state) return;
    done(msg.kind === 'cashier' ? 'cashier' : msg.game);
    if (msg.balances) state.balances = msg.balances;
    if (typeof msg.jackpot === 'number') state.jackpot = msg.jackpot;
    if (msg.recentWins) state.recentWins = msg.recentWins;

    if (msg.kind === 'cashier') {
      updateHeader();
      if (msg.ok) {
        Sfx.chip();
        showToast(msg.message, true);
        closeCashier();
      } else {
        Sfx.lose();
        $('cashierError').textContent = msg.message || 'Transaction failed.';
      }
      renderStage();
      return;
    }

    if (msg.kind === 'game') {
      const game = msg.game;
      if (game === 'roulette') {
        if (msg.ok && msg.state) {
          const idx = msg.state.wheelIndex || 0;
          const segAngle = 360 / WHEEL_ORDER.length;
          const targetMod = (360 - (idx * segAngle)) % 360;
          const curMod = ((roulRotation % 360) + 360) % 360;
          const delta = (targetMod - curMod + 360) % 360;
          roulRotation += 1440 + delta;
          const svg = $('roulWheelSvg');
          if (svg) svg.style.transform = `rotate(${roulRotation}deg)`;

          setTimeout(() => {
            roulSpinning = false;
            roulLastResult = { number: msg.state.number, color: msg.state.color };
            state.games.roulette.history = msg.state.history || state.games.roulette.history;
            updateHeader();
            showToast(msg.message, msg.state.payout > 0);
            if (msg.state.payout > msg.state.totalBet) Sfx.win();
            else if (msg.state.payout === 0) Sfx.lose();
            renderStage();
          }, 3150);
          return;
        }
        roulSpinning = false;
        showToast(msg.message, false);
        Sfx.lose();
        renderStage();
        return;
      }

      if (game === 'slots') {
        if (msg.ok && msg.state) {
          setTimeout(() => {
            slotsSpinning = false;
            slotsReels = arr(msg.state.reels);
            slotsLastMsg = msg.state.winLabel || msg.message || '';
            state.games.slots.freeSpins = msg.state.freeSpins || 0;
            state.games.slots.freeSpinBet = msg.state.freeSpinBet || 0;
            updateHeader();
            if (msg.state.isJackpot) Sfx.bigwin();
            else if (msg.state.payout > 0) Sfx.win();
            else Sfx.lose();
            if (msg.state.payout > 0) showToast(slotsLastMsg, true);
            renderStage();
          }, 680);
          return;
        }
        slotsSpinning = false;
        showToast(msg.message, false);
        Sfx.lose();
        renderStage();
        return;
      }

      if (game === 'craps' && msg.subAction === 'roll') {
        setTimeout(() => {
          crapsRolling = false;
          if (msg.state) state.games.craps = msg.state;
          updateHeader();
          if (msg.ok && msg.state && msg.state.lastPayout > 0) Sfx.win();
          else if (!msg.ok) Sfx.lose();
          showToast(msg.message, msg.ok);
          renderStage();
        }, 480);
        return;
      }

      if (msg.state && state.games[game]) {
        state.games[game] = msg.state;
      }
      updateHeader();
      if (!msg.ok) {
        Sfx.lose();
        showToast(msg.message, false);
      } else {
        const st = msg.state || {};
        if (game === 'vault' && st.tripped) Sfx.lose();
        else if ((st.lastPayout || st.payout || 0) > 0) Sfx.win();
        if (msg.message) showToast(msg.message, !(game === 'vault' && st.tripped));
      }
      renderStage();
    }
  }

  $('navMenu').addEventListener('click', (e) => {
    const btn = e.target.closest('button[data-tab]');
    if (!btn) return;
    Sfx.click();
    setTab(btn.dataset.tab);
  });

  $('cashierBtn').addEventListener('click', () => { Sfx.click(); openCashier('buy'); });
  $('cashierCloseBtn').addEventListener('click', () => { Sfx.click(); closeCashier(); });
  $('closeBtn').addEventListener('click', () => { Sfx.click(); post('close'); });

  $('muteBtn').addEventListener('click', () => {
    muted = !muted;
    $('muteBtn').textContent = muted ? 'SFX: OFF' : 'SFX: ON';
    $('muteBtn').setAttribute('aria-pressed', String(muted));
  });

  $('cashierModeTabs').addEventListener('click', (e) => {
    const btn = e.target.closest('button[data-mode]');
    if (!btn) return;
    cashierMode = btn.dataset.mode;
    document.querySelectorAll('#cashierModeTabs button').forEach((b) => {
      b.setAttribute('aria-pressed', String(b === btn));
    });
    updateCashierSummary();
  });

  $('cashierAccountTabs').addEventListener('click', (e) => {
    const btn = e.target.closest('button[data-acct]');
    if (!btn) return;
    cashierAcct = btn.dataset.acct;
    document.querySelectorAll('#cashierAccountTabs button').forEach((b) => {
      b.setAttribute('aria-pressed', String(b === btn));
    });
    updateCashierSummary();
  });

  $('cashierPresets').addEventListener('click', (e) => {
    const btn = e.target.closest('button[data-amt]');
    if (!btn || !state) return;
    const raw = btn.dataset.amt;
    if (raw === 'max') {
      const b = state.balances || {};
      const lim = state.limits || {};
      if (cashierMode === 'buy') {
        const avail = cashierAcct === 'bank' ? (b.bank || 0) : (b.cash || 0);
        const maxC = Math.min(lim.maxBuyChips || 250000, Math.floor(avail / (state.chipRate || 1)));
        $('cashierAmount').value = Math.max(1, maxC);
      } else {
        $('cashierAmount').value = Math.max(1, Math.min(lim.maxCashoutChips || 250000, b.chips || 0));
      }
    } else {
      $('cashierAmount').value = parseInt(raw, 10) || 100;
    }
    Sfx.chip();
    updateCashierSummary();
  });

  $('cashierAmount').addEventListener('input', updateCashierSummary);

  $('cashierSubmitBtn').addEventListener('click', () => {
    const amt = parseInt($('cashierAmount').value, 10) || 0;
    if (amt <= 0) {
      $('cashierError').textContent = 'Enter a positive chip amount.';
      return;
    }
    if (busy('cashier')) return;
    post('cashier', { mode: cashierMode, amount: amt, account: cashierAcct });
  });

  window.addEventListener('keydown', (e) => {
    if (e.key === 'Escape' && !root.hidden) {
      e.preventDefault();
      if (!cashierModal.hidden) closeCashier();
      else post('close');
    }
  });

  window.addEventListener('message', (e) => {
    const d = e.data || {};
    if (d.action === 'open') {
      state = d;
      root.hidden = false;
      closeCashier();
      updateHeader();
      setTab(d.tab || 'lobby');
    } else if (d.action === 'close') {
      root.hidden = true;
      closeCashier();
    } else if (d.action === 'result') {
      handleResult(d);
    } else if (d.action === 'roulette' && state) {
      // another player at the table spun: the new number shows at once (not while our own wheel still turns)
      if (state.games && state.games.roulette) state.games.roulette.history = arr(d.history);
      if (currentTab === 'roulette' && !roulSpinning) renderStage();
    } else if (d.action === 'jackpot' && state) {
      if (typeof d.jackpot === 'number') state.jackpot = d.jackpot;
      if (d.recentWins) state.recentWins = d.recentWins;
      updateHeader();
    }
  });
})();
