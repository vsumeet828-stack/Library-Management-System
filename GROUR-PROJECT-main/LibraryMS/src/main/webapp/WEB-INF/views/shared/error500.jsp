<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isErrorPage="true"%>
<!DOCTYPE html>
<html lang="en" data-theme="light">
<head>
  <meta charset="UTF-8"/><meta name="viewport" content="width=device-width, initial-scale=1"/>
  <title>500 – Server Error</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css"/>
  <script>(function(){ var t=localStorage.getItem('lms-theme')||'light'; document.documentElement.setAttribute('data-theme',t); })();</script>
  <style>
    body { display:flex; align-items:center; justify-content:center; min-height:100vh; background:var(--bg); }
    .err-box { text-align:center; max-width:420px; padding:40px; }
    .err-code { font-size:6rem; font-weight:800; font-family:'Sora',sans-serif; color:var(--warning); line-height:1; }
  </style>
</head>
<body>
<div class="err-box">
  <div class="err-code">500</div>
  <h2 style="margin:16px 0 8px;">Internal Server Error</h2>
  <p class="text-muted">Something went wrong on our end. Please try again later.</p>
  <pre style="text-align: left; background: #eee; padding: 10px; overflow-x: auto; font-size: 12px; margin-top: 20px;">
    <% if (exception != null) { exception.printStackTrace(new java.io.PrintWriter(out)); } %>
  </pre>
  <a href="${pageContext.request.contextPath}/login" class="btn btn-primary mt-20">← Go Home</a>
</div>
<script src="${pageContext.request.contextPath}/js/app.js"></script>
</body>
</html>
