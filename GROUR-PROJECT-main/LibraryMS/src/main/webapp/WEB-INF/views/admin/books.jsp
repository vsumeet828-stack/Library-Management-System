<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<jsp:include page="../shared/header.jsp"><jsp:param name="title" value="Manage Books"/></jsp:include>
<jsp:include page="../shared/sidebar.jsp"/>

<div class="main-content">
  <header class="topbar">
    <div class="topbar-left">
      <button class="topbar-btn hamburger" onclick="toggleSidebar()"><i class="fas fa-bars"></i></button>
      <div>
        <div class="page-title"><i class="fas fa-book" style="color:var(--primary);margin-right:8px;"></i>Book Inventory</div>
        <div class="breadcrumb">Manage all library books</div>
      </div>
    </div>
    <div class="topbar-right">
      <a href="${pageContext.request.contextPath}/admin/books?action=add" class="btn btn-primary btn-sm">
        <i class="fas fa-plus"></i> Add Book
      </a>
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

    <div class="card fade-in">
      <div class="card-header">
        <div>
          <div class="card-title">Book Collection</div>
          <div class="card-subtitle">Total: <strong>${books.size()}</strong> books in catalog</div>
        </div>
        <div class="d-flex gap-8">
          <a href="${pageContext.request.contextPath}/admin/reports?export=pdf" class="btn btn-ghost btn-sm">
            <i class="fas fa-file-pdf"></i> PDF
          </a>
          <a href="${pageContext.request.contextPath}/admin/reports?export=excel" class="btn btn-ghost btn-sm">
            <i class="fas fa-file-excel"></i> Excel
          </a>
        </div>
      </div>

      <!-- Filter Bar -->
      <div class="filter-bar">
        <div style="position:relative; flex:1; min-width:200px;">
          <i class="fas fa-search" style="position:absolute;left:12px;top:50%;transform:translateY(-50%);color:var(--text-muted);font-size:.85rem;"></i>
          <input type="text" id="bookSearch" class="form-control" placeholder="Filter by title, author, category..."
                 style="padding-left:36px;" oninput="filterTable('bookSearch','booksTable')">
        </div>
        <form action="${pageContext.request.contextPath}/admin/books" method="GET" style="display:flex;gap:8px;">
          <input type="text" name="q" class="form-control" placeholder="Server-side search..." value="${keyword}" style="width:220px;">
          <button type="submit" class="btn btn-primary btn-sm"><i class="fas fa-search"></i> Search</button>
          <c:if test="${not empty keyword}">
            <a href="${pageContext.request.contextPath}/admin/books" class="btn btn-ghost btn-sm">Clear</a>
          </c:if>
        </form>
      </div>

      <!-- Grid Wrapper instead of Table -->
      <div class="academic-books-grid" style="margin-top: 24px; display: grid; grid-template-columns: repeat(auto-fill, minmax(200px, 1fr)); gap: 24px;">
        <c:choose>
          <c:when test="${empty books}">
            <div class="empty-state" style="grid-column: 1 / -1; text-align: center; padding: 40px; color: var(--text-muted);">
              <i class="fas fa-book-open" style="font-size:2.5rem; margin-bottom:12px; display:block;"></i>
              No books found. <br><a href="${pageContext.request.contextPath}/admin/books?action=add" class="btn btn-primary btn-sm mt-10" style="display:inline-block;">Add the first book →</a>
            </div>
          </c:when>
          <c:otherwise>
            <c:forEach var="book" items="${books}">
              <div class="academic-book-card" style="position:relative; background: var(--card-bg); border: 1px solid var(--border-color); border-radius: 12px; overflow: hidden; box-shadow: 0 4px 6px -1px rgba(0,0,0,0.05); transition: transform 0.2s, box-shadow 0.2s;">
                
                <!-- Admin Overlays (Edit/Delete) -->
                <div class="admin-overlay" style="position:absolute; top:8px; right:8px; display:flex; gap:8px; z-index:10; opacity:0.9; transition: opacity 0.2s;">
                   <a href="${pageContext.request.contextPath}/admin/books?action=edit&id=${book.id}" class="btn btn-primary" style="width:32px; height:32px; padding:0; display:flex; align-items:center; justify-content:center; font-size:0.8rem; border-radius:50%; box-shadow:0 2px 5px rgba(0,0,0,0.2);" title="Edit"><i class="fas fa-pen"></i></a>
                   <a href="${pageContext.request.contextPath}/admin/books?action=delete&id=${book.id}" class="btn btn-danger" style="width:32px; height:32px; padding:0; display:flex; align-items:center; justify-content:center; font-size:0.8rem; border-radius:50%; box-shadow:0 2px 5px rgba(0,0,0,0.2);" title="Delete" onclick="return confirm('Delete this book? This cannot be undone.');"><i class="fas fa-trash"></i></a>
                </div>

                <!-- Cover Image (Clickable for Modal) -->
                <div class="book-cover-wrapper" style="cursor:pointer; height:250px; background:var(--bg-page); display:flex; align-items:center; justify-content:center; overflow:hidden;" onclick="showBookModal('${book.id}')">
                  <c:choose>
                    <c:when test="${book.coverImage ne 'book_default.png' and not empty book.coverImage}">
                      <img src="${book.coverImage.startsWith('http') ? '' : pageContext.request.contextPath.concat('/uploads/covers/')}${book.coverImage}" alt="Cover" style="width:100%; height:100%; object-fit:contain; padding: 8px; background: #f8fafc;" onerror="this.onerror=null; this.parentNode.innerHTML='<div class=\'cover-placeholder\' style=\'color:var(--text-muted); font-weight:600;\'>📘 No Cover</div>';"/>
                    </c:when>
                    <c:otherwise><div class="cover-placeholder" style="color:var(--text-muted); font-weight:600;">📘 No Cover</div></c:otherwise>
                  </c:choose>
                </div>
                
                <!-- Details Section -->
                <div class="book-details" style="padding: 16px;">
                  <div class="book-title" onclick="showBookModal('${book.id}')" style="cursor:pointer; font-weight:700; font-size:1.05rem; margin-bottom:4px; color:var(--text-dark); overflow:hidden; display:-webkit-box; -webkit-line-clamp:2; line-clamp:2; -webkit-box-orient:vertical; text-overflow:ellipsis; min-height: 2.2em;" title="${book.title}">${book.title}</div>
                  <div class="book-author" style="font-size:0.85rem; color:var(--text-muted); margin-bottom:12px; white-space: nowrap; overflow: hidden; text-overflow: ellipsis;">by ${book.author}</div>
                  
                  <div class="d-flex" style="justify-content:space-between; align-items:center; margin-bottom:12px;">
                     <span class="badge badge-info" style="font-size:0.75rem; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; max-width: 60%;"><i class="fas fa-tag"></i> ${book.category}</span>
                     <span class="text-xs text-muted" style="font-weight:600; white-space: nowrap;">Qty: ${book.totalQty}</span>
                  </div>
                  
                  <div class="book-status">
                    <c:choose>
                      <c:when test="${book.availableQty > 0}">
                        <span class="status-available" style="color:#15803d; font-size:0.85rem; font-weight:600;"><i class="fas fa-circle-check"></i> Available (${book.availableQty})</span>
                      </c:when>
                      <c:otherwise>
                        <span class="status-issued" style="color:#b91c1c; font-size:0.85rem; font-weight:600;"><i class="fas fa-circle-xmark"></i> Out of Stock</span>
                      </c:otherwise>
                    </c:choose>
                  </div>
                  
                  <!-- Hidden Data for Modal -->
                  <div id="book-data-${book.id}" style="display:none;"
                       data-title="${book.title}" data-author="${book.author}" 
                       data-isbn="${book.isbn}" data-pub="${book.publisher}"
                       data-qty="${book.totalQty}" data-avail="${book.availableQty}">
                  </div>
                </div>
              </div>
            </c:forEach>
          </c:otherwise>
        </c:choose>
      </div>

    </div>
  </div>
