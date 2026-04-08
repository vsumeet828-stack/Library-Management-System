<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<jsp:include page="../shared/header.jsp"><jsp:param name="title" value="Circulation Record"/></jsp:include>
<jsp:include page="../shared/sidebar.jsp"/>

<div class="main-content">
  <!-- Small Academic Topbar -->
  <header class="topbar academic-topbar">
    <div class="topbar-left">
      <button class="topbar-btn hamburger" onclick="toggleSidebar()">☰</button>
      <div class="welcome-text">
        <h2 style="font-size: 1.15rem; margin:0; color:var(--academic-primary); font-weight: 700;">Circulation Record</h2>
        <span class="breadcrumb">Items currently checked out to your account</span>
      </div>
    </div>
    <div class="topbar-right">
      <a href="${pageContext.request.contextPath}/student/notifications" class="topbar-btn" title="Notifications">
        🔔
      </a>
    </div>
  </header>

  <div class="page-padding">
    <div class="section-title">
      <h3>📚 Active Loans</h3>
    </div>

    <div class="academic-table-container">
      <c:choose>
        <c:when test="${empty issuedBooks}">
          <!-- MOCK DEMO TABLE for Presentation when the student has no issued books -->
          <table class="academic-table">
            <thead>
              <tr>
                <th>Resource Title</th>
                <th>Author</th>
                <th>Check-Out Date</th>
                <th>Due Date</th>
                <th>Fines Expected</th>
                <th>Status</th>
              </tr>
            </thead>
            <tbody>
              <tr>
                <td>
                    <div style="display:flex; align-items:center; gap:12px;">
                        <div style="width:40px; height:56px; background:#f1f5f9; border-radius:4px; display:flex; align-items:center; justify-content:center; border:1px solid #e2e8f0; font-size:1.2rem;">📘</div>
                        <span class="fw-bold" style="color: var(--academic-primary);">Artificial Intelligence</span>
                    </div>
                </td>
                <td class="text-muted">Stuart Russell</td>
                <td>2026-02-15</td>
                <td class="fw-bold text-danger">2026-03-01</td>
                <td class="fw-bold text-danger">
                  ₹50 
                  <br><button onclick="openPaymentModal(this)" data-title="Artificial Intelligence" data-amount="50" class="btn btn-primary" style="padding:4px 8px; font-size:0.75rem; margin-top:6px; border-radius:6px; background:#10b981; border:none; box-shadow:0 2px 4px rgba(16, 185, 129, 0.3);"><i class="fas fa-qrcode"></i> Pay UPI</button>
                </td>
                <td><span class="status-issued">Overdue</span></td>
              </tr>
            </tbody>
          </table>
        </c:when>
        <c:otherwise>
          <table class="academic-table">
            <thead>
              <tr>
                <th>Resource Title</th>
                <th>Author</th>
                <th>Check-Out Date</th>
                <th>Due Date</th>
                <th>Fines Expected</th>
                <th>Status</th>
              </tr>
            </thead>
            <tbody>
              <c:forEach var="ib" items="${issuedBooks}">
                <tr>
                  <td>
                      <div style="display:flex; align-items:center; gap:12px;">
                          <c:choose>
                              <c:when test="${not empty ib.bookCover}">
                                  <img src="${ib.bookCover}" alt="Cover" style="width:40px; height:56px; object-fit:cover; border-radius:4px; border:1px solid #e2e8f0;"/>
                              </c:when>
                              <c:otherwise>
                                  <div style="width:40px; height:56px; background:#f1f5f9; border-radius:4px; display:flex; align-items:center; justify-content:center; border:1px solid #e2e8f0; font-size:1.2rem;">📖</div>
                              </c:otherwise>
                          </c:choose>
                          <span class="fw-bold" style="color: var(--academic-primary);">${ib.bookTitle}</span>
                      </div>
                  </td>
                  <td class="text-muted">${ib.bookAuthor}</td>
                  <td>${ib.issueDate}</td>
                  <td class="${ib.overdue ? 'fw-bold text-danger' : ''}">${ib.dueDate}</td>
                  <td class="${ib.calculateFine() > 0 ? 'fw-bold text-danger' : 'fw-bold'}">
                    ₹${ib.calculateFine()} 
                    <!-- Always showing button for demo purposes -->
                    <br><button onclick="openPaymentModal(this)" data-title="<c:out value="${ib.bookTitle}"/>" data-amount="${ib.calculateFine() == 0 ? '50' : ib.calculateFine()}" class="btn btn-primary" style="padding:4px 8px; font-size:0.75rem; margin-top:6px; border-radius:6px; background:#10b981; border:none; box-shadow:0 2px 4px rgba(16, 185, 129, 0.3);"><i class="fas fa-qrcode"></i> Pay via UPI</button>
                  </td>
                  <td>
                    <c:choose>
                      <c:when test="${ib.status.name() eq 'OVERDUE'}"><span class="status-issued">Overdue</span></c:when>
                      <c:otherwise><span class="status-available">Active Loan</span></c:otherwise>
                    </c:choose>
                  </td>
                </tr>
              </c:forEach>
            </tbody>
          </table>
        </c:otherwise>
      </c:choose>
    </div>
  </div>
