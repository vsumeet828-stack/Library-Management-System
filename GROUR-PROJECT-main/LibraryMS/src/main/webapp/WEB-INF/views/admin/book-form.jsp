<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<jsp:include page="../shared/header.jsp">
  <jsp:param name="title" value="${empty book ? 'Add Book' : 'Edit Book'}"/>
</jsp:include>
<jsp:include page="../shared/sidebar.jsp"/>

<div class="main-content">
  <header class="topbar">
    <div class="topbar-left">
      <button class="topbar-btn hamburger" onclick="toggleSidebar()">☰</button>
      <div>
        <div class="page-title">${empty book ? '➕ Add New Book' : '✏️ Edit Book'}</div>
      </div>
    </div>
    <div class="topbar-right">
      <a href="${pageContext.request.contextPath}/admin/books" class="btn btn-ghost btn-sm">← Back</a>
      <button class="topbar-btn" onclick="toggleTheme()" id="themeToggle">🌙</button>
    </div>
  </header>

  <div class="page-body">
    <div class="card" style="max-width:720px; margin:0 auto;">
      <form method="POST" action="${pageContext.request.contextPath}/admin/books"
            enctype="multipart/form-data">
        <c:if test="${not empty book}">
          <input type="hidden" name="id" value="${book.id}"/>
        </c:if>

        <div class="grid-2">
          <div class="form-group" style="grid-column:1/-1;">
            <label class="form-label">Title <span class="required">*</span></label>
            <input type="text" name="title" class="form-control" required
                   value="${book.title}" placeholder="Book title"/>
          </div>
          <div class="form-group">
            <label class="form-label">Author <span class="required">*</span></label>
            <input type="text" name="author" class="form-control" required
                   value="${book.author}" placeholder="Author name"/>
          </div>
          <div class="form-group">
            <label class="form-label">ISBN</label>
            <div style="display: flex; gap: 8px;">
               <input type="text" name="isbn" id="isbnInput" class="form-control"
                      value="${book.isbn}" placeholder="978-xxx-xxx" style="flex:1;"/>
               <button type="button" class="btn btn-outline" onclick="fetchAIBookData()" title="Fetch book details automatically based on ISBN or Title">🔍 Auto-Fetch</button>
            </div>
          </div>
          <div class="form-group">
            <label class="form-label">Category <span class="required">*</span></label>
            <input type="text" name="category" class="form-control" required
                   value="${book.category}" placeholder="e.g. Technology, Fiction"
                   list="categoryList"/>
            <datalist id="categoryList">
              <c:forEach var="cat" items="${categories}">
                <option value="${cat}"/>
              </c:forEach>
            </datalist>
          </div>
          <div class="form-group">
            <label class="form-label">Publisher</label>
            <input type="text" name="publisher" class="form-control"
                   value="${book.publisher}" placeholder="Publisher name"/>
          </div>
          <div class="form-group">
            <label class="form-label">Published Year</label>
            <input type="number" name="publishedYear" class="form-control"
                   value="${book.publishedYear}" min="1800" max="2100" placeholder="2024"/>
          </div>
          <div class="form-group">
            <label class="form-label">Total Quantity <span class="required">*</span></label>
            <input type="number" name="totalQty" class="form-control" required
                   value="${empty book ? 1 : book.totalQty}" min="1"/>
          </div>
          <div class="form-group">
            <label class="form-label">Cover Image</label>
            <div style="display: flex; flex-direction: column; gap: 4px;">
              <input type="file" name="coverImage" class="form-control"
                     accept="image/*" id="coverFileInput"/>
              <div style="font-size: 0.75rem; text-align: center; color: var(--text-muted);">--- OR ---</div>
              <input type="url" name="coverImageUrl" class="form-control" 
                     placeholder="https://example.com/image.jpg" title="Alternatively, paste a direct image URL"/>
            </div>
            <c:if test="${not empty book.coverImage and book.coverImage ne 'book_default.png'}">
              <div class="mt-8">
                <img src="${book.coverImage.startsWith('http') ? '' : pageContext.request.contextPath.concat('/uploads/covers/')}${book.coverImage}"
                     style="height:60px;border-radius:4px;" onerror="this.onerror=null; this.parentNode.innerHTML='📗';"/>
              </div>
            </c:if>
          </div>
          <div class="form-group" style="grid-column:1/-1;">
            <label class="form-label">Description</label>
            <textarea name="description" class="form-control" rows="4"
                      placeholder="Brief description of the book…">${book.description}</textarea>
          </div>
        </div>

        <div class="d-flex gap-12 mt-16">
          <button type="submit" class="btn btn-primary">
            ${empty book ? '➕ Add Book' : '💾 Save Changes'}
          </button>
          <a href="${pageContext.request.contextPath}/admin/books" class="btn btn-ghost">Cancel</a>
        </div>
      </form>
    </div>
  </div>
</div>

<script>
async function fetchAIBookData() {
  const isbn = document.getElementById('isbnInput').value.trim();
  const title = document.querySelector('input[name="title"]').value.trim();
  
  if (!isbn && !title) {
    alert("Please enter at least an ISBN or Title to discover metadata.");
    return;
  }
  
  const btn = document.querySelector('button[onclick="fetchAIBookData()"]');
  const ogText = btn.innerText;
  btn.innerText = "⏳ Fetching...";
  btn.disabled = true;
  
  try {
    const contextPath = '${pageContext.request.contextPath}';
    const res = await fetch(contextPath + '/api/autofill?isbn=' + encodeURIComponent(isbn) + '&title=' + encodeURIComponent(title));
    const data = await res.json();
    
    document.querySelector('input[name="title"]').value = data.title || '';
    document.querySelector('input[name="author"]').value = data.author || '';
    document.querySelector('input[name="category"]').value = data.category || '';
    document.querySelector('input[name="publisher"]').value = data.publisher || '';
    document.querySelector('input[name="publishedYear"]').value = data.publishedYear || '';
    document.querySelector('textarea[name="description"]').value = data.description || '';
    
    // Slight flash animation
    document.querySelector('input[name="title"]').parentElement.classList.add('flash');
    setTimeout(() => document.querySelector('input[name="title"]').parentElement.classList.remove('flash'), 500);
    
  } catch (e) {
    console.error(e);
    alert("Metadata service temporarily unavailable.");
  } finally {
    btn.innerText = ogText;
    btn.disabled = false;
  }
}
</script>

<jsp:include page="../shared/footer.jsp"/>
