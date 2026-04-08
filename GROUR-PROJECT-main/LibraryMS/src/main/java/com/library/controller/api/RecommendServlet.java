package com.library.controller.api;

import com.library.dao.BookDAO;
import com.library.model.Book;
import com.library.model.User;
import com.library.utils.SessionUtil;
import com.google.gson.Gson;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.util.List;

/**
 * RecommendServlet – returns JSON list of AI-recommended books for the current student.
 */
public class RecommendServlet extends HttpServlet {

    private final BookDAO bookDAO = new BookDAO();
    private final Gson    gson    = new Gson();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        resp.setContentType("application/json;charset=UTF-8");
        resp.setHeader("Cache-Control", "no-cache");

        User user = SessionUtil.getLoggedInUser(req);
        if (user == null) {
            resp.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
            resp.getWriter().write("{\"error\":\"not authenticated\"}");
            return;
        }

        int limit = 6;
        String limitParam = req.getParameter("limit");
        if (limitParam != null && limitParam.matches("\\d+")) {
            limit = Integer.parseInt(limitParam);
        }

        List<Book> recommended = bookDAO.recommend(user.getId(), limit);

        // If no personal history yet, fall back to most-borrowed
        if (recommended.isEmpty()) {
            recommended = bookDAO.findMostBorrowed(limit);
        }

        resp.getWriter().write(gson.toJson(recommended));
    }
}
