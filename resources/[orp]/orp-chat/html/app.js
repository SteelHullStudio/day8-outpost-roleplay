(() => {
  const $ = (id) => document.getElementById(id);
  const cfg = { enabled: false, maxLines: 80, fade: 12, maxLength: 250, history: 30 };
  const history = [];
  let cursor = -1, fadeTimer = null, open = false, held = false;

  const esc = (s) => String(s ?? '').replace(/[&<>"]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));
  const colours = (s) => esc(s).replace(/\[([0-9a-fA-F]{6})\](.*?)(\[-\]|$)/g, '<span style="color:#$1">$2</span>');

  function post(name, body) {
    if (typeof GetParentResourceName !== 'function') return Promise.resolve();
    return fetch(`https://${GetParentResourceName()}/${name}`, { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(body || {}) }).catch(() => {});
  }

  function wake() {
    const chat = $('chat');
    chat.classList.remove('faded');
    clearTimeout(fadeTimer);
    if (cfg.fade > 0 && !open && !held) fadeTimer = setTimeout(() => chat.classList.add('faded'), cfg.fade * 1000);
  }

  function line(m) {
    const feed = $('feed');
    const atBottom = feed.scrollHeight - feed.scrollTop - feed.clientHeight < 24;
    const d = document.createElement('div');
    const channel = ['system', 'whisper'].includes(m.channel) ? m.channel : 'global';
    d.className = `line ${channel}`;
    if (m.color && /^[0-9a-fA-F]{6}$/.test(m.color)) d.style.color = `#${m.color}`;
    d.innerHTML = (m.author ? `<span class="who">${esc(m.author)}</span>` : '') + colours(m.text);
    feed.append(d);
    while (feed.children.length > cfg.maxLines) feed.firstElementChild.remove();
    if (atBottom || !open) feed.scrollTop = feed.scrollHeight;
    wake();
  }

  function show() {
    open = true;
    $('chat').classList.add('open');
    $('entry').hidden = false;
    cursor = -1;
    wake();
    const input = $('input');
    input.value = '';
    input.focus();
  }

  function close(sent) {
    open = false;
    $('chat').classList.remove('open');
    $('entry').hidden = true;
    $('input').blur();
    $('feed').scrollTop = $('feed').scrollHeight;
    wake();
    if (!sent) post('close');
  }

  $('entry').addEventListener('submit', (e) => {
    e.preventDefault();
    const text = $('input').value.trim();
    if (text) {
      if (history[0] !== text) history.unshift(text);
      history.length = Math.min(history.length, cfg.history);
    }
    post('send', { text });
    close(true);
  });

  $('input').addEventListener('keydown', (e) => {
    if (e.key === 'Escape') { e.preventDefault(); close(false); }
    else if (e.key === 'Enter' && !e.isComposing) { e.preventDefault(); $('entry').requestSubmit(); }
    else if (e.key === 'ArrowUp' && history.length) { e.preventDefault(); cursor = Math.min(cursor + 1, history.length - 1); $('input').value = history[cursor]; }
    else if (e.key === 'ArrowDown') { e.preventDefault(); cursor = Math.max(cursor - 1, -1); $('input').value = cursor < 0 ? '' : history[cursor]; }
  });

  function onMessage(m) {
    if (!m || typeof m !== 'object') return;
    switch (m.action) {
      case 'config':
        for (const k of Object.keys(cfg)) if (m[k] !== undefined) cfg[k] = m[k];
        $('input').maxLength = cfg.maxLength;
        $('chat').hidden = !cfg.enabled;
        wake();
        break;
      case 'line': line(m); break;
      case 'open': if (cfg.enabled) show(); break;
      case 'hold': held = !!m.on; wake(); break;   // lines stay visible (a showcase, a cutscene)
    }
  }

  window.addEventListener('message', (e) => onMessage(e.data));
  window.addEventListener('focus', () => { if (open) $('input').focus(); });
  window.ORP_CHAT = { onMessage };
  post('ready');
})();
