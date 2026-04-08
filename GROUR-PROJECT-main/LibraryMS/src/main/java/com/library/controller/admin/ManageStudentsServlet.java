package com.library.controller.admin;

import com.library.dao.UserDAO;
import com.library.model.User;
import com.library.utils.SessionUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;

/**
 * ManageStudentsServlet – list, add, edit, toggle-active, delete students.
 */
public class ManageStudentsServlet extends HttpServlet {

    private final UserDAO userDAO = new UserDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String action = req.getParameter("action");
        String ctx    = req.getContextPath();

        if ("edit".equals(action)) {
            int id = Integer.parseInt(req.getParameter("id"));
            req.setAttribute("student", userDAO.findById(id));
            req.getRequestDispatcher("/WEB-INF/views/admin/student-form.jsp").forward(req, resp);

        } else if ("add".equals(action)) {
            req.getRequestDispatcher("/WEB-INF/views/admin/student-form.jsp").forward(req, resp);

        } else if ("delete".equals(action)) {
            userDAO.delete(Integer.parseInt(req.getParameter("id")));
            SessionUtil.setSuccess(req, "Student deleted.");
            resp.sendRedirect(ctx + "/admin/students");

        } else if ("toggle".equals(action)) {
            userDAO.toggleActive(Integer.parseInt(req.getParameter("id")));
            SessionUtil.setSuccess(req, "Student status updated.");
            resp.sendRedirect(ctx + "/admin/students");

        } else {
            String keyword = req.getParameter("q");
            if (keyword != null && !keyword.isBlank()) {
                req.setAttribute("students", userDAO.searchStudents(keyword.trim()));
                req.setAttribute("keyword", keyword);
            } else {
                req.setAttribute("students", userDAO.findAllStudents());
            }
            SessionUtil.clearMessages(req);
            req.getRequestDispatcher("/WEB-INF/views/admin/students.jsp").forward(req, resp);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String idStr  = req.getParameter("id");
        boolean isEdit = (idStr != null && !idStr.isBlank());
        String ctx    = req.getContextPath();

        String name    = req.getParameter("name");
        String email   = req.getParameter("email");
        String phone   = req.getParameter("phone");
        String address = req.getParameter("address");

        if (isEdit) {
            User student = userDAO.findById(Integer.parseInt(idStr));
            if (student == null) { resp.sendRedirect(ctx + "/admin/students"); return; }
            student.setName(name);
            student.setEmail(email);
            student.setPhone(phone);
            student.setAddress(address);
            userDAO.update(student);
            SessionUtil.setSuccess(req, "Student updated.");
        } else {
            // Admin manually adding a student
            if (userDAO.emailExists(email)) {
                SessionUtil.setError(req, "Email already exists.");
                resp.sendRedirect(ctx + "/admin/students?action=add");
                return;
            }
            String password = req.getParameter("password");
            User newStudent = new User(name, email, password, User.Role.STUDENT);
            newStudent.setPhone(phone);
            newStudent.setAddress(address);
            userDAO.insert(newStudent);
            SessionUtil.setSuccess(req, "Student added.");
        }
        resp.sendRedirect(ctx + "/admin/students");
    }
}
