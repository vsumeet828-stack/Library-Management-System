package com.library.controller;

import com.library.dao.UserDAO;
import com.library.model.User;
import com.library.utils.SessionUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;

/**
 * RegisterServlet – student self-registration.
 */
public class RegisterServlet extends HttpServlet {

    private final UserDAO userDAO = new UserDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        // Already logged in → redirect
        if (SessionUtil.getLoggedInUser(req) != null) {
            resp.sendRedirect(req.getContextPath() + "/student/dashboard");
            return;
        }
        req.getRequestDispatcher("/WEB-INF/views/shared/register.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String name     = req.getParameter("name");
        String email    = req.getParameter("email");
        String password = req.getParameter("password");
        String confirm  = req.getParameter("confirmPassword");
        String phone    = req.getParameter("phone");

        // Validation
        if (name == null || name.isBlank()) {
            forward(req, resp, "Name is required.", name, email, phone); return;
        }
        if (email == null || !email.matches("^[\\w.+\\-]+@[\\w\\-]+(\\.[\\w\\-]+)+$")) {
            forward(req, resp, "Please enter a valid email.", name, email, phone); return;
        }
        if (password == null || password.length() < 6) {
            forward(req, resp, "Password must be at least 6 characters.", name, email, phone); return;
        }
        if (!password.equals(confirm)) {
            forward(req, resp, "Passwords do not match.", name, email, phone); return;
        }
        if (userDAO.emailExists(email.trim())) {
            forward(req, resp, "Email is already registered.", name, email, phone); return;
        }

        User newUser = new User(name.trim(), email.trim(), password, User.Role.STUDENT);
        newUser.setPhone(phone);

        int id = userDAO.insert(newUser);
        if (id > 0) {
            req.setAttribute("success", "Registration successful! Please login.");
            req.getRequestDispatcher("/WEB-INF/views/shared/login.jsp").forward(req, resp);
        } else {
            forward(req, resp, "Registration failed. Please try again.", name, email, phone);
        }
    }

    private void forward(HttpServletRequest req, HttpServletResponse resp,
                         String error, String name, String email, String phone)
            throws ServletException, IOException {
        req.setAttribute("error", error);
        req.setAttribute("nameValue",  name);
        req.setAttribute("emailValue", email);
        req.setAttribute("phoneValue", phone);
        req.getRequestDispatcher("/WEB-INF/views/shared/register.jsp").forward(req, resp);
    }
}
