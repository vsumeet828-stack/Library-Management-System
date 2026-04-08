<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<jsp:include page="../shared/header.jsp"><jsp:param name="title" value="AI Librarian"/></jsp:include>
<jsp:include page="../shared/sidebar.jsp"/>

<%-- Store context path in a variable for JS --%>
<c:set var="ctx" value="${pageContext.request.contextPath}" />

<style>
    .ai-page-wrapper {
        padding: 24px;
    }

    .ai-chat-box {
        max-width: 960px;
        margin: 0 auto;
        display: flex;
        flex-direction: column;
        height: calc(100vh - 150px);
        background: #ffffff;
        border-radius: 16px;
        border: 1px solid #e2e8f0;
        box-shadow: 0 10px 25px rgba(0,0,0,0.06);
        overflow: hidden;
    }

    [data-theme="dark"] .ai-chat-box {
        background: #1e293b;
        border-color: #334155;
    }

    .ai-chat-header {
        padding: 20px 24px;
        background: linear-gradient(135deg, #2563eb, #7c3aed);
        color: #fff;
        display: flex;
        align-items: center;
        gap: 14px;
        flex-shrink: 0;
    }

    .ai-chat-header .ai-icon {
        width: 44px;
        height: 44px;
        background: rgba(255,255,255,0.2);
        border-radius: 12px;
        display: flex;
        align-items: center;
        justify-content: center;
        font-size: 1.3rem;
    }

    .ai-chat-header h3 {
        margin: 0;
        font-size: 1.15rem;
        font-weight: 700;
        color: #fff;
    }

    .ai-chat-header p {
        margin: 2px 0 0;
        font-size: 0.78rem;
        opacity: 0.75;
    }

    /* Messages area */
    #msgList {
        flex: 1;
        overflow-y: auto;
        padding: 20px;
        display: flex;
        flex-direction: column;
        gap: 14px;
        background: #f8fafc;
    }

    [data-theme="dark"] #msgList {
        background: #0f172a;
    }

    .msg {
        padding: 12px 16px;
        border-radius: 14px;
        font-size: 0.92rem;
        line-height: 1.55;
        max-width: 82%;
        word-wrap: break-word;
        overflow-wrap: break-word;
    }

    .msg-ai {
        align-self: flex-start;
        background: #ffffff;
        color: #1e293b;
        border: 1px solid #e2e8f0;
        border-bottom-left-radius: 4px;
    }

    [data-theme="dark"] .msg-ai {
        background: #1e293b;
        color: #e2e8f0;
        border-color: #334155;
    }

    .msg-user {
        align-self: flex-end;
        background: #2563eb;
        color: #ffffff;
        border-bottom-right-radius: 4px;
    }

    .msg-error {
        align-self: flex-start;
        background: #fee2e2;
        color: #991b1b;
        border: 1px solid #fca5a5;
        border-bottom-left-radius: 4px;
    }

    .msg-thinking {
        align-self: flex-start;
        background: #f1f5f9;
        color: #64748b;
        border: 1px solid #e2e8f0;
        border-bottom-left-radius: 4px;
        font-size: 0.85rem;
    }

    [data-theme="dark"] .msg-thinking {
        background: #1e293b;
        color: #94a3b8;
        border-color: #334155;
    }

    /* Input area */
    .ai-input-bar {
        padding: 16px 20px;
        border-top: 1px solid #e2e8f0;
        display: flex;
        gap: 10px;
        align-items: center;
        background: #ffffff;
        flex-shrink: 0;
    }

    [data-theme="dark"] .ai-input-bar {
        background: #1e293b;
        border-color: #334155;
    }

    .ai-input-bar input {
        flex: 1;
        padding: 12px 18px;
        border-radius: 24px;
        border: 1.5px solid #e2e8f0;
        outline: none;
        background: #f8fafc;
        color: #1e293b;
        font-size: 0.95rem;
        font-family: inherit;
    }

    [data-theme="dark"] .ai-input-bar input {
        background: #0f172a;
        border-color: #334155;
        color: #f8fafc;
    }

    .ai-input-bar input:focus {
        border-color: #2563eb;
        box-shadow: 0 0 0 3px rgba(37, 99, 235, 0.1);
    }

    .ai-send-btn {
        width: 46px;
        height: 46px;
        border-radius: 50%;
        border: none;
        background: #2563eb;
        color: #fff;
        cursor: pointer;
        display: flex;
        align-items: center;
        justify-content: center;
        font-size: 1rem;
        flex-shrink: 0;
        transition: background 0.2s, transform 0.2s;
    }

    .ai-send-btn:hover {
        background: #1d4ed8;
        transform: scale(1.05);
    }
