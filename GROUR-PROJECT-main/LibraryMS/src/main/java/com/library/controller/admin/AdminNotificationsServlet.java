package com.library.controller.admin;

import com.library.dao.NotificationDAO;
import com.library.model.User;
import com.library.utils.SessionUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;

/**
 * AdminNotificationsServlet – display and mark-read notifications for Admin and SuperAdmin.
 */
public class AdminNotificationsServlet extends HttpServlet {

    private final NotificationDAO notifyDAO = new NotificationDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        User user = SessionUtil.getLoggedInUser(req);
        if (user == null || (user.getRole() != User.Role.ADMIN && user.getRole() != User.Role.SUPER_ADMIN)) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        notifyDAO.markAllRead(user.getId());
        req.setAttribute("notifications", notifyDAO.findByUser(user.getId()));
        req.getRequestDispatcher("/WEB-INF/views/admin/notifications.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        User user = SessionUtil.getLoggedInUser(req);
        if (user == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        String action = req.getParameter("action");
        String idParam = req.getParameter("id");

        if ("delete".equals(action) && idParam != null) {
            notifyDAO.delete(Integer.parseInt(idParam));
            SessionUtil.setSuccess(req, "Message deleted.");
        }

        if (user.getRole() == User.Role.SUPER_ADMIN) {
            resp.sendRedirect(req.getContextPath() + "/superadmin/messages");
        } else {
            resp.sendRedirect(req.getContextPath() + "/admin/messages");
        }
    }
}
