<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<jsp:include page="../shared/header.jsp"><jsp:param name="title" value="My Dashboard"/></jsp:include>
<jsp:include page="../shared/sidebar.jsp"/>

<style>
    :root {
        --dash-gap: 24px;
        --card-radius: 12px;
        --card-shadow: 0 4px 6px -1px rgb(0 0 0 / 0.1), 0 2px 4px -2px rgb(0 0 0 / 0.1);
        --card-bg: white;
        --border-color: #e2e8f0;
    }
    .dark-mode {
        --card-bg: #1e293b;
        --card-shadow: 0 4px 6px -1px rgb(0 0 0 / 0.5);
        --border-color: #334155;
    }

    .dashboard-container {
        max-width: 1400px;
        margin: 0 auto;
        padding: var(--dash-gap);
        display: grid;
        grid-template-columns: repeat(12, 1fr);
        gap: var(--dash-gap);
    }
    
    .dash-section {
        background: var(--card-bg);
        border-radius: var(--card-radius);
        box-shadow: var(--card-shadow);
        border: 1px solid var(--border-color);
        padding: 24px;
        display: flex;
        flex-direction: column;
    }
    
    .dash-title {
        font-size: 1.1rem;
        font-weight: 700;
        margin: 0 0 16px 0;
        display: flex;
        align-items: center;
        gap: 8px;
        color: var(--text-primary);
    }

    /* Grid Areas */
    .sect-reading { grid-column: span 12; }
    .sect-stats   { grid-column: span 12; }
    .sect-magic   { grid-column: span 12; }
    .sect-popular { grid-column: span 12; }
    .sect-requests { grid-column: span 12; }

    @media (min-width: 768px) {
        .sect-reading { grid-column: span 8; }
        .sect-stats   { grid-column: span 4; }
        .sect-magic   { grid-column: span 8; }
    }

    @media (min-width: 1024px) {
        .sect-reading { grid-column: span 8; }
        .sect-stats   { grid-column: span 4; }
        .sect-magic   { grid-column: span 8; }
    }

    /* Book Cards */
    .book-grid {
        display: grid;
        grid-template-columns: repeat(auto-fit, minmax(140px, 1fr));
        gap: 16px;
        width: 100%;
    }

    .book-card {
        background: var(--card-bg);
        border: 1px solid var(--border-color);
        border-radius: 8px;
        overflow: hidden;
        transition: transform 0.2s, box-shadow 0.2s;
        cursor: pointer;
        display: flex;
        flex-direction: column;
    }
    .book-card:hover {
        transform: translateY(-4px);
        box-shadow: 0 10px 15px -3px rgb(0 0 0 / 0.1);
    }

    .book-cover {
        width: 100%;
        aspect-ratio: 2/3;
        object-fit: cover;
        background: #f1f5f9;
        display: flex;
        align-items: center;
        justify-content: center;
    }

    .book-info {
        padding: 12px;
        flex-grow: 1;
        display: flex;
        flex-direction: column;
    }

    .book-title {
        font-weight: 600;
        font-size: 0.9rem;
        color: var(--text-primary);
        display: -webkit-box;
        -webkit-line-clamp: 2;
        line-clamp: 2;
        -webkit-box-orient: vertical;
        overflow: hidden;
        margin-bottom: 4px;
        line-height: 1.3;
    }

    .book-author {
        font-size: 0.8rem;
        color: var(--text-muted);
        white-space: nowrap;
        overflow: hidden;
        text-overflow: ellipsis;
    }

    /* Skeletons */
    .skeleton {
        animation: pulse 2s cubic-bezier(0.4, 0, 0.6, 1) infinite;
        background: #e2e8f0;
    }
    .dark-mode .skeleton { background: #334155; }
    
    @keyframes pulse {
        0%, 100% { opacity: 1; }
        50% { opacity: .5; }
    }

    .stat-item {
        display: flex;
        align-items: center;
        gap: 16px;
        padding: 12px 0;
        border-bottom: 1px solid var(--border-color);
    }
    .stat-item:last-child { border-bottom: none; }
</style>

<div class="main-content">
  <header class="topbar">
    <div class="topbar-left">
      <button class="topbar-btn hamburger" onclick="toggleSidebar()">
        <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><line x1="3" y1="6" x2="21" y2="6"/><line x1="3" y1="12" x2="21" y2="12"/><line x1="3" y1="18" x2="21" y2="18"/></svg>
      </button>
      <div>
        <h2 style="font-size:1.1rem;margin:0;font-weight:700;">
          Welcome back, <span style="color:var(--primary);">${not empty loggedInUser.name ? loggedInUser.name.split(' ')[0] : 'Student'}</span> 👋
        </h2>
        <div class="breadcrumb">University Library Portal</div>
      </div>
    </div>
    <div class="topbar-right">
      <a href="${pageContext.request.contextPath}/student/notifications" class="topbar-btn" title="Notifications" style="position:relative;">
        <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M18 8A6 6 0 006 8c0 7-3 9-3 9h18s-3-2-3-9"/><path d="M13.73 21a2 2 0 01-3.46 0"/></svg>
        <c:if test="${unreadCount > 0}"><span class="notif-dot"></span></c:if>
      </a>
      <button class="topbar-btn" onclick="toggleTheme()" id="themeToggle" title="Dark/Light Mode"></button>
    </div>
  </header>

  <div class="page-body" style="padding:0;">
    <div class="dashboard-container">
        
        <%-- Alerts --%>
        <div style="grid-column: span 12; width: 100%;">
            <c:if test="${not empty sessionScope.successMessage}">
            <div class="alert alert-success" data-auto-dismiss>
                ${sessionScope.successMessage}
            </div>
            <% session.removeAttribute("successMessage"); %>
            </c:if>
            <c:if test="${not empty sessionScope.errorMessage}">
            <div class="alert alert-danger" data-auto-dismiss>
                ${sessionScope.errorMessage}
            </div>
            <% session.removeAttribute("errorMessage"); %>
            </c:if>
            <c:forEach var="ib" items="${activeIssues}">
            <c:if test="${ib.status.name() eq 'OVERDUE'}">
                <div class="alert alert-danger" style="margin-bottom:12px;">
                <strong>Overdue!</strong> "${ib.bookTitle}" was due on ${ib.dueDate}. Please return it immediately.
                </div>
            </c:if>
            </c:forEach>
        </div>

        <%-- 1. Currently Reading --%>
        <div class="dash-section sect-reading">
            <div style="display:flex; justify-content:space-between; align-items:center;">
                <h3 class="dash-title"><i class="fas fa-book-reader" style="color:var(--primary);"></i> Currently Reading</h3>
                <a href="${pageContext.request.contextPath}/student/issued" class="btn btn-ghost btn-xs">History</a>
            </div>
            
            <c:choose>
                <c:when test="${empty activeIssues}">
                    <div style="flex:1; display:flex; flex-direction:column; align-items:center; justify-content:center; color:var(--text-muted); padding: 40px 0;">
                        <i class="fas fa-ghost fa-3x" style="opacity:0.2; margin-bottom:16px;"></i>
                        <p>You aren't reading any books right now.</p>
                        <a href="${pageContext.request.contextPath}/student/books" class="btn btn-primary btn-sm" style="margin-top:16px;">Browse Library</a>
                    </div>
                </c:when>
                <c:otherwise>
                    <div style="display:flex; flex-direction:column; gap:12px; margin-top:12px;">
                        <c:forEach var="ib" items="${activeIssues}">
                            <div style="border:1px solid var(--border-color); border-radius:8px; padding:16px; display:flex; justify-content:space-between; align-items:center;">
                                <div>
                                    <div style="font-weight:700; color:var(--text-primary); margin-bottom:4px;">${ib.bookTitle}</div>
                                    <div style="font-size:0.8rem; color:var(--text-muted);">${ib.bookAuthor}</div>
                                </div>
                                <div style="text-align:right;">
                                    <span class="badge ${ib.status.name() eq 'OVERDUE' ? 'badge-danger' : 'badge-info'}" style="margin-bottom:6px; display:inline-block;">
                                        ${ib.status.name() eq 'OVERDUE' ? 'OVERDUE' : 'ISSUED'}
                                    </span>
                                    <div style="font-size:0.75rem; color:var(--text-muted);">Due: <strong class="local-date" data-date="${ib.dueDate}"></strong></div>
                                </div>
                            </div>
                        </c:forEach>
                    </div>
                </c:otherwise>
            </c:choose>
        </div>

        <%-- 2. Stats Summary --%>
        <div class="dash-section sect-stats">
            <h3 class="dash-title">Library Stats</h3>
            <div style="flex:1; display:flex; flex-direction:column; justify-content:center;">
                <div class="stat-item">
                    <div class="stat-icon blue" style="width:48px; height:48px; font-size:1.2rem; border-radius:12px; display:flex; align-items:center; justify-content:center; background:#eff6ff; color:#3b82f6;"><i class="fas fa-layer-group"></i></div>
                    <div>
                        <div style="font-weight:800; font-size:1.4rem;">${totalBooks}</div>
                        <div style="font-size:0.8rem; color:var(--text-muted);">Total In Catalog</div>
                    </div>
                </div>
                <div class="stat-item">
                    <div class="stat-icon amber" style="width:48px; height:48px; font-size:1.2rem; border-radius:12px; display:flex; align-items:center; justify-content:center; background:#fffbeb; color:#f59e0b;"><i class="fas fa-paper-plane"></i></div>
                    <div>
                        <div style="font-weight:800; font-size:1.4rem;">${myRequests.size()}</div>
                        <div style="font-size:0.8rem; color:var(--text-muted);">Active Borrow Requests</div>
                    </div>
                </div>
            </div>
        </div>









        <%-- 6. My Acquisition Requests --%>
        <div class="dash-section sect-requests">
            <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:16px;">
                <h3 class="dash-title"><i class="fas fa-shopping-basket" style="color:var(--primary);"></i> My Acquisition Requests</h3>
                <button onclick="openAcquisitionModal()" class="btn btn-primary btn-xs">+ New Request</button>
            </div>
            <div style="overflow-x:auto;">
                <table class="table" style="font-size:0.9rem; width:100%;">
                    <thead>
                        <tr>
                            <th>Book Title</th>
                            <th>Author</th>
                            <th>Status</th>
                            <th>Requested On</th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:choose>
                            <c:when test="${empty myAcquisitions}">
                                <tr>
                                    <td colspan="4" style="text-align:center; padding:30px; color:var(--text-muted);">No acquisition requests yet.</td>
                                </tr>
                            </c:when>
                            <c:otherwise>
                                <c:forEach var="req" items="${myAcquisitions}" end="4">
                                    <tr>
                                        <td style="font-weight:600;">${req.title}</td>
                                        <td>${req.author}</td>
                                        <td>
                                            <span class="badge ${req.status eq 'PENDING' ? 'badge-info' : (req.status eq 'APPROVED' ? 'badge-success' : 'badge-danger')}">
                                                ${req.status}
                                            </span>
                                        </td>
                                        <td><fmt:parseDate value="${req.createdAt}" pattern="yyyy-MM-dd'T'HH:mm" var="parsedDate" type="both" /><fmt:formatDate value="${parsedDate}" pattern="MMM dd, yyyy" /></td>
                                    </tr>
                                </c:forEach>
                            </c:otherwise>
                        </c:choose>
                    </tbody>
                </table>
            </div>
        </div>

    </div>
  </div>
</div>

<script>
document.addEventListener("DOMContentLoaded", function() {
    // Auto-format dates
    document.querySelectorAll('.local-date').forEach(el => {
        if(el.dataset.date) {
            el.innerText = new Date(el.dataset.date).toLocaleDateString(undefined, {
                year: 'numeric', month: 'short', day: 'numeric'
            });
        }
    });

});
</script>


<jsp:include page="../shared/footer.jsp"/>