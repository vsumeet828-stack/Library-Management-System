package com.library.controller.student;

import com.library.dao.NotificationDAO;
import com.library.dao.RequestDAO;
import com.library.dao.UserDAO;
import com.library.model.Notification;
import com.library.model.User;
import com.library.utils.SessionUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.util.List;

/**
 * BookRequestServlet – student can request a book or cancel a pending request.
 */
public class BookRequestServlet extends HttpServlet {

    private final RequestDAO     requestDAO = new RequestDAO();
    private final NotificationDAO notifyDAO = new NotificationDAO();
    private final UserDAO         userDAO   = new UserDAO();

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        User   user   = SessionUtil.getLoggedInUser(req);
        String action = req.getParameter("action");
        String ctx    = req.getContextPath();

        if ("request".equals(action)) {
            int bookId = Integer.parseInt(req.getParameter("bookId"));
            int result = requestDAO.insert(user.getId(), bookId);

            if (result == -2) {
                SessionUtil.setError(req, "You already have a pending request for this book.");
            } else if (result > 0) {
                SessionUtil.setSuccess(req, "Book request submitted successfully!");
                // Notify all admins
                notifyAdmins(user, bookId);
            } else {
                SessionUtil.setError(req, "Failed to submit request. Please try again.");
            }

        } else if ("cancel".equals(action)) {
            int requestId = Integer.parseInt(req.getParameter("requestId"));
            requestDAO.updateStatus(requestId,
                    com.library.model.BookRequest.Status.CANCELLED, "Cancelled by student");
            SessionUtil.setSuccess(req, "Request cancelled.");
        }

        resp.sendRedirect(ctx + "/student/dashboard");
    }

    private void notifyAdmins(User student, int bookId) {
        // Notify all admins and super-admins
        List<User> admins = userDAO.findByRole(User.Role.ADMIN);
        admins.addAll(userDAO.findByRole(User.Role.SUPER_ADMIN));
        for (User admin : admins) {
            notifyDAO.notify(admin.getId(),
                    "New Book Request",
                    student.getName() + " has requested book #" + bookId,
                    Notification.Type.INFO);
        }
    }
}
