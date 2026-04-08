<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<jsp:include page="../shared/header.jsp"><jsp:param name="title" value="Acquisition Requests"/></jsp:include>
<jsp:include page="../shared/sidebar.jsp"/>

<div class="main-content">
  <header class="topbar">
    <div class="topbar-left">
      <button class="topbar-btn hamburger" onclick="toggleSidebar()"><i class="fas fa-bars"></i></button>
      <div>
        <h2 style="font-size:1.1rem;margin:0;font-weight:700;">Acquisition Requests</h2>
        <div class="breadcrumb">Manage student requests for new books</div>
      </div>
    </div>
  </header>

  <div class="page-body">
    <%-- Alerts --%>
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

    <style>
      .initials-avatar {
        display: inline-flex;
        align-items: center;
        justify-content: center;
        width: 32px;
        height: 32px;
        border-radius: 50%;
        background-color: #e0e7ff;
        color: #4f46e5;
        font-weight: 700;
        font-size: 0.8rem;
        text-transform: uppercase;
        margin-right: 12px;
      }
      .badge-new-pending { background-color: #fef3c7; color: #b45309; border: 1px solid #fde68a; }
      .badge-new-approved { background-color: #dcfce7; color: #15803d; border: 1px solid #bbf7d0; }
      .badge-new-rejected { background-color: #fee2e2; color: #b91c1c; border: 1px solid #fecaca; }
      
      .justification-cell {
        max-width: 250px;
        white-space: normal;
        display: -webkit-box;
        -webkit-line-clamp: 2;
        line-clamp: 2;
        -webkit-box-orient: vertical;
        overflow: hidden;
        color: var(--text-muted);
        font-size: 0.85rem;
        line-height: 1.4;
      }
      
      .req-title { font-weight: 600; color: var(--text-primary); margin-bottom: 2px; }
      .req-author { font-size: 0.8rem; color: var(--text-muted); }
      .req-user { font-weight: 600; color: var(--text-primary); font-size: 0.9rem; }
      
      /* Optional Action Filters */
      .action-filters { display: flex; gap: 8px; margin-bottom: 16px; margin-top: -8px; }
      .filter-btn { padding: 4px 12px; font-size: 0.85rem; border: 1px solid var(--border-color); background: var(--bg); color: var(--text-muted); border-radius: 6px; cursor: pointer; }
      .filter-btn.active { background: var(--primary); color: #fff; border-color: var(--primary); }
    </style>

    <div class="card" style="box-shadow: 0 4px 6px -1px rgba(0, 0, 0, 0.05); border-radius: 12px; overflow: hidden; border: 1px solid var(--border-color);">
      <div class="card-header" style="background:#f8fafc; border-bottom: 1px solid var(--border-color); padding: 20px 24px;">
        <div class="card-title" style="font-weight: 700; font-size: 1.1rem; color: #0f172a;"><i class="fas fa-book-medical" style="color:var(--primary); margin-right:8px;"></i> Student Acquisition Requests</div>
      </div>
      
      <div class="table-responsive">
        <table class="table" style="width: 100%; border-collapse: collapse;">
          <thead style="background: #f1f5f9; text-transform: uppercase; font-size: 0.75rem; letter-spacing: 0.05em; color: #64748b;">
            <tr>
              <th style="padding: 12px 24px;">Requester</th>
              <th style="padding: 12px 24px;">Book Info</th>
              <th style="padding: 12px 24px;">Justification</th>
              <th style="padding: 12px 24px;">Date</th>
              <th style="padding: 12px 24px;">Status</th>
              <th style="padding: 12px 24px;">Actions</th>
            </tr>
          </thead>
          <tbody>
            <c:choose>
              <c:when test="${empty acquisitionRequests}">
                <tr><td colspan="6" class="text-center" style="padding:40px; color:#64748b; font-size:0.9rem;">No acquisition requests currently require attention.</td></tr>
              </c:when>
              <c:otherwise>
                <c:forEach var="req" items="${acquisitionRequests}">
                  <tr style="border-bottom: 1px solid var(--border-color); transition: background-color 0.2s;">
                    
                    <td style="padding: 16px 24px; vertical-align: top;">
                      <div style="display:flex; align-items: center;">
                        <div class="initials-avatar">
                          ${req.userName.substring(0,2)}
                        </div>
                        <div class="req-user">${req.userName}</div>
                      </div>
                    </td>
                    
                    <td style="padding: 16px 24px; vertical-align: top;">
                      <div class="req-title">${req.title}</div>
                      <div class="req-author">by ${empty req.author ? 'Unknown' : req.author}</div>
                    </td>
                    
                    <td style="padding: 16px 24px; vertical-align: top;">
                      <div class="justification-cell" title="${req.reason}">
                        ${req.reason}
                      </div>
                    </td>
                    
                    <td style="padding: 16px 24px; vertical-align: top; color: var(--text-muted); font-size: 0.85rem;">
                      ${req.createdAt.toString().substring(0, 10)}
                    </td>
                    
                    <td style="padding: 16px 24px; vertical-align: top;">
                      <c:choose>
                        <c:when test="${req.status eq 'PENDING'}"><span class="badge badge-new-pending">Pending</span></c:when>
                        <c:when test="${req.status eq 'APPROVED'}"><span class="badge badge-new-approved">Approved</span></c:when>
                        <c:when test="${req.status eq 'REJECTED'}"><span class="badge badge-new-rejected">Rejected</span></c:when>
                      </c:choose>
                    </td>
                    
                    <td style="padding: 16px 24px; vertical-align: top;">
                      <c:choose>
                         <c:when test="${req.status eq 'PENDING'}">
                            <div style="display:flex; gap:8px;">
                              <form action="${pageContext.request.contextPath}/admin/acquisition-requests" method="POST" style="margin:0;">
                                <input type="hidden" name="action" value="approve">
                                <input type="hidden" name="id" value="${req.id}">
                                <button type="submit" class="btn" style="background: #10b981; color:#fff; padding:6px 12px; font-size:0.8rem; border-radius:6px; font-weight:600; border:none;" title="Approve Request">Approve</button>
                              </form>
                              <form action="${pageContext.request.contextPath}/admin/acquisition-requests" method="POST" style="margin:0;">
                                <input type="hidden" name="action" value="reject">
                                <input type="hidden" name="id" value="${req.id}">
                                <button type="submit" class="btn" style="background: transparent; color:#ef4444; padding:6px 12px; font-size:0.8rem; border-radius:6px; font-weight:600; border:1px solid #fecaca;" title="Reject Request" onclick="return confirm('Reject this request?')">Reject</button>
                              </form>
                            </div>
                         </c:when>
                         <c:otherwise>
                            <span style="font-size:0.75rem; text-transform:uppercase; color:#94a3b8; font-weight:700; letter-spacing:0.05em; display:block; margin-bottom:4px;">Processed</span>
                            <form action="${pageContext.request.contextPath}/admin/acquisition-requests" method="POST" style="margin:0;">
                              <input type="hidden" name="action" value="delete">
                              <input type="hidden" name="id" value="${req.id}">
                              <button type="submit" class="btn" style="background: transparent; color:#ef4444; padding:4px 8px; font-size:0.75rem; border-radius:6px; font-weight:600; border:1px solid #fecaca;" title="Delete Request" onclick="return confirm('Delete this request permanently?')">Delete</button>
                            </form>
                         </c:otherwise>
                      </c:choose>
                    </td>
                  </tr>
                </c:forEach>
              </c:otherwise>
            </c:choose>
          </tbody>
        </table>
      </div>
    </div>
  </div>
</div>

<jsp:include page="../shared/footer.jsp"/>
