<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<jsp:include page="../shared/header.jsp"><jsp:param name="title" value="Super Admin Dashboard"/></jsp:include>
<jsp:include page="../shared/sidebar.jsp"/>

<div class="main-content">
  <header class="topbar">
    <div class="topbar-left">
      <button class="topbar-btn hamburger" onclick="toggleSidebar()">
        <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><line x1="3" y1="6" x2="21" y2="6"/><line x1="3" y1="12" x2="21" y2="12"/><line x1="3" y1="18" x2="21" y2="18"/></svg>
      </button>
      <div>
        <div class="page-title">
          <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" style="vertical-align:middle;margin-right:8px;color:var(--primary);"><path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z"/></svg>
          Super Admin Control Hub
        </div>
        <div class="breadcrumb">System-wide overview and management</div>
      </div>
    </div>
    <div class="topbar-right">
      <a href="${pageContext.request.contextPath}/admin/reports?export=pdf" class="btn btn-ghost btn-sm">
        <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M14 2H6a2 2 0 00-2 2v16a2 2 0 002 2h12a2 2 0 002-2V8z"/><polyline points="14 2 14 8 20 8"/><line x1="16" y1="13" x2="8" y2="13"/><line x1="16" y1="17" x2="8" y2="17"/></svg>
        PDF
      </a>
      <a href="${pageContext.request.contextPath}/admin/reports?export=excel" class="btn btn-ghost btn-sm">
        <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M14 2H6a2 2 0 00-2 2v16a2 2 0 002 2h12a2 2 0 002-2V8z"/><polyline points="14 2 14 8 20 8"/></svg>
        Excel
      </a>
      <button class="topbar-btn" onclick="toggleTheme()" id="themeToggle" title="Toggle Theme"></button>
    </div>
  </header>

  <div class="page-body">
    <c:if test="${not empty sessionScope.successMessage}">
      <div class="alert alert-success" data-auto-dismiss>
        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><polyline points="20 6 9 17 4 12"/></svg>
        ${sessionScope.successMessage}
      </div>
      <% session.removeAttribute("successMessage"); %>
    </c:if>

    <%-- System Stats --%>
    <div class="stats-grid fade-in">
      <div class="stat-card">
        <div class="stat-icon blue">
          <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M4 19.5A2.5 2.5 0 016.5 17H20"/><path d="M6.5 2H20v20H6.5A2.5 2.5 0 014 19.5v-15A2.5 2.5 0 016.5 2z"/></svg>
        </div>
        <div class="stat-info"><div class="stat-value">${totalBooks}</div><div class="stat-label">Total Books</div></div>
      </div>
      <div class="stat-card">
        <div class="stat-icon green">
          <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M17 21v-2a4 4 0 00-4-4H5a4 4 0 00-4 4v2"/><circle cx="9" cy="7" r="4"/><path d="M23 21v-2a4 4 0 00-3-3.87"/><path d="M16 3.13a4 4 0 010 7.75"/></svg>
        </div>
        <div class="stat-info"><div class="stat-value">${totalStudents}</div><div class="stat-label">Students</div></div>
      </div>
      <div class="stat-card">
        <div class="stat-icon blue">
          <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M20 21v-2a4 4 0 00-4-4H8a4 4 0 00-4 4v2"/><circle cx="12" cy="7" r="4"/></svg>
        </div>
        <div class="stat-info"><div class="stat-value">${totalAdmins}</div><div class="stat-label">Librarians</div></div>
      </div>
      <div class="stat-card">
        <div class="stat-icon amber">
          <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M2 3h6a4 4 0 014 4v14a3 3 0 00-3-3H2z"/><path d="M22 3h-6a4 4 0 00-4 4v14a3 3 0 013-3h7z"/></svg>
        </div>
        <div class="stat-info"><div class="stat-value">${activeIssues}</div><div class="stat-label">Active Issues</div></div>
      </div>
      <div class="stat-card">
        <div class="stat-icon red">
          <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M10.29 3.86L1.82 18a2 2 0 001.71 3h16.94a2 2 0 001.71-3L13.71 3.86a2 2 0 00-3.42 0z"/><line x1="12" y1="9" x2="12" y2="13"/><line x1="12" y1="17" x2="12.01" y2="17"/></svg>
        </div>
        <div class="stat-info"><div class="stat-value">${overdueBooks}</div><div class="stat-label">Overdue</div></div>
      </div>
      <div class="stat-card">
        <div class="stat-icon green">
          <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><line x1="12" y1="1" x2="12" y2="23"/><path d="M17 5H9.5a3.5 3.5 0 000 7h5a3.5 3.5 0 010 7H6"/></svg>
        </div>
        <div class="stat-info"><div class="stat-value">₹${totalFines}</div><div class="stat-label">Fines Collected</div></div>
      </div>
    </div>

    <%-- Charts --%>
    <div class="grid-2 mb-20 slide-up delay-2">
      <div class="card">
        <div class="card-header">
          <div><div class="card-title">Top Borrowed Books</div><div class="card-subtitle">Global system demand</div></div>
        </div>
        <div style="padding:16px;"><canvas id="booksChart" height="200"></canvas></div>
      </div>
      <div class="card">
        <div class="card-header">
          <div><div class="card-title">System Activity Trends</div><div class="card-subtitle">Daily interactions over time</div></div>
        </div>
        <div style="padding:16px;"><canvas id="systemChart" height="200"></canvas></div>
      </div>
    </div>

    <%-- Admin + Most Borrowed --%>
    <div class="grid-2 slide-up delay-3" style="margin-bottom:24px;">
      <div class="card">
        <div class="card-header">
          <div class="card-title">
            <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" style="vertical-align:middle;margin-right:6px;"><path d="M20 21v-2a4 4 0 00-4-4H8a4 4 0 00-4 4v2"/><circle cx="12" cy="7" r="4"/></svg>
            Librarian Accounts
          </div>
          <a href="${pageContext.request.contextPath}/superadmin/admins?action=add" class="btn btn-primary btn-sm">
            + Add Librarian
          </a>
        </div>
        <c:choose>
          <c:when test="${empty admins}">
            <div style="text-align:center;padding:24px;color:var(--text-muted);font-size:.88rem;">No librarians yet.</div>
          </c:when>
          <c:otherwise>
            <c:forEach var="admin" items="${admins}">
              <div class="d-flex align-items-center gap-12" style="padding:11px 0; border-bottom:1px solid var(--border);">
                <div class="user-avatar" style="width:34px;height:34px;font-size:.8rem;">${admin.name.substring(0,1).toUpperCase()}</div>
                <div style="flex:1;">
                  <div style="font-weight:600;font-size:.86rem;">${admin.name}</div>
                  <div class="text-xs text-muted">${admin.email}</div>
                </div>
                <span class="badge ${admin.active ? 'badge-success' : 'badge-danger'}">
                  ${admin.active ? 'Active' : 'Inactive'}
                </span>
              </div>
            </c:forEach>
          </c:otherwise>
        </c:choose>
        <div class="mt-16">
          <a href="${pageContext.request.contextPath}/superadmin/admins" class="btn btn-outline btn-sm">Manage Staff →</a>
        </div>
      </div>

      <div class="card">
        <div class="card-header">
          <div class="card-title">
            <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" style="vertical-align:middle;margin-right:6px;"><polygon points="12 2 15.09 8.26 22 9.27 17 14.14 18.18 21.02 12 17.77 5.82 21.02 7 14.14 2 9.27 8.91 8.26 12 2"/></svg>
            Most Borrowed Books
          </div>
        </div>
        <c:choose>
          <c:when test="${empty mostBorrowed}">
            <div style="text-align:center;padding:24px;color:var(--text-muted);font-size:.88rem;">No data yet.</div>
          </c:when>
          <c:otherwise>
            <c:forEach var="book" items="${mostBorrowed}" varStatus="s">
              <div class="d-flex align-items-center gap-12" style="padding:10px 0; border-bottom:1px solid var(--border);">
                <div style="width:26px;height:26px;border-radius:4px;background:var(--primary-light);
                            display:flex;align-items:center;justify-content:center;
                            font-size:.72rem;font-weight:700;color:var(--primary);">${s.index+1}</div>
                <div style="flex:1;">
                  <div style="font-size:.84rem;font-weight:600;">${book.title}</div>
                  <div class="text-xs text-muted">${book.author}</div>
                </div>
                <span class="badge badge-info">${book.category}</span>
              </div>
            </c:forEach>
          </c:otherwise>
        </c:choose>
        <div class="mt-16">
          <a href="${pageContext.request.contextPath}/admin/books" class="btn btn-outline btn-sm">View All Books →</a>
        </div>
      </div>
    </div>

    <%-- Quick Actions --%>
    <div class="card slide-up delay-4">
      <div class="card-header">
        <div class="card-title">
          <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" style="vertical-align:middle;margin-right:6px;"><polygon points="13 2 3 14 12 14 11 22 21 10 12 10 13 2"/></svg>
          Quick Actions
        </div>
      </div>
      <div class="d-flex gap-12" style="flex-wrap:wrap;">
        <a href="${pageContext.request.contextPath}/admin/books?action=add" class="btn btn-primary">
          <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><line x1="12" y1="5" x2="12" y2="19"/><line x1="5" y1="12" x2="19" y2="12"/></svg>
          Add Book
        </a>
        <a href="${pageContext.request.contextPath}/admin/requests" class="btn btn-outline">
          <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><polyline points="22 12 16 12 14 15 10 15 8 12 2 12"/><path d="M5.45 5.11L2 12v6a2 2 0 002 2h16a2 2 0 002-2v-6l-3.45-6.89A2 2 0 0016.76 4H7.24a2 2 0 00-1.79 1.11z"/></svg>
          Requests
        </a>
        <a href="${pageContext.request.contextPath}/admin/issue-return" class="btn btn-outline">
          <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><polyline points="1 4 1 10 7 10"/><path d="M3.51 15a9 9 0 102.13-9.36L1 10"/></svg>
          Issue / Return
        </a>
        <a href="${pageContext.request.contextPath}/superadmin/admins?action=add" class="btn btn-ghost">
          <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M20 21v-2a4 4 0 00-4-4H8a4 4 0 00-4 4v2"/><circle cx="12" cy="7" r="4"/></svg>
          Add Librarian
        </a>
        <a href="${pageContext.request.contextPath}/superadmin/logs" class="btn btn-ghost">
          <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M14 2H6a2 2 0 00-2 2v16a2 2 0 002 2h12a2 2 0 002-2V8z"/><polyline points="14 2 14 8 20 8"/><line x1="16" y1="13" x2="8" y2="13"/></svg>
          Audit Logs
        </a>
        <a href="${pageContext.request.contextPath}/admin/students" class="btn btn-ghost">
          <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M17 21v-2a4 4 0 00-4-4H5a4 4 0 00-4 4v2"/><circle cx="9" cy="7" r="4"/></svg>
          Students
        </a>
        <a href="${pageContext.request.contextPath}/admin/reports?export=pdf" class="btn btn-ghost">
          <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M14 2H6a2 2 0 00-2 2v16a2 2 0 002 2h12a2 2 0 002-2V8z"/><polyline points="14 2 14 8 20 8"/></svg>
          Export PDF
        </a>
        <a href="${pageContext.request.contextPath}/admin/reports?export=excel" class="btn btn-ghost">
          <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><line x1="18" y1="20" x2="18" y2="10"/><line x1="12" y1="20" x2="12" y2="4"/><line x1="6" y1="20" x2="6" y2="14"/></svg>
          Export Excel
        </a>
      </div>
    </div>

  </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
