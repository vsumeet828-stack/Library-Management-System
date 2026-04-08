package com.library.controller.student;

import com.library.dao.AcquisitionRequestDAO;
import com.library.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;

@WebServlet("/student/acquisition-request")
public class AcquisitionRequestServlet extends HttpServlet {

    private AcquisitionRequestDAO dao;

    @Override
    public void init() {
        dao = new AcquisitionRequestDAO();
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("loggedInUser") : null;
        if (user == null || user.getRole() != User.Role.STUDENT) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }
        
        // Pass any previous requests so they can see their history on the same page
        req.setAttribute("myAcquisitions", dao.getRequestsByUser(user.getId()));
        
        req.getRequestDispatcher("/WEB-INF/views/student/acquisition-request.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("loggedInUser") : null;
        if (user == null || user.getRole() != User.Role.STUDENT) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        String title = req.getParameter("title");
        String author = req.getParameter("author");
        String reason = req.getParameter("reason");
        String action = req.getParameter("action");
        String idParam = req.getParameter("id");

        if ("delete".equals(action) && idParam != null) {
            if (dao.delete(Integer.parseInt(idParam))) {
                session.setAttribute("toastSuccess", "Acquisition request deleted.");
            } else {
                session.setAttribute("toastError", "Failed to delete request.");
            }
            resp.sendRedirect(req.getContextPath() + "/student/acquisition-request");
            return;
        }

        if (title == null || title.trim().isEmpty()) {
            session.setAttribute("toastError", "Title is required.");
            resp.sendRedirect(req.getContextPath() + "/student/dashboard");
            return;
        }

        String safeAuthor = author != null ? author.trim() : "";
        String safeReason = reason != null ? reason.trim() : "";

        if (dao.hasPendingRequest(user.getId(), title.trim(), safeAuthor)) {
            session.setAttribute("toastError", "You already have a pending request for this book.");
            resp.sendRedirect(req.getContextPath() + "/student/dashboard");
            return;
        }

        boolean success = dao.createRequest(user.getId(), title.trim(), safeAuthor, safeReason);
        if (success) {
            session.setAttribute("toastSuccess", "Your book request has been submitted!");
            
            // Notify ADMIN and SUPER_ADMIN users
            com.library.dao.UserDAO userDAO = new com.library.dao.UserDAO();
            com.library.dao.NotificationDAO notifyDAO = new com.library.dao.NotificationDAO();
            
            java.util.List<User> admins = userDAO.findByRole(User.Role.ADMIN);
            java.util.List<User> superAdmins = userDAO.findByRole(User.Role.SUPER_ADMIN);
            
            String msgTitle = "New Book Request";
            String msgBody = "Student " + user.getName() + " requested the book: " + title.trim();
            
            for (User admin : admins) {
                notifyDAO.notify(admin.getId(), msgTitle, msgBody, com.library.model.Notification.Type.INFO);
            }
            for (User superAdmin : superAdmins) {
                notifyDAO.notify(superAdmin.getId(), msgTitle, msgBody, com.library.model.Notification.Type.INFO);
            }
            
        } else {
            session.setAttribute("toastError", "Failed to submit request. Please try again.");
        }
        resp.sendRedirect(req.getContextPath() + "/student/dashboard");
    }
}
