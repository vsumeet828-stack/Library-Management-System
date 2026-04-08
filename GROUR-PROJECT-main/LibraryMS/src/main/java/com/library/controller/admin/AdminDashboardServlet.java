package com.library.controller.admin;

import com.library.dao.*;
import com.library.utils.SessionUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;

/**
 * AdminDashboardServlet – loads KPI cards and summary tables.
 */
public class AdminDashboardServlet extends HttpServlet {

    private final BookDAO       bookDAO    = new BookDAO();
    private final UserDAO       userDAO    = new UserDAO();
    private final IssuedBookDAO issuedDAO  = new IssuedBookDAO();
    private final RequestDAO    requestDAO = new RequestDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        issuedDAO.updateOverdueStatuses();

        req.setAttribute("totalBooks",     bookDAO.countAll());
        req.setAttribute("availableBooks", bookDAO.countAvailable());
        req.setAttribute("totalStudents",  userDAO.countStudents());
        req.setAttribute("activeIssues",   issuedDAO.countActive());
        req.setAttribute("overdueBooks",   issuedDAO.countOverdue());
        req.setAttribute("pendingRequests",requestDAO.countPending());
        req.setAttribute("totalFines",     issuedDAO.totalFinesCollected());
        req.setAttribute("mostBorrowed",   bookDAO.findMostBorrowed(5));
        req.setAttribute("recentIssues",   issuedDAO.findActive());
        req.setAttribute("pendingList",    requestDAO.findPending());

        SessionUtil.clearMessages(req);
        req.getRequestDispatcher("/WEB-INF/views/admin/dashboard.jsp").forward(req, resp);
    }
}