</div>

<!-- Book Details Modal -->
<div id="bookModal" class="modal" style="display:none; position:fixed; z-index:9999; left:0; top:0; width:100%; height:100%; background:rgba(15, 23, 42, 0.6); backdrop-filter:blur(4px); align-items:center; justify-content:center; opacity:0; transition:opacity 0.2s;">
    <div class="modal-content card" style="max-width:450px; width:90%; padding:30px; position:relative; transform:scale(0.95); transition:transform 0.2s; box-shadow:0 25px 50px -12px rgba(0,0,0,0.25);">
        <span class="close" onclick="closeBookModal()" style="position:absolute; right:24px; top:24px; font-size:1.5rem; color:var(--text-muted); cursor:pointer; background:#f1f5f9; width:32px; height:32px; display:flex; align-items:center; justify-content:center; border-radius:50%; transition:all 0.2s;">&times;</span>
        
        <h2 id="modalTitle" style="margin-bottom:6px; font-weight:700; color:var(--text-dark); font-size:1.4rem; padding-right:40px;"></h2>
        <p id="modalAuthor" style="color:var(--primary); font-weight:600; font-size:0.95rem; margin-bottom:24px;"></p>
        
        <div style="display:grid; grid-template-columns:1fr 1fr; gap:16px; margin-bottom:24px; background:#f8fafc; padding:16px; border-radius:12px; border:1px solid var(--border-color);">
           <div><div style="font-size:0.75rem; color:var(--text-muted); text-transform:uppercase; font-weight:700; margin-bottom:4px;">Publisher</div> <div id="modalPub" style="font-weight:600; color:var(--text-dark); font-size:0.9rem;"></div></div>
           <div><div style="font-size:0.75rem; color:var(--text-muted); text-transform:uppercase; font-weight:700; margin-bottom:4px;">ISBN</div> <div id="modalIsbn" style="font-weight:600; color:var(--text-dark); font-size:0.9rem;"></div></div>
           <div><div style="font-size:0.75rem; color:var(--text-muted); text-transform:uppercase; font-weight:700; margin-bottom:4px;">Total Stock</div> <div id="modalQty" style="font-weight:600; color:var(--text-dark); font-size:0.9rem;"></div></div>
           <div><div style="font-size:0.75rem; color:var(--text-muted); text-transform:uppercase; font-weight:700; margin-bottom:4px;">Available</div> <div id="modalAvail" style="font-weight:600; color:#15803d; font-size:0.9rem;"></div></div>
        </div>
        
        <div style="background:#ffffff; padding:20px; border-radius:12px; border:2px dashed var(--border-color); text-align:center;">
           <p style="margin-bottom:12px; font-size:0.8rem; font-weight:700; letter-spacing:1px; color:var(--text-muted);">SCANNABLE BARCODE</p>
           <svg id="modalBarcode" style="max-width:100%; height:auto;"></svg>
        </div>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/jsbarcode@3.11.5/dist/JsBarcode.all.min.js"></script>
