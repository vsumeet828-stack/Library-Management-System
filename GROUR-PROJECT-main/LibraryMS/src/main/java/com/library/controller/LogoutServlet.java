package com.library.controller;

import com.library.dao.SystemLogDAO;
import com.library.model.User;
import com.library.utils.SessionUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;

/**
 * LogoutServlet – invalidates session and redirects to login.
 */
public class LogoutServlet extends HttpServlet {

    private final SystemLogDAO logDAO = new SystemLogDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        User user = SessionUtil.getLoggedInUser(req);
        if (user != null) {
            logDAO.log(req, user.getId(), "LOGOUT", user.getName() + " logged out");
        }
        SessionUtil.invalidate(req);
        resp.sendRedirect(req.getContextPath() + "/login?msg=logged_out");
    }
}
