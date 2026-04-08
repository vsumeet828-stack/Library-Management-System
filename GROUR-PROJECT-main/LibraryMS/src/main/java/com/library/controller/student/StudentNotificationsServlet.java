package com.library.controller.student;

import com.library.dao.NotificationDAO;
import com.library.model.User;
import com.library.utils.SessionUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;

/**
 * StudentNotificationsServlet – display and mark-read notifications.
 */
public class StudentNotificationsServlet extends HttpServlet {

    private final NotificationDAO notifyDAO = new NotificationDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        User user = SessionUtil.getLoggedInUser(req);
        notifyDAO.markAllRead(user.getId());
        req.setAttribute("notifications", notifyDAO.findByUser(user.getId()));
        req.getRequestDispatcher("/WEB-INF/views/student/notifications.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String action = req.getParameter("action");
        String idParam = req.getParameter("id");

        if ("delete".equals(action) && idParam != null) {
            notifyDAO.delete(Integer.parseInt(idParam));
            SessionUtil.setSuccess(req, "Notification deleted.");
        }

        resp.sendRedirect(req.getContextPath() + "/student/notifications");
    }
}
