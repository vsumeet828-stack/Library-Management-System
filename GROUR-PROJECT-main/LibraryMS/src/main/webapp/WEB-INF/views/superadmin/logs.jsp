<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<jsp:include page="../shared/header.jsp"><jsp:param name="title" value="System Logs"/></jsp:include>
<jsp:include page="../shared/sidebar.jsp"/>

<div class="main-content">
  <header class="topbar">
    <div class="topbar-left">
      <button class="topbar-btn hamburger" onclick="toggleSidebar()">☰</button>
      <div>
        <div class="page-title">🗒️ System Audit Logs</div>
        <div class="breadcrumb">Last 200 events</div>
      </div>
    </div>
    <div class="topbar-right">
      <button class="topbar-btn" onclick="toggleTheme()" id="themeToggle">🌙</button>
    </div>
  </header>

  <div class="page-body">
    <div class="card">
      <div class="card-header">
        <div class="card-title">Audit Trail</div>
        <input type="text" id="logSearch" class="form-control"
               placeholder="Filter logs…" style="width:240px;"/>
      </div>

      <div class="table-wrapper">
        <table class="data-table" id="logsTable">
          <thead>
            <tr>
              <th>#</th>
              <th>Timestamp</th>
              <th>User</th>
              <th>Action</th>
              <th>Description</th>
              <th>IP Address</th>
            </tr>
          </thead>
          <tbody>
            <c:forEach var="log" items="${logs}" varStatus="s">
              <tr>
                <td class="text-muted text-xs">${s.index+1}</td>
                <td class="text-xs" style="white-space:nowrap;">${log.created_at}</td>
                <td class="text-sm">
                  <c:choose>
                    <c:when test="${not empty log.user_name}">
                      <span style="font-weight:600;">${log.user_name}</span>
                    </c:when>
                    <c:otherwise><span class="text-muted">System</span></c:otherwise>
                  </c:choose>
                </td>
                <td>
                  <%-- Colour-code common action types --%>
                  <c:choose>
                    <c:when test="${log.action.contains('LOGIN_SUCCESS')}">
                      <span class="badge badge-success">${log.action}</span>
                    </c:when>
                    <c:when test="${log.action.contains('LOGIN_FAILED')}">
                      <span class="badge badge-danger">${log.action}</span>
                    </c:when>
                    <c:when test="${log.action.contains('DELETE') or log.action.contains('REMOVED')}">
                      <span class="badge badge-danger">${log.action}</span>
                    </c:when>
                    <c:when test="${log.action.contains('CREATED') or log.action.contains('ADDED')}">
                      <span class="badge badge-success">${log.action}</span>
                    </c:when>
                    <c:when test="${log.action.contains('UPDATED')}">
                      <span class="badge badge-info">${log.action}</span>
                    </c:when>
                    <c:otherwise>
                      <span class="badge badge-muted">${log.action}</span>
                    </c:otherwise>
                  </c:choose>
                </td>
                <td class="text-sm text-muted">${log.description}</td>
                <td class="text-xs text-muted">${log.ip_address}</td>
              </tr>
            </c:forEach>
            <c:if test="${empty logs}">
              <tr>
                <td colspan="6" style="text-align:center; padding:40px; color:var(--text-muted);">
                  No logs yet.
                </td>
              </tr>
            </c:if>
          </tbody>
        </table>
      </div>
    </div>
  </div>
</div>

<script src="${pageContext.request.contextPath}/js/app.js"></script>
<script>
  filterTable('logSearch', 'logsTable');
</script>
<jsp:include page="../shared/footer.jsp"/>
