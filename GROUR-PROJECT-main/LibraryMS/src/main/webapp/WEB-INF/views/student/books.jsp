<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<jsp:include page="../shared/header.jsp"><jsp:param name="title" value="Browse Books"/></jsp:include>
<jsp:include page="../shared/sidebar.jsp"/>

<div class="main-content">
  <!-- Small Academic Topbar -->
  <header class="topbar academic-topbar">
    <div class="topbar-left">
      <button class="topbar-btn hamburger" onclick="toggleSidebar()">☰</button>
      <div class="welcome-text">
        <h2 style="font-size: 1.15rem; margin:0; color:var(--academic-primary); font-weight: 700;">Browse Catalog</h2>
        <span class="breadcrumb">Search and Request Books</span>
      </div>
    </div>
    <div class="topbar-right">
      <a href="${pageContext.request.contextPath}/student/notifications" class="topbar-btn" title="Notifications">
        🔔
      </a>
    </div>
  </header>

  <div class="page-padding">
    
    <!-- Academic Search + Filter -->
    <div class="library-search-container mb-20">
      <form method="GET" action="${pageContext.request.contextPath}/student/books">
        <div class="d-flex gap-12" style="flex-wrap:wrap; align-items:flex-end;">
          <div style="flex:1; min-width:280px;">
            <label class="form-label" style="font-weight: 600; color: #475569; margin-bottom: 6px; display: block;">Search Catalog</label>
            <div class="library-search-form" style="display:flex; width: 100%;">
              <input type="text" name="q" placeholder="Title, author, keyword…" value="${keyword}" style="flex:1;"/>
              <button type="submit" class="btn-academic" style="border-radius: 0 4px 4px 0; margin-left: -4px;">Find</button>
            </div>
          </div>
          <div style="min-width:200px;">
            <label class="form-label" style="font-weight: 600; color: #475569; margin-bottom: 6px; display: block;">Filter by Category</label>
            <select name="category" class="form-control" onchange="this.form.submit()" style="padding: 10px 14px; border: 1px solid #cbd5e1; border-radius: 4px; font-size: 0.95rem;">
              <option value="">All Categories</option>
              <c:forEach var="cat" items="${categories}">
                <option value="${cat}" ${cat eq category ? 'selected' : ''}>${cat}</option>
              </c:forEach>
            </select>
          </div>
          <c:if test="${not empty keyword or not empty category}">
            <a href="${pageContext.request.contextPath}/student/books" class="btn btn-ghost" style="padding: 10px 16px;">✕ Clear</a>
          </c:if>
        </div>
      </form>
    </div>

    <!-- Results info -->
    <div class="section-title">
      <h3>📖 Catalog Results</h3>
      <span class="text-muted text-sm" style="font-weight: 500;">
        Showing ${books.size()} books
        <c:if test="${not empty keyword}"> for "${keyword}"</c:if>
      </span>
    </div>

    <!-- Book Grid -->
    <c:choose>
      <c:when test="${empty books}">
        <div class="empty-state">
            <div style="font-size:2.5rem; margin-bottom:12px;">📭</div>
            <h4 style="margin: 0 0 8px; color: var(--text-primary); font-size: 1.1rem;">No books found</h4>
            <p style="margin: 0; color: var(--text-secondary);">Try adjusting your search or category filters.</p>
            <a href="${pageContext.request.contextPath}/student/books" class="btn btn-academic mt-16" style="display:inline-block; padding: 10px 24px;">View Entire Catalog</a>
        </div>
      </c:when>
      <c:otherwise>
        <div class="academic-books-grid">
          <c:forEach var="book" items="${books}">
            <div class="academic-book-card">
              <div class="book-cover-wrapper" style="height: 280px; padding: 0; background: #f8fafc; border-bottom: 1px solid var(--border);">
                <div class="book-flip-container" onclick="location.href='${pageContext.request.contextPath}/student/book-detail?id=${book.id}'" style="height: 100%;">
                  <div class="book-flip-card" style="height: 100%;">
                    <%-- Front: The Cover --%>
                    <div class="book-flip-front" style="height: 100%;">
                      <c:choose>
                        <c:when test="${book.coverImage ne 'book_default.png' and not empty book.coverImage}">
                          <img src="${book.coverImage.startsWith('http') ? '' : pageContext.request.contextPath.concat('/uploads/covers/')}${book.coverImage}" 
                               alt="${book.title}" 
                               style="width:100%; height:100%; object-fit:contain; background: #f1f5f9;"/>
                        </c:when>
                        <c:otherwise>
                          <div class="cover-placeholder" style="height:100%; display:flex; align-items:center; justify-content:center; background:#f1f5f9;">📘 No Cover</div>
                        </c:otherwise>
                      </c:choose>
                    </div>
                    <%-- Back: The Description --%>
                    <div class="book-flip-back" style="padding: 20px; text-align: left; overflow: hidden; height: 100%; background: white;">
                       <div style="font-weight: 800; font-size: 0.7rem; text-transform: uppercase; color: var(--primary); margin-bottom: 8px;">Synopsis</div>
                       <p style="font-size: 0.75rem; color: #334155; line-height: 1.5; display: -webkit-box; -webkit-line-clamp: 8; -webkit-box-orient: vertical; overflow: hidden;">
                         ${not empty book.description ? book.description : 'No description available for this title. Click to view full library records and metadata.'}
                       </p>
                       <div style="margin-top: auto; font-weight: 700; color: var(--primary); font-size: 0.7rem;">
                         CLICK FOR FULL DETAILS →
                       </div>
                    </div>
                  </div>
                </div>
              </div>
              <div class="book-details" style="padding: 15px; flex: 1; display: flex; flex-direction: column;">
                <a href="${pageContext.request.contextPath}/student/book-detail?id=${book.id}" class="book-title" title="${book.title}" style="text-decoration:none; color:inherit; font-weight:700; display: -webkit-box; -webkit-line-clamp: 2; -webkit-box-orient: vertical; overflow: hidden; margin-bottom: 5px;">${book.title}</a>
                <div class="book-author" style="font-size: 0.85rem; color: #64748b; margin-bottom: 3px;">by ${book.author}</div>
                <div class="book-category" style="font-size: 0.75rem; color: var(--primary); font-weight: 600; text-transform: uppercase; margin-bottom: 10px;">${book.category} <c:if test="${not empty book.publishedYear}">· ${book.publishedYear}</c:if></div>
                <div class="book-status" style="margin-top: auto; margin-bottom: 10px;">
                  <c:choose>
                    <c:when test="${book.availableQty > 0}">
                      <span class="status-available" style="color: #16a34a; font-weight: 600; font-size: 0.85rem;">● Available (${book.availableQty})</span>
                    </c:when>
                    <c:otherwise>
                      <span class="status-issued" style="color: #dc2626; font-weight: 600; font-size: 0.85rem;">● Unavailable</span>
                    </c:otherwise>
                  </c:choose>
                </div>
                <!-- Action Button at the bottom -->
                <c:if test="${book.availableQty > 0}">
                  <form method="POST" action="${pageContext.request.contextPath}/student/request" class="request-form">
                    <input type="hidden" name="action" value="request"/>
                    <input type="hidden" name="bookId" value="${book.id}"/>
                    <button type="submit" class="btn-request" style="width:100%;" onclick="return confirm('Request book: ${book.title}?')">Request Book</button>
                  </form>
                </c:if>
              </div>
            </div>
          </c:forEach>
        </div>

        <!-- Pagination -->
        <c:if test="${totalPages > 1}">
          <div class="pagination mt-20" style="gap: 8px;">
            <c:if test="${currentPage > 1}">
              <a href="?page=${currentPage-1}<c:if test="${not empty keyword}">&q=${keyword}</c:if><c:if test="${not empty category}">&category=${category}</c:if>" class="page-btn">‹</a>
            </c:if>
            <c:forEach begin="1" end="${totalPages}" var="p">
              <a href="?page=${p}<c:if test="${not empty keyword}">&q=${keyword}</c:if><c:if test="${not empty category}">&category=${category}</c:if>"
                 class="page-btn ${p eq currentPage ? 'active' : ''}">${p}</a>
            </c:forEach>
            <c:if test="${currentPage < totalPages}">
              <a href="?page=${currentPage+1}<c:if test="${not empty keyword}">&q=${keyword}</c:if><c:if test="${not empty category}">&category=${category}</c:if>" class="page-btn">›</a>
            </c:if>
          </div>
        </c:if>
      </c:otherwise>
    </c:choose>
  </div>
</div>
<jsp:include page="../shared/footer.jsp"/>
