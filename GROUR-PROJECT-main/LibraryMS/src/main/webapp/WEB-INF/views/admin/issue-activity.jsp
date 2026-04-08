<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<jsp:include page="../shared/header.jsp"><jsp:param name="title" value="Issue Activity"/></jsp:include>
<jsp:include page="../shared/sidebar.jsp"/>
<div class="main-content">
  <header class="topbar">
    <div class="topbar-left">
      <button class="topbar-btn hamburger" onclick="toggleSidebar()">☰</button>
      <div>
        <div class="page-title">Issue Activity</div>
        <div class="breadcrumb">Admin Dashboard</div>
      </div>
    </div>
    <div class="topbar-right">
      <button class="topbar-btn" onclick="toggleTheme()" id="themeToggle" title="Toggle Theme">🌙</button>
    </div>
  </header>
  <div class="page-body">
    <div class="grid-2 mb-20 slide-up delay-2">
      <div class="card">
        <div class="card-header">
          <div>
            <div class="card-title">Daily Issue Activity</div>
            <div class="card-subtitle">Number of books issued over last 7 days</div>
          </div>
        </div>
        <div style="padding:16px;">
          <canvas id="issueActivityChart" height="200"></canvas>
        </div>
      </div>
      <div class="card">
        <div class="card-header">
          <div>
            <div class="card-title">Request Status Breakdown</div>
            <div class="card-subtitle">Distribution of all incoming requests</div>
          </div>
        </div>
        <div style="padding:16px; display:flex; justify-content:center;">
          <canvas id="requestStatusChart" height="200" style="max-height:300px;"></canvas>
        </div>
      </div>
    </div>
  </div>
</div>
<script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
<script>
document.addEventListener("DOMContentLoaded", function() {
    // Check if theme is dark
    const isDark = document.body.getAttribute('data-theme') === 'dark';
    const textColor = isDark ? '#94a3b8' : '#64748b';
    const gridColor = isDark ? '#334155' : '#e2e8f0';

    // 1. Daily Issue Activity Chart (Bar Chart)
    const ctxIssue = document.getElementById('issueActivityChart');
    if (ctxIssue) {
        new Chart(ctxIssue, {
            type: 'bar',
            data: {
                labels: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
                datasets: [{
                    label: 'Books Issued',
                    data: [12, 19, 15, 25, 22, 10, 8],
                    backgroundColor: '#3b82f6',
                    borderRadius: 4,
                    barPercentage: 0.6
                }]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                scales: {
                    y: { beginAtZero: true, grid: { color: gridColor }, ticks: { color: textColor } },
                    x: { grid: { display: false }, ticks: { color: textColor } }
                },
                plugins: {
                    legend: { display: false }
                }
            }
        });
    }

    // 2. Request Status Breakdown Chart (Doughnut Chart)
    const ctxStatus = document.getElementById('requestStatusChart');
    if (ctxStatus) {
        new Chart(ctxStatus, {
            type: 'doughnut',
            data: {
                labels: ['Pending', 'Approved', 'Rejected'],
                datasets: [{
                    data: [45, 30, 25],
                    backgroundColor: ['#eab308', '#22c55e', '#ef4444'],
                    borderWidth: 0,
                    hoverOffset: 4
                }]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                cutout: '75%',
                plugins: {
                    legend: {
                        position: 'bottom',
                        labels: { color: textColor, padding: 20, usePointStyle: true }
                    }
                }
            }
        });
    }
});
</script>
<jsp:include page="../shared/footer.jsp"/>
