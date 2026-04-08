<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8"/>
    <meta name="viewport" content="width=device-width, initial-scale=1"/>
    <title>Register – Library Management System</title>
    <link rel="preconnect" href="https://fonts.googleapis.com"/>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css"/>
    <style>
        /* Exact same CSS root and base as login.jsp */
        :root {
            --bg-page: #f8fafc;
            --card-bg: #ffffff;
            --text-dark: #0f172a;
            --text-main: #334155;
            --text-muted: #64748b;
            --primary: #2563eb;
            --primary-hover: #1d4ed8;
            --input-bg: #f1f5f9;
            --border-color: #e2e8f0;
            --gradient-left: linear-gradient(135deg, #eff6ff 0%, #dbeafe 100%);
        }

        * { box-sizing: border-box; margin: 0; padding: 0; font-family: 'Inter', sans-serif; }
        
        body {
            background-color: var(--bg-page);
            display: flex; align-items: center; justify-content: center;
            min-height: 100vh; color: var(--text-main); padding: 20px;
        }

        .login-container {
            display: flex; background: var(--card-bg);
            max-width: 1000px; width: 100%; min-height: 600px;
            border-radius: 24px; overflow: hidden;
            box-shadow: 0 20px 40px -15px rgba(0, 0, 0, 0.1);
            animation: fadeInScale 0.6s cubic-bezier(0.16, 1, 0.3, 1);
        }

        /* Left Panel */
        .hero-panel {
            flex: 1; background: var(--gradient-left);
            display: flex; flex-direction: column; align-items: center;
            justify-content: center; padding: 40px; text-align: center;
            border-right: 1px solid var(--border-color);
        }
        .hero-panel img {
            width: 100%; max-width: 300px; height: auto; margin-bottom: 30px;
            filter: drop-shadow(0 10px 15px rgba(0,0,0,0.05));
            animation: float 6s ease-in-out infinite;
        }
        .hero-panel h2 { font-size: 2rem; color: var(--text-dark); margin-bottom: 12px; font-weight: 700; }
        .hero-panel p { color: var(--text-muted); font-size: 1.05rem; font-weight: 400; max-width: 280px; line-height: 1.5; }

        /* Right Panel */
        .form-panel {
            flex: 1; padding: 40px 60px; display: flex; flex-direction: column;
            justify-content: center; background: var(--card-bg); overflow-y: auto;
        }
        
        .form-header { margin-bottom: 30px; }
        .form-header h1 { font-size: 1.75rem; font-weight: 700; color: var(--text-dark); margin-bottom: 8px; }
        .form-header p { color: var(--text-muted); font-size: 0.95rem; }

        /* Form Controls */
        .form-group { margin-bottom: 20px; }
        .grid-row { display: grid; grid-template-columns: 1fr 1fr; gap: 15px; }
        .form-group label { display: block; font-size: 0.875rem; font-weight: 600; color: var(--text-dark); margin-bottom: 6px; }
        .form-group label .required { color: #ef4444; }

        .input-box { position: relative; display: flex; align-items: center; }
        .input-box input {
            width: 100%; padding: 12px 12px 12px 42px; font-size: 0.95rem;
            border: 1px solid var(--border-color); border-radius: 12px;
            outline: none; color: var(--text-dark); background: var(--card-bg);
            transition: all 0.2s ease;
        }
        .input-box input:focus { border-color: var(--primary); box-shadow: 0 0 0 3px rgba(37, 99, 235, 0.1); }
        .input-box i { position: absolute; left: 16px; color: var(--text-muted); font-size: 1rem; transition: color 0.2s; }
        .input-box input:focus + i { color: var(--primary); }

        /* 3D Button */
        .btn-submit {
            width: 100%; padding: 14px; background: var(--primary);
            color: white; border: none; border-radius: 12px;
            font-size: 1rem; font-weight: 600; cursor: pointer; margin-top: 10px;
            box-shadow: 0 6px 0 var(--primary-hover), 0 10px 15px rgba(0,0,0,0.1);
            transition: all 0.1s ease; transform: translateY(0); display: flex; align-items: center; justify-content: center; gap: 10px;
        }
        .btn-submit:hover { box-shadow: 0 6px 0 var(--primary-hover), 0 15px 20px rgba(0,0,0,0.15); }
        .btn-submit:active { transform: translateY(6px); box-shadow: 0 0 0 var(--primary-hover), 0 2px 4px rgba(0,0,0,0.1); }

        .auth-footer { text-align: center; margin-top: 25px; font-size: 0.9rem; color: var(--text-muted); }
        .auth-footer a { color: var(--primary); text-decoration: none; font-weight: 600; transition: color 0.2s; }
        .auth-footer a:hover { color: var(--primary-hover); text-decoration: underline; }

        /* Alerts */
        .alert { padding: 12px 16px; border-radius: 10px; margin-bottom: 24px; font-size: 0.875rem; display: flex; align-items: center; gap: 10px; animation: slideIn 0.4s ease; }
        .alert-danger { background: #fef2f2; color: #b91c1c; border: 1px solid #fecaca; }

        /* Animations */
        @keyframes fadeInScale { from { opacity: 0; transform: scale(0.98); } to { opacity: 1; transform: scale(1); } }
        @keyframes slideIn { from { opacity: 0; transform: translateY(-10px); } to { opacity: 1; transform: translateY(0); } }
        @keyframes float { 0% { transform: translateY(0px); } 50% { transform: translateY(-10px); } 100% { transform: translateY(0px); } }

        /* Responsive */
        @media (max-width: 900px) {
            .login-container { flex-direction: column; max-width: 480px; }
            .hero-panel { padding: 30px 20px; border-right: none; border-bottom: 1px solid var(--border-color); }
            .hero-panel img { max-width: 200px; margin-bottom: 20px; }
            .form-panel { padding: 40px 30px; }
        }
    </style>
</head>
<body>

    <div class="login-container">
        <!-- Left Panel: Hero Section -->
        <div class="hero-panel">
            <img src="${pageContext.request.contextPath}/img/login-books.png" alt="Library Illustration" onerror="this.src='https://cdn3d.iconscout.com/3d/premium/thumb/books-4996229-4159676.png'">
            <h2>Join LibNexus</h2>
            <p>Get access to thousands of books, digital papers, and institutional knowledge.</p>
        </div>

        <!-- Right Panel: Form Section -->
        <div class="form-panel">
            <div class="form-header">
                <h1>Student Registration</h1>
                <p>Register to manage complete institutional resources.</p>
            </div>

            <c:if test="${not empty error}">
                <div class="alert alert-danger">
                    <i class="fas fa-exclamation-circle"></i> ${error}
                </div>
            </c:if>

            <form method="POST" action="${pageContext.request.contextPath}/register" onsubmit="return validatePw()">
                <div class="form-group">
                    <label>Full Name <span class="required">*</span></label>
                    <div class="input-box">
                        <input type="text" name="name" placeholder="Full Name" required value="${nameValue}" autofocus/>
                        <i class="fas fa-user"></i>
                    </div>
                </div>

                <div class="form-group">
                    <label>Email Address <span class="required">*</span></label>
                    <div class="input-box">
                        <input type="email" name="email" placeholder="Email Address" required value="${emailValue}"/>
                        <i class="fas fa-envelope"></i>
                    </div>
                </div>

                <div class="form-group">
                    <label>Phone Number</label>
                    <div class="input-box">
                        <input type="tel" name="phone" placeholder="Phone Number" value="${phoneValue}"/>
                        <i class="fas fa-phone"></i>
                    </div>
                </div>

                <div class="grid-row">
                    <div class="form-group">
                        <label>Password <span class="required">*</span></label>
                        <div class="input-box">
                            <input type="password" name="password" id="pw" placeholder="••••••••" required/>
                            <i class="fas fa-lock"></i>
                        </div>
                    </div>
                    <div class="form-group">
                        <label>Confirm <span class="required">*</span></label>
                        <div class="input-box">
                            <input type="password" name="confirmPassword" id="cpw" placeholder="••••••••" required/>
                            <i class="fas fa-lock"></i>
                        </div>
                    </div>
                </div>

                <button type="submit" class="btn-submit">
                    <i class="fas fa-user-plus"></i> Create Account
                </button>
            </form>

            <div class="auth-footer" id="authFooter">
                <span>Already have an account? <a href="${pageContext.request.contextPath}/login">Sign In</a></span>
            </div>
        </div>
    </div>

    <script>
      function validatePw() {
        const pw = document.getElementById('pw').value;
        const cpw = document.getElementById('cpw').value;
        if (pw !== cpw) { alert('Passwords do not match!'); return false; }
        if (pw.length < 6) { alert('Password must be at least 6 characters.'); return false; }
        return true;
      }
    </script>
</body>
</html>
