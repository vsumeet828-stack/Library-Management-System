<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<jsp:include page="../shared/header.jsp">
  <jsp:param name="title" value="${empty student ? 'Add Student' : 'Edit Student'}"/>
</jsp:include>
<jsp:include page="../shared/sidebar.jsp"/>

<div class="main-content">
  <header class="topbar">
    <div class="topbar-left">
      <button class="topbar-btn hamburger" onclick="toggleSidebar()">☰</button>
      <div><div class="page-title">${empty student ? '➕ Add Student' : '✏️ Edit Student'}</div></div>
    </div>
    <div class="topbar-right">
      <a href="${pageContext.request.contextPath}/admin/students" class="btn btn-ghost btn-sm">← Back</a>
    </div>
  </header>
  <div class="page-body">
    <div class="card" style="max-width:580px;margin:0 auto;">
      <form method="POST" action="${pageContext.request.contextPath}/admin/students">
        <c:if test="${not empty student}">
          <input type="hidden" name="id" value="${student.id}"/>
        </c:if>
        <div class="form-group">
          <label class="form-label">Full Name <span class="required">*</span></label>
          <input type="text" name="name" class="form-control" required value="${student.name}"/>
        </div>
        <div class="form-group">
          <label class="form-label">Email <span class="required">*</span></label>
          <input type="email" name="email" class="form-control" required value="${student.email}"/>
        </div>
        <div class="form-group">
          <label class="form-label">Phone</label>
          <input type="tel" name="phone" class="form-control" value="${student.phone}"/>
        </div>
        <div class="form-group">
          <label class="form-label">Address</label>
          <textarea name="address" class="form-control">${student.address}</textarea>
        </div>
        <c:if test="${empty student}">
          <div class="form-group">
            <label class="form-label">Password <span class="required">*</span></label>
            <input type="password" name="password" class="form-control" required/>
          </div>
        </c:if>
        <div class="d-flex gap-12 mt-16">
          <button type="submit" class="btn btn-primary">💾 Save</button>
          <a href="${pageContext.request.contextPath}/admin/students" class="btn btn-ghost">Cancel</a>
        </div>
      </form>
    </div>
  </div>
</div>
<jsp:include page="../shared/footer.jsp"/>
