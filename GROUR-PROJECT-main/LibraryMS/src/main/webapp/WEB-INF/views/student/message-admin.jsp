<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<jsp:include page="../shared/header.jsp"><jsp:param name="title" value="Contact Administration"/></jsp:include>
<jsp:include page="../shared/sidebar.jsp"/>

<div class="main-content">
  <header class="topbar">
    <div class="topbar-left">
      <button class="topbar-btn hamburger" onclick="toggleSidebar()">
        <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><line x1="3" y1="6" x2="21" y2="6"/><line x1="3" y1="12" x2="21" y2="12"/><line x1="3" y1="18" x2="21" y2="18"/></svg>
      </button>
      <div>
        <h2 style="font-size:1.1rem;margin:0;font-weight:700;">Contact Administration</h2>
        <div class="breadcrumb">Student Portal / Message Admin</div>
      </div>
    </div>
    <div class="topbar-right">
      <button class="topbar-btn" onclick="toggleTheme()" id="themeToggle" title="Dark/Light Mode"></button>
    </div>
  </header>

  <div class="page-body">
    <div style="max-width: 800px; margin: 0 auto; width: 100%;">
      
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

      <div style="background:var(--card-bg, #fff); border:1px solid var(--border-color, #e2e8f0); border-radius:12px; padding:30px; box-shadow:0 4px 6px -1px rgb(0 0 0 / 0.1);">
        <div style="display:flex; align-items:center; gap:16px; margin-bottom:24px;">
            <div style="width:48px; height:48px; border-radius:12px; background:var(--primary); color:white; display:flex; align-items:center; justify-content:center; font-size:1.4rem;">
                <i class="fas fa-headset"></i>
            </div>
            <div>
                <h3 style="margin:0; font-weight:700; font-size:1.2rem;">How can we help?</h3>
                <p style="margin:4px 0 0 0; color:var(--text-muted); font-size:0.9rem;">Send a direct message to the Librarian and System Administrators.</p>
            </div>
        </div>

        <form action="${pageContext.request.contextPath}/student/message-admin" method="POST">
            <div class="form-group" style="margin-bottom:20px;">
                <label style="display:block; font-weight:600; margin-bottom:8px; color:var(--text-primary);">Your Message</label>
                <textarea name="message" class="form-control" rows="6" placeholder="Describe your issue, ask a question, or report a bug..." required style="width:100%; border:1px solid var(--border-color, #e2e8f0); border-radius:8px; padding:16px; font-family:inherit; background:var(--bg, #f8fafc); color:var(--text-primary); resize:vertical; font-size:0.95rem;"></textarea>
            </div>
            
            <div style="display:flex; justify-content:space-between; align-items:center;">
                <span style="font-size:0.8rem; color:var(--text-muted);"><i class="fas fa-info-circle"></i> Responses will usually be sent to your email or notifications.</span>
                <button type="submit" class="btn btn-primary" style="padding:10px 24px;">
                    <i class="fas fa-paper-plane" style="margin-right:6px;"></i> Send Message
                </button>
            </div>
        </form>
      </div>
      
    </div>
  </div>
</div>

<jsp:include page="../shared/footer.jsp"/>
