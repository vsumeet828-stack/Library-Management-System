<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<jsp:include page="../shared/header.jsp"><jsp:param name="title" value="My Profile"/></jsp:include>
<jsp:include page="../shared/sidebar.jsp"/>

<style>
  .profile-qr-card {
    background: white;
    border-radius: var(--radius);
    border: 1px solid var(--border);
    padding: 28px 24px;
    text-align: center;
    box-shadow: var(--shadow);
  }
  .qr-wrapper {
    display: inline-flex;
    flex-direction: column;
    align-items: center;
    gap: 12px;
    padding: 20px;
    border: 2px dashed var(--border);
    border-radius: var(--radius);
    background: #f8fafc;
    margin-top: 16px;
    width: 100%;
  }
  #qrCode canvas, #qrCode img { border-radius: 8px; }
  .qr-info-row { display:flex; justify-content:space-between; padding:7px 0; border-bottom:1px solid var(--border); font-size:.84rem; }
  .qr-info-row:last-child { border-bottom:none; }
  .qr-label { color:var(--text-secondary); font-weight:600; }
  .qr-val   { color:var(--text-primary); font-weight:500; }
  .profile-avatar-big {
    width:80px; height:80px; border-radius:50%;
    background: linear-gradient(135deg, var(--primary), #7c3aed);
    color:#fff; display:inline-flex; align-items:center; justify-content:center;
    font-size:2rem; font-weight:700; margin-bottom:12px;
  }
  .stat-mini { text-align:center; padding:16px 12px; background:var(--bg); border-radius:10px; }
  .stat-mini .n { font-size:1.5rem; font-weight:800; color:var(--primary); }
  .stat-mini .l { font-size:.75rem; color:var(--text-muted); font-weight:600; margin-top:2px; }
</style>

<div class="main-content">
  <header class="topbar">
    <div class="topbar-left">
      <button class="topbar-btn hamburger" onclick="toggleSidebar()">
        <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><line x1="3" y1="6" x2="21" y2="6"/><line x1="3" y1="12" x2="21" y2="12"/><line x1="3" y1="18" x2="21" y2="18"/></svg>
      </button>
      <div>
        <div class="page-title">
          <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" style="vertical-align:middle;margin-right:6px;color:var(--primary);"><path d="M20 21v-2a4 4 0 00-4-4H8a4 4 0 00-4 4v2"/><circle cx="12" cy="7" r="4"/></svg>
          My Profile
        </div>
        <div class="breadcrumb">Student ID Card &amp; Preferences</div>
      </div>
    </div>
    <div class="topbar-right">
      <button onclick="printQR()" class="btn btn-outline btn-sm">
        <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><polyline points="6 9 6 2 18 2 18 9"/><path d="M6 18H4a2 2 0 01-2-2v-5a2 2 0 012-2h16a2 2 0 012 2v5a2 2 0 01-2 2h-2"/><rect x="6" y="14" width="12" height="8"/></svg>
        Print ID Card
      </button>
      <button class="topbar-btn" onclick="toggleTheme()" id="themeToggle"></button>
    </div>
  </header>

  <div class="page-body">
    <c:if test="${not empty sessionScope.successMessage}">
      <div class="alert alert-success" data-auto-dismiss>${sessionScope.successMessage}</div>
      <c:remove var="successMessage" scope="session"/>
    </c:if>
    <c:if test="${not empty sessionScope.errorMessage}">
      <div class="alert alert-danger" data-auto-dismiss>${sessionScope.errorMessage}</div>
      <c:remove var="errorMessage" scope="session"/>
    </c:if>

    <div class="grid-3" style="gap:20px;">

      <%-- ── Student QR ID Card ─────────────────────────────── --%>
      <div class="profile-qr-card fade-in" id="idCardPrint">
        <div class="profile-avatar-big">${fn:substring(sessionScope.loggedInUser.name, 0, 1)}</div>
        <h3 style="margin:0 0 4px;font-size:1.15rem;">${sessionScope.loggedInUser.name}</h3>
        <p style="margin:0 0 4px;font-size:.82rem;color:var(--text-muted);">${sessionScope.loggedInUser.email}</p>
        <span class="badge badge-info" style="margin-bottom:16px;">STUDENT</span>

        <div class="qr-wrapper">
          <div id="qrCode"></div>
          <div style="font-size:.7rem;color:var(--text-muted);font-weight:600;letter-spacing:.08em;">SCAN TO VIEW STUDENT PROFILE</div>
        </div>

        <div style="margin-top:16px; text-align:left;">
          <div class="qr-info-row">
            <span class="qr-label">Student ID</span>
            <span class="qr-val" style="font-family:monospace;">#LIB-${sessionScope.loggedInUser.id}</span>
          </div>
          <div class="qr-info-row">
            <span class="qr-label">Phone</span>
            <span class="qr-val">${not empty sessionScope.loggedInUser.phone ? sessionScope.loggedInUser.phone : '—'}</span>
          </div>
          <div class="qr-info-row">
            <span class="qr-label">Member Since</span>
            <span class="qr-val">
              <c:if test="${not empty sessionScope.loggedInUser.createdAt}">${sessionScope.loggedInUser.createdAt.toLocalDate()}</c:if>
              <c:if test="${empty sessionScope.loggedInUser.createdAt}">N/A</c:if>
            </span>
          </div>
        </div>

        <div style="display:grid;grid-template-columns:1fr 1fr;gap:10px;margin-top:16px;">
          <div class="stat-mini">
            <div class="n">${fn:length(activeIssues)}</div>
            <div class="l">Borrowed</div>
          </div>
          <div class="stat-mini">
            <div class="n">${fn:length(pendingRequests)}</div>
            <div class="l">Requests</div>
          </div>
        </div>

        <div style="margin-top:16px;font-size:.7rem;color:var(--text-muted);">
          <strong>LibNexus University Library</strong><br>
          This card authorises library access. Not transferable.
        </div>
      </div>

      <%-- ── Edit Profile Form ─────────────────────────────── --%>
      <div class="card fade-in" style="grid-column: span 2;">
        <div class="card-header">
          <div class="card-title">
            <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" style="vertical-align:middle;margin-right:6px;"><path d="M11 4H4a2 2 0 00-2 2v14a2 2 0 002 2h14a2 2 0 002-2v-7"/><path d="M18.5 2.5a2.121 2.121 0 013 3L12 15l-4 1 1-4 9.5-9.5z"/></svg>
            Edit Profile
          </div>
        </div>
        <form method="POST" action="${pageContext.request.contextPath}/student/profile">
          <div class="grid-2">
            <div class="form-group" style="grid-column:1/-1;">
              <label class="form-label">Full Name <span class="required">*</span></label>
              <input type="text" name="name" class="form-control" required
                     value="${sessionScope.loggedInUser.name}" placeholder="Your full name"/>
            </div>
            <div class="form-group">
              <label class="form-label">Email (read-only)</label>
              <input type="email" class="form-control" value="${sessionScope.loggedInUser.email}" disabled readonly
                     style="background:var(--bg);color:var(--text-muted);"/>
            </div>
            <div class="form-group">
              <label class="form-label">Phone</label>
              <input type="text" name="phone" class="form-control"
                     value="${sessionScope.loggedInUser.phone}" placeholder="Your phone number"/>
            </div>
            <div class="form-group" style="grid-column:1/-1;">
              <label class="form-label">Address</label>
              <textarea name="address" class="form-control" rows="3" placeholder="Your address">${sessionScope.loggedInUser.address}</textarea>
            </div>
          </div>
          <div class="d-flex gap-12 mt-16">
            <button type="submit" class="btn btn-primary">
              <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M19 21H5a2 2 0 01-2-2V5a2 2 0 012-2h11l5 5v11a2 2 0 01-2 2z"/><polyline points="17 21 17 13 7 13 7 21"/><polyline points="7 3 7 8 15 8"/></svg>
              Save Changes
            </button>
          </div>
        </form>

        </form>

        <%-- ── Face Login Setup Card ─────────────────────────────── --%>
        <div style="margin-top:24px;border-top:1px solid var(--border);padding-top:24px;">
          <div class="card-title" style="margin-bottom:14px; display:flex; justify-content:space-between; align-items:center;">
            <div>
              <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" style="vertical-align:middle;margin-right:6px;"><path d="M23 19a2 2 0 0 1-2 2H3a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2h4l2-3h6l2 3h4a2 2 0 0 1 2 2z"></path><circle cx="12" cy="13" r="4"></circle></svg>
              Face ID Login Setup
            </div>
            <c:if test="${not empty sessionScope.loggedInUser.faceData}">
                <span class="badge badge-success">✓ Face ID Registered</span>
            </c:if>
          </div>
          <p style="color:var(--text-muted);font-size:.88rem;margin-bottom:16px;">
            Set up Face Login to securely access your student dashboard using just your device's camera.
          </p>
          <div id="faceSetupArea" style="display:none; text-align:center; background:#f1f5f9; padding:20px; border-radius:12px; margin-bottom:16px;">
              <video id="videoElement" width="320" height="240" autoplay muted style="border-radius:8px; border:2px solid var(--primary); display:inline-block;"></video>
              <div id="faceStatus" style="margin-top:12px; font-weight:600; color:var(--primary);">Please look directly at the camera...</div>
          </div>
          <button type="button" class="btn btn-outline" id="btnSetupFace" onclick="startFaceSetup()">
            <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"></path><polyline points="14 2 14 8 20 8"></polyline><line x1="12" y1="18" x2="12" y2="12"></line><line x1="9" y1="15" x2="15" y2="15"></line></svg>
            <c:choose><c:when test="${not empty sessionScope.loggedInUser.faceData}">Update Face ID</c:when><c:otherwise>Setup Face ID</c:otherwise></c:choose>
          </button>
        </div>

        <%-- Borrowing History Card --%>
        <div style="margin-top:24px;border-top:1px solid var(--border);padding-top:24px;">
          <div class="card-title" style="margin-bottom:14px;">
            <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" style="vertical-align:middle;margin-right:6px;"><polyline points="1 4 1 10 7 10"/><path d="M3.51 15a9 9 0 102.13-9.36L1 10"/></svg>
            Active Borrowed Books
          </div>
          <c:choose>
            <c:when test="${empty activeIssues}">
              <p style="color:var(--text-muted);font-size:.88rem;">No books currently borrowed.</p>
            </c:when>
            <c:otherwise>
              <div class="table-wrapper">
                <table class="data-table">
                  <thead><tr><th>Title</th><th>Author</th><th>Due Date</th><th>Status</th></tr></thead>
                  <tbody>
                    <c:forEach var="ib" items="${activeIssues}">
                      <tr>
                        <td style="font-weight:600;">${ib.bookTitle}</td>
                        <td class="text-muted">${ib.bookAuthor}</td>
                        <td class="text-sm ${ib.status.name() eq 'OVERDUE' ? 'text-danger' : ''}">${ib.dueDate}</td>
                        <td>
                          <c:choose>
                            <c:when test="${ib.status.name() eq 'OVERDUE'}"><span class="badge badge-danger">⚠ Overdue</span></c:when>
                            <c:otherwise><span class="badge badge-success">✓ Active</span></c:otherwise>
                          </c:choose>
                        </td>
                      </tr>
                    </c:forEach>
                  </tbody>
                </table>
              </div>
            </c:otherwise>
          </c:choose>
        </div>
      </div>

    </div>
  </div>
</div>

<%-- QR Code library --%>
<script src="https://cdn.jsdelivr.net/npm/qrcodejs@1.0.0/qrcode.min.js"></script>
<script>
  // Build QR data from student info
  const studentData = [
    "LibNexus Student ID Card",
    "Name: ${sessionScope.loggedInUser.name}",
    "Email: ${sessionScope.loggedInUser.email}",
    "ID: LIB-${sessionScope.loggedInUser.id}",
    "Phone: ${not empty sessionScope.loggedInUser.phone ? sessionScope.loggedInUser.phone : 'N/A'}",
    "Role: STUDENT",
    "Library: LibNexus University Library"
  ].join("\n");

  new QRCode(document.getElementById("qrCode"), {
    text: studentData,
    width: 160,
    height: 160,
    colorDark: "#1a2332",
    colorLight: "#ffffff",
    correctLevel: QRCode.CorrectLevel.H
  });

  function printQR() {
    const card = document.getElementById("idCardPrint").innerHTML;
    const w = window.open('', '_blank');
    w.document.write('<html><head><title>Student ID Card</title>');
    w.document.write('<style>body{font-family:Inter,sans-serif;padding:20px;max-width:380px;margin:auto;}');
    w.document.write('.badge-info{background:#dbeafe;color:#1e40af;border-radius:20px;padding:3px 12px;font-size:.78rem;font-weight:700;}');
    w.document.write('h3{font-size:1.1rem;margin:4px 0;}p{margin:2px 0;font-size:.82rem;color:#64748b;}');
    w.document.write('.qr-wrapper{border:2px dashed #e2e8f0;border-radius:10px;padding:16px;text-align:center;margin-top:12px;}');
    w.document.write('</style></head><body>');
    w.document.write('<h2 style="color:#2563eb;margin-bottom:16px;">LibNexus University Library</h2>');
    w.document.write(card);
    w.document.write('</body></html>');
    w.document.close();
    setTimeout(() => { w.print(); w.close(); }, 500);
  }
</script>

<script defer src="https://vladmandic.github.io/face-api/dist/face-api.js"></script>
<script>
  let videoStream = null;

  async function startFaceSetup() {
      const setupArea = document.getElementById('faceSetupArea');
      const statusDiv = document.getElementById('faceStatus');
      const btn = document.getElementById('btnSetupFace');
      
      if (setupArea.style.display === 'block') {
          // Cancel setup
          setupArea.style.display = 'none';
          btn.innerHTML = '<svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"></path><polyline points="14 2 14 8 20 8"></polyline><line x1="12" y1="18" x2="12" y2="12"></line><line x1="9" y1="15" x2="15" y2="15"></line></svg> Setup Face ID';
          if (videoStream) {
             videoStream.getTracks().forEach(track => track.stop());
          }
          return;
      }
      
      setupArea.style.display = 'block';
      statusDiv.innerText = "Loading AI models... This may take a moment.";
      btn.innerText = "Cancel Face Setup";
      
      try {
          // Load SSD Mobilenet model from Vladmandic's reliable repo
          const MODEL_URL = 'https://vladmandic.github.io/face-api/model/';
          await Promise.all([
             faceapi.nets.ssdMobilenetv1.loadFromUri(MODEL_URL),
             faceapi.nets.faceLandmark68Net.loadFromUri(MODEL_URL),
             faceapi.nets.faceRecognitionNet.loadFromUri(MODEL_URL)
          ]);
          
          statusDiv.innerText = "Accessing camera...";
          const video = document.getElementById('videoElement');
          videoStream = await navigator.mediaDevices.getUserMedia({ video: true });
          video.srcObject = videoStream;
          
          video.addEventListener('play', () => {
              statusDiv.innerText = "Scanning face... Please hold still.";
              
              // Only run once every 500ms until successful
              const scanInterval = setInterval(async () => {
                  const detection = await faceapi.detectSingleFace(video).withFaceLandmarks().withFaceDescriptor();
                  
                  if (detection) {
                      clearInterval(scanInterval);
                      statusDiv.innerHTML = "<span style='color:green'>Face detected successfully! Saving...</span>";
                      
                      // Stop camera
                      videoStream.getTracks().forEach(track => track.stop());
                      video.pause();
                      
                      const faceData = JSON.stringify(Array.from(detection.descriptor));
                      
                      // Send to backend
                      const response = await fetch('${pageContext.request.contextPath}/face-auth', {
                          method: 'POST',
                          headers: { 'Content-Type': 'application/json' },
                          body: JSON.stringify({ action: 'register', faceData: faceData })
                      });
                      
                      const result = await response.json();
                      if(result.success) {
                          statusDiv.innerHTML = "✅ Face ID Setup Complete! Reloading...";
                          setTimeout(() => window.location.reload(), 1500);
                      } else {
                          statusDiv.innerHTML = "❌ Failed to save: " + result.message;
                      }
                  }
              }, 500);
          });
      } catch(err) {
          console.error(err);
          statusDiv.innerHTML = "<span style='color:red'>Setup failed: " + err.message + "</span>";
      }
  }
</script>

<jsp:include page="../shared/footer.jsp"/>
