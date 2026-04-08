<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<jsp:include page="../shared/header.jsp">
    <jsp:param name="title" value="Request a Book"/>
</jsp:include>
<jsp:include page="../shared/sidebar.jsp"/>

<div class="main-content">
  <header class="topbar">
    <div class="topbar-left">
      <button class="topbar-btn hamburger" onclick="toggleSidebar()">
        <i class="fas fa-bars"></i>
      </button>
      <div>
        <h2 style="font-size:1.1rem;margin:0;font-weight:700;">Request New Book</h2>
        <div class="breadcrumb">Ask the library to acquire a book not in the catalog</div>
      </div>
    </div>
    <div class="topbar-right">
       <!-- Action buttons or profile links can go here -->
    </div>
  </header>

  <div class="page-body">
    <c:if test="${not empty sessionScope.toastSuccess}">
      <div class="alert alert-success" data-auto-dismiss>
        <i class="fas fa-check-circle"></i> ${sessionScope.toastSuccess}
      </div>
      <% session.removeAttribute("toastSuccess"); %>
    </c:if>
    <c:if test="${not empty sessionScope.toastError}">
      <div class="alert alert-danger" data-auto-dismiss>
        <i class="fas fa-exclamation-circle"></i> ${sessionScope.toastError}
      </div>
      <% session.removeAttribute("toastError"); %>
    </c:if>

    <div class="dashboard-grid" style="grid-template-columns: 1fr 1fr; gap: 24px;">
      
      <!-- Form Card -->
      <div class="card" style="padding: 24px;">
        <h3 style="margin-bottom:16px; color:var(--text-primary);"><i class="fas fa-book-medical" style="color:var(--primary);"></i> Request Book Acquisition</h3>
        <p style="font-size:0.9rem; color:var(--text-muted); margin-bottom:20px;">Can't find a book in our catalog? Provide the details here and we'll review it for purchase.</p>
        
        <form action="${pageContext.request.contextPath}/student/acquisition-request" method="POST">
           <div class="form-group" style="margin-bottom:16px;">
              <label style="display:block; font-size:0.85rem; font-weight:600; margin-bottom:8px; color:var(--text-primary);">Book Title *</label>
              <input type="text" name="title" required class="form-control" style="width:100%; padding:10px; border-radius:8px; border:1px solid var(--border-color);">
           </div>
           <div class="form-group" style="margin-bottom:16px;">
              <label style="display:block; font-size:0.85rem; font-weight:600; margin-bottom:8px; color:var(--text-primary);">Author(s)</label>
              <input type="text" name="author" class="form-control" placeholder="E.g., John Doe" style="width:100%; padding:10px; border-radius:8px; border:1px solid var(--border-color);">
           </div>
           <div class="form-group" style="margin-bottom:24px;">
              <label style="display:block; font-size:0.85rem; font-weight:600; margin-bottom:8px; color:var(--text-primary);">Justification for Acquisition *</label>
              <textarea name="reason" rows="4" required minlength="40" placeholder="E.g., This book is essential for the CS-301 curriculum, or it covers modern patterns not found in our current catalog." class="form-control" style="width:100%; padding:10px; border-radius:8px; border:1px solid var(--border-color); resize:vertical;"></textarea>
              <div style="font-size:0.75rem; color:var(--text-muted); margin-top:4px;">Minimum 40 characters required.</div>
           </div>
           <button type="submit" class="btn btn-primary" style="width:100%; padding:12px; border-radius:8px; font-weight:700;"><i class="fas fa-paper-plane" style="margin-right:6px;"></i> Submit Request</button>
        </form>
      </div>

      <!-- History Card -->
      <div class="card" style="padding: 24px;">
        <h3 style="margin-bottom:16px; color:var(--text-primary);"><i class="fas fa-history" style="color:var(--primary);"></i> My Recent Requests</h3>
        
        <div style="max-height: 400px; overflow-y: auto;">
            <c:choose>
              <c:when test="${empty myAcquisitions}">
                <div style="text-align:center; padding: 40px 20px; color: var(--text-muted);">
                  <i class="fas fa-inbox" style="font-size: 2rem; margin-bottom: 12px; opacity:0.5;"></i>
                  <p>You haven't made any acquisition requests yet.</p>
                </div>
              </c:when>
              <c:otherwise>
                <ul style="list-style:none; padding:0; margin:0;">
                  <c:forEach var="req" items="${myAcquisitions}">
                    <li style="padding: 16px 0; border-bottom: 1px solid var(--border-color);">
                        <div style="display:flex; justify-content:space-between; align-items:flex-start; margin-bottom:4px;">
                            <div style="font-weight:600; color:var(--text-primary);">${req.title}</div>
                            <c:choose>
                                <c:when test="${req.status eq 'PENDING'}">
                                    <span style="font-size:0.7rem; font-weight:700; padding:2px 8px; border-radius:12px; background:#fef3c7; color:#b45309;">PENDING</span>
                                </c:when>
                                <c:when test="${req.status eq 'APPROVED'}">
                                    <span style="font-size:0.7rem; font-weight:700; padding:2px 8px; border-radius:12px; background:#dcfce7; color:#15803d;">APPROVED</span>
                                </c:when>
                                <c:when test="${req.status eq 'REJECTED'}">
                                    <span style="font-size:0.7rem; font-weight:700; padding:2px 8px; border-radius:12px; background:#fee2e2; color:#b91c1c;">REJECTED</span>
                                </c:when>
                            </c:choose>
                        </div>
                        <div style="font-size:0.8rem; color:var(--text-muted); margin-bottom:8px;">by ${empty req.author ? 'Unknown' : req.author}</div>
                        <div style="font-size:0.8rem; color:var(--text-muted); font-style:italic;">"${req.reason}"</div>
                    </li>
                  </c:forEach>
                </ul>
              </c:otherwise>
            </c:choose>
        </div>
      </div>
      
    </div>
  </div>
</div>

<jsp:include page="../shared/footer.jsp"/>
