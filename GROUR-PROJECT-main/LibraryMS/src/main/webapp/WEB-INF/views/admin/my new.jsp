<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
    <%@ taglib prefix="c" uri="jakarta.tags.core" %>
        <jsp:include page="../shared/header.jsp">
            <jsp:param name="title" value="Reports & Analytics" />
        </jsp:include>
        <jsp:include page="../shared/sidebar.jsp" />

        <div class="main-content">
            <header class="topbar">
                <div class="topbar-left">
                    <button class="topbar-btn hamburger" onclick="toggleSidebar()">☰</button>
                    <div>
                        <div class="page-title">📈 Reports & Analytics</div>
                    </div>
                </div>
                <div class="topbar-right">
                    <a href="?export=pdf" class="btn btn-danger  btn-sm">📄 PDF</a>
                    <a href="?export=excel" class="btn btn-success btn-sm">📊 Excel</a>
                    <button class="topbar-btn" onclick="toggleTheme()" id="themeToggle">🌙</button>
                </div>
            </header>

            <div class="page-body">
                <!-- Stats row -->
                <div class="stats-grid">
                    <div class="stat-card">
                        <div class="stat-icon blue">📚</div>
                        <div class="stat-info">
                            <div class="stat-value">${totalBooks}</div>
                            <div class="stat-label">Total Books</div>
                        </div>
                    </div>
                    <div class="stat-card">
                        <div class="stat-icon green">👨‍🎓</div>
                        <div class="stat-info">
                            <div class="stat-value">${totalStudents}</div>
                            <div class="stat-label">Students</div>
                        </div>
                    </div>
                    <div class="stat-card">
                        <div class="stat-icon amber">📖</div>
                        <div class="stat-info">
                            <div class="stat-value">${activeIssueCount}</div>
                            <div class="stat-label">Active Issues</div>
                        </div>
                    </div>
                    <div class="stat-card">
                        <div class="stat-icon red">⚠️</div>
                        <div class="stat-info">
                            <div class="stat-value">${overdueCount}</div>
                            <div class="stat-label">Overdue</div>
                        </div>
                    </div>
                    <div class="stat-card">
                        <div class="stat-icon green">💰</div>
                        <div class="stat-info">
                            <div class="stat-value">₹${totalFines}</div>
                            <div class="stat-label">Fines Collected</div>
                        </div>
                    </div>
                </div>

                <div class="grid-2">
                    <!-- Most Borrowed -->
                    <div class="card">
                        <div class="card-header">
                            <div class="card-title">🏆 Most Borrowed Books (Top 10)</div>
                        </div>
                        <c:forEach var="book" items="${mostBorrowed}" varStatus="s">
                            <div class="d-flex align-items-center gap-12"
                                style="padding:9px 0; border-bottom:1px solid var(--border);">
                                <div style="width:26px;height:26px;border-radius:8px;background:var(--primary-light);
                        display:flex;align-items:center;justify-content:center;
                        font-size:.72rem;font-weight:700;color:var(--primary);">${s.index+1}</div>
                                <div style="flex:1;">
                                    <div style="font-size:.84rem;font-weight:600;">${book.title}</div>
                                    <div class="text-xs text-muted">${book.author} · ${book.category}</div>
                                </div>
                            </div>
                        </c:forEach>
                    </div>

                    <!-- Full issues table -->
                    <div class="card">
                        <div class="card-header">
                            <div class="card-title">📋 All Issues (${allIssues.size()})</div>
                        </div>
                        <div class="table-wrapper" style="max-height:420px;overflow-y:auto;">
                            <table class="data-table">
                                <thead>
                                    <tr>
                                        <th>Student</th>
                                        <th>Book</th>
                                        <th>Issue Date</th>
                                        <th>Status</th>
                                        <th>Fine</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <c:forEach var="ib" items="${allIssues}">
                                        <tr>
                                            <td class="text-sm">${ib.userName}</td>
                                            <td style="font-size:.82rem;">${ib.bookTitle}</td>
                                            <td class="text-xs text-muted">${ib.issueDate}</td>
                                            <td>
                                                <c:choose>
                                                    <c:when test="${ib.status.name() eq 'RETURNED'}"><span
                                                            class="badge badge-success">Returned</span></c:when>
                                                    <c:when test="${ib.status.name() eq 'OVERDUE'}"><span
                                                            class="badge badge-danger">Overdue</span></c:when>
                                                    <c:otherwise><span class="badge badge-info">Issued</span>
                                                    </c:otherwise>
                                                </c:choose>
                                            </td>
                                            <td class="text-xs ${ib.fineAmount > 0 ? 'text-danger' : 'text-muted'}">
                                                ₹${ib.fineAmount}</td>
                                        </tr>
                                    </c:forEach>
                                </tbody>
                            </table>
                        </div>
                    </div>
                </div>
            </div>
        </div>
        <jsp:include page="../shared/footer.jsp" />