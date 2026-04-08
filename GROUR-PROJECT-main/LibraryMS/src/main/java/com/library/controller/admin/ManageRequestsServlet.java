package com.library.controller.admin;

import com.library.dao.IssuedBookDAO;
import com.library.dao.NotificationDAO;
import com.library.dao.RequestDAO;
import com.library.model.BookRequest;
import com.library.model.Notification;
import com.library.model.User;
import com.library.utils.SessionUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;

/**
 * ManageRequestsServlet – admin approves or rejects book requests.
 * On approval → auto-issues the book.
 */
public class ManageRequestsServlet extends HttpServlet {

    private final RequestDAO     requestDAO = new RequestDAO();
    private final IssuedBookDAO  issuedDAO  = new IssuedBookDAO();
    private final NotificationDAO notifyDAO = new NotificationDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String filter = req.getParameter("status");
        if (filter != null && !filter.isBlank()) {
            try {
                req.setAttribute("requests",
                        requestDAO.findByStatus(BookRequest.Status.valueOf(filter.toUpperCase())));
                req.setAttribute("filter", filter.toUpperCase());
            } catch (IllegalArgumentException e) {
                req.setAttribute("requests", requestDAO.findAll());
            }
        } else {
            req.setAttribute("requests", requestDAO.findAll());
        }
        SessionUtil.clearMessages(req);
        req.getRequestDispatcher("/WEB-INF/views/admin/requests.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        User  admin     = SessionUtil.getLoggedInUser(req);
        int   requestId = Integer.parseInt(req.getParameter("requestId"));
        String action   = req.getParameter("action");
        String remarks  = req.getParameter("remarks");
        String ctx      = req.getContextPath();

        BookRequest br = requestDAO.findById(requestId);
        if (br == null || br.getStatus() != BookRequest.Status.PENDING) {
            SessionUtil.setError(req, "Request not found or already processed.");
            resp.sendRedirect(ctx + "/admin/requests");
            return;
        }

        if ("approve".equals(action)) {
            // Issue the book
            int issuedId = issuedDAO.issue(br.getUserId(), br.getBookId(), requestId, admin.getId());
            if (issuedId > 0) {
                requestDAO.updateStatus(requestId, BookRequest.Status.APPROVED, remarks);
                notifyDAO.notify(br.getUserId(),
                        "Request Approved ✓",
                        "Your request for \"" + br.getBookTitle() + "\" has been approved. Please collect it.",
                        Notification.Type.SUCCESS);
                SessionUtil.setSuccess(req, "Request approved and book issued.");
            } else {
                SessionUtil.setError(req, "Book not available in stock.");
            }

        } else if ("reject".equals(action)) {
            requestDAO.updateStatus(requestId, BookRequest.Status.REJECTED, remarks);
            notifyDAO.notify(br.getUserId(),
                    "Request Rejected",
                    "Your request for \"" + br.getBookTitle() + "\" was rejected. Reason: " +
                    (remarks != null ? remarks : "Not specified"),
                    Notification.Type.DANGER);
            SessionUtil.setSuccess(req, "Request rejected.");
        } else if ("delete".equals(action)) {
            requestDAO.delete(requestId);
            SessionUtil.setSuccess(req, "Request deleted.");
        }

        resp.sendRedirect(ctx + "/admin/requests");
    }
}
