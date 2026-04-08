<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<jsp:include page="../shared/header.jsp"><jsp:param name="title" value="Manage Students"/></jsp:include>
<jsp:include page="../shared/sidebar.jsp"/>

<div class="main-content">
  <header class="topbar">
    <div class="topbar-left">
      <button class="topbar-btn hamburger" onclick="toggleSidebar()">☰</button>
      <div><div class="page-title">Member Directory</div></div>
    </div>
    <div class="topbar-right">
      <div class="navbar-search">
        <input type="text" placeholder="Global system search..." disabled title="Use table search for directory filtration">
      </div>
      <a href="${pageContext.request.contextPath}/admin/students?action=add" class="btn btn-primary btn-sm">Add New Student</a>
      <button class="topbar-btn" onclick="toggleTheme()" id="themeToggle" title="Toggle Theme">🌙</button>
    </div>
  </header>

  <div class="page-body">
    <c:if test="${not empty sessionScope.successMessage}">
      <div class="alert alert-success" data-auto-dismiss>✅ ${sessionScope.successMessage}</div>
    </c:if>
    <c:if test="${not empty sessionScope.errorMessage}">
      <div class="alert alert-danger" data-auto-dismiss>⚠️ ${sessionScope.errorMessage}</div>
    </c:if>

    <div class="card fade-in">
      <div class="card-header">
        <div class="card-title">Student Records (${students.size()})</div>
      </div>

      <div class="table-wrapper">
        <table class="data-table">
          <thead>
            <tr><th>Name</th><th>Email</th><th>Phone</th><th>Status</th><th>Joined</th><th>Actions</th></tr>
          </thead>
          <tbody>
            <c:forEach var="s" items="${students}">
              <tr>
                <td>
                  <div class="d-flex align-items-center gap-8">
                    <div class="user-avatar" style="width:32px;height:32px;font-size:.75rem;">
                      ${s.name.substring(0,1).toUpperCase()}
                    </div>
                    <span style="font-weight:600;font-size:.88rem;">${s.name}</span>
                  </div>
                </td>
                <td class="text-sm">${s.email}</td>
                <td class="text-sm text-muted">${not empty s.phone ? s.phone : '—'}</td>
                <td>
                  <c:choose>
                    <c:when test="${s.active}"><span class="badge badge-success">Active</span></c:when>
                    <c:otherwise><span class="badge badge-danger">Inactive</span></c:otherwise>
                  </c:choose>
                </td>
                <td class="text-xs text-muted">${s.createdAt}</td>
                <td>
                  <div class="d-flex gap-8">
                    <a href="${pageContext.request.contextPath}/admin/students?action=edit&id=${s.id}"
                       class="btn btn-outline btn-xs">Edit</a>
                    <a href="${pageContext.request.contextPath}/admin/students?action=toggle&id=${s.id}"
                       class="btn btn-ghost btn-xs">${s.active ? 'Deactivate' : 'Activate'}</a>
                    <a href="${pageContext.request.contextPath}/admin/students?action=delete&id=${s.id}"
                       class="btn btn-danger btn-xs"
                       onclick="return confirm('Delete this record?')">Delete</a>
                  </div>
                </td>
              </tr>
            </c:forEach>
          </tbody>
        </table>
      </div>
    </div>
  </div>
</div>
<jsp:include page="../shared/footer.jsp"/>
