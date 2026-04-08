package com.library.controller.superadmin;

import com.library.dao.SystemLogDAO;
import com.library.dao.UserDAO;
import com.library.model.User;
import com.library.utils.SessionUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;

/**
 * ManageAdminsServlet – super-admin creates and removes Admin accounts.
 */
public class ManageAdminsServlet extends HttpServlet {

    private final UserDAO userDAO = new UserDAO();
    private final SystemLogDAO logDAO = new SystemLogDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String action = req.getParameter("action");
        String ctx = req.getContextPath();

        if ("delete".equals(action)) {
            int id = Integer.parseInt(req.getParameter("id"));
            // Cannot delete yourself
            User current = SessionUtil.getLoggedInUser(req);
            if (current.getId() == id) {
                SessionUtil.setError(req, "You cannot delete your own account.");
            } else {
                userDAO.delete(id);
                logDAO.log(req, current.getId(), "ADMIN_DELETED", "Deleted admin id=" + id);
                SessionUtil.setSuccess(req, "Admin removed.");
            }
            resp.sendRedirect(ctx + "/superadmin/admins");
            return;
        }

        if ("add".equals(action)) {
            req.getRequestDispatcher("/WEB-INF/views/superadmin/admin-form.jsp").forward(req, resp);
            return;
        }

        req.setAttribute("admins", userDAO.findAllAdmins());
        SessionUtil.clearMessages(req);
        req.getRequestDispatcher("/WEB-INF/views/superadmin/admins.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String name = req.getParameter("name");
        String email = req.getParameter("email");
        String password = req.getParameter("password");
        String ctx = req.getContextPath();
        User current = SessionUtil.getLoggedInUser(req);

        if (userDAO.emailExists(email)) {
            SessionUtil.setError(req, "Email already in use.");
            resp.sendRedirect(ctx + "/superadmin/admins?action=add");
            return;
        }

        User admin = new User(name, email, password, User.Role.ADMIN);
        int id = userDAO.insert(admin);

        if (id > 0) {
            logDAO.log(req, current.getId(), "ADMIN_CREATED", "Created admin: " + email);
            SessionUtil.setSuccess(req, "Admin account created.");
        } else {
            SessionUtil.setError(req, "Failed to create admin.");
        }
        resp.sendRedirect(ctx + "/superadmin/admins");
    }
}
