<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en" data-theme="light">
<head>
  <meta charset="UTF-8"/>
  <meta name="viewport" content="width=device-width, initial-scale=1"/>
  <title>${param.title} | LibNexus</title>
  <link rel="preconnect" href="https://fonts.googleapis.com"/>
  <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap" rel="stylesheet"/>
  <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css"/>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css"/>
  <script>
    (function(){ var t=localStorage.getItem('lms-theme')||'light';
      document.documentElement.setAttribute('data-theme',t); })();
    window.contextPath = '${pageContext.request.contextPath}';
  </script>
</head>
<body>
<div id="toast-container" class="toast-container"></div>
<div class="app-wrapper">
