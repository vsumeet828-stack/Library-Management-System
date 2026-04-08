# 📚 Library Management System
### Java Servlet + JSP + JDBC + MySQL | Full-Stack MVC Project

---

## 🗂️ Project Structure

```
LibraryMS/
├── pom.xml                                  ← Maven build file
├── sql/
│   └── schema.sql                           ← Full DB schema + seed data
└── src/main/
    ├── resources/
    │   └── db.properties                    ← DB credentials (edit this!)
    ├── webapp/
    │   ├── index.jsp                        ← Root redirect
    │   ├── css/style.css                    ← Complete stylesheet (dark mode)
    │   ├── js/app.js                        ← Frontend JS
    │   └── WEB-INF/
    │       ├── web.xml                      ← Servlet/filter mappings
    │       └── views/
    │           ├── shared/                  ← header, footer, sidebar, login, register, errors
    │           ├── student/                 ← dashboard, books, issued, notifications
    │           ├── admin/                   ← dashboard, books, students, requests, issue-return, reports
    │           └── superadmin/              ← dashboard, admins, logs
    └── java/com/library/
        ├── model/        User, Book, BookRequest, IssuedBook, Notification
        ├── dao/          UserDAO, BookDAO, RequestDAO, IssuedBookDAO, NotificationDAO, SystemLogDAO
        ├── controller/
        │   ├── LoginServlet, LogoutServlet, RegisterServlet
        │   ├── student/  StudentDashboardServlet, BookSearchServlet, BookRequestServlet, ...
        │   ├── admin/    AdminDashboardServlet, ManageBooksServlet, ManageStudentsServlet, ...
        │   ├── superadmin/ SuperAdminDashboardServlet, ManageAdminsServlet, SystemLogsServlet
        │   └── api/      NotifyServlet, RecommendServlet
        ├── filters/      AuthenticationFilter, RoleFilter
        └── utils/        DBConnection, PasswordUtil, SessionUtil
```

---

## ⚙️ Prerequisites

| Tool | Version | Download |
|------|---------|----------|
| JDK  | 17+     | https://adoptium.net |
| Maven | 3.8+  | https://maven.apache.org |
| MySQL | 8.0+  | https://dev.mysql.com/downloads |
| Apache Tomcat | 10.1+ | https://tomcat.apache.org |
| IDE  | IntelliJ IDEA / Eclipse | — |

> ⚠️ **Tomcat 10.x required** — uses `jakarta.*` namespace (not `javax.*`).

---

## 🚀 Step-by-Step Setup

### Step 1 — Clone / Extract the project
```bash
# Place the LibraryMS folder wherever you keep your projects
cd ~/projects/LibraryMS
```

### Step 2 — Set up MySQL Database
```bash
# Log into MySQL
mysql -u root -p

# Run the schema script (creates DB, tables, and seed data)
SOURCE /path/to/LibraryMS/sql/schema.sql;

# Verify
USE library_ms;
SHOW TABLES;
SELECT name, email, role FROM users;
```

Expected output:
```
+-------------------+-------------------------+-------------+
| name              | email                   | role        |
+-------------------+-------------------------+-------------+
| Super Administrator| superadmin@library.com | SUPER_ADMIN |
| Library Admin     | admin@library.com       | ADMIN       |
+-------------------+-------------------------+-------------+
```

### Step 3 — Configure Database Connection
Edit `src/main/resources/db.properties`:
```properties
db.driver=com.mysql.cj.jdbc.Driver
db.url=jdbc:mysql://localhost:3306/library_ms?useSSL=false&serverTimezone=UTC&allowPublicKeyRetrieval=true
db.user=root
db.password=YOUR_ACTUAL_PASSWORD
```

### Step 4 — Build with Maven
```bash
cd LibraryMS
mvn clean package -DskipTests
```
This produces: `target/LibraryMS.war`

### Step 5 — Deploy to Tomcat

**Option A — Copy WAR file:**
```bash
cp target/LibraryMS.war /path/to/tomcat/webapps/
# Tomcat auto-deploys on copy
```

