package com.library.controller.admin;

import com.library.dao.*;
import com.library.model.Notification;
import com.library.model.User;
import com.library.utils.SessionUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.math.BigDecimal;
import java.io.IOException;

public class IssueReturnServlet extends HttpServlet {
    private final BookDAO bookDAO = new BookDAO();
    private final UserDAO userDAO = new UserDAO();
    private final IssuedBookDAO issuedDAO = new IssuedBookDAO();
    private final NotificationDAO notifyDAO = new NotificationDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        issuedDAO.updateOverdueStatuses();
        req.setAttribute("activeIssues", issuedDAO.findActive());
        req.setAttribute("students", userDAO.findAllStudents());
        req.setAttribute("books", bookDAO.findAll());
        SessionUtil.clearMessages(req);
        req.getRequestDispatcher("/WEB-INF/views/admin/issue-return.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        User admin = SessionUtil.getLoggedInUser(req);
        String action = req.getParameter("action");
        String ctx = req.getContextPath();
        if ("issue".equals(action)) {
            int userId = Integer.parseInt(req.getParameter("userId"));
            int bookId = Integer.parseInt(req.getParameter("bookId"));
            int result = issuedDAO.issue(userId, bookId, null, admin.getId());
            if (result > 0) {
                // Notify the student
                notifyDAO.notify(userId,
                        "Book Issued",
                        "A book has been issued to you. Please return it within 14 days.",
                        Notification.Type.INFO);
                SessionUtil.setSuccess(req, "Book issued successfully.");
            } else {
                SessionUtil.setError(req, "Failed to issue – book may be unavailable.");
            }

        } else if ("return".equals(action)) {
            int issuedId = Integer.parseInt(req.getParameter("issuedId"));
            BigDecimal fine = issuedDAO.returnBook(issuedId);
            if (fine != null) {
                // Get userId from the issued record for notification
                var ib = issuedDAO.findById(issuedId); // Already returned, fetch with different query
                String fineMsg = fine.compareTo(BigDecimal.ZERO) > 0
                        ? " Fine of ₹" + fine + " is pending."
                        : " No fine.";
                SessionUtil.setSuccess(req, "Book returned." + fineMsg);
            } else {
                SessionUtil.setError(req, "Return failed.");
            }
        } else if ("delete".equals(action)) {
            int issuedId = Integer.parseInt(req.getParameter("issuedId"));
            if (issuedDAO.delete(issuedId)) {
                SessionUtil.setSuccess(req, "Issued book record deleted.");
            } else {
                SessionUtil.setError(req, "Failed to delete record.");
            }
        }

        resp.sendRedirect(ctx + "/admin/issue-return");
    }
}
