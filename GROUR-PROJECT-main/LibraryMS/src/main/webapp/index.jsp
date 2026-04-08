<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%
  // If already logged in, redirect to dashboard; otherwise to login
  com.library.model.User u = (com.library.model.User)
      (session != null ? session.getAttribute("loggedInUser") : null);
  if (u != null) {
    if (u.getRole() == com.library.model.User.Role.SUPER_ADMIN) {
      response.sendRedirect(request.getContextPath() + "/superadmin/dashboard");
    } else if (u.getRole() == com.library.model.User.Role.ADMIN) {
      response.sendRedirect(request.getContextPath() + "/admin/dashboard");
    } else {
      response.sendRedirect(request.getContextPath() + "/student/dashboard");
    }
  } else {
    response.sendRedirect(request.getContextPath() + "/login");
  }
%>
