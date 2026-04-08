package com.library.filters;

import com.library.model.User;
import com.library.utils.SessionUtil;
import jakarta.servlet.*;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;

/**
 * RequestLoggingFilter — Logs every HTTP request to the console in real-time.
 * This makes the backend terminal show live activity during demo/presentation.
 *
 * Example output:
 *   [11:25:03] ➜ GET    /student/dashboard         ← Sumeet (STUDENT) [200 OK] 45ms
 *   [11:25:05] ➜ POST   /student/request            ← Sumeet (STUDENT) [302 REDIRECT] 120ms
 *   [11:25:06] ➜ GET    /admin/books                ← Admin (ADMIN) [200 OK] 32ms
 */
@WebFilter("/*")
public class RequestLoggingFilter implements Filter {

    private static final DateTimeFormatter TIME_FMT = DateTimeFormatter.ofPattern("HH:mm:ss");

    // ANSI color codes for colorful terminal output
    private static final String RESET  = "\u001B[0m";
    private static final String GREEN  = "\u001B[32m";
    private static final String YELLOW = "\u001B[33m";
    private static final String CYAN   = "\u001B[36m";
    private static final String BLUE   = "\u001B[34m";
    private static final String RED    = "\u001B[31m";
    private static final String BOLD   = "\u001B[1m";
    private static final String DIM    = "\u001B[2m";

    @Override
    public void init(FilterConfig filterConfig) throws ServletException {
        System.out.println();
        System.out.println(BOLD + GREEN + "╔══════════════════════════════════════════════════════════════╗" + RESET);
        System.out.println(BOLD + GREEN + "║     📡 LIVE REQUEST MONITOR — Library Management System     ║" + RESET);
        System.out.println(BOLD + GREEN + "╚══════════════════════════════════════════════════════════════╝" + RESET);
        System.out.println(DIM + "  Every browser action will appear here in real-time..." + RESET);
        System.out.println();
    }

    @Override
    public void doFilter(ServletRequest req, ServletResponse res, FilterChain chain)
            throws IOException, ServletException {

        HttpServletRequest  request  = (HttpServletRequest) req;
        HttpServletResponse response = (HttpServletResponse) res;

        String path = request.getRequestURI();
        String contextPath = request.getContextPath();

        // Remove context path prefix for cleaner display
        String cleanPath = path;
        if (contextPath != null && !contextPath.isEmpty()) {
            cleanPath = path.substring(contextPath.length());
        }

        // Skip logging for static resources (CSS, JS, images) to reduce noise
        if (isStaticResource(cleanPath)) {
            chain.doFilter(req, res);
            return;
        }

        // Capture timing
        long startTime = System.currentTimeMillis();

        // Execute the actual request
        chain.doFilter(req, res);

        long duration = System.currentTimeMillis() - startTime;

        // Get user info from session
        String userName = "Anonymous";
        String userRole = "GUEST";
        HttpSession session = request.getSession(false);
        if (session != null) {
            User user = (User) session.getAttribute(SessionUtil.ATTR_USER);
            if (user != null) {
                userName = user.getName();
                userRole = user.getRole().name();
            }
        }

        // Get HTTP method and color-code it
        String method = request.getMethod();
        String methodColor = method.equals("GET") ? GREEN : method.equals("POST") ? YELLOW : CYAN;

        // Get status code and color-code it
        int status = response.getStatus();
        String statusColor = status < 300 ? GREEN : status < 400 ? BLUE : RED;
        String statusText = getStatusText(status);

        // Format time
        String time = LocalDateTime.now().format(TIME_FMT);

        // Build the log line
        String logLine = String.format(
            "%s[%s]%s %s➜%s %s%-6s%s %-35s %s←%s %-12s %s(%s)%s  %s[%d %s]%s  %s%dms%s",
            DIM, time, RESET,
            BOLD, RESET,
            methodColor + BOLD, method, RESET,
            cleanPath,
            DIM, RESET,
            userName,
            DIM, userRole, RESET,
            statusColor, status, statusText, RESET,
            DIM, duration, RESET
        );

        System.out.println(logLine);

        // Special highlights for important actions
        if (cleanPath.contains("/login") && method.equals("POST")) {
            System.out.println(BOLD + "   🔐 Login attempt by: " + request.getParameter("email") + RESET);
        }
        if (cleanPath.contains("/register") && method.equals("POST")) {
            System.out.println(BOLD + "   📝 New student registration!" + RESET);
        }
        if (cleanPath.contains("/request") && method.equals("POST")) {
            System.out.println(BOLD + CYAN + "   📚 Book request submitted!" + RESET);
        }
        if (cleanPath.contains("/issue-return") && method.equals("POST")) {
            System.out.println(BOLD + GREEN + "   📖 Book issue/return processed!" + RESET);
        }
        if (cleanPath.contains("/ai-chat") && method.equals("POST")) {
            System.out.println(BOLD + BLUE + "   🤖 AI Chatbot query received!" + RESET);
        }
        if (cleanPath.contains("/admin/books") && method.equals("POST")) {
            System.out.println(BOLD + YELLOW + "   📕 Book catalog updated!" + RESET);
        }
    }

    /**
     * Returns true for static resources we don't want to log.
     */
    private boolean isStaticResource(String path) {
        return path.endsWith(".css") || path.endsWith(".js") || path.endsWith(".png")
            || path.endsWith(".jpg") || path.endsWith(".jpeg") || path.endsWith(".gif")
            || path.endsWith(".webp") || path.endsWith(".ico") || path.endsWith(".svg")
            || path.endsWith(".woff") || path.endsWith(".woff2") || path.endsWith(".ttf")
            || path.startsWith("/uploads/");
    }

    /**
     * Maps HTTP status codes to human-readable text.
     */
    private String getStatusText(int status) {
        return switch (status) {
            case 200 -> "OK";
            case 302 -> "REDIRECT";
            case 304 -> "NOT MODIFIED";
            case 400 -> "BAD REQUEST";
            case 401 -> "UNAUTHORIZED";
            case 403 -> "FORBIDDEN";
            case 404 -> "NOT FOUND";
            case 500 -> "SERVER ERROR";
            default  -> String.valueOf(status);
        };
    }

    @Override
    public void destroy() {
        System.out.println();
        System.out.println(RED + "📡 Live Request Monitor stopped." + RESET);
    }
}
