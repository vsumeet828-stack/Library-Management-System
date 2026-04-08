<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%
  com.library.model.User _u = (com.library.model.User)
      session.getAttribute(com.library.utils.SessionUtil.ATTR_USER);
  String _role = (_u != null) ? _u.getRole().name() : "";
  String _initial = (_u != null && _u.getName() != null && !_u.getName().isEmpty())
      ? String.valueOf(_u.getName().charAt(0)).toUpperCase() : "?";
  String _path = request.getRequestURI();
%>
<style>
  .nav-item { display:flex; align-items:center; gap:12px; }
  .nav-item .nav-icon { width:16px; text-align:center; flex-shrink:0; font-size:.85rem; opacity:.8; }
</style>
<nav class="sidebar" id="sidebar">
  <div class="sidebar-brand">
    <div class="brand-icon" style="background: var(--primary); color: white; display:flex; align-items:center; justify-content:center; font-size:1rem;">
      <span style="font-size:1.2rem;">&#128218;</span>
    </div>
    <h1>LibNexus</h1>
    <p>Library Management</p>
  </div>

  <div class="sidebar-nav">

    <%-- STUDENT NAV --%>
    <% if ("STUDENT".equals(_role)) { %>
    <div class="nav-section-label">Student Portal</div>

    <a class="nav-item <%= _path.contains("/student/dashboard") ? "active" : "" %>"
       href="${pageContext.request.contextPath}/student/dashboard">
      <svg class="nav-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="3" y="3" width="7" height="7"/><rect x="14" y="3" width="7" height="7"/><rect x="3" y="14" width="7" height="7"/><rect x="14" y="14" width="7" height="7"/></svg>
      Dashboard
    </a>

    <a class="nav-item <%= _path.contains("/student/books") ? "active" : "" %>"
       href="${pageContext.request.contextPath}/student/books">
      <svg class="nav-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M4 19.5A2.5 2.5 0 016.5 17H20"/><path d="M6.5 2H20v20H6.5A2.5 2.5 0 014 19.5v-15A2.5 2.5 0 016.5 2z"/></svg>
      Browse Books
    </a>

    <a class="nav-item <%= _path.contains("/student/issued") ? "active" : "" %>"
       href="${pageContext.request.contextPath}/student/issued">
      <svg class="nav-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><polyline points="1 4 1 10 7 10"/><path d="M3.51 15a9 9 0 102.13-9.36L1 10"/></svg>
      My Borrowed Books
    </a>

    <a class="nav-item <%= _path.contains("/student/notifications") ? "active" : "" %>"
       href="${pageContext.request.contextPath}/student/notifications">
      <svg class="nav-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M18 8A6 6 0 006 8c0 7-3 9-3 9h18s-3-2-3-9"/><path d="M13.73 21a2 2 0 01-3.46 0"/></svg>
      Notifications
      <span class="nav-badge" id="notifBadge" style="display:none;"></span>
    </a>

    <a class="nav-item <%= _path.contains("/student/acquisition-request") ? "active" : "" %>" href="${pageContext.request.contextPath}/student/acquisition-request">
      <svg class="nav-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M12 4v16m8-8H4"/></svg>
      Request a Book
    </a>

    <a class="nav-item <%= _path.contains("/student/profile") ? "active" : "" %>"
       href="${pageContext.request.contextPath}/student/profile">
      <svg class="nav-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M20 21v-2a4 4 0 00-4-4H8a4 4 0 00-4 4v2"/><circle cx="12" cy="7" r="4"/></svg>
      My Profile
    </a>

    <a class="nav-item <%= _path.contains("/student/message-admin") ? "active" : "" %>"
       href="${pageContext.request.contextPath}/student/message-admin">
      <svg class="nav-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M21 15a2 2 0 01-2 2H7l-4 4V5a2 2 0 012-2h14a2 2 0 012 2z"/></svg>
      Message Admin
    </a>

    <div class="nav-section-label">AI Tools</div>
    <a class="nav-item <%= _path.contains("/student/ai-librarian") ? "active" : "" %>"
       href="${pageContext.request.contextPath}/student/ai-librarian">
      <svg class="nav-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M12 2a10 10 0 0 1 10 10c0 5.523-4.477 10-10 10S2 17.523 2 12A10 10 0 0 1 12 2z"/><path d="M12 8v4"/><path d="M12 16h.01"/></svg>
      AI Librarian
    </a>
    <% } %>

    <%-- ADMIN NAV --%>
    <% if ("ADMIN".equals(_role) || "SUPER_ADMIN".equals(_role)) { %>
    <div class="nav-section-label">Operations</div>

    <a class="nav-item <%= _path.contains("/admin/dashboard") ? "active" : "" %>"
       href="${pageContext.request.contextPath}/admin/dashboard">
      <svg class="nav-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><polyline points="22 12 18 12 15 21 9 3 6 12 2 12"/></svg>
      Dashboard
    </a>

    <a class="nav-item <%= _path.contains("/admin/books") ? "active" : "" %>"
       href="${pageContext.request.contextPath}/admin/books">
      <svg class="nav-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M4 19.5A2.5 2.5 0 016.5 17H20"/><path d="M6.5 2H20v20H6.5A2.5 2.5 0 014 19.5v-15A2.5 2.5 0 016.5 2z"/></svg>
      Book Inventory
    </a>

    <a class="nav-item <%= _path.contains("/admin/students") ? "active" : "" %>"
       href="${pageContext.request.contextPath}/admin/students">
      <svg class="nav-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M17 21v-2a4 4 0 00-4-4H5a4 4 0 00-4 4v2"/><circle cx="9" cy="7" r="4"/><path d="M23 21v-2a4 4 0 00-3-3.87"/><path d="M16 3.13a4 4 0 010 7.75"/></svg>
      Students
    </a>

    <a class="nav-item <%= _path.contains("/admin/requests") ? "active" : "" %>"
       href="${pageContext.request.contextPath}/admin/requests">
      <svg class="nav-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><polyline points="22 12 16 12 14 15 10 15 8 12 2 12"/><path d="M5.45 5.11L2 12v6a2 2 0 002 2h16a2 2 0 002-2v-6l-3.45-6.89A2 2 0 0016.76 4H7.24a2 2 0 00-1.79 1.11z"/></svg>
      Book Requests
      <span class="nav-badge" id="reqBadge" style="display:none;"></span>
    </a>

    <a class="nav-item <%= _path.contains("/admin/acquisition-requests") ? "active" : "" %>"
       href="${pageContext.request.contextPath}/admin/acquisition-requests">
      <svg class="nav-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M12 4v16m8-8H4"/></svg>
      Acquisition Requests
    </a>

    <a class="nav-item <%= _path.contains("/admin/issue-return") ? "active" : "" %>"
       href="${pageContext.request.contextPath}/admin/issue-return">
      <svg class="nav-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><polyline points="1 4 1 10 7 10"/><path d="M3.51 15a9 9 0 102.13-9.36L1 10"/></svg>
      Issue &amp; Return
    </a>

    <a class="nav-item <%= _path.contains("/admin/issue-activity") ? "active" : "" %>"
       href="${pageContext.request.contextPath}/admin/issue-activity">
      <svg class="nav-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="12" cy="12" r="10"/><polyline points="12 6 12 12 16 14"/></svg>
      Issue Activity
    </a>

    <a class="nav-item <%= _path.contains("/admin/reports") ? "active" : "" %>"
       href="${pageContext.request.contextPath}/admin/reports">
      <svg class="nav-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><line x1="18" y1="20" x2="18" y2="10"/><line x1="12" y1="20" x2="12" y2="4"/><line x1="6" y1="20" x2="6" y2="14"/></svg>
      Reports &amp; Analytics
    </a>

    <a class="nav-item <%= _path.contains("/admin/messages") ? "active" : "" %>"
       href="${pageContext.request.contextPath}/admin/messages">
      <svg class="nav-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M4 4h16c1.1 0 2 .9 2 2v12c0 1.1-.9 2-2 2H4c-1.1 0-2-.9-2-2V6c0-1.1.9-2 2-2z"/><polyline points="22,6 12,13 2,6"/></svg>
      Messages Received
    </a>
    <% } %>

    <%-- SUPER ADMIN EXTRA --%>
    <% if ("SUPER_ADMIN".equals(_role)) { %>
    <div class="nav-section-label">Administration</div>

    <a class="nav-item <%= _path.contains("/superadmin/dashboard") ? "active" : "" %>"
       href="${pageContext.request.contextPath}/superadmin/dashboard">
      <svg class="nav-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z"/></svg>
      System Overview
    </a>

    <a class="nav-item <%= _path.contains("/superadmin/admins") ? "active" : "" %>"
       href="${pageContext.request.contextPath}/superadmin/admins">
      <svg class="nav-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M20 21v-2a4 4 0 00-4-4H8a4 4 0 00-4 4v2"/><circle cx="12" cy="7" r="4"/></svg>
      Staff Management
    </a>

    <a class="nav-item <%= _path.contains("/superadmin/logs") ? "active" : "" %>"
       href="${pageContext.request.contextPath}/superadmin/logs">
      <svg class="nav-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M14 2H6a2 2 0 00-2 2v16a2 2 0 002 2h12a2 2 0 002-2V8z"/><polyline points="14 2 14 8 20 8"/><line x1="16" y1="13" x2="8" y2="13"/><line x1="16" y1="17" x2="8" y2="17"/><polyline points="10 9 9 9 8 9"/></svg>
      Audit Logs
    </a>

    <a class="nav-item <%= _path.contains("/superadmin/messages") ? "active" : "" %>"
       href="${pageContext.request.contextPath}/superadmin/messages">
      <svg class="nav-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M4 4h16c1.1 0 2 .9 2 2v12c0 1.1-.9 2-2 2H4c-1.1 0-2-.9-2-2V6c0-1.1.9-2 2-2z"/><polyline points="22,6 12,13 2,6"/></svg>
      Messages Received
    </a>
    <% } %>

  </div>

  <div class="sidebar-footer">
    <div class="user-mini">
      <div class="user-avatar"><%= _initial %></div>
      <div class="user-mini-info">
        <div class="name"><%= _u != null ? _u.getName() : "" %></div>
        <div class="role"><%= _role.replace("_", " ") %></div>
      </div>
    </div>
    <a href="${pageContext.request.contextPath}/logout"
       class="btn btn-ghost btn-sm w-100 mt-8" style="justify-content:center; border:1px solid rgba(255,255,255,0.12); gap:8px;">
      <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><path d="M9 21H5a2 2 0 01-2-2V5a2 2 0 012-2h4"/><polyline points="16 17 21 12 16 7"/><line x1="21" y1="12" x2="9" y2="12"/></svg>
      Logout
    </a>
  </div>
</nav>
