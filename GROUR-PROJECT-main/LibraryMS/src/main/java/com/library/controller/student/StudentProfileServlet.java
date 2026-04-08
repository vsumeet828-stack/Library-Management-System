package com.library.controller.student;

import com.library.dao.*;
import com.library.model.User;
import com.library.utils.SessionUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;

/**
 * StudentProfileServlet – view and update student profile.
 */
public class StudentProfileServlet extends HttpServlet {

    private final UserDAO userDAO = new UserDAO();
    private final IssuedBookDAO issuedDAO = new IssuedBookDAO();
    private final RequestDAO requestDAO = new RequestDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        User user = SessionUtil.getLoggedInUser(req);

        // Stats
        req.setAttribute("activeIssues", issuedDAO.findActiveByUser(user.getId()));
        req.setAttribute("pendingRequests", requestDAO.findByUser(user.getId()));

        req.getRequestDispatcher("/WEB-INF/views/student/profile.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        User user = SessionUtil.getLoggedInUser(req);
        String ctx = req.getContextPath();

        String name    = req.getParameter("name");
        String phone   = req.getParameter("phone");
        String address = req.getParameter("address");

        if (name != null && !name.isBlank()) {
            user.setName(name.trim());
        }
        if (phone != null) {
            user.setPhone(phone.trim());
        }
        if (address != null) {
            user.setAddress(address.trim());
        }

        boolean updated = userDAO.updateProfile(user);
        if (updated) {
            // Re-fetch the user to update session
            User refreshed = userDAO.findById(user.getId());
            if (refreshed != null) {
                SessionUtil.setLoggedInUser(req, refreshed);
            }
            SessionUtil.setSuccess(req, "Profile updated successfully!");
        } else {
            SessionUtil.setError(req, "Failed to update profile.");
        }

        resp.sendRedirect(ctx + "/student/profile");
    }
}
