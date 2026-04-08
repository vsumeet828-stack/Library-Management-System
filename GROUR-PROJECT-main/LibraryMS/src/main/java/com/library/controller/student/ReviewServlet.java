package com.library.controller.student;

import com.library.dao.ReviewDAO;
import com.library.model.Review;
import com.library.model.User;
import com.library.utils.SessionUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;

@WebServlet("/student/review")
public class ReviewServlet extends HttpServlet {
    private final ReviewDAO reviewDAO = new ReviewDAO();

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        User user = SessionUtil.getLoggedInUser(req);
        if (user == null || !"STUDENT".equals(user.getRole())) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        try {
            int bookId = Integer.parseInt(req.getParameter("bookId"));
            int rating = Integer.parseInt(req.getParameter("rating"));
            String comment = req.getParameter("comment");

            if (rating >= 1 && rating <= 5 && !reviewDAO.hasUserReviewed(bookId, user.getId())) {
                Review review = new Review();
                review.setBookId(bookId);
                review.setUserId(user.getId());
                review.setRating(rating);
                review.setComment(comment);
                reviewDAO.addReview(review);
            }
            resp.sendRedirect(req.getContextPath() + "/student/book-detail?id=" + bookId);
        } catch (Exception e) {
            e.printStackTrace();
            resp.sendRedirect(req.getContextPath() + "/student/books");
        }
    }
}
