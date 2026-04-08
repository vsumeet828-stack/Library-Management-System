package com.library.filters;

import com.library.model.User;
import com.library.utils.SessionUtil;
import jakarta.servlet.*;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;

/**
 * RoleFilter – enforces role-based access control.
 *
 *  /student/*    → STUDENT, ADMIN, SUPER_ADMIN
 *  /admin/*      → ADMIN, SUPER_ADMIN
 *  /superadmin/* → SUPER_ADMIN only
 */
public class RoleFilter implements Filter {

    @Override
    public void doFilter(ServletRequest req, ServletResponse res, FilterChain chain)
            throws IOException, ServletException {

        HttpServletRequest  request  = (HttpServletRequest)  req;
        HttpServletResponse response = (HttpServletResponse) res;

        HttpSession session = request.getSession(false);
        User user = (session != null) ? (User) session.getAttribute(SessionUtil.ATTR_USER) : null;

        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        String path = request.getServletPath();
        boolean allowed = false;

        if (path.startsWith("/superadmin/")) {
            allowed = user.isSuperAdmin();
        } else if (path.startsWith("/admin/")) {
            allowed = user.isAdmin() || user.isSuperAdmin();
        } else if (path.startsWith("/student/")) {
            allowed = true; // Any authenticated user can view student area
        } else {
            allowed = true;
        }

        if (!allowed) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN,
                    "You don't have permission to access this page.");
            return;
        }

        chain.doFilter(req, res);
    }
}
