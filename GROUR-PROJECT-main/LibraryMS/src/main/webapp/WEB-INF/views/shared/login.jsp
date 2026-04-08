<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8"/>
    <meta name="viewport" content="width=device-width, initial-scale=1"/>
    <title>Login – Library Management System</title>
    <link rel="preconnect" href="https://fonts.googleapis.com"/>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css"/>
    <style>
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

        * {
            box-sizing: border-box;
            margin: 0;
            padding: 0;
            font-family: 'Inter', sans-serif;
        }

        body {
            background-color: var(--bg-page);
            display: flex;
            align-items: center;
            justify-content: center;
            min-height: 100vh;
            color: var(--text-main);
            padding: 20px;
        }

        .login-container {
            display: flex;
            background: var(--card-bg);
            max-width: 1000px;
            width: 100%;
            min-height: 600px;
            border-radius: 24px;
            overflow: hidden;
            box-shadow: 0 20px 40px -15px rgba(0, 0, 0, 0.1);
            animation: fadeInScale 0.6s cubic-bezier(0.16, 1, 0.3, 1);
        }

        /* Left Panel */
        .hero-panel {
            flex: 1;
            background: var(--gradient-left);
            display: flex;
            flex-direction: column;
            align-items: center;
            justify-content: center;
            padding: 40px;
            text-align: center;
            border-right: 1px solid var(--border-color);
        }

        .hero-panel img {
            width: 100%;
            max-width: 300px;
            height: auto;
            margin-bottom: 30px;
            filter: drop-shadow(0 10px 15px rgba(0,0,0,0.05));
            animation: float 6s ease-in-out infinite;
        }

        .hero-panel h2 {
            font-size: 2rem;
            color: var(--text-dark);
            margin-bottom: 12px;
            font-weight: 700;
        }

        .hero-panel p {
            color: var(--text-muted);
            font-size: 1.05rem;
            font-weight: 400;
            max-width: 280px;
            line-height: 1.5;
        }

        /* Right Panel */
        .form-panel {
            flex: 1;
            padding: 60px;
            display: flex;
            flex-direction: column;
            justify-content: center;
            background: var(--card-bg);
        }

        .form-header {
            margin-bottom: 40px;
        }

        .form-header h1 {
            font-size: 1.75rem;
            font-weight: 700;
            color: var(--text-dark);
            margin-bottom: 8px;
        }

        .form-header p {
            color: var(--text-muted);
            font-size: 0.95rem;
        }

        /* Role Tabs */
        .role-tabs {
            display: flex;
            background: var(--input-bg);
            padding: 6px;
            border-radius: 12px;
            margin-bottom: 30px;
            gap: 4px;
        }

        .role-tab {
            flex: 1;
            text-align: center;
            padding: 10px 12px;
            font-size: 0.875rem;
            font-weight: 600;
            color: var(--text-muted);
            cursor: pointer;
            border-radius: 8px;
            transition: all 0.3s ease;
        }

        .role-tab:hover {
            color: var(--text-dark);
        }

        .role-tab.active {
            background: var(--card-bg);
            color: var(--primary);
            box-shadow: 0 2px 4px rgba(0,0,0,0.05);
        }

        /* Form Controls */
        .form-group {
            margin-bottom: 24px;
        }

        .form-group label {
            display: block;
            font-size: 0.875rem;
            font-weight: 600;
            color: var(--text-dark);
            margin-bottom: 8px;
        }

        .input-box {
            position: relative;
            display: flex;
            align-items: center;
        }

        .input-box input {
            width: 100%;
            padding: 14px 14px 14px 44px;
            font-size: 0.95rem;
            border: 1px solid var(--border-color);
            border-radius: 12px;
            outline: none;
            color: var(--text-dark);
            background: var(--card-bg);
            transition: all 0.2s ease;
        }

        .input-box input:focus {
            border-color: var(--primary);
            box-shadow: 0 0 0 3px rgba(37, 99, 235, 0.1);
        }

        .input-box i {
            position: absolute;
            left: 16px;
            color: var(--text-muted);
            font-size: 1.1rem;
            transition: color 0.2s;
        }

        .input-box input:focus + i {
            color: var(--primary);
        }

        .btn-signin {
            width: 100%;
            padding: 14px;
            background: var(--primary);
            color: white;
            border: none;
            border-radius: 12px;
            font-size: 1rem;
            font-weight: 600;
            cursor: pointer;
            margin-top: 10px;
            box-shadow: 0 6px 0 var(--primary-hover), 0 10px 15px rgba(0,0,0,0.1);
            transition: all 0.1s ease;
            transform: translateY(0);
        }

        .btn-signin:hover {
            box-shadow: 0 6px 0 var(--primary-hover), 0 15px 20px rgba(0,0,0,0.15);
        }

        .btn-signin:active {
            transform: translateY(6px);
            box-shadow: 0 0 0 var(--primary-hover), 0 2px 4px rgba(0,0,0,0.1);
        }

        .auth-footer {
            text-align: center;
            margin-top: 30px;
            font-size: 0.9rem;
            color: var(--text-muted);
        }

        .auth-footer a {
            color: var(--primary);
            text-decoration: none;
            font-weight: 600;
            transition: color 0.2s;
        }

        .auth-footer a:hover {
            color: var(--primary-hover);
            text-decoration: underline;
        }

        /* Alerts */
        .alert {
            padding: 12px 16px;
            border-radius: 10px;
            margin-bottom: 24px;
            font-size: 0.875rem;
            display: flex;
            align-items: center;
            gap: 10px;
            animation: slideIn 0.4s ease;
        }
        .alert-danger { background: #fef2f2; color: #b91c1c; border: 1px solid #fecaca; }
        .alert-success { background: #f0fdf4; color: #15803d; border: 1px solid #bbf7d0; }
        .alert-info { background: #eff6ff; color: #1d4ed8; border: 1px solid #bfdbfe; }

        /* Animations */
        @keyframes fadeInScale {
            from { opacity: 0; transform: scale(0.98); }
            to { opacity: 1; transform: scale(1); }
        }

        @keyframes slideIn {
            from { opacity: 0; transform: translateY(-10px); }
            to { opacity: 1; transform: translateY(0); }
        }

        @keyframes float {
            0% { transform: translateY(0px); }
            50% { transform: translateY(-10px); }
            100% { transform: translateY(0px); }
        }

        /* Responsive */
        @media (max-width: 900px) {
            .login-container {
                flex-direction: column;
                max-width: 480px;
            }
            .hero-panel {
                padding: 30px 20px;
                border-right: none;
                border-bottom: 1px solid var(--border-color);
            }
            .hero-panel img {
                max-width: 200px;
                margin-bottom: 20px;
            }
            .form-panel {
                padding: 40px 30px;
            }
        }
    </style>
</head>
<body>

    <div class="login-container">
        <!-- Left Panel: Hero Section -->
        <div class="hero-panel">
            <img src="${pageContext.request.contextPath}/img/login-books.png" alt="Library Illustration" onerror="this.src='https://cdn3d.iconscout.com/3d/premium/thumb/books-4996229-4159676.png'">
            <h2>Welcome Back</h2>
            <p>Access your university's digital library portal anytime, anywhere.</p>
        </div>

        <!-- Right Panel: Form Section -->
        <div class="form-panel">
            <div class="form-header">
                <h1>Sign In</h1>
                <p>Please enter your details to continue</p>
            </div>

            <c:if test="${not empty error}">
                <div class="alert alert-danger">
                    <i class="fas fa-exclamation-circle"></i> ${error}
                </div>
            </c:if>
            <c:if test="${not empty success}">
                <div class="alert alert-success">
                    <i class="fas fa-check-circle"></i> ${success}
                </div>
            </c:if>
            <c:if test="${param.msg eq 'logged_out'}">
                <div class="alert alert-info">
                    <i class="fas fa-info-circle"></i> You have been logged out.
                </div>
            </c:if>

            <div class="role-tabs">
                <div class="role-tab active" data-role="STUDENT" onclick="switchRole(this)">Student</div>
                <div class="role-tab" data-role="ADMIN" onclick="switchRole(this)">Librarian</div>
                <div class="role-tab" data-role="SUPER_ADMIN" onclick="switchRole(this)">Admin</div>
            </div>

            <form method="POST" action="${pageContext.request.contextPath}/login" id="loginForm">
                <input type="hidden" name="role" id="roleInput" value="STUDENT">
                
                <div class="form-group">
                    <label id="userIdLabel">Student Email</label>
                    <div class="input-box">
                        <input type="email" name="email" id="userIdInput" placeholder="Enter your email" required value="${emailValue}" autofocus/>
                        <i class="fas fa-envelope" id="userIcon"></i>
                    </div>
                </div>
                
                <div class="form-group">
                    <label>Password</label>
                    <div class="input-box">
                        <input type="password" name="password" placeholder="Enter your password" required/>
                        <i class="fas fa-lock"></i>
                    </div>
                </div>
                
                <button type="submit" class="btn-signin" id="btnSignIn">Sign In</button>
                <div style="text-align:center; margin:15px 0; color:var(--text-muted); font-size:0.85rem; position:relative;">
                   <hr style="border:none; border-top:1px solid var(--border-color); position:absolute; top:50%; width:100%; z-index:1;">
                   <span style="background:var(--card-bg); padding:0 10px; position:relative; z-index:2;">OR</span>
                </div>
                <button type="button" class="btn-signin" id="btnFaceLogin" style="background:#0f172a;" onclick="startFaceLogin()">
                    <i class="fas fa-camera"></i> Login with Face ID
                </button>
                
                <div id="faceLoginArea" style="display:none; text-align:center; background:#f1f5f9; padding:15px; border-radius:12px; margin-top:20px;">
                    <video id="videoElementLogin" width="100%" autoplay muted style="border-radius:8px; border:2px solid var(--primary); display:block; max-height:220px; object-fit:cover;"></video>
                    <div id="faceStatusLogin" style="margin-top:12px; font-weight:600; color:var(--primary); font-size:0.9rem;">Initializing camera...</div>
                </div>
            </form>

            <div class="auth-footer" id="authFooter">
                <span>New student? <a href="${pageContext.request.contextPath}/register">Create an Account</a></span>
            </div>
        </div>
    </div>

    <script>
        function switchRole(element) {
            // Update active styling on tabs
            document.querySelectorAll('.role-tab').forEach(t => t.classList.remove('active'));
            element.classList.add('active');
            
            // Get DOM elements
            const role = element.getAttribute('data-role');
            const roleInput = document.getElementById('roleInput');
            const userIdInput = document.getElementById('userIdInput');
            const userIdLabel = document.getElementById('userIdLabel');
            const authFooter = document.getElementById('authFooter');
            const icon = document.getElementById('userIcon');

            // Set hidden role input for form submission
            roleInput.value = role;
            
            // Clear input so previous role's data doesn't persist
            userIdInput.value = '';

            // Apply specific UI changes based on role
            switch(role) {
                case 'STUDENT':
                    userIdLabel.innerText = 'Student Email';
                    userIdInput.placeholder = 'Enter your email';
                    userIdInput.type = 'email';
                    authFooter.style.display = 'block';
                    icon.className = 'fas fa-envelope';
                    break;
                    
                case 'ADMIN': // Librarian Role
                    userIdLabel.innerText = 'Librarian Email';
                    userIdInput.placeholder = 'Enter librarian email';
                    userIdInput.type = 'email';
                    authFooter.style.display = 'none';
                    icon.className = 'fas fa-user-shield';
                    break;
                    
                case 'SUPER_ADMIN': // System Admin Role
                    userIdLabel.innerText = 'Admin Username';
                    userIdInput.placeholder = 'Enter admin username';
                    userIdInput.type = 'text'; // Allows usernames
                    authFooter.style.display = 'none';
                    icon.className = 'fas fa-user-cog';
                    break;
            }
        }
    </script>
    <script defer src="https://vladmandic.github.io/face-api/dist/face-api.js"></script>
    <script>
      let loginVideoStream = null;
    
      async function startFaceLogin() {
          const roleInput = document.getElementById('roleInput').value;
          // emailInput is no longer strictly required for Face Login since the backend searches optimally!
    
          const loginArea = document.getElementById('faceLoginArea');
          const statusDiv = document.getElementById('faceStatusLogin');
          const btn = document.getElementById('btnFaceLogin');
          
          if (loginArea.style.display === 'block') {
              loginArea.style.display = 'none';
              btn.innerHTML = '<i class="fas fa-camera"></i> Login with Face ID';
              if (loginVideoStream) {
                 loginVideoStream.getTracks().forEach(track => track.stop());
              }
              return;
          }
          
          loginArea.style.display = 'block';
          statusDiv.innerText = "Loading AI models... Hold on.";
          btn.innerText = "Cancel Face Login";
          
          try {
              const MODEL_URL = 'https://vladmandic.github.io/face-api/model/';
              await Promise.all([
                 faceapi.nets.ssdMobilenetv1.loadFromUri(MODEL_URL),
                 faceapi.nets.faceLandmark68Net.loadFromUri(MODEL_URL),
                 faceapi.nets.faceRecognitionNet.loadFromUri(MODEL_URL),
                 faceapi.nets.faceExpressionNet.loadFromUri(MODEL_URL)
              ]);
              
              statusDiv.innerText = "Accessing camera...";
              const video = document.getElementById('videoElementLogin');
              loginVideoStream = await navigator.mediaDevices.getUserMedia({ video: true });
              video.srcObject = loginVideoStream;
              
              video.addEventListener('play', () => {
                  statusDiv.innerHTML = "Anti-Spoofing: Please <span style='font-weight:900; color:#ca8a04'>SMILE</span> at the camera to login!";
                  
                  const scanInterval = setInterval(async () => {
                      // We now look for expressions as well to ensure a static photo isn't used!
                      const detection = await faceapi.detectSingleFace(video).withFaceLandmarks().withFaceExpressions().withFaceDescriptor();
                      
                      if (detection) {
                          // Liveness Detection: Must be smiling with high confidence
                          const smileScore = detection.expressions.happy;
                          
                          if (smileScore > 0.8) {
                                clearInterval(scanInterval);
                                statusDiv.innerHTML = "<span style='color:#ca8a04'>Liveness confirmed! Verifying face...</span>";
                                
                                loginVideoStream?.getTracks().forEach(track => track.stop());
                                video.pause();
                                
                                const faceData = JSON.stringify(Array.from(detection.descriptor));
                                
                                try {
                                    const response = await fetch('${pageContext.request.contextPath}/face-auth', {
                                        method: 'POST',
                                        headers: { 'Content-Type': 'application/json' },
                                        // Omit email to trigger backend exhaustive search
                                        body: JSON.stringify({ action: 'login', email: '', role: roleInput, faceData: faceData })
                                    });
                              
                              const result = await response.json();
                              if(result.success) {
                                  statusDiv.innerHTML = "<span style='color:green'>✅ Verified! Logging you in...</span>";
                                  setTimeout(() => window.location.href = result.redirectUrl, 1000);
                              } else {
                                  statusDiv.innerHTML = "<span style='color:red'>❌ Failed: " + result.message + "</span>";
                                  btn.innerHTML = '<i class="fas fa-camera"></i> Try Face Login Again';
                                    loginArea.style.display = 'none';
                                }
                            } catch (e) {
                                statusDiv.innerHTML = "<span style='color:red'>❌ Network error verifying face.</span>";
                            }
                        } else {
                            // Can show a subtle hint without logging too much spam
                            // statusDiv.innerHTML = "Anti-Spoofing: Please <span style='font-weight:900; color:#ca8a04'>SMILE</span> at the camera to login!";
                        }
                    }
                  }, 600);
              });
          } catch(err) {
              console.error(err);
              statusDiv.innerHTML = "<span style='color:red'>Camera error: " + err.message + "</span>";
          }
      }
    </script>
</body>
</html>
