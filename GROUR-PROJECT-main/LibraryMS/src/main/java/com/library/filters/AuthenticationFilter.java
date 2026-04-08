package com.library.filters;

import com.library.model.User;
import com.library.utils.SessionUtil;
import jakarta.servlet.*;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;

/**
 * AuthenticationFilter – blocks unauthenticated access to protected URLs.
 * Applies to /student/*, /admin/*, /superadmin/*, /api/*
 */
public class AuthenticationFilter implements Filter {

    @Override
    public void doFilter(ServletRequest req, ServletResponse res, FilterChain chain)
            throws IOException, ServletException {

        HttpServletRequest  request  = (HttpServletRequest)  req;
        HttpServletResponse response = (HttpServletResponse) res;

        HttpSession session = request.getSession(false);
        User user = (session != null) ? (User) session.getAttribute(SessionUtil.ATTR_USER) : null;

        if (user == null) {
            // Not logged in → redirect to login
            String contextPath = request.getContextPath();
            response.sendRedirect(contextPath + "/login?redirect=" +
                    request.getRequestURI());
            return;
        }

        // Prevent caching of protected pages
        response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
        response.setHeader("Pragma", "no-cache");
        response.setDateHeader("Expires", 0);

        chain.doFilter(req, res);
    }
}
