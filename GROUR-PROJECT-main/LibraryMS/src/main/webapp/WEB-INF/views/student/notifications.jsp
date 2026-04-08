<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
  <%@ taglib prefix="c" uri="jakarta.tags.core" %>
    <jsp:include page="../shared/header.jsp">
      <jsp:param name="title" value="Notifications" />
    </jsp:include>
    <jsp:include page="../shared/sidebar.jsp" />

    <div class="main-content">
      <!-- Small Academic Topbar -->
      <header class="topbar academic-topbar">
        <div class="topbar-left">
          <button class="topbar-btn hamburger" onclick="toggleSidebar()">☰</button>
          <div class="welcome-text">
            <h2 style="font-size: 1.15rem; margin:0; color:var(--academic-primary); font-weight: 700;">Notices & Alerts
            </h2>
            <span class="breadcrumb">Updates regarding your circulation record</span>
          </div>
        </div>
      </header>

      <div class="page-padding">
        <div class="academic-table-container"
          style="max-width:800px; margin: 40px auto; padding: 32px; box-shadow: 0 4px 6px -1px rgba(0, 0, 0, 0.05); min-height: 400px; display: flex; flex-direction: column;">
          <div class="section-title">
            <h3>📬 Recent Notices</h3>
          </div>

          <c:choose>
            <c:when test="${empty notifications}">
              <div class="empty-state">
                <div style="font-size:2.5rem; margin-bottom:12px;">🔕</div>
                <h4 style="margin: 0 0 8px; color: var(--text-primary); font-size: 1.1rem;">No Active Notices</h4>
                <p style="margin: 0; color: var(--text-secondary);">You are completely up-to-date with your library
                  notifications.</p>
              </div>
            </c:when>
            <c:otherwise>
              <div style="display: flex; flex-direction: column; gap: 12px; margin-top: 16px;">
                <c:forEach var="n" items="${notifications}">
                  <div class="notif-item"
                    style="display: flex; gap: 16px; padding: 16px; border: 1px solid #e2e8f0; border-radius: 4px; background: #fff; align-items: flex-start;">
                    <div class="notif-dot-type ${n.type}"
                      style="width: 12px; height: 12px; border-radius: 50%; margin-top: 4px; flex-shrink: 0;"></div>
                    <div style="flex:1;">
                      <div style="font-weight:700; font-size:1rem; color: #1e293b; margin-bottom: 6px;">${n.title}</div>
                      <div style="font-size:0.9rem; color: #475569; margin-bottom: 8px;">${n.message}</div>
                      <div style="font-size:0.75rem; color: #94a3b8; font-weight: 600;">${n.createdAt}</div>
                    </div>
                  </div>
                </c:forEach>
              </div>
            </c:otherwise>
          </c:choose>
        </div>
      </div>
    </div>
    <jsp:include page="../shared/footer.jsp" />