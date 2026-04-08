package com.library.controller.student;

import com.library.dao.NotificationDAO;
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

public class MessageAdminServlet extends HttpServlet {

    private final UserDAO userDAO = new UserDAO();
    private final NotificationDAO notificationDAO = new NotificationDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        User student = SessionUtil.getLoggedInUser(req);
        if (student == null || student.getRole() != User.Role.STUDENT) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }
        req.getRequestDispatcher("/WEB-INF/views/student/message-admin.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        User student = SessionUtil.getLoggedInUser(req);
        if (student == null || student.getRole() != User.Role.STUDENT) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        String message = req.getParameter("message");
        if (message == null || message.trim().isEmpty()) {
            req.getSession().setAttribute("errorMessage", "Message cannot be empty.");
            resp.sendRedirect(req.getContextPath() + "/student/message-admin");
            return;
        }

        // Fetch all ADMINs
        List<User> admins = userDAO.findByRole(User.Role.ADMIN);
        // Fetch all SUPER_ADMINs
        List<User> superAdmins = userDAO.findByRole(User.Role.SUPER_ADMIN);

        String title = "Message from Student: " + student.getName();
        String fullMessage = "Student email: " + student.getEmail() + "\n\nIssue:\n" + message;

        int sentTo = 0;
        for (User admin : admins) {
            notificationDAO.notify(admin.getId(), title, fullMessage, Notification.Type.WARNING);
            sentTo++;
        }
        for (User superAdmin : superAdmins) {
            notificationDAO.notify(superAdmin.getId(), title, fullMessage, Notification.Type.WARNING);
            sentTo++;
        }

        if (sentTo > 0) {
            req.getSession().setAttribute("successMessage", "Your message was successfully sent to the administration.");
        } else {
            req.getSession().setAttribute("errorMessage", "Could not find any administrators to receive your message.");
        }

        resp.sendRedirect(req.getContextPath() + "/student/message-admin");
    }
}