**Option B — IntelliJ IDEA:**
1. Run → Edit Configurations → + → Tomcat Server → Local
2. Deployment tab → + → Artifact → LibraryMS:war exploded
3. Application context: `/LibraryMS`
4. Click Run ▶

**Option C — Eclipse:**
1. Right-click project → Run As → Run on Server
2. Select Apache Tomcat 10.x

### Step 6 — Open in Browser
```
http://localhost:8080/LibraryMS/
```

---

## 🔑 Default Login Credentials

| Role | Email | Password |
|------|-------|----------|
| Super Admin | `superadmin@library.com` | `SuperAdmin@123` |
| Admin | `admin@library.com` | `Admin@123` |
| Student | Register via `/register` | Your choice |

> ⚠️ **Change these passwords in production!**
> The SQL file contains BCrypt hashes. To generate new hashes:
> ```java
> System.out.println(PasswordUtil.hash("YourNewPassword"));
> // Then UPDATE users SET password='...' WHERE email='...';
> ```

---

## 🔐 Security Features

| Feature | Implementation |
|---------|---------------|
| Password hashing | BCrypt (cost=12) via `jBCrypt` |
| SQL Injection prevention | `PreparedStatement` throughout |
| Session authentication | `AuthenticationFilter` on all protected URLs |
| Role-based access | `RoleFilter` — Student/Admin/SuperAdmin |
| Session timeout | 30 minutes (web.xml) |
| CSRF protection | Form-based POST with session validation |
| Cache prevention | No-cache headers on authenticated pages |

---

## 🌐 URL Map

| Path | Role | Description |
|------|------|-------------|
| `/login` | All | Login page |
| `/register` | Guest | Student self-registration |
| `/logout` | All | Invalidate session |
| `/student/dashboard` | Student | Home + stats |
| `/student/books` | Student | Browse & search books |
| `/student/request` | Student | POST to request/cancel |
| `/student/issued` | Student | My borrowed books |
| `/student/notifications` | Student | View notifications |
| `/admin/dashboard` | Admin+ | KPI dashboard |
| `/admin/books` | Admin+ | CRUD books + cover upload |
| `/admin/students` | Admin+ | CRUD students |
| `/admin/requests` | Admin+ | Approve/reject requests |
| `/admin/issue-return` | Admin+ | Manual issue & return |
| `/admin/reports` | Admin+ | Analytics + PDF/Excel export |
| `/superadmin/dashboard` | SuperAdmin | System overview |
| `/superadmin/admins` | SuperAdmin | Create/remove admins |
| `/superadmin/logs` | SuperAdmin | Audit trail |
| `/api/notifications` | Auth | JSON — unread count |
| `/api/recommend` | Auth | JSON — AI recommendations |

---

## 🤖 AI Features

### 1. Book Recommendation Engine
- **Algorithm:** Collaborative-style category matching
- **Logic:** Finds books in categories the student has previously borrowed, that they haven't read yet
- **Fallback:** Shows most-borrowed books if student has no history
- **Endpoint:** `/api/recommend?limit=6`

### 2. Smart Search
- **Multi-field search:** title, author, category, description, ISBN simultaneously
- **Partial matching:** `%keyword%` pattern
- **Case-insensitive**

### 3. Analytics Dashboard
- Most borrowed books (SQL aggregation)
- Overdue detection (auto-updated on page load)
- Fine calculation: ₹5/day after due date
- Export to PDF (iText) and Excel (Apache POI)

---

## 💰 Fine System

| Rule | Value |
|------|-------|
| Loan period | 14 days |
| Fine rate | ₹5 per overdue day |
| Fine calculation | Automatic on return |
| Fine display | Shown to student in issued books table |

**Example:** Book due Jan 1, returned Jan 6 → Fine = 5 × ₹5 = **₹25**

---

## 📁 File Uploads

Book cover images are stored at:
```
{tomcat_webapps}/LibraryMS/uploads/covers/
```

Accessing in browser:
```
http://localhost:8080/LibraryMS/uploads/covers/filename.jpg
```

Supported formats: JPG, PNG, GIF, WebP (any `image/*`)

