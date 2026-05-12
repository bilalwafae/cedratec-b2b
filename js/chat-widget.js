// ── CHAT WIDGET LOGIC ──

function toggleChat() {
  const widget = document.getElementById('cedratec-chat-widget');
  const overlay = document.getElementById('cedratec-chat-overlay');
  const iframe = document.getElementById('cedratec-chat-iframe');
  
  if (!widget) return;
  const isActive = widget.classList.contains('active');
  
  if (!isActive) {
    if (iframe.src === 'about:blank' || iframe.src === '') {
      iframe.src = 'chat-ia.html?widget=true';
    }
    widget.style.display = 'flex';
    overlay.classList.add('active');
    setTimeout(() => {
      widget.classList.add('active');
      overlay.style.opacity = '1';
      
      // Tenter de donner le focus au champ texte dans l'iframe
      setTimeout(() => {
        try {
          if (iframe.contentWindow && iframe.contentWindow.document) {
            const input = iframe.contentWindow.document.getElementById('user-input');
            if (input) input.focus();
          }
        } catch(e) { console.log("Focus cross-origin blocké ou erreur:", e); }
      }, 500);
    }, 10);
    document.body.style.overflow = 'hidden';
  } else {
    widget.classList.remove('active');
    widget.classList.remove('maximized');
    overlay.style.opacity = '0';
    setTimeout(() => {
      widget.style.display = 'none';
      overlay.classList.remove('active');
      document.body.style.overflow = '';
    }, 300);
  }
}

function maximizeChat() {
  const widget = document.getElementById('cedratec-chat-widget');
  widget.classList.toggle('maximized');
  const icon = document.querySelector('.chat-header-actions i:first-child');
  if (icon) {
      if (widget.classList.contains('maximized')) {
        icon.className = 'far fa-window-restore';
      } else {
        icon.className = 'far fa-window-maximize';
      }
  }
}

// ── ENGINE DE REDIMENSIONNEMENT ──
function initResize() {
    const widget = document.getElementById('cedratec-chat-widget');
    const handle = document.querySelector('.chat-resize-handle');
    if (!widget || !handle) return;

    let startX, startY, startWidth, startHeight;

    handle.addEventListener('mousedown', function(e) {
        e.preventDefault();
        startX = e.clientX;
        startY = e.clientY;
        startWidth = parseInt(document.defaultView.getComputedStyle(widget).width, 10);
        startHeight = parseInt(document.defaultView.getComputedStyle(widget).height, 10);
        
        document.documentElement.classList.add('resizing');
        document.addEventListener('mousemove', doResize, false);
        document.addEventListener('mouseup', stopResize, false);
    }, false);

    function doResize(e) {
        if (widget.classList.contains('maximized')) return;
        const newWidth = startWidth - (e.clientX - startX);
        const newHeight = startHeight - (e.clientY - startY);
        
        // Comme on est positionné en 'right' et 'bottom', le calcul change
        // Pour simplifier on utilise directement la différence
        const diffX = e.clientX - startX;
        const diffY = e.clientY - startY;
        
        widget.style.width = (startWidth - diffX) + 'px';
        widget.style.height = (startHeight - diffY) + 'px';
    }

    function stopResize() {
        document.documentElement.classList.remove('resizing');
        document.removeEventListener('mousemove', doResize, false);
        document.removeEventListener('mouseup', stopResize, false);
    }
}

// Injecter le HTML du widget s'il n'existe pas
document.addEventListener('DOMContentLoaded', () => {
    // Ne pas injecter sur les pages admin
    const page = window.location.pathname.split('/').pop().toLowerCase();
    if (page.includes('admin') || page.includes('server')) {
        console.log("Chat Widget: Désactivé sur les pages admin.");
        return;
    }

    if (!document.getElementById('cedratec-chat-widget')) {
        const widgetHTML = `
          <div id="cedratec-chat-overlay" onclick="toggleChat()"></div>
          <div id="cedratec-chat-widget">
            <div class="resize-shield"></div>
            <div id="cedratec-chat-header">
              <h6><i class="fas fa-robot mr-2" style="color:#00bfff"></i>Assistant CEDRATEC</h6>
              <div class="chat-header-actions">
                <i class="far fa-window-maximize" onclick="maximizeChat()" title="Agrandir / Réduire"></i>
                <i class="fas fa-times" onclick="toggleChat()" title="Fermer"></i>
              </div>
            </div>
            <iframe id="cedratec-chat-iframe" src="about:blank"></iframe>
            <div class="chat-resize-handle"></div>
          </div>
          <div class="floating-chat-btn" onclick="toggleChat()" title="Besoin d'aide ? Chat IA">
            <i class="fas fa-comment-dots"></i>
            <span class="badge-ai">IA</span>
          </div>
        `;
        document.body.insertAdjacentHTML('beforeend', widgetHTML);
        initResize();
    }
});