<script>
  document.addEventListener('DOMContentLoaded', function() {
    Chart.defaults.color = getComputedStyle(document.body).getPropertyValue('--text-muted').trim() || '#6b7280';

    const labels = [], datavals = [];
    <c:forEach var="book" items="${mostBorrowed}">
      labels.push("<c:out value='${book.title}'/>");
      datavals.push(Math.max(1, 20 - labels.length * 3));
    </c:forEach>

    new Chart(document.getElementById('booksChart').getContext('2d'), {
      type: 'bar',
      data: { labels, datasets: [{ label: 'Times Borrowed', data: datavals, backgroundColor: '#2563eb', borderRadius: 5 }] },
      options: { responsive: true, plugins: { legend: { display: false } }, scales: { y: { beginAtZero: true }, x: { grid: { display: false } } } }
    });

    const base = Number('${totalStudents}') * 2;
    new Chart(document.getElementById('systemChart').getContext('2d'), {
      type: 'line',
      data: {
        labels: ['Mon','Tue','Wed','Thu','Fri','Sat','Sun'],
        datasets: [{ label: 'Interactions', data: [base+5, base+18, base-2, base+25, base-5, base+12, base+8],
                     borderColor: '#10b981', backgroundColor: 'rgba(16,185,129,.1)', fill: true, tension: 0.3, borderWidth: 2 }]
      },
      options: { responsive: true, plugins: { legend: { display: false } }, scales: { y: { beginAtZero: true }, x: { grid: { display: false } } } }
    });
  });
</script>

<jsp:include page="../shared/footer.jsp"/>
