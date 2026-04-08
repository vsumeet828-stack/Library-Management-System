<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<jsp:include page="../shared/header.jsp"><jsp:param name="title" value="Book Requests"/></jsp:include>
<jsp:include page="../shared/sidebar.jsp"/>

<div class="main-content">
  <header class="topbar">
    <div class="topbar-left">
      <button class="topbar-btn hamburger" onclick="toggleSidebar()"><i class="fas fa-bars"></i></button>
      <div>
        <div class="page-title"><i class="fas fa-inbox" style="color:var(--primary);margin-right:8px;"></i>Book Requests</div>
        <div class="breadcrumb">Approve or reject student book requests</div>
      </div>
    </div>
    <div class="topbar-right">
      <button class="topbar-btn" onclick="toggleTheme()" id="themeToggle" title="Toggle Theme"></button>
    </div>
  </header>

  <div class="page-body">
    <c:if test="${not empty sessionScope.successMessage}">
      <div class="alert alert-success" data-auto-dismiss><i class="fas fa-circle-check"></i> ${sessionScope.successMessage}</div>
      <% session.removeAttribute("successMessage"); %>
    </c:if>
    <c:if test="${not empty sessionScope.errorMessage}">
      <div class="alert alert-danger" data-auto-dismiss><i class="fas fa-circle-xmark"></i> ${sessionScope.errorMessage}</div>
      <% session.removeAttribute("errorMessage"); %>
    </c:if>

    <!-- Filter tabs -->
    <div class="d-flex gap-8 mb-20">
      <a href="?status=" class="btn ${empty filter ? 'btn-primary' : 'btn-ghost'} btn-sm">
        <i class="fas fa-list"></i> All
      </a>
      <a href="?status=PENDING" class="btn ${filter eq 'PENDING' ? 'btn-primary' : 'btn-ghost'} btn-sm">
        <i class="fas fa-hourglass-half"></i> Pending
      </a>
      <a href="?status=APPROVED" class="btn ${filter eq 'APPROVED' ? 'btn-success' : 'btn-ghost'} btn-sm">
        <i class="fas fa-circle-check"></i> Approved
      </a>
      <a href="?status=REJECTED" class="btn ${filter eq 'REJECTED' ? 'btn-danger' : 'btn-ghost'} btn-sm">
        <i class="fas fa-circle-xmark"></i> Rejected
      </a>
    </div>

    <div class="card fade-in">
      <!-- Filter Bar -->
      <div class="card-header">
        <div class="card-title">
          Request List
          <c:if test="${not empty requests}">
            <span class="badge badge-info" style="margin-left:8px;">${requests.size()}</span>
          </c:if>
        </div>
        <div style="position:relative; width:240px;">
          <i class="fas fa-search" style="position:absolute;left:10px;top:50%;transform:translateY(-50%);color:var(--text-muted);font-size:.8rem;"></i>
          <input type="text" class="form-control" placeholder="Filter requests..." style="padding-left:30px; padding-top:8px; padding-bottom:8px;"
                 oninput="filterTable(this.id,'requestsTable')" id="reqSearch">
        </div>
      </div>

      <div class="table-wrapper">
        <table class="data-table" id="requestsTable">
          <thead>
            <tr>
              <th>#</th>
              <th>Student</th>
              <th>Book</th>
              <th><i class="fas fa-calendar"></i> Requested</th>
              <th>Status</th>
              <th>Action</th>
            </tr>
          </thead>
          <tbody>
            <c:forEach var="req" items="${requests}" varStatus="s">
              <tr>
                <td class="text-muted text-xs">${s.index+1}</td>
                <td>
                  <div style="display:flex;align-items:center;gap:10px;">
                    <div style="width:34px;height:34px;border-radius:50%;background:var(--primary-light);
                                display:flex;align-items:center;justify-content:center;font-weight:700;
                                font-size:.8rem;color:var(--primary);flex-shrink:0;">
                      ${not empty req.userName ? req.userName.substring(0,1).toUpperCase() : '?'}
                    </div>
                    <div>
                      <div style="font-weight:600;font-size:.88rem;">${req.userName}</div>
                      <div class="text-xs text-muted">${req.userEmail}</div>
                    </div>
                  </div>
                </td>
                <td>
                  <div style="font-weight:600;font-size:.88rem;">${req.bookTitle}</div>
                  <div class="text-xs text-muted">${req.bookAuthor}</div>
                </td>
                <td class="text-xs text-muted">${req.requestDate}</td>
                <td>
                  <c:choose>
                    <c:when test="${req.status.name() eq 'PENDING'}">
                      <span class="badge badge-warning"><i class="fas fa-hourglass-half"></i> Pending</span>
                    </c:when>
                    <c:when test="${req.status.name() eq 'APPROVED'}">
                      <span class="badge badge-success"><i class="fas fa-circle-check"></i> Approved</span>
                    </c:when>
                    <c:when test="${req.status.name() eq 'REJECTED'}">
                      <span class="badge badge-danger"><i class="fas fa-circle-xmark"></i> Rejected</span>
                    </c:when>
                    <c:otherwise>
                      <span class="badge badge-muted"><i class="fas fa-ban"></i> Cancelled</span>
                    </c:otherwise>
                  </c:choose>
                </td>
                <td>
                  <c:if test="${req.status.name() eq 'PENDING'}">
                    <form method="POST" action="${pageContext.request.contextPath}/admin/requests"
                          style="display:inline-flex;gap:6px;">
                      <input type="hidden" name="requestId" value="${req.id}"/>
                      <button name="action" value="approve" class="btn btn-success btn-xs"
                              onclick="return confirm('Approve and issue this book to ${req.userName}?')">
                        <i class="fas fa-check"></i> Approve
                      </button>
                      <button name="action" value="reject" class="btn btn-warning btn-xs"
                              onclick="return confirm('Reject this request?')">
                        <i class="fas fa-times"></i> Reject
                      </button>
                    </form>
                  </c:if>
                  <c:if test="${not empty req.remarks}">
                    <div class="text-xs text-muted mt-4"><i class="fas fa-note-sticky"></i> ${req.remarks}</div>
                  </c:if>
                </td>
              </tr>
            </c:forEach>
            <c:if test="${empty requests}">
              <tr>
                <td colspan="6" class="empty-state">
                  <i class="fas fa-inbox" style="font-size:2rem;color:var(--text-muted);display:block;margin-bottom:12px;"></i>
                  No requests found for the selected filter.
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
<jsp:include page="../shared/footer.jsp"/>
