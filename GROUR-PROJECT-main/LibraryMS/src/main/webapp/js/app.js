/* ============================================================
   Library MS – Main JavaScript
   ============================================================ */

// ── Dark Mode ────────────────────────────────────────────────
(function () {
  const saved = localStorage.getItem('lms-theme') || 'light';
  document.documentElement.setAttribute('data-theme', saved);
})();

function toggleTheme() {
  const current = document.documentElement.getAttribute('data-theme');
  const next = current === 'dark' ? 'light' : 'dark';
  document.documentElement.setAttribute('data-theme', next);
  localStorage.setItem('lms-theme', next);
  const btn = document.getElementById('themeToggle');
  if (btn) btn.innerHTML = next === 'dark' ? '<i class="fas fa-sun"></i>' : '<i class="fas fa-moon"></i>';
}

// ── Sidebar Toggle (mobile) ──────────────────────────────────
function toggleSidebar() {
  const sidebar = document.querySelector('.sidebar');
  sidebar.classList.toggle('open');
  
  let overlay = document.querySelector('.sidebar-overlay');
  if(!overlay) {
      overlay = document.createElement('div');
      overlay.className = 'sidebar-overlay';
      overlay.onclick = toggleSidebar;
      document.body.appendChild(overlay);
  }
  
  if (sidebar.classList.contains('open')) {
      overlay.classList.add('active');
  } else {
      overlay.classList.remove('active');
  }
}

// ── Toast Notification System ────────────────────────────────
const Toast = (function () {
  const icons = {
    success: '<i class="fas fa-circle-check toast-icon"></i>',
    error:   '<i class="fas fa-circle-xmark toast-icon"></i>',
    warning: '<i class="fas fa-triangle-exclamation toast-icon"></i>',
    info:    '<i class="fas fa-circle-info toast-icon"></i>'
  };

  function show(message, type, duration) {
    type = type || 'info';
    duration = duration || 4000;
    const container = document.getElementById('toast-container');
    if (!container) return;

    const toast = document.createElement('div');
    toast.className = 'toast toast-' + type;
    toast.innerHTML =
      (icons[type] || '') +
      '<span class="toast-msg">' + message + '</span>' +
      '<button class="toast-close" onclick="this.parentElement.remove()">&times;</button>';
    container.appendChild(toast);

    setTimeout(() => {
      toast.classList.add('hiding');
      setTimeout(() => toast.remove(), 260);
    }, duration);
  }

  return { show, success: m => show(m,'success'), error: m => show(m,'error'),
           warning: m => show(m,'warning'), info: m => show(m,'info') };
})();

// ── Auto-dismiss alerts + show as toasts if preferred ────────
document.addEventListener('DOMContentLoaded', () => {
  document.querySelectorAll('.alert[data-auto-dismiss]').forEach(alert => {
    setTimeout(() => {
      alert.style.opacity = '0';
      alert.style.transform = 'translateY(-8px)';
      alert.style.transition = 'all .4s ease';
      setTimeout(() => alert.remove(), 400);
    }, 5000);
  });

  // Set theme icon
  const btn = document.getElementById('themeToggle');
  if (btn) {
    const t = localStorage.getItem('lms-theme') || 'light';
    btn.innerHTML = t === 'dark' ? '<i class="fas fa-sun"></i>' : '<i class="fas fa-moon"></i>';
  }

  // Convert flash messages to toasts if present on page
  document.querySelectorAll('.alert-success[data-auto-dismiss]').forEach(el => {
    Toast.success(el.textContent.trim());
  });
  document.querySelectorAll('.alert-danger[data-auto-dismiss]').forEach(el => {
    Toast.error(el.textContent.trim());
  });
});

// ── Confirm delete ───────────────────────────────────────────
function confirmDelete(message) {
  return confirm(message || 'Are you sure you want to delete this? This action cannot be undone.');
}

// ── Live table search filter ─────────────────────────────────
function debounce(fn, delay) {
  let t;
  return function (...args) {
    clearTimeout(t);
    t = setTimeout(() => fn.apply(this, args), delay);
  };
}

function filterTable(inputId, tableId) {
  const input = document.getElementById(inputId);
  const table = document.getElementById(tableId);
  if (!input || !table) return;

  input.addEventListener('input', debounce(() => {
    const q = input.value.toLowerCase();
    let count = 0;
    table.querySelectorAll('tbody tr').forEach(row => {
      const match = row.textContent.toLowerCase().includes(q);
      row.style.display = match ? '' : 'none';
      if (match) count++;
    });
    // Update result count badge if present
    const countEl = document.getElementById(tableId + '-count');
    if (countEl) countEl.textContent = count;
  }, 250));
}

