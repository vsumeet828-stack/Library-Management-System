<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<jsp:include page="../shared/header.jsp"/>

<style>
:root {
  --genre-accent: #3b82f6; /* Default Blue */
  --genre-bg-light: #eff6ff;
}
<c:choose>
  <c:when test="${book.category eq 'Technology' or book.category eq 'Computer Science'}">
    :root { --genre-accent: #0ea5e9; --genre-bg-light: #f0f9ff; }
  </c:when>
  <c:when test="${book.category eq 'Fiction' or book.category eq 'Literature'}">
    :root { --genre-accent: #8b5cf6; --genre-bg-light: #f5f3ff; }
  </c:when>
  <c:when test="${book.category eq 'Science' or book.category eq 'Mathematics'}">
    :root { --genre-accent: #10b981; --genre-bg-light: #ecfdf5; }
  </c:when>
  <c:when test="${book.category eq 'History' or book.category eq 'Social Science'}">
    :root { --genre-accent: #b45309; --genre-bg-light: #fffbeb; }
  </c:when>
  <c:when test="${book.category eq 'Self-Help' or book.category eq 'Psychology'}">
    :root { --genre-accent: #f59e0b; --genre-bg-light: #fffbeb; }
  </c:when>
  <c:when test="${book.category eq 'Mystery' or book.category eq 'Thriller'}">
    :root { --genre-accent: #1e293b; --genre-bg-light: #f1f5f9; }
  </c:when>
</c:choose>

.genre-header {
  background: linear-gradient(135deg, var(--genre-accent) 0%, #1e293b 100%);
  color: #fff;
  padding: 40px 32px;
  border-radius: 0 0 40px 40px;
  margin-bottom: -40px;
  display: flex;
  justify-content: space-between;
  align-items: center;
}
.genre-header h2 { color: #fff; margin:0; }
.genre-header p { color: rgba(255,255,255,0.7); margin-top: 4px; }
.btn-back-light {
    background: rgba(255,255,255,0.15);
    color: #fff;
    padding: 10px 20px;
    border-radius: 30px;
    backdrop-filter: blur(10px);
    font-weight: 600;
    transition: background 0.2s;
}
.btn-back-light:hover { background: rgba(255,255,255,0.25); }
</style>

<div class="main-content">
  <header class="genre-header">
    <div>
      <h2>📖 Book Details</h2>
      <p>Category: <strong style="color:#fff;">${book.category}</strong></p>
    </div>
    <a href="${pageContext.request.contextPath}/student/books" class="btn-back-light" style="text-decoration: none;">← Back to Catalog</a>
  </header>

  <div class="page-padding">
    <div style="display: grid; grid-template-columns: 280px 1fr; gap: 40px; max-width: 1000px;">

      <!-- Book Cover -->
      <div style="position: sticky; top: 24px; align-self: start; z-index: 10;">
        <div style="width: 280px; height: 400px; background: var(--genre-bg-light); border-radius: 12px; overflow: hidden; box-shadow: 0 20px 40px rgba(0,0,0,0.15); border: 1px solid rgba(255,255,255,0.2);">
          <c:choose>
            <c:when test="${book.coverImage ne 'book_default.png' and not empty book.coverImage}">
              <img src="${book.coverImage.startsWith('http') ? '' : pageContext.request.contextPath.concat('/uploads/covers/')}${book.coverImage}" alt="${book.title}"
                   style="width:100%; height:100%; object-fit:contain; padding: 8px; background: #f8fafc;"
                   onerror="this.onerror=null; this.parentNode.innerHTML='<div style=\'display:flex;align-items:center;justify-content:center;height:100%;font-size:5rem;background:#edf5ff;\'>📘</div>';"/>
            </c:when>
            <c:otherwise>
              <div style="display:flex;align-items:center;justify-content:center;height:100%;font-size:5rem; background:#edf5ff;">📘</div>
            </c:otherwise>
          </c:choose>
        </div>

        <!-- Action Buttons -->
        <div style="margin-top: 20px;">
          <c:choose>
            <c:when test="${hasPending}">
              <div style="text-align:center; padding: 14px; background: #fef3c7; color: #92400e; border-radius: 8px; font-weight: 600; font-size: 0.95rem;">
                ⏳ Request Already Pending
              </div>
            </c:when>
            <c:when test="${book.available}">
              <form method="POST" action="${pageContext.request.contextPath}/student/request">
                <input type="hidden" name="action" value="request"/>
                <input type="hidden" name="bookId" value="${book.id}"/>
                <button type="submit" onclick="return confirm('Request this book?')"
                        style="width:100%; padding:14px; background: var(--genre-accent); color:#fff; border:none; border-radius:30px; font-size:1rem; font-weight:700; cursor:pointer; transition: transform 0.2s, background 0.2s; box-shadow: 0 10px 20px rgba(0,0,0,0.1);"
                        onmouseover="this.style.transform='translateY(-2px)'" onmouseout="this.style.transform='translateY(0)'">
                  📩 Request This Book
                </button>
              </form>
            </c:when>
            <c:otherwise>
              <div style="text-align:center; padding: 14px; background: #fee2e2; color: #b91c1c; border-radius: 8px; font-weight: 600; font-size: 0.95rem;">
                ❌ Currently Unavailable
              </div>
            </c:otherwise>
          </c:choose>
        </div>
      </div>

      <!-- Book Info -->
      <div>
        <h1 style="font-size: 2rem; color: #1e293b; margin-bottom: 8px;">${book.title}</h1>
        <p style="font-size: 1.1rem; color: #64748b; margin-bottom: 24px;">by <strong style="color: #475569;">${book.author}</strong></p>

        <!-- Dynamic Star Rating Header (Add next to title) -->
        <c:if test="${avgRating > 0}">
          <div style="margin-bottom: 24px; color:#f59e0b; font-size:1.1rem; font-weight:700;">
             ★ ${avgRating} / 5.0 <span style="color:#64748b; font-size:0.9rem; font-weight:400; margin-left:6px;">(${reviews.size()} reviews)</span>
          </div>
        </c:if>

        <!-- Status Badge -->
        <div style="display: flex; gap: 12px; margin-bottom: 32px; flex-wrap: wrap;">
          <c:if test="${book.available}">
            <span style="padding: 6px 16px; background: #d1fae5; color: #047857; border-radius: 20px; font-weight: 600; font-size: 0.85rem;">✅ Available</span>
          </c:if>
          <c:if test="${!book.available}">
            <span style="padding: 6px 16px; background: #fee2e2; color: #b91c1c; border-radius: 20px; font-weight: 600; font-size: 0.85rem;">❌ Unavailable</span>
          </c:if>
          <c:if test="${not empty book.category}">
            <span style="padding: 6px 16px; background: #dbeafe; color: #1d4ed8; border-radius: 20px; font-weight: 600; font-size: 0.85rem;">📂 ${book.category}</span>
          </c:if>
        </div>

        <!-- Book Metadata Table -->
        <div style="background: #f8fafc; border-radius: 12px; padding: 24px; margin-bottom: 32px; border: 1px solid #e2e8f0;">
          <h3 style="font-size: 1rem; color: #1e293b; margin-bottom: 16px;">📋 Book Information</h3>
          <table style="width:100%; border-collapse: collapse;">
            <tr style="border-bottom: 1px solid #e2e8f0;">
              <td style="padding: 12px 0; color: #64748b; font-weight: 600; width: 160px;">ISBN</td>
              <td style="padding: 12px 0; color: #1e293b;">${not empty book.isbn ? book.isbn : 'N/A'}</td>
            </tr>
            <tr style="border-bottom: 1px solid #e2e8f0;">
              <td style="padding: 12px 0; color: #64748b; font-weight: 600;">Publisher</td>
              <td style="padding: 12px 0; color: #1e293b;">${not empty book.publisher ? book.publisher : 'N/A'}</td>
            </tr>
            <tr style="border-bottom: 1px solid #e2e8f0;">
              <td style="padding: 12px 0; color: #64748b; font-weight: 600;">Published Year</td>
              <td style="padding: 12px 0; color: #1e293b;">${book.publishedYear > 0 ? book.publishedYear : 'N/A'}</td>
            </tr>
            <tr style="border-bottom: 1px solid #e2e8f0;">
              <td style="padding: 12px 0; color: #64748b; font-weight: 600;">Total Copies</td>
              <td style="padding: 12px 0; color: #1e293b;">${book.totalQty}</td>
            </tr>
            <tr>
              <td style="padding: 12px 0; color: #64748b; font-weight: 600;">Available Copies</td>
              <td style="padding: 12px 0; color: ${book.availableQty > 0 ? '#047857' : '#b91c1c'}; font-weight: 700;">${book.availableQty}</td>
            </tr>
          </table>
        </div>

        <!-- Description -->
        <c:if test="${not empty book.description}">
          <div style="background: #f8fafc; border-radius: 12px; padding: 24px; border: 1px solid #e2e8f0;">
            <h3 style="font-size: 1rem; color: #1e293b; margin-bottom: 12px;">📝 Description</h3>
            <p style="color: #475569; line-height: 1.8; font-size: 0.95rem;">${book.description}</p>
          </div>
        </c:if>

        <!-- Student Reviews Section -->
        <div style="margin-top: 40px; margin-bottom:40px;">
           <h3 style="font-size: 1.25rem; color: #1e293b; margin-bottom: 24px; border-bottom: 2px solid #e2e8f0; padding-bottom: 8px;">Student Reviews</h3>
           
           <!-- Write a review form -->
           <c:if test="${!hasReviewed}">
             <div style="background: var(--card-bg); padding: 24px; border-radius: 12px; margin-bottom: 24px; border: 1px solid var(--border-color);">
                <h4 style="margin-bottom:16px; font-size:1rem; color:var(--text-dark);">Leave a Review</h4>
                <form action="${pageContext.request.contextPath}/student/review" method="POST">
                   <input type="hidden" name="bookId" value="${book.id}">
                   <div style="margin-bottom: 16px;">
                      <label style="display:block; font-weight:600; font-size:0.9rem; margin-bottom:8px;">Rating (1-5 Stars)</label>
                      <select name="rating" required style="padding:10px; width:150px; border-radius:6px; border:1px solid var(--border-color); font-size:1rem;">
                         <option value="5">★★★★★ (5/5)</option>
                         <option value="4">★★★★☆ (4/5)</option>
                         <option value="3">★★★☆☆ (3/5)</option>
                         <option value="2">★★☆☆☆ (2/5)</option>
                         <option value="1">★☆☆☆☆ (1/5)</option>
                      </select>
                   </div>
                   <div style="margin-bottom: 16px;">
                      <label style="display:block; font-weight:600; font-size:0.9rem; margin-bottom:8px;">Your Review</label>
                      <textarea name="comment" rows="3" required placeholder="What did you think of this book?" style="width:100%; padding:12px; border-radius:8px; border:1px solid var(--border-color); font-family:inherit; resize:vertical;"></textarea>
                   </div>
                   <button type="submit" class="btn btn-primary" style="padding:10px 20px;">Submit Review</button>
                </form>
             </div>
           </c:if>
           <c:if test="${hasReviewed}">
             <div style="background: #f0fdf4; color:#15803d; padding:12px 16px; border-radius:8px; margin-bottom:24px; font-weight:600; border: 1px solid #bbf7d0;">
               <i class="fas fa-check-circle"></i> You have already reviewed this book. Thank you!
             </div>
           </c:if>

           <!-- Render Reviews -->
           <c:choose>
             <c:when test="${empty reviews}">
               <div style="color:var(--text-muted); font-style:italic;">No reviews yet. Be the first to review!</div>
             </c:when>
             <c:otherwise>
               <div style="display:flex; flex-direction:column; gap:16px;">
                 <c:forEach var="rev" items="${reviews}">
                    <div style="background:var(--card-bg); padding:20px; border-radius:12px; border:1px solid var(--border-color); box-shadow: 0 2px 4px rgba(0,0,0,0.02);">
                       <div style="display:flex; justify-content:space-between; margin-bottom:12px;">
                          <div style="font-weight:700; color:var(--text-dark);">${rev.userName}</div>
                          <div style="color:var(--text-muted); font-size:0.85rem;">${rev.createdAt.toString().substring(0,10)}</div>
                       </div>
                       <div style="color:#f59e0b; margin-bottom:12px; font-size:1.1rem;">
                          <c:forEach begin="1" end="${rev.rating}">★</c:forEach><c:forEach begin="${rev.rating + 1}" end="5"><span style="color:#e2e8f0;">★</span></c:forEach>
                       </div>
                       <div style="color:var(--text-main); line-height:1.6; font-size:0.95rem;">
                          ${rev.comment}
                       </div>
                    </div>
                 </c:forEach>
               </div>
             </c:otherwise>
           </c:choose>
        </div>
      </div>
    </div>
  </div>
</div>

<jsp:include page="../shared/footer.jsp"/>
