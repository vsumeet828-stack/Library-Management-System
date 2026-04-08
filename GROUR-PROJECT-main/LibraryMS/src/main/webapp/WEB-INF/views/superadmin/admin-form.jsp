<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<jsp:include page="../shared/header.jsp"><jsp:param name="title" value="Add Admin"/></jsp:include>
<jsp:include page="../shared/sidebar.jsp"/>

<div class="main-content">
  <header class="topbar">
    <div class="topbar-left">
      <button class="topbar-btn hamburger" onclick="toggleSidebar()">☰</button>
      <div><div class="page-title">➕ Add New Admin</div></div>
    </div>
    <div class="topbar-right">
      <a href="${pageContext.request.contextPath}/superadmin/admins" class="btn btn-ghost btn-sm">← Back</a>
    </div>
  </header>

  <div class="page-body">
    <c:if test="${not empty sessionScope.errorMessage}">
      <div class="alert alert-danger" data-auto-dismiss>⚠️ ${sessionScope.errorMessage}</div>
    </c:if>

    <div class="card" style="max-width:520px; margin:0 auto;">
      <div class="card-header">
        <div class="card-title">Admin Account Details</div>
        <div class="card-subtitle">New admin will have full library management access</div>
      </div>
      <form method="POST" action="${pageContext.request.contextPath}/superadmin/admins">
        <div class="form-group">
          <label class="form-label">Full Name <span class="required">*</span></label>
          <input type="text" name="name" class="form-control" required
                 placeholder="Admin full name" autofocus/>
        </div>
        <div class="form-group">
          <label class="form-label">Email Address <span class="required">*</span></label>
          <input type="email" name="email" class="form-control" required
                 placeholder="admin@library.com"/>
        </div>
        <div class="form-group">
          <label class="form-label">Password <span class="required">*</span></label>
          <input type="password" name="password" id="pw" class="form-control" required
                 placeholder="Min 8 characters" minlength="6"/>
        </div>
        <div class="form-group">
          <label class="form-label">Confirm Password <span class="required">*</span></label>
          <input type="password" name="confirmPassword" id="cpw" class="form-control" required
                 placeholder="Repeat password"/>
        </div>

        <div class="alert alert-info" style="font-size:.82rem;">
          🔐 Admin can manage books, students, and requests — but cannot create other admins.
        </div>

        <div class="d-flex gap-12 mt-16">
          <button type="submit" class="btn btn-primary" onclick="return validatePw()">
            🧑‍💼 Create Admin
          </button>
          <a href="${pageContext.request.contextPath}/superadmin/admins" class="btn btn-ghost">Cancel</a>
        </div>
      </form>
    </div>
  </div>
</div>
<script src="${pageContext.request.contextPath}/js/app.js"></script>
<script>
  function validatePw() {
    const pw = document.getElementById('pw').value;
    const cpw = document.getElementById('cpw').value;
    if (pw !== cpw) { alert('Passwords do not match!'); return false; }
    return true;
  }
</script>
<jsp:include page="../shared/footer.jsp"/>