// ── Notification polling ─────────────────────────────────────
function startNotifPolling(ctx, intervalMs) {
  intervalMs = intervalMs || 30000;
  function poll() {
    fetch(ctx + '/api/notifications')
      .then(r => r.json())
      .then(data => {
        const dot = document.getElementById('notifDot');
        const badge = document.getElementById('notifBadge');
        if (data.unread > 0) {
          if (dot)   { dot.style.display = 'block'; }
          if (badge) { badge.textContent = data.unread; badge.style.display = 'inline-flex'; }
        } else {
          if (dot)   dot.style.display = 'none';
          if (badge) badge.style.display = 'none';
        }
      }).catch(() => {}); // Silent fail
  }
  poll();
  setInterval(poll, intervalMs);
}

// ── Book request handler ─────────────────────────────────────
function requestBook(bookId, bookTitle) {
  if (!confirm('Request "' + bookTitle + '"?')) return;
  const form = document.createElement('form');
  form.method = 'POST';
  form.action = window.contextPath + '/student/request';
  form.innerHTML =
    '<input name="action" value="request">' +
    '<input name="bookId" value="' + bookId + '">';
  document.body.appendChild(form);
  form.submit();
}

// ── Modal helpers ────────────────────────────────────────────
function openModal(id) {
  const m = document.getElementById(id);
  if (m) { m.style.display = 'flex'; document.body.style.overflow = 'hidden'; }
}

function closeModal(id) {
  const m = document.getElementById(id);
  if (m) { m.style.display = 'none'; document.body.style.overflow = ''; }
}

document.addEventListener('click', e => {
  if (e.target.classList.contains('modal-overlay')) {
    e.target.style.display = 'none';
    document.body.style.overflow = '';
  }
});
// ── AI Chatbot Logic ──────────────────────────────────────
window.toggleAIChat = function() {
  const panel = document.getElementById('chatbotPanel');
  if (!panel) return;
  const isHidden = panel.style.display === 'none' || panel.style.display === '';
  panel.style.display = isHidden ? 'flex' : 'none';
  if (isHidden) {
    document.getElementById('chatInput')?.focus();
  }
};

window.sendChatMessage = function() {
  const input = document.getElementById('chatInput');
  const msg = input?.value.trim();
  if (!msg) return;

  const chatBox = document.getElementById('chatMessages');
  if (!chatBox) return;

  chatBox.innerHTML += `<div style="align-self:flex-end; background:var(--primary); color:#fff; padding:10px 14px; border-radius:12px 12px 0 12px; max-width:85%;">${msg}</div>`;
  input.value = '';
  chatBox.scrollTop = chatBox.scrollHeight;

  const waitId = 'wait-' + Date.now();
  chatBox.innerHTML += `<div id="${waitId}" style="align-self:flex-start; background:var(--bg); padding:10px 14px; border-radius:12px 12px 12px 0; color:var(--text-primary); border:1px solid var(--border-color); font-size:0.8rem;"><i class="fas fa-ellipsis-h fa-fade"></i> Thinking...</div>`;
  chatBox.scrollTop = chatBox.scrollHeight;

  fetch(window.contextPath + '/student/ai-chat', {
    method: 'POST',
    headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
    body: 'message=' + encodeURIComponent(msg)
  })
  .then(res => res.text())
  .then(data => {
    const waitEl = document.getElementById(waitId);
    if (waitEl) waitEl.remove();
    const htmlData = data.replace(/\*\*(.*?)\*\*/g, '<strong>$1</strong>');
    chatBox.innerHTML += `<div style="align-self:flex-start; background:var(--bg); padding:10px 14px; border-radius:12px 12px 12px 0; color:var(--text-primary); border:1px solid var(--border-color); max-width:85%; line-height:1.5;">${htmlData}</div>`;
    chatBox.scrollTop = chatBox.scrollHeight;
  })
  .catch(err => {
    const waitEl = document.getElementById(waitId);
    if (waitEl) waitEl.remove();
    chatBox.innerHTML += `<div style="align-self:flex-start; background:#fee2e2; padding:10px 14px; border-radius:12px 12px 12px 0; color:#b91c1c; border:1px solid #fca5a5; max-width:85%;">Error connecting to AI. Try again later.</div>`;
    chatBox.scrollTop = chatBox.scrollHeight;
  });
};

document.addEventListener('DOMContentLoaded', () => {
    const chatInput = document.getElementById('chatInput');
    if (chatInput) {
        chatInput.addEventListener('keypress', e => {
            if (e.key === 'Enter') window.sendChatMessage();
        });
    }
});
