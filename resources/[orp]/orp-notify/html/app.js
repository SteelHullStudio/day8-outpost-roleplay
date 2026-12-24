(() => {
  const $ = (id) => document.getElementById(id);
  const ICONS = {
    success: '<path d="M12 2a10 10 0 1 0 0 20 10 10 0 0 0 0-20zm-1.4 14.2-4-4 1.4-1.4 2.6 2.6 5.4-5.4 1.4 1.4z"/>',
    error: '<path d="M12 2a10 10 0 1 0 0 20 10 10 0 0 0 0-20zm1 15h-2v-2h2zm0-4h-2V7h2z"/>',
    info: '<path d="M12 2a10 10 0 1 0 0 20 10 10 0 0 0 0-20zm1 15h-2v-6h2zm0-8h-2V7h2z"/>',
  };
  let max = 5;
  const prompts = new Map();

  const esc = (s) => String(s ?? '').replace(/[&<>"]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));
  const colours = (s) => esc(s).replace(/\[([0-9a-fA-F]{6})\](.*?)(\[-\]|$)/g, '<span style="color:#$1">$2</span>');

  function remove(node) {
    if (!node.isConnected || node.classList.contains('out')) return;
    node.classList.add('out');
    setTimeout(() => node.remove(), 260);
  }

  function notify(m) {
    const type = ICONS[m.type] ? m.type : 'info';
    const seconds = Math.min(30, Math.max(1, Number(m.seconds) || 4));
    const box = $('toasts');
    const t = document.createElement('div');
    t.className = `toast ${type}`;
    t.innerHTML = `<svg viewBox="0 0 24 24" aria-hidden="true">${ICONS[type]}</svg>`
      + `<div>${m.title ? `<span class="toast-title">${esc(m.title)}</span>` : ''}<span class="toast-text">${colours(m.text)}</span></div>`
      + `<span class="life" style="animation-duration:${seconds}s;animation-timing-function:steps(${Math.max(1, Math.round(seconds * 10))})"></span>`;   // 10 steps a second: a smooth bar repaints the screen 60 times a second
    box.prepend(t);
    const live = [...box.children].filter((c) => !c.classList.contains('out'));
    live.slice(max).forEach(remove);
    setTimeout(() => remove(t), seconds * 1000);
  }

  function showPrompt() {
    const last = [...prompts.values()].pop();
    if (!last) { $('prompt').hidden = true; $('prompt-bar').hidden = true; return; }
    const m = String(last.text || '').match(/\{(\w+)\}|\[(\w{1,6})\]/);
    const key = m ? (m[1] === 'key' ? 'E' : (m[1] || m[2])) : 'E';
    const text = String(last.text || '').replace(/^\s*(press|hold)\s+(\{key\}|\[\w{1,6}\]|\w)\s+(to\s+)?/i, '').replace(/\{key\}/g, key);
    $('prompt-key').textContent = key.toUpperCase();
    $('prompt-text').textContent = text.charAt(0).toUpperCase() + text.slice(1);
    $('prompt-hold').hidden = !(last.holdMs > 0);
    $('prompt-hold').textContent = last.holdMs > 0 ? `hold ${(last.holdMs / 1000).toFixed(last.holdMs % 1000 ? 1 : 0)}s` : '';
    $('prompt').hidden = false;
  }

  function onMessage(m) {
    if (!m || typeof m !== 'object') return;
    switch (m.action) {
      case 'config':
        if (m.position) $('toasts').className = `toasts ${m.position}`;
        if (m.max) max = m.max;
        break;
      case 'notify': notify(m); break;
      case 'prompt': prompts.delete(m.id); prompts.set(m.id, m); showPrompt(); break;
      case 'promptHide': prompts.delete(m.id); showPrompt(); break;
      case 'promptHold': {
        const p = prompts.get(m.id);
        const bar = $('prompt-bar');
        bar.classList.remove('run');
        bar.hidden = !(m.holding && p && p.holdMs > 0);
        if (!bar.hidden) { bar.style.setProperty('--ms', `${p.holdMs}ms`); void bar.offsetWidth; bar.classList.add('run'); }
        break;
      }
    }
  }

  window.addEventListener('message', (e) => onMessage(e.data));
  window.ORP_NOTIFY = { onMessage };
  if (typeof GetParentResourceName === 'function') {
    fetch(`https://${GetParentResourceName()}/ready`, { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: '{}' }).catch(() => {});
  }
})();