<script>
function showBookModal(id) {
    const data = document.getElementById('book-data-' + id);
    if(!data) return;
    
    document.getElementById('modalTitle').innerText = data.getAttribute('data-title');
    document.getElementById('modalAuthor').innerText = "by " + data.getAttribute('data-author');
    document.getElementById('modalPub').innerText = data.getAttribute('data-pub') || 'Unknown';
    document.getElementById('modalIsbn').innerText = data.getAttribute('data-isbn') || 'N/A';
    document.getElementById('modalQty').innerText = data.getAttribute('data-qty');
    document.getElementById('modalAvail').innerText = data.getAttribute('data-avail');
    
    // Render Barcode dynamically
    let isbn = data.getAttribute('data-isbn');
    let bcVal = isbn ? isbn : 'LIB-' + id;
    JsBarcode("#modalBarcode", bcVal, {
        format: "CODE128", linecolor: "#0f172a", width: 1.8, height: 45, displayValue: true, fontSize: 13, background: "transparent"
    });
    
    const modal = document.getElementById('bookModal');
    modal.style.display = 'flex';
    // Small delay to trigger CSS transition
    setTimeout(() => {
        modal.style.opacity = '1';
        modal.querySelector('.modal-content').style.transform = 'scale(1)';
    }, 10);
}

function closeBookModal() {
    const modal = document.getElementById('bookModal');
    modal.style.opacity = '0';
    modal.querySelector('.modal-content').style.transform = 'scale(0.95)';
    setTimeout(() => {
        modal.style.display = 'none';
    }, 200); // match transition duration
}

// Close modal if clicking outside content
document.getElementById('bookModal').addEventListener('click', function(e) {
    if(e.target === this) closeBookModal();
});
</script>
<script src="${pageContext.request.contextPath}/js/app.js"></script>
<jsp:include page="../shared/footer.jsp"/>