</div>

<!-- Modern UPI Payment Modal -->
<style>
@import url('https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap');

#paymentModal * {
    font-family: 'Inter', sans-serif;
    box-sizing: border-box;
}

.modern-payment-modal {
    max-width: 360px;
    width: 90%;
    background: #ffffff;
    border-radius: 24px;
    padding: 32px 24px;
    position: relative;
    transform: scale(0.95) translateY(10px);
    opacity: 0;
    transition: all 0.3s cubic-bezier(0.34, 1.56, 0.64, 1);
    box-shadow: 0 20px 40px -10px rgba(0,0,0,0.15), 0 0 0 1px rgba(0,0,0,0.05);
    text-align: center;
}

#paymentModal.modal-open .modern-payment-modal {
    transform: scale(1) translateY(0);
    opacity: 1;
}

[data-theme='dark'] .modern-payment-modal {
    background: #1e293b;
    box-shadow: 0 20px 40px -10px rgba(0,0,0,0.5), 0 0 0 1px rgba(255,255,255,0.1);
}

.modern-close-btn {
    position: absolute;
    right: 16px;
    top: 16px;
    width: 32px;
    height: 32px;
    border-radius: 50%;
    background: #f1f5f9;
    color: #64748b;
    display: flex;
    align-items: center;
    justify-content: center;
    font-size: 1.25rem;
    cursor: pointer;
    border: none;
    transition: all 0.2s ease;
}

.modern-close-btn:hover {
    background: #e2e8f0;
    color: #0f172a;
}

