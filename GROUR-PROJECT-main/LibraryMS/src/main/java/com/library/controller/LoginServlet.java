package com.library.controller;

import com.library.dao.SystemLogDAO;
import com.library.dao.UserDAO;
import com.library.model.User;
import com.library.utils.SessionUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;

/**
 * LoginServlet – handles GET (show form) and POST (authenticate).
 */
public class LoginServlet extends HttpServlet {

    private final UserDAO userDAO = new UserDAO();
    private final SystemLogDAO logDAO = new SystemLogDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        // Already logged in → redirect to dashboard
        User user = SessionUtil.getLoggedInUser(req);
        if (user != null) {
            redirectToDashboard(resp, req.getContextPath(), user);
            return;
        }
        req.getRequestDispatcher("/WEB-INF/views/shared/login.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String email       = req.getParameter("email");
        String password    = req.getParameter("password");
        String expectedRole = req.getParameter("role");

        // Basic validation
        if (email == null || email.isBlank() || password == null || password.isBlank()) {
            req.setAttribute("error", "Email and password are required.");
            req.getRequestDispatcher("/WEB-INF/views/shared/login.jsp").forward(req, resp);
            return;
        }

        User user = userDAO.authenticate(email.trim(), password);

        if (user == null) {
            req.setAttribute("error", "Invalid email or password.");
            req.setAttribute("emailValue", email);
            logDAO.log(req, null, "LOGIN_FAILED", "Failed login attempt for: " + email);
            req.getRequestDispatcher("/WEB-INF/views/shared/login.jsp").forward(req, resp);
            return;
        }

        // Role Enforcement
        if (expectedRole != null && !user.getRole().name().equals(expectedRole)) {
            String roleName = expectedRole.replace("_", " ").toLowerCase();
            req.setAttribute("error", "This account does not have " + roleName + " privileges.");
            req.setAttribute("emailValue", email);
            logDAO.log(req, user.getId(), "LOGIN_DENIED", "Role mismatch: expected " + expectedRole + " but got " + user.getRole());
            req.getRequestDispatcher("/WEB-INF/views/shared/login.jsp").forward(req, resp);
            return;
        }

        // Create session
        // Invalidate any existing session to prevent session fixation attacks
        if (req.getSession(false) != null) {
            req.getSession(false).invalidate();
        }
        SessionUtil.setLoggedInUser(req, user);

        logDAO.log(req, user.getId(), "LOGIN_SUCCESS", user.getName() + " logged in");

        redirectToDashboard(resp, req.getContextPath(), user);
    }

    private void redirectToDashboard(HttpServletResponse resp, String ctx, User user)
            throws IOException {
        switch (user.getRole()) {
            case SUPER_ADMIN -> resp.sendRedirect(ctx + "/superadmin/dashboard");
            case ADMIN -> resp.sendRedirect(ctx + "/admin/dashboard");
            case STUDENT -> resp.sendRedirect(ctx + "/student/dashboard");
        }
    }
}
