package com.library.controller.superadmin;

import com.library.dao.SystemLogDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;

/**
 * SystemLogsServlet – shows the 200 most recent system audit logs.
 */
public class SystemLogsServlet extends HttpServlet {

    private final SystemLogDAO logDAO = new SystemLogDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        req.setAttribute("logs", logDAO.findRecent(200));
        req.getRequestDispatcher("/WEB-INF/views/superadmin/logs.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String action = req.getParameter("action");
        if ("clearAll".equals(action)) {
            logDAO.deleteAll();
            req.getSession().setAttribute("successMessage", "All system logs cleared.");
        }
        resp.sendRedirect(req.getContextPath() + "/superadmin/logs");
    }
}
