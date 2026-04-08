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
 * StudentDashboardServlet – loads summary data for the student home page.
 */
public class StudentDashboardServlet extends HttpServlet {

    private final BookDAO bookDAO = new BookDAO();
    private final IssuedBookDAO issuedDAO = new IssuedBookDAO();
    private final RequestDAO requestDAO = new RequestDAO();
    private final NotificationDAO notifyDAO = new NotificationDAO();
    private final AcquisitionRequestDAO acquisitionDAO = new AcquisitionRequestDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        User user = SessionUtil.getLoggedInUser(req);

        // Update any overdue statuses for this student
        issuedDAO.updateOverdueStatuses();

        // Dashboard stats
        req.setAttribute("activeIssues", issuedDAO.findActiveByUser(user.getId()));
        req.setAttribute("myRequests", requestDAO.findByUser(user.getId()));
        req.setAttribute("unreadCount", notifyDAO.countUnread(user.getId()));
        req.setAttribute("recommendations", bookDAO.recommend(user.getId(), 4)); 
        req.setAttribute("totalBooks", bookDAO.countAvailable());
        req.setAttribute("myAcquisitions", acquisitionDAO.getRequestsByUser(user.getId()));

        // Clear flash messages
        SessionUtil.clearMessages(req);

        // Fetch all books to create "Recent" and "Popular" splits
        java.util.List<com.library.model.Book> allBooks = bookDAO.findAll();
        if (allBooks != null && !allBooks.isEmpty()) {
            int total = allBooks.size();
            req.setAttribute("recentBooks", allBooks.subList(Math.max(0, total - 4), total));
            // For popular, we can just take the first few books or shuffle
            req.setAttribute("popularBooks", allBooks.subList(0, Math.min(4, total)));
        }

        req.getRequestDispatcher("/WEB-INF/views/student/dashboard.jsp").forward(req, resp);
    }
}
