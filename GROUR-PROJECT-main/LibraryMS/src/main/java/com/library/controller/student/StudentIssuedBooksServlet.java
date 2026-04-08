package com.library.controller.student;

import com.library.dao.IssuedBookDAO;
import com.library.model.User;
import com.library.utils.SessionUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;

/**
 * StudentIssuedBooksServlet – shows currently issued books with fine info.
 */
public class StudentIssuedBooksServlet extends HttpServlet {

    private final IssuedBookDAO issuedDAO = new IssuedBookDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        User user = SessionUtil.getLoggedInUser(req);
        issuedDAO.updateOverdueStatuses();
        req.setAttribute("issuedBooks", issuedDAO.findActiveByUser(user.getId()));
        req.getRequestDispatcher("/WEB-INF/views/student/issued.jsp").forward(req, resp);
    }
}
