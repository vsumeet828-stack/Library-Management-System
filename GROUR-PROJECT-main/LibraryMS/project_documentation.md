# 📚 Library Management System — Complete Project Documentation

> **Project Title:** Library Management System (LibraryMS)
> **Technology Stack:** Java Servlets + JSP + JDBC + MySQL
> **Architecture Pattern:** Model-View-Controller (MVC)
> **Java Version:** JDK 17 | **Server:** Apache Tomcat 10.1 | **Build Tool:** Apache Maven

---

## 📑 Table of Contents

1. [Project Overview & Objectives](#1-project-overview--objectives)
2. [Technology Stack & Justification](#2-technology-stack--justification)
3. [System Architecture (MVC Pattern)](#3-system-architecture-mvc-pattern)
4. [Database Design (ER Diagram & Schema)](#4-database-design-er-diagram--schema)
5. [Project Structure & File Organization](#5-project-structure--file-organization)
6. [Module-Wise Detailed Breakdown](#6-module-wise-detailed-breakdown)
7. [Security Implementation](#7-security-implementation)
8. [AI-Powered Features](#8-ai-powered-features)
9. [Report Generation (PDF & Excel)](#9-report-generation-pdf--excel)
10. [Background Automation](#10-background-automation)
11. [UI/UX Design Approach](#11-uiux-design-approach)
12. [URL Routing & Servlet Mapping](#12-url-routing--servlet-mapping)
13. [Deployment & Setup Guide](#13-deployment--setup-guide)
14. [Concepts Used (Deep Dive)](#14-concepts-used-deep-dive)
15. [Future Enhancements](#15-future-enhancements)

---

## 1. Project Overview & Objectives

### What is this project?

The **Library Management System (LibraryMS)** is a full-stack Java web application that digitizes and automates the day-to-day operations of a university or college library. It replaces traditional paper-based book tracking with a modern, role-based web platform.

### Key Objectives

| # | Objective | How it's Achieved |
|---|-----------|-------------------|
| 1 | Digitize book inventory management | MySQL database with full CRUD operations |
| 2 | Automate book issue/return workflows | Request → Approve → Issue → Return pipeline |
| 3 | Role-based access for 3 user types | Servlet Filters enforce STUDENT / ADMIN / SUPER_ADMIN roles |
| 4 | Real-time fine calculation | Automatic ₹5/day penalty computed on overdue books |
| 5 | AI-powered book recommendations | Google Gemini & Groq API integration |
| 6 | Exportable analytics & reports | PDF (iText) and Excel (Apache POI) report generation |
| 7 | Secure authentication | BCrypt password hashing + session management |
| 8 | Automated data cleanup | Background scheduled job purges old records every 48 hours |

### Three User Roles

```mermaid
graph LR
    A[👨‍🎓 Student] -->|Browse, Request, Review| B[📚 Library System]
    C[👨‍💼 Admin] -->|Manage Books, Issue/Return, Reports| B
    D[🛡️ Super Admin] -->|Manage Admins, View Logs, System Control| B
```

- **Student** — Browse books, request books, view issued books, get AI recommendations, chat with AI Librarian
- **Admin** — Manage book inventory, approve/reject requests, issue/return books, view reports
- **Super Admin** — Manage admin accounts, view system audit logs, full system overview

---

## 2. Technology Stack & Justification

### Backend Technologies

| Technology | Version | Purpose | Why Chosen |
|-----------|---------|---------|------------|
| **Java (JDK)** | 17+ | Core programming language | Industry standard, strong OOP support, robust ecosystem |
| **Jakarta Servlets** | 5.0 | HTTP request handling | Direct control over request/response lifecycle |
| **JSP (JavaServer Pages)** | 3.0 | Server-side HTML rendering | Tight integration with Servlets, supports JSTL tags |
| **JSTL** | 3.0 | Template logic (loops, conditionals) | Cleaner JSP code without scriptlets |
| **JDBC** | — | Database connectivity | Direct SQL control, no ORM overhead |
| **MySQL** | 8.0+ | Relational database | Reliable, free, supports ACID transactions |

### Frontend Technologies

| Technology | Purpose |
|-----------|---------|
| **HTML5 + CSS3** | Page structure and styling |
| **Vanilla JavaScript** | Client-side interactivity, AJAX calls |
| **Google Fonts (Sora + DM Sans)** | Modern typography |
| **CSS Variables + Dark Mode** | Theming system |

### Libraries & Dependencies

| Library | Version | Purpose |
|---------|---------|---------|
| `mysql-connector-j` | 8.3.0 | JDBC driver for MySQL |
| `jbcrypt` | 0.4 | BCrypt password hashing |
| `commons-fileupload` | 1.5 | Multipart file upload (book covers) |
| `commons-io` | 2.15.1 | I/O utilities for file handling |
| `itextpdf` | 5.5.13.3 | PDF report generation |
| `poi-ooxml` | 5.2.5 | Excel (XLSX) report generation |
| `gson` | 2.10.1 | JSON serialization for API endpoints |

### Build & Deployment

| Tool | Purpose |
|------|---------|
| **Apache Maven** | Dependency management, build lifecycle |
| **Cargo Maven Plugin** | Auto-downloads and deploys to Tomcat 10.x |
| **Apache Tomcat 10.1** | Servlet container (uses `jakarta.*` namespace) |

---

## 3. System Architecture (MVC Pattern)

### Architecture Diagram

```mermaid
graph TB
    subgraph "Browser (Client)"
        UI[HTML/CSS/JS Views]
    end

    subgraph "Servlet Container - Tomcat 10.1"
        subgraph "Filters Layer"
            XSS[XSSFilter]
            AUTH[AuthenticationFilter]
            ROLE[RoleFilter]
        end

        subgraph "Controller Layer - Servlets"
            LOGIN[LoginServlet]
            REG[RegisterServlet]
            SD[StudentDashboardServlet]
            BS[BookSearchServlet]
            MB[ManageBooksServlet]
            IR[IssueReturnServlet]
            REP[ReportsServlet]
            SAL[SystemLogsServlet]
            AI[AIChatbotServlet]
        end

        subgraph "Model Layer - POJOs"
            USER[User.java]
            BOOK[Book.java]
            ISSUED[IssuedBook.java]
            BREQ[BookRequest.java]
            NOTIF[Notification.java]
        end

        subgraph "DAO Layer - Data Access"
            UDAO[UserDAO]
            BDAO[BookDAO]
            IDAO[IssuedBookDAO]
            RDAO[RequestDAO]
            NDAO[NotificationDAO]
            LDAO[SystemLogDAO]
        end

        subgraph "View Layer - JSP"
            VJSP[JSP Pages in WEB-INF/views/]
        end
    end

    subgraph "Database"
        DB[(MySQL - library_ms)]
    end

    subgraph "External APIs"
        GEMINI[Google Gemini API]
        GROQ[Groq API]
    end

    UI -->|HTTP Request| XSS --> AUTH --> ROLE
    ROLE --> LOGIN & REG & SD & BS & MB & IR & REP & SAL & AI
    SD & BS & MB & IR --> UDAO & BDAO & IDAO & RDAO & NDAO
    SAL --> LDAO
    UDAO & BDAO & IDAO & RDAO & NDAO & LDAO -->|JDBC| DB
    AI -->|REST API| GEMINI & GROQ
    SD & BS & MB & IR & REP & SAL -->|Forward| VJSP
    VJSP -->|HTML Response| UI
```

### How MVC Works in This Project

| Layer | Role | Implementation |
|-------|------|----------------|
| **Model** | Data representation | `com.library.model.*` — 7 Java POJO classes (User, Book, IssuedBook, BookRequest, Notification, AcquisitionRequest, Review) |
| **View** | User interface | 32 JSP files organized in `/WEB-INF/views/` by role (student, admin, superadmin, shared) |
| **Controller** | Business logic & routing | 25 Servlet classes handling HTTP GET/POST requests |
| **DAO** | Database operations | 8 DAO classes with pure JDBC `PreparedStatement` queries |

### Request Lifecycle (Example: Student Requests a Book)

```mermaid
sequenceDiagram
    participant Browser
    participant AuthFilter
    participant RoleFilter
    participant BookRequestServlet
    participant RequestDAO
    participant NotificationDAO
    participant Database

    Browser->>AuthFilter: POST /student/request
    AuthFilter->>AuthFilter: Check session for logged-in user
    AuthFilter->>RoleFilter: User authenticated ✓
    RoleFilter->>RoleFilter: Check path starts with /student/
    RoleFilter->>BookRequestServlet: Role authorized ✓
    BookRequestServlet->>RequestDAO: createRequest(userId, bookId)
    RequestDAO->>Database: INSERT INTO requests...
    Database-->>RequestDAO: Success (requestId)
    BookRequestServlet->>NotificationDAO: Create notification for admins
    NotificationDAO->>Database: INSERT INTO notifications...
    BookRequestServlet-->>Browser: Redirect with success message
```

---

## 4. Database Design (ER Diagram & Schema)

### Entity-Relationship Diagram

```mermaid
erDiagram
    USERS ||--o{ REQUESTS : "places"
    USERS ||--o{ ISSUED_BOOKS : "borrows"
    USERS ||--o{ NOTIFICATIONS : "receives"
    USERS ||--o{ REVIEWS : "writes"
    USERS ||--o{ SYSTEM_LOGS : "generates"
    USERS ||--o{ ACQUISITION_REQUESTS : "submits"
    BOOKS ||--o{ REQUESTS : "requested for"
    BOOKS ||--o{ ISSUED_BOOKS : "issued as"
    BOOKS ||--o{ REVIEWS : "reviewed on"

    USERS {
        int id PK
        varchar name
        varchar email UK
        varchar password
        enum role
        varchar phone
        text address
        varchar profile_pic
        tinyint is_active
        datetime created_at
        datetime updated_at
    }

    BOOKS {
        int id PK
        varchar title
        varchar author
        varchar isbn UK
        varchar category
        varchar publisher
        year published_year
        text description
        varchar cover_image
        int total_qty
        int available_qty
        datetime created_at
        datetime updated_at
    }

    REQUESTS {
        int id PK
        int user_id FK
        int book_id FK
        enum status
        datetime request_date
        text remarks
    }

    ISSUED_BOOKS {
        int id PK
        int user_id FK
        int book_id FK
        int request_id FK
        date issue_date
        date due_date
        date return_date
        decimal fine_amount
        tinyint fine_paid
        enum status
        int issued_by FK
    }

    NOTIFICATIONS {
        int id PK
        int user_id FK
        varchar title
        text message
        enum type
        tinyint is_read
        datetime created_at
    }

    REVIEWS {
        int id PK
        int book_id FK
        int user_id FK
        int rating
        text comment
        timestamp created_at
    }

    SYSTEM_LOGS {
        int id PK
        int user_id FK
        varchar action
        text description
        varchar ip_address
        datetime created_at
    }
```

### Table Details

#### `users` — Stores all three roles
- **Roles:** `SUPER_ADMIN`, `ADMIN`, `STUDENT` (MySQL ENUM)
- **Password:** Always stored as BCrypt hash (cost factor = 12)
- **`is_active`:** Allows admins to deactivate student accounts without deleting data
- **Cascading Deletes:** Removing a user cascades to their requests, issued books, notifications, and reviews

#### `books` — Book inventory with availability tracking
- **Quantity Logic:** `available_qty` is decremented on issue and incremented on return
- **Smart Update:** The update query uses `GREATEST(0, available_qty + (new_total - old_total))` to adjust availability when total quantity changes

#### `issued_books` — Core transaction table
- **Status Lifecycle:** `ISSUED` → `RETURNED` (or `OVERDUE` if past due date)
- **Fine Calculation:** `₹5 × number_of_overdue_days` — computed in `IssuedBook.calculateFine()` method
- **Loan Period:** 14 days from issue date

#### `requests` — Book request workflow
- **Status Flow:** `PENDING` → `APPROVED` / `REJECTED` / `CANCELLED`
- **Auto-Cleanup:** Processed requests are deleted after 48 hours by the background job

---

## 5. Project Structure & File Organization

```
LibraryMS/
├── pom.xml                              ← Maven build configuration (dependencies, plugins)
├── sql/
│   └── schema.sql                       ← Complete database schema + seed data
├── src/main/
│   ├── resources/
│   │   ├── db.properties                ← Database connection credentials
│   │   └── app.properties               ← AI API keys (Gemini, Groq)
│   ├── java/com/library/
│   │   ├── model/                       ← 7 POJO classes (data representation)
│   │   │   ├── User.java                    Role enum: SUPER_ADMIN, ADMIN, STUDENT
│   │   │   ├── Book.java                    Tracks total & available quantity
│   │   │   ├── IssuedBook.java              Fine calculation logic (₹5/day)
│   │   │   ├── BookRequest.java             Status enum: PENDING, APPROVED, REJECTED, CANCELLED
│   │   │   ├── Notification.java            Type enum: INFO, SUCCESS, WARNING, DANGER
│   │   │   ├── AcquisitionRequest.java      Students request new book titles
│   │   │   └── Review.java                  1-5 star rating + comment
│   │   ├── dao/                         ← 8 Data Access Object classes (JDBC queries)
│   │   │   ├── UserDAO.java                 Authentication, CRUD, search, role filtering
│   │   │   ├── BookDAO.java                 CRUD, search, recommendations, analytics
│   │   │   ├── IssuedBookDAO.java           Issue, return, overdue detection, fine totals
│   │   │   ├── RequestDAO.java              Request lifecycle management
│   │   │   ├── NotificationDAO.java         Create, read, mark-as-read, count unread
│   │   │   ├── AcquisitionRequestDAO.java   New book acquisition workflow
│   │   │   ├── ReviewDAO.java               Book reviews and ratings
│   │   │   └── SystemLogDAO.java            Audit trail logging
│   │   ├── controller/                  ← 25 Servlet classes (business logic)
│   │   │   ├── LoginServlet.java            Session creation, role-based redirect
│   │   │   ├── LogoutServlet.java           Session invalidation
│   │   │   ├── RegisterServlet.java         Student self-registration
│   │   │   ├── student/                 ← 11 student-facing servlets
│   │   │   ├── admin/                   ← 8 admin-facing servlets
│   │   │   ├── superadmin/              ← 3 super admin servlets
│   │   │   └── api/                     ← 4 JSON API endpoints
│   │   ├── filters/                     ← 3 Servlet Filters (security)
│   │   │   ├── AuthenticationFilter.java    Blocks unauthenticated access
│   │   │   ├── RoleFilter.java              Enforces role-based access control
│   │   │   └── XSSFilter.java               Strips XSS attack patterns
│   │   ├── utils/                       ← 3 Utility classes
│   │   │   ├── DBConnection.java            Singleton JDBC connection factory
│   │   │   ├── PasswordUtil.java            BCrypt hash/verify wrapper
│   │   │   └── SessionUtil.java             Session attribute helpers
│   │   └── config/
│   │       └── BackgroundCleanupJob.java    Scheduled 48-hour data purge
│   └── webapp/
│       ├── index.jsp                    ← Root redirect to /login
│       ├── css/style.css                ← Complete stylesheet (dark mode support)
│       ├── js/app.js                    ← Frontend JavaScript
│       ├── images/                      ← Static image assets
│       └── WEB-INF/
│           ├── web.xml                  ← Servlet & filter mappings (289 lines)
│           └── views/
│               ├── shared/              ← 8 shared pages (login, register, header, sidebar, errors)
│               ├── student/             ← 8 student pages (dashboard, books, issued, AI librarian)
│               ├── admin/               ← 12 admin pages (dashboard, books, reports, issue-return)
│               └── superadmin/          ← 4 super admin pages (dashboard, admins, logs)
```

**Total File Count:** 7 models + 8 DAOs + 25 controllers + 3 filters + 3 utils + 1 config + 32 JSP views + 1 CSS + 1 JS = **~81 source files**

---

## 6. Module-Wise Detailed Breakdown

### Module 1: Authentication & Session Management

**Files Involved:** `LoginServlet.java`, `LogoutServlet.java`, `RegisterServlet.java`, `AuthenticationFilter.java`, `SessionUtil.java`, `PasswordUtil.java`

**How Login Works (Step-by-Step):**
1. User submits email + password via POST to `/login`
2. `LoginServlet.doPost()` calls `UserDAO.authenticate(email, password)`
3. `UserDAO` fetches the user row by email, then calls `PasswordUtil.verify(plainText, bcryptHash)`
4. If credentials match: existing session is **invalidated** (prevents session fixation attacks), a new session is created, and the `User` object is stored in the session
5. User is redirected to their role-specific dashboard (`/student/dashboard`, `/admin/dashboard`, or `/superadmin/dashboard`)
6. Every failed login attempt is recorded in `system_logs` via `SystemLogDAO.log()`

**Registration Flow:**
1. Student fills the registration form (name, email, password, phone, address)
2. `RegisterServlet` checks if email already exists (`UserDAO.emailExists()`)
3. Password is hashed with BCrypt (cost=12) before storing
4. User is created with role `STUDENT` and `is_active = true`

### Module 2: Book Management (Admin)

**Files Involved:** `ManageBooksServlet.java`, `BookDAO.java`, `Book.java`, `books.jsp`, `book-form.jsp`

**Features:**
- **List all books** with search (keyword matches title, author, category, ISBN, description)
- **Add new book** with cover image upload (multipart form)
- **Edit existing book** with smart quantity adjustment
- **Delete book** (cascades to remove related requests and issued records)
- **Cover image upload** — Files stored in `{tomcat}/webapps/LibraryMS/uploads/covers/` with UUID filenames to prevent collisions

**Cover Image Upload Logic:**
```
1. Extract Part from multipart request
2. Generate UUID-based filename (e.g., "a1b2c3d4.jpg")
3. Create /uploads/covers/ directory if not exists
4. Write file to disk
5. Store filename in books.cover_image column
```

### Module 3: Book Request Workflow

**Files Involved:** `BookRequestServlet.java`, `ManageRequestsServlet.java`, `RequestDAO.java`, `BookRequest.java`

**Complete Workflow:**
```mermaid
stateDiagram-v2
    [*] --> PENDING: Student requests book
    PENDING --> APPROVED: Admin approves
    PENDING --> REJECTED: Admin rejects
    PENDING --> CANCELLED: Student cancels
    APPROVED --> ISSUED: Admin issues book
    REJECTED --> [*]: Auto-deleted after 48h
    CANCELLED --> [*]: Auto-deleted after 48h
    APPROVED --> [*]: Auto-deleted after 48h
```

### Module 4: Issue & Return Management

**Files Involved:** `IssueReturnServlet.java`, `IssuedBookDAO.java`, `IssuedBook.java`

**Issue Flow:**
1. Admin selects student + book from the issue-return page
2. System checks if book has `available_qty > 0`
3. Creates `issued_books` record with `issue_date = today`, `due_date = today + 14 days`
4. Decrements `books.available_qty` by 1
5. Sends notification to student: "Book has been issued to you"

**Return Flow:**
1. Admin clicks "Return" on an issued book
2. System sets `return_date = today`, `status = RETURNED`
3. Calculates fine: `MAX(0, (today - due_date)) × ₹5`
4. Increments `books.available_qty` by 1
5. Sends notification to student with fine details

### Module 5: Student Dashboard & Book Browsing

**Files Involved:** `StudentDashboardServlet.java`, `BookSearchServlet.java`, `BookDetailServlet.java`, `StudentIssuedBooksServlet.java`

**Dashboard Stats:** Total books borrowed, currently active issues, pending requests, and overdue books — all computed via SQL aggregate queries.

**Smart Search Algorithm:**
```sql
SELECT * FROM books WHERE
    title LIKE '%keyword%' OR
    author LIKE '%keyword%' OR
    category LIKE '%keyword%' OR
    description LIKE '%keyword%' OR
    isbn LIKE '%keyword%'
ORDER BY title
```
Searches across 5 fields simultaneously with partial matching.

### Module 6: Notifications System

**Files Involved:** `NotificationDAO.java`, `Notification.java`, `NotifyServlet.java`, `StudentNotificationsServlet.java`

**Types:** INFO (blue), SUCCESS (green), WARNING (yellow), DANGER (red)

**Live Polling:** The frontend makes AJAX calls to `/api/notifications` every 30 seconds to update the unread notification badge count — no page refresh needed.

### Module 7: Super Admin Panel

**Files Involved:** `SuperAdminDashboardServlet.java`, `ManageAdminsServlet.java`, `SystemLogsServlet.java`

**Capabilities:**
- View system-wide statistics (total users, books, active issues)
- Create/remove admin accounts
- View complete audit trail (login attempts, book operations, user management actions)
- Each log entry includes: user, action, description, IP address, timestamp

---

## 7. Security Implementation

| Security Layer | Implementation | Code Location |
|---------------|----------------|---------------|
| **Password Hashing** | BCrypt with cost factor 12 (2^12 = 4096 iterations) | `PasswordUtil.java` |
| **SQL Injection Prevention** | `PreparedStatement` used for every single query | All DAO classes |
| **Session Authentication** | `AuthenticationFilter` checks for `loggedInUser` session attribute | `AuthenticationFilter.java` |
| **Role-Based Access Control** | `RoleFilter` inspects URL path prefix to determine required role | `RoleFilter.java` |
| **XSS Prevention** | `XSSFilter` wraps all requests, strips `<script>`, `javascript:`, `eval()`, etc. | `XSSFilter.java` |
| **Session Fixation Prevention** | Old session invalidated before creating new one on login | `LoginServlet.java` line 72-74 |
| **Session Timeout** | 30-minute idle timeout configured in `web.xml` | `web.xml` line 266 |
| **HTTP-Only Cookies** | Session cookies marked `HttpOnly` to prevent JavaScript access | `web.xml` line 268 |
| **Cache Prevention** | `no-cache, no-store, must-revalidate` headers on authenticated pages | `AuthenticationFilter.java` line 37-39 |
| **Audit Logging** | Every security-relevant action logged with IP address | `SystemLogDAO.java` |

### Filter Chain Execution Order

```
Client Request → XSSFilter → AuthenticationFilter → RoleFilter → Target Servlet
```

The XSS filter runs first (annotated with `@WebFilter("/*")`), sanitizing all input. Then the authentication filter checks login status. Finally, the role filter verifies the user has permission for the requested URL path.

---

## 8. AI-Powered Features

### Feature 1: AI Librarian Chatbot

**File:** `AIChatbotServlet.java` (224 lines)

**How it works:**
1. Student types a question in the chat interface on the AI Librarian page
2. Frontend sends AJAX POST to `/student/ai-chat` with the message
3. Servlet constructs a system prompt: *"You are a helpful and very concise AI Librarian for a University Library..."*
4. **Primary API:** Groq (Mixtral-8x7b model) — 30 requests/minute free tier
5. **Fallback API:** Google Gemini (gemini-2.5-flash) — used if Groq fails
6. Response is returned as plain text and displayed in the chat bubble

**Dual-API Fallback Architecture:**
```
Student Message → Try Groq API → Success? → Return Response
                                  ↓ Fail
                              Try Gemini API → Success? → Return Response
                                                ↓ Fail
                                            Return Error Message
```

### Feature 2: AI Book Recommendations

**File:** `AIRecommendationServlet.java` (157 lines)

**Three-tier recommendation strategy:**

1. **SQL-Based Recommendations (Always available):**
   ```sql
   -- Find books in categories the student has borrowed before, that they haven't read yet
   SELECT b.* FROM books b
   WHERE b.available_qty > 0
   AND b.category IN (
       SELECT DISTINCT bk.category FROM issued_books ib
       JOIN books bk ON ib.book_id = bk.id WHERE ib.user_id = ?
   )
   AND b.id NOT IN (
       SELECT book_id FROM issued_books WHERE user_id = ?
   )
   ```

2. **AI-Enhanced Recommendations (When Gemini API key is set):**
   - Sends the entire book catalog to Gemini with the prompt to select 4 compelling books
   - Gemini returns book IDs as a JSON array
   - System validates that returned IDs exist and have availability

3. **Fallback:** If both AI and SQL recommendations return empty, shows the first 4 books from the catalog

### Feature 3: Auto-Fill Book Details

**File:** `AutoFillServlet.java` — When admin adds a new book, they can enter just the title and the system uses AI to auto-populate author, category, publisher, year, and description.

---

## 9. Report Generation (PDF & Excel)

**File:** `ReportsServlet.java` (149 lines)

### PDF Export (iText Library)
- Triggered via GET `/admin/reports?export=pdf`
- Creates an A4 document with a styled table
- Columns: #, Student, Book, Issue Date, Due Date, Status
- Dark gray header row with white text
- Auto-downloads as `issued_books_report.pdf`

### Excel Export (Apache POI)
- Triggered via GET `/admin/reports?export=excel`
- Creates XLSX workbook with "Issued Books" sheet
- 9 columns including Fine amount and Return Date
- Bold header row with auto-sized columns
- Auto-downloads as `issued_books_report.xlsx`

### Analytics Dashboard Data
The reports page also displays:
- Most borrowed books (top 10, SQL aggregation with JOIN)
- Active issue count
- Overdue book count
- Total fines collected
- Total students and total books

---

## 10. Background Automation

**File:** `BackgroundCleanupJob.java` (79 lines)

**Concept:** Uses `ServletContextListener` (@WebListener) to start a `ScheduledExecutorService` when the application starts. The background task runs every **1 hour** and deletes records older than **48 hours**.

**What gets cleaned up:**

| Table | Cleanup Rule |
|-------|-------------|
| `notifications` | All notifications older than 48 hours |
| `system_logs` | All audit logs older than 48 hours |
| `requests` | Non-pending requests older than 48 hours |
| `acquisition_requests` | Non-pending requests older than 48 hours |
| `issued_books` | Returned books where `return_date` is older than 48 hours |

**Lifecycle:**
- `contextInitialized()` → Starts the scheduler
- `contextDestroyed()` → Calls `scheduler.shutdownNow()` for clean container exit

---

## 11. UI/UX Design Approach

| Feature | Implementation |
|---------|---------------|
| **Dark Mode** | CSS variables toggle via JavaScript, preference saved in `localStorage` |
| **Responsive Design** | Collapsible sidebar on mobile viewports |
| **Typography** | Sora (headings) + DM Sans (body) from Google Fonts |
| **Color Theme** | Deep Navy primary + Amber accent color |
| **Animations** | Alert slide-in, card hover lift effects |
| **Auto-Dismiss Alerts** | Flash messages disappear after 4 seconds |
| **Live Notification Badge** | AJAX polling every 30 seconds updates unread count |
| **Sidebar Navigation** | Role-aware: shows different menu items for Student vs Admin vs Super Admin |

### Page Layout Structure
```
┌──────────────────────────────────────────┐
│ Header (Logo, Dark Mode Toggle, Profile) │
├──────┬───────────────────────────────────┤
│      │                                   │
│ Side │        Main Content Area          │
│ bar  │                                   │
│      │    (Dashboard / Tables / Forms)   │
│      │                                   │
├──────┴───────────────────────────────────┤
│             Footer                       │
└──────────────────────────────────────────┘
```

---

## 12. URL Routing & Servlet Mapping

All route mappings are defined in `web.xml` (289 lines):

### Public Routes (No Login Required)
| URL | Servlet | Purpose |
|-----|---------|---------|
| `/login` | LoginServlet | Login page + authentication |
| `/register` | RegisterServlet | Student self-registration |
| `/logout` | LogoutServlet | Session invalidation |

### Student Routes (STUDENT / ADMIN / SUPER_ADMIN)
| URL | Servlet | Purpose |
|-----|---------|---------|
| `/student/dashboard` | StudentDashboardServlet | Home with stats |
| `/student/books` | BookSearchServlet | Browse & search books |
| `/student/request` | BookRequestServlet | Request/cancel a book |
| `/student/issued` | StudentIssuedBooksServlet | View borrowed books |
| `/student/notifications` | StudentNotificationsServlet | View notifications |
| `/student/book-detail` | BookDetailServlet | Book detail with reviews |
| `/student/profile` | StudentProfileServlet | Edit profile |
| `/student/ai-chat` | AIChatbotServlet | AI Librarian chatbot |

### Admin Routes (ADMIN / SUPER_ADMIN only)
| URL | Servlet | Purpose |
|-----|---------|---------|
| `/admin/dashboard` | AdminDashboardServlet | KPI dashboard |
| `/admin/books` | ManageBooksServlet | CRUD books + cover upload |
| `/admin/students` | ManageStudentsServlet | CRUD students |
| `/admin/requests` | ManageRequestsServlet | Approve/reject requests |
| `/admin/issue-return` | IssueReturnServlet | Manual issue & return |
| `/admin/reports` | ReportsServlet | Analytics + PDF/Excel |

### Super Admin Routes (SUPER_ADMIN only)
| URL | Servlet | Purpose |
|-----|---------|---------|
| `/superadmin/dashboard` | SuperAdminDashboardServlet | System overview |
| `/superadmin/admins` | ManageAdminsServlet | Create/remove admins |
| `/superadmin/logs` | SystemLogsServlet | Audit trail viewer |

### API Routes (JSON Responses)
| URL | Servlet | Purpose |
|-----|---------|---------|
| `/api/notifications` | NotifyServlet | Unread notification count |
| `/api/recommend` | RecommendServlet | Book recommendations |
| `/api/recommendations` | AIRecommendationServlet | AI-powered recommendations |
| `/api/autofill` | AutoFillServlet | AI auto-fill book details |

---

## 13. Deployment & Setup Guide

### Prerequisites
| Tool | Version | Download |
|------|---------|----------|
| JDK | 17+ | https://adoptium.net |
| Maven | 3.8+ | Bundled in project (`apache-maven-3.9.6/`) |
| MySQL | 8.0+ | https://dev.mysql.com/downloads |

### Step-by-Step Setup

**Step 1 — Set up MySQL Database**
```sql
mysql -u root -p
SOURCE path/to/LibraryMS/sql/schema.sql;
```
This creates the `library_ms` database, all 7 tables, and inserts seed data (2 users + 10 sample books).

**Step 2 — Configure Database Connection**
Edit `src/main/resources/db.properties`:
```properties
db.driver=com.mysql.cj.jdbc.Driver
db.url=jdbc:mysql://localhost:3306/library_ms?useSSL=false&serverTimezone=UTC
db.user=root
db.password=YOUR_PASSWORD
```

**Step 3 — (Optional) Configure AI APIs**
Edit `src/main/resources/app.properties`:
```properties
groq.api.key=gsk_YOUR_KEY_HERE
gemini.api.key=AIzaSy_YOUR_KEY_HERE
```

**Step 4 — Build & Run**
```bash
cd LibraryMS
mvn clean package cargo:run
```
Maven will download Tomcat 10.1.18 automatically, build the WAR, deploy it, and start the server.

**Step 5 — Access the Application**
```
http://localhost:8080/LibraryMS/
```

### Default Credentials
| Role | Email | Password |
|------|-------|----------|
| Super Admin | `superadmin@library.com` | `SuperAdmin@123` |
| Admin | `admin@library.com` | `Admin@123` |
| Student | Register via `/register` | Your choice |

---

## 14. Concepts Used (Deep Dive)

### 1. Object-Oriented Programming (OOP)
- **Encapsulation:** All model fields are private with public getters/setters
- **Enum Types:** `User.Role`, `IssuedBook.Status`, `BookRequest.Status`, `Notification.Type` — type-safe constants
- **Inheritance:** All servlets extend `HttpServlet`, all filters implement `Filter` interface
- **Polymorphism:** `doGet()` and `doPost()` method overriding in every servlet

### 2. Design Patterns
- **MVC Pattern:** Separation of Model (POJOs), View (JSPs), Controller (Servlets)
- **DAO Pattern:** All database operations isolated in dedicated DAO classes, controllers never touch JDBC directly
- **Singleton Pattern:** `DBConnection` uses a private constructor with static methods — only one configuration loaded
- **Filter Chain Pattern:** Three filters execute in sequence before reaching the target servlet
- **Front Controller Pattern:** `web.xml` routes all URLs to specific servlets

### 3. JDBC Concepts
- **PreparedStatement:** Parameterized queries prevent SQL injection
- **Connection Management:** Try-with-resources ensures connections are always closed
- **ResultSet Mapping:** `mapRow()` methods convert database rows to Java objects
- **Generated Keys:** `Statement.RETURN_GENERATED_KEYS` retrieves auto-increment IDs after INSERT
- **Transactions:** Atomic operations for issue/return (decrement/increment book quantity)

### 4. Servlet & JSP Concepts
- **Servlet Lifecycle:** `init()` → `service()` → `destroy()`
- **Request Dispatching:** `request.getRequestDispatcher().forward()` for server-side rendering
- **Redirect vs Forward:** POST-Redirect-GET pattern prevents form resubmission
- **JSTL Tags:** `<c:forEach>`, `<c:if>`, `<c:choose>` for template logic
- **EL Expressions:** `${book.title}`, `${sessionScope.loggedInUser.name}` for data binding
- **Session Management:** `HttpSession` for maintaining user state across requests
- **Multipart Config:** `<multipart-config>` in `web.xml` enables file upload (10MB limit)

### 5. Security Concepts
- **BCrypt Hashing:** One-way password hashing with built-in salt (cost=12)
- **Session Fixation Prevention:** Session invalidated before re-creation on login
- **RBAC (Role-Based Access Control):** URL-based role enforcement via filter
- **XSS Prevention:** Input sanitization strips dangerous HTML/JS patterns
- **HTTP-Only Cookies:** Prevents client-side JavaScript from reading session cookie

### 6. Concurrency & Scheduling
- **ScheduledExecutorService:** Java's concurrent utility for periodic background tasks
- **ServletContextListener:** Lifecycle hook to start/stop background jobs with the application

### 7. External API Integration
- **RESTful API Calls:** `HttpURLConnection` for making POST requests to Gemini/Groq APIs
- **JSON Processing:** Gson library for serializing Java objects to JSON and parsing API responses
- **Fallback Strategy:** Dual-API architecture with automatic failover

### 8. File I/O
- **Multipart File Upload:** `Part.write()` for saving uploaded book cover images
- **UUID Filenames:** `UUID.randomUUID()` prevents filename collisions
- **Properties Files:** `java.util.Properties` for externalized configuration

---

## 15. Future Enhancements

| Enhancement | Difficulty | Description |
|------------|-----------|-------------|
| Email Notifications | Medium | Send email when book is approved/due/overdue using Jakarta Mail |
| QR Code Book Tracking | Medium | Generate QR codes for each book for quick scanning |
| Payment Gateway Integration | High | Online fine payment via UPI/Razorpay |
| Mobile App | High | REST API backend + Flutter/React Native frontend |
| Advanced Analytics | Medium | Charts and graphs using Chart.js on the reports page |
| Multi-Library Support | High | Support multiple library branches with shared database |

---

> **Built with ❤️ using Java Servlets + JSP + JDBC + MySQL**
>
> *Total Source Files: ~81 | Total Lines of Code: ~5000+ | Database Tables: 7 | Servlet Controllers: 25 | JSP Views: 32*
