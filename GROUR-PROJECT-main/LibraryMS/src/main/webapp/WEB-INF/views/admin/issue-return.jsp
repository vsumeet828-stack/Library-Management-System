<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<jsp:include page="../shared/header.jsp"><jsp:param name="title" value="Issue / Return Books"/></jsp:include>
<jsp:include page="../shared/sidebar.jsp"/>

<div class="main-content">
  <header class="topbar">
    <div class="topbar-left">
      <button class="topbar-btn hamburger" onclick="toggleSidebar()">☰</button>
      <div><div class="page-title">🔄 Issue / Return Books</div></div>
    </div>
    <div class="topbar-right">
      <button class="topbar-btn" onclick="toggleTheme()" id="themeToggle">🌙</button>
    </div>
  </header>

  <div class="page-body">
    <c:if test="${not empty sessionScope.successMessage}">
      <div class="alert alert-success" data-auto-dismiss>✅ ${sessionScope.successMessage}</div>
    </c:if>
    <c:if test="${not empty sessionScope.errorMessage}">
      <div class="alert alert-danger" data-auto-dismiss>⚠️ ${sessionScope.errorMessage}</div>
    </c:if>

    <div class="grid-2">
      <!-- Issue Book -->
      <div class="card">
        <div class="card-header">
          <div class="card-title">📤 Issue Book Manually</div>
        </div>
        <form method="POST" action="${pageContext.request.contextPath}/admin/issue-return">
          <input type="hidden" name="action" value="issue"/>
          <div class="form-group">
            <label class="form-label">Select Student <span class="required">*</span></label>
            <select name="userId" class="form-control" required>
              <option value="">-- Choose Student --</option>
              <c:forEach var="st" items="${students}">
                <option value="${st.id}">${st.name} (${st.email})</option>
              </c:forEach>
            </select>
          </div>
          <div class="form-group">
            <label class="form-label">Select Book <span class="required">*</span></label>
            <select name="bookId" class="form-control" required>
              <option value="">-- Choose Book --</option>
              <c:forEach var="bk" items="${books}">
                <c:if test="${bk.available}">
                  <option value="${bk.id}" data-isbn="${bk.isbn}">${bk.title} — ${bk.author} (${bk.availableQty} left)</option>
                </c:if>
              </c:forEach>
            </select>
          </div>
          <p class="form-hint">📅 Loan period: 14 days. Fine: ₹5/day after due date.</p>
          <button type="submit" class="btn btn-primary w-100 mt-8"
                  style="justify-content:center;"
                  onclick="return confirm('Issue this book?')">
            📤 Issue Book
          </button>
        </form>
      </div>

      <!-- Return Book -->
      <div class="card">
        <div class="card-header">
          <div class="card-title">📥 Return Book</div>
        </div>
        <c:choose>
          <c:when test="${empty activeIssues}">
            <p class="text-muted text-sm" style="padding:16px 0;">No books currently issued.</p>
          </c:when>
          <c:otherwise>
            <div class="table-wrapper">
              <table class="data-table">
                <thead><tr><th>Student</th><th>Book</th><th>Due</th><th>Fine</th><th></th></tr></thead>
                <tbody>
                  <c:forEach var="ib" items="${activeIssues}">
                    <tr>
                      <td class="text-sm">${ib.userName}</td>
                      <td style="font-size:.82rem;font-weight:600;">${ib.bookTitle}</td>
                      <td class="text-xs ${ib.overdue ? 'text-danger fw-bold' : 'text-muted'}">${ib.dueDate}</td>
                      <td class="text-xs ${ib.fineAmount > 0 ? 'text-danger fw-bold' : ''}">₹${ib.calculateFine()}</td>
                      <td>
                        <form method="POST" action="${pageContext.request.contextPath}/admin/issue-return" style="display:inline-block;">
                          <input type="hidden" name="action" value="return"/>
                          <input type="hidden" name="issuedId" value="${ib.id}"/>
                          <button type="submit" class="btn btn-success btn-xs"
                                  onclick="return confirm('Mark as returned?')">📥 Return</button>
                        </form>
                      </td>
                    </tr>
                  </c:forEach>
                </tbody>
              </table>
            </div>
          </c:otherwise>
        </c:choose>
      </div>
    </div>
  </div>
</div>

<script>
  // Add global passive listener for USB Barcode/QR Scanners
  // USB Scanners simulate very fast keyboard typing
  let scanBuffer = "";
  let scanTimer = null;

  document.addEventListener("keydown", function(e) {
    // If user is actively typing in a search box or input, let them type
    if (e.target.tagName === 'INPUT' || e.target.tagName === 'TEXTAREA') return;

    if (e.key.length === 1) {
      scanBuffer += e.key;
    } else if (e.key === 'Enter') {
      scanBuffer += ' '; // convert Enter to space to keep multi-line QR as one string
    }

    clearTimeout(scanTimer);
    // If no keystrokes for 150ms, process buffer
    scanTimer = setTimeout(() => {
      processScan(scanBuffer.trim());
      scanBuffer = "";
    }, 150);
  });

  function processScan(str) {
    if (!str || str.length < 3) return;

    // Check if it's a student QR code (multiline string containing STUDENT and LIB-xxx)
    let isStudentQR = str.includes("STUDENT") || str.includes("Student ID Card");
    let idMatch = str.match(/LIB-(\d+)/);

    if (isStudentQR && idMatch) {
      // Auto-select student
      let userId = idMatch[1];
      let selUser = document.querySelector('select[name="userId"]');
      if (selUser && selUser.querySelector(`option[value="${userId}"]`)) {
        selUser.value = userId;
        showToast('Student Auto-Selected: LIB-' + userId, 'success');
      } else {
        showToast('Student LIB-' + userId + ' not found or inactive.', 'warning');
      }
    } else if (idMatch) {
      // Not a student QR, but has LIB-xxx pattern -> Must be a book barcode fallback
      let bookId = idMatch[1];
      let selBook = document.querySelector('select[name="bookId"]');
      if (selBook && selBook.querySelector(`option[value="${bookId}"]`)) {
        selBook.value = bookId;
        showToast('Book Auto-Selected: LIB-' + bookId, 'success');
      } else {
        showToast('Book LIB-' + bookId + ' is unavailable or not found.', 'warning');
      }
    } else {
      // Assume it's a standard ISBN book barcode
      let selBook = document.querySelector('select[name="bookId"]');
      if (selBook) {
        let matched = false;
        let options = selBook.options;
        for (let i = 0; i < options.length; i++) {
          if (options[i].getAttribute('data-isbn') === str) {
            selBook.value = options[i].value;
            showToast('Book Auto-Selected (ISBN: ' + str + ')', 'success');
            matched = true;
            break;
          }
        }
        if (!matched) {
          showToast('Scanned code [' + str.substring(0,10) + '...] not recognized.', 'danger');
        }
      }
    }
  }

  // Simple toast fallback if app.js showToast is missing
  if (typeof showToast !== 'function') {
    window.showToast = function(msg) { alert(msg); };
  }
</script>

<jsp:include page="../shared/footer.jsp"/>