---

## 🐛 Troubleshooting

### `ClassNotFoundException: com.mysql.cj.jdbc.Driver`
→ Ensure MySQL Connector JAR is in `pom.xml` and run `mvn clean package`

### `Communications link failure` (DB connection error)
→ Check `db.properties` — correct host, port, username, password

### `404` on all pages after deploy
→ Verify Application Context is `/LibraryMS` in Tomcat config

### BCrypt hash mismatch (can't login)
→ The SQL file has pre-generated hashes. If they don't work, regenerate:
```java
// Run this once in a main() method:
String hash = com.library.utils.PasswordUtil.hash("SuperAdmin@123");
System.out.println(hash);
// Then: UPDATE users SET password='<hash>' WHERE email='superadmin@library.com';
```

### `jakarta.servlet` not found
→ Must use **Tomcat 10.x**, not 9.x. Tomcat 9 uses `javax.servlet`.

### File upload not working
→ Ensure Tomcat has write permission to the `uploads/covers/` directory

---

## 🔧 Configuration Options

| Setting | File | Key | Default |
|---------|------|-----|---------|
| DB URL | `db.properties` | `db.url` | localhost:3306/library_ms |
| DB user | `db.properties` | `db.user` | root |
| Session timeout | `web.xml` | `<session-timeout>` | 30 min |
| Loan period | `IssuedBookDAO.java` | `LOAN_DAYS` | 14 |
| Fine per day | `IssuedBook.java` | `calculateFine()` | ₹5 |
| BCrypt cost | `PasswordUtil.java` | `BCRYPT_COST` | 12 |

---

## 📦 Dependencies Summary

| Library | Version | Purpose |
|---------|---------|---------|
| `jakarta.servlet-api` | 5.0.0 | Servlet spec |
| `jakarta.servlet.jsp-api` | 3.0.0 | JSP spec |
| `jakarta.servlet.jsp.jstl` | 2.0.0 | JSTL tags |
| `mysql-connector-j` | 8.3.0 | JDBC driver |
| `jbcrypt` | 0.4 | BCrypt password hashing |
| `commons-fileupload` | 1.5 | Multipart file upload |
| `itextpdf` | 5.5.13.3 | PDF export |
| `poi-ooxml` | 5.2.5 | Excel export |
| `gson` | 2.10.1 | JSON API responses |

---

## 🎨 UI Features

- **Dark Mode** — Toggle button in topbar, persisted in `localStorage`
- **Responsive** — Collapsible sidebar on mobile
- **Fonts** — Sora (headings) + DM Sans (body)
- **Color theme** — Deep Navy + Amber accent
- **Animations** — Alert slide-in, card hover lift
- **Auto-dismiss alerts** — Flash messages disappear after 4 seconds
- **Live notification polling** — Badge updated every 30 seconds via AJAX

---

## 🧪 Test Data

After running `schema.sql`, the following books are pre-loaded:
- Clean Code — Robert C. Martin
- The Pragmatic Programmer — Thomas & Hunt
- Design Patterns — Gang of Four
- To Kill a Mockingbird — Harper Lee
- 1984 — George Orwell
- Sapiens — Yuval Noah Harari
- The Great Gatsby — F. Scott Fitzgerald
- Atomic Habits — James Clear
- Introduction to Algorithms — CLRS
- The Alchemist — Paulo Coelho

---

## 🛠️ Extending the Project

### Add Email Notifications
1. Add `javax.mail` / `jakarta.mail` dependency to `pom.xml`
2. Create `utils/EmailUtil.java` with SMTP configuration
3. Call `EmailUtil.send(...)` in `ManageRequestsServlet` and `IssueReturnServlet`

### Add Student Profile Photo Upload
1. Add file input to student registration form
2. Follow the same pattern as book cover upload in `ManageBooksServlet`

### Add Fine Payment Tracking
1. Add `fine_paid` update endpoint in `IssueReturnServlet`
2. Add a "Mark Fine Paid" button in the issue-return view

---

*Built with ❤️ using Java Servlets + JSP + JDBC + MySQL*
