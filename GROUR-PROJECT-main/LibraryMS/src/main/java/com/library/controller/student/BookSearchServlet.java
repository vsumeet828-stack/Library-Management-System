package com.library.controller.student;

import com.library.dao.BookDAO;
import com.library.model.Book;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.util.List;

/**
 * BookSearchServlet – browse & search books with pagination.
 */
public class BookSearchServlet extends HttpServlet {

    private static final int PAGE_SIZE = 12;
    private final BookDAO bookDAO = new BookDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String keyword  = req.getParameter("q");
        String category = req.getParameter("category");
        String pageStr  = req.getParameter("page");
        int page = (pageStr != null && pageStr.matches("\\d+")) ? Integer.parseInt(pageStr) : 1;
        int offset = (page - 1) * PAGE_SIZE;

        List<Book> books;
        if (keyword != null && !keyword.isBlank()) {
            books = bookDAO.search(keyword.trim());
        } else if (category != null && !category.isBlank()) {
            books = bookDAO.findByCategory(category.trim());
        } else {
            books = bookDAO.findAll(offset, PAGE_SIZE);
        }

        int totalBooks = bookDAO.countAll();
        int totalPages = (int) Math.ceil((double) totalBooks / PAGE_SIZE);

        req.setAttribute("books",      books);
        req.setAttribute("categories", bookDAO.findAllCategories());
        req.setAttribute("keyword",    keyword);
        req.setAttribute("category",   category);
        req.setAttribute("currentPage",page);
        req.setAttribute("totalPages", totalPages);

        req.getRequestDispatcher("/WEB-INF/views/student/books.jsp").forward(req, resp);
    }
}
