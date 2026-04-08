<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<jsp:include page="../shared/header.jsp"><jsp:param name="title" value="Manage Admins"/></jsp:include>
<jsp:include page="../shared/sidebar.jsp"/>

<div class="main-content">
  <header class="topbar">
    <div class="topbar-left">
      <button class="topbar-btn hamburger" onclick="toggleSidebar()">☰</button>
      <div><div class="page-title">🧑‍💼 Manage Admins</div></div>
    </div>
    <div class="topbar-right">
      <a href="${pageContext.request.contextPath}/superadmin/admins?action=add" class="btn btn-primary btn-sm">+ Add Admin</a>
      <button class="topbar-btn" onclick="toggleTheme()" id="themeToggle">🌙</button>
    </div>
  </header>

  <div class="page-body">
    <c:if test="${not empty sessionScope.successMessage}">
      <div class="alert alert-success" data-auto-dismiss>✅ ${sessionScope.successMessage}</div>
    </c:if>
    <c:if test="${not empty sessionScope.errorMessage}">
      <div class="alert alert-danger" data-auto-dismiss>⚠️ ${sessionScope.errorMessage}</div>
    </c:if>

    <div class="card">
      <div class="card-header">
        <div class="card-title">All Admins (${admins.size()})</div>
      </div>
      <div class="table-wrapper">
        <table class="data-table">
          <thead>
            <tr><th>#</th><th>Name</th><th>Email</th><th>Status</th><th>Created</th><th>Action</th></tr>
          </thead>
          <tbody>
            <c:forEach var="admin" items="${admins}" varStatus="s">
              <tr>
                <td class="text-muted text-sm">${s.index+1}</td>
                <td>
                  <div class="d-flex align-items-center gap-8">
                    <div class="user-avatar" style="width:32px;height:32px;font-size:.75rem;">
                      ${admin.name.substring(0,1).toUpperCase()}
                    </div>
                    <span style="font-weight:600;font-size:.88rem;">${admin.name}</span>
                  </div>
                </td>
                <td class="text-sm">${admin.email}</td>
                <td>
                  <c:choose>
                    <c:when test="${admin.active}"><span class="badge badge-success">Active</span></c:when>
                    <c:otherwise><span class="badge badge-danger">Inactive</span></c:otherwise>
                  </c:choose>
                </td>
                <td class="text-xs text-muted">${admin.createdAt}</td>
                <td>
                  <a href="${pageContext.request.contextPath}/superadmin/admins?action=delete&id=${admin.id}"
                     class="btn btn-danger btn-xs"
                     onclick="return confirmDelete('Remove admin ${admin.name}? This cannot be undone.')">
                    🗑️ Remove
                  </a>
                </td>
              </tr>
            </c:forEach>
            <c:if test="${empty admins}">
              <tr><td colspan="6" style="text-align:center;padding:32px;color:var(--text-muted);">No admins found.</td></tr>
            </c:if>
          </tbody>
        </table>
      </div>
    </div>
  </div>
</div>
<jsp:include page="../shared/footer.jsp"/>