[data-theme='dark'] .modern-close-btn { background: #334155; color: #cbd5e1; }
[data-theme='dark'] .modern-close-btn:hover { background: #475569; color: #fff; }

.modern-payment-icon {
    width: 56px;
    height: 56px;
    background: #ecfdf5;
    color: #10b981;
    border-radius: 50%;
    display: flex;
    align-items: center;
    justify-content: center;
    font-size: 1.5rem;
    margin: 0 auto 16px;
}

.modern-payment-title {
    font-size: 1.25rem;
    font-weight: 700;
    color: #0f172a;
    margin: 0 0 4px 0;
}
[data-theme='dark'] .modern-payment-title { color: #f8fafc; }

.modern-payment-subtitle {
    font-size: 0.875rem;
    color: #64748b;
    margin: 0 0 24px 0;
    line-height: 1.4;
    display: -webkit-box;
    -webkit-line-clamp: 2;
    -webkit-box-orient: vertical;
    overflow: hidden;
}
[data-theme='dark'] .modern-payment-subtitle { color: #94a3b8; }

.qr-container {
    background: #ffffff;
    border: 2px solid #e2e8f0;
    border-radius: 16px;
    padding: 16px;
    margin: 0 auto 24px;
    display: inline-block;
    box-shadow: 0 4px 6px -1px rgba(0,0,0,0.05);
}

.qr-container img {
    width: 180px;
    height: 180px;
    border-radius: 8px;
    display: block;
}

.modern-payment-amount {
    font-size: 1.5rem;
    font-weight: 700;
    color: #0f172a;
    margin: 0 0 16px 0;
}
[data-theme='dark'] .modern-payment-amount { color: #f8fafc; }

.modern-payment-instruction {
    font-size: 0.875rem;
    color: #64748b;
    margin: 0 0 24px 0;
    font-weight: 500;
}
[data-theme='dark'] .modern-payment-instruction { color: #94a3b8; }

.modern-pay-btn {
    width: 100%;
    background: #3b82f6;
    color: white;
    border: none;
    padding: 14px 20px;
    border-radius: 12px;
    font-size: 1rem;
    font-weight: 600;
    display: flex;
    align-items: center;
    justify-content: center;
    gap: 8px;
    cursor: pointer;
    transition: all 0.2s ease;
    box-shadow: 0 4px 12px rgba(59, 130, 246, 0.3);
}

.modern-pay-btn:hover {
    background: #2563eb;
    transform: translateY(-2px);
    box-shadow: 0 6px 16px rgba(59, 130, 246, 0.4);
}

.modern-pay-btn:active {
    background: #1d4ed8;
    transform: translateY(0);
}

.modern-pay-btn.success-state {
    background: #10b981;
    cursor: default;
    box-shadow: 0 4px 12px rgba(16, 185, 129, 0.3);
    transform: translateY(0);
}
</style>

<div id="paymentModal" style="display:none; position:fixed; z-index:9999; left:0; top:0; width:100%; height:100%; background:rgba(15, 23, 42, 0.6); backdrop-filter:blur(4px); align-items:center; justify-content:center; opacity:0; transition:opacity 0.3s ease;">
    <div class="modern-payment-modal">
        <button class="modern-close-btn" onclick="closePaymentModal()" aria-label="Close">&times;</button>
        
        <div class="modern-payment-icon">
           <i class="fas fa-indian-rupee-sign"></i>
        </div>
        
        <h2 class="modern-payment-title">Pay Library Due</h2>
        <p id="payBookTitle" class="modern-payment-subtitle"></p>
        
        <div class="modern-payment-amount">Total: ₹<span id="payAmount"></span></div>

        <div class="qr-container">
           <img id="qrCodeImg" src="" alt="UPI QR Code">
        </div>
        
        <p class="modern-payment-instruction">Scan using any UPI app</p>
        
        <button id="payButton" onclick="markAsPaid()" class="modern-pay-btn">
            <i class="fas fa-check-circle"></i> <span>I Have Paid</span>
        </button>
    </div>
</div>

<script>
function openPaymentModal(btnEl) {
    const bookTitle = btnEl.getAttribute('data-title');
    const amount = btnEl.getAttribute('data-amount');
    
    document.getElementById('payBookTitle').innerText = "Late fine for: " + bookTitle;
    document.getElementById('payAmount').innerText = amount;
    
    // Reset button state
    const payBtn = document.getElementById('payButton');
    payBtn.className = 'modern-pay-btn';
    payBtn.innerHTML = '<i class="fas fa-check-circle"></i> <span>I Have Paid</span>';
    payBtn.disabled = false;
    
    const imagePath = window.contextPath + '/images/qr.jpg';
    document.getElementById('qrCodeImg').src = imagePath;
    
    const modal = document.getElementById('paymentModal');
    modal.style.display = 'flex';
    // Trigger transition
    setTimeout(() => {
        modal.style.opacity = '1';
        modal.classList.add('modal-open');
    }, 10);
}

function closePaymentModal() {
    const modal = document.getElementById('paymentModal');
    modal.style.opacity = '0';
    modal.classList.remove('modal-open');
    setTimeout(() => {
        modal.style.display = 'none';
        document.getElementById('qrCodeImg').src = ''; // Clear image
    }, 300);
}

function markAsPaid() {
    const payBtn = document.getElementById('payButton');
    payBtn.classList.add('success-state');
    payBtn.innerHTML = '<i class="fas fa-spinner fa-spin"></i> <span>Verifying...</span>';
    payBtn.disabled = true;
    
    setTimeout(() => {
        payBtn.innerHTML = '<i class="fas fa-check-double"></i> <span>Payment Confirmed</span>';
        setTimeout(() => {
            closePaymentModal();
        }, 1500);
    }, 1500);
}

// Close modal if clicking outside
document.getElementById('paymentModal').addEventListener('click', function(e) {
    if(e.target === this) closePaymentModal();
});
</script>


<jsp:include page="../shared/footer.jsp"/>
