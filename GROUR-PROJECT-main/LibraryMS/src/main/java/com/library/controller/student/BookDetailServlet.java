package com.library.controller.student;

import com.library.dao.BookDAO;
import com.library.dao.RequestDAO;
import com.library.dao.ReviewDAO;
import com.library.model.Book;
import com.library.model.User;
import com.library.utils.SessionUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;

/**
 * BookDetailServlet – shows full details of a single book.
 */
public class BookDetailServlet extends HttpServlet {

    private final BookDAO bookDAO = new BookDAO();
    private final RequestDAO requestDAO = new RequestDAO();
    private final ReviewDAO reviewDAO = new ReviewDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        User user = SessionUtil.getLoggedInUser(req);
        String idStr = req.getParameter("id");

        if (idStr == null || idStr.isBlank()) {
            resp.sendRedirect(req.getContextPath() + "/student/books");
            return;
        }

        int bookId = Integer.parseInt(idStr);
        Book book = bookDAO.findById(bookId);

        if (book == null) {
            resp.sendRedirect(req.getContextPath() + "/student/books");
            return;
        }

        req.setAttribute("book", book);
        req.setAttribute("hasPending", requestDAO.hasPendingRequest(user.getId(), bookId));
        
        // Inject Review Data
        req.setAttribute("avgRating", reviewDAO.getAverageRating(bookId));
        req.setAttribute("reviews", reviewDAO.getReviewsByBookId(bookId));
        req.setAttribute("hasReviewed", reviewDAO.hasUserReviewed(bookId, user.getId()));

        req.getRequestDispatcher("/WEB-INF/views/student/book-detail.jsp").forward(req, resp);
    }
}