</style>

<div class="main-content">
    <header class="topbar">
        <div class="topbar-left">
            <button class="topbar-btn hamburger" onclick="toggleSidebar()">
                <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><line x1="3" y1="6" x2="21" y2="6"/><line x1="3" y1="12" x2="21" y2="12"/><line x1="3" y1="18" x2="21" y2="18"/></svg>
            </button>
            <div>
                <h2 style="font-size:1.1rem;margin:0;font-weight:700;">AI Librarian</h2>
                <div class="breadcrumb">Smart Book Assistance</div>
            </div>
        </div>
        <div class="topbar-right">
            <button class="topbar-btn" onclick="toggleTheme()" id="themeToggle" title="Dark/Light Mode"></button>
        </div>
    </header>

    <div class="ai-page-wrapper">
        <div class="ai-chat-box">
            <div class="ai-chat-header">
                <div class="ai-icon"><i class="fas fa-robot"></i></div>
                <div>
                    <h3>AI Library Assistant</h3>
                    <p>Powered by Gemini AI &bull; Ask me anything about books</p>
                </div>
            </div>

            <div id="msgList">
                <div class="msg msg-ai">
                    Hello! 👋 I'm your AI Librarian. I can help you with book recommendations, finding titles, research topics, or any library-related questions. What would you like to know?
                </div>
            </div>

            <div class="ai-input-bar">
                <input type="text" id="chatMsg" placeholder="Type your message here..." autocomplete="off" />
                <button class="ai-send-btn" id="sendBtn" title="Send">
                    <i class="fas fa-paper-plane"></i>
                </button>
            </div>
        </div>
    </div>
</div>

<script>
(function() {
    var CTX = '<c:out value="${ctx}" />';
    var msgList = document.getElementById('msgList');
    var chatInput = document.getElementById('chatMsg');
    var sendBtn = document.getElementById('sendBtn');

    function appendMsg(text, type) {
        var div = document.createElement('div');
        div.className = 'msg msg-' + type;
        if (type === 'ai') {
            div.innerHTML = text.replace(/\*\*(.*?)\*\*/g, '<strong>$1</strong>');
        } else {
            div.textContent = text;
        }
        msgList.appendChild(div);
        msgList.scrollTop = msgList.scrollHeight;
        return div;
    }

    function doSend() {
        var text = chatInput.value.trim();
        if (!text) return;

        // 1) Show user message immediately
        appendMsg(text, 'user');
        chatInput.value = '';
        chatInput.focus();

        // 2) Show thinking indicator
        var thinkEl = appendMsg('Thinking...', 'thinking');

        // 3) Call the AI backend
        var xhr = new XMLHttpRequest();
        xhr.open('POST', CTX + '/student/ai-chat', true);
        xhr.setRequestHeader('Content-Type', 'application/x-www-form-urlencoded');
        xhr.onload = function() {
            thinkEl.remove();
            if (xhr.status === 200) {
                appendMsg(xhr.responseText, 'ai');
            } else {
                appendMsg('Error: Server returned status ' + xhr.status, 'error');
            }
        };
        xhr.onerror = function() {
            thinkEl.remove();
            appendMsg('Error: Could not connect to server. Please try again.', 'error');
        };
        xhr.send('message=' + encodeURIComponent(text));
    }

    sendBtn.addEventListener('click', doSend);
    chatInput.addEventListener('keypress', function(e) {
        if (e.key === 'Enter') doSend();
    });
})();
</script>

<jsp:include page="../shared/footer.jsp"/>
