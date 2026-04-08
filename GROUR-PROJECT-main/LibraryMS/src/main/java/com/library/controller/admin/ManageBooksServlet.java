package com.library.controller.admin;

import com.library.dao.BookDAO;
import com.library.dao.SystemLogDAO;
import com.library.model.Book;
import com.library.model.User;
import com.library.utils.SessionUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.Part;

import java.io.File;
import java.io.IOException;
import java.nio.file.Paths;
import java.util.UUID;

/**
 * ManageBooksServlet – list, add, edit, delete books + cover upload.
 */
public class ManageBooksServlet extends HttpServlet {

    private final BookDAO      bookDAO = new BookDAO();
    private final SystemLogDAO logDAO  = new SystemLogDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String action = req.getParameter("action");
        String ctx    = req.getContextPath();

        if ("edit".equals(action)) {
            int id   = Integer.parseInt(req.getParameter("id"));
            Book book = bookDAO.findById(id);
            if (book == null) { resp.sendRedirect(ctx + "/admin/books"); return; }
            req.setAttribute("book", book);
            req.setAttribute("categories", bookDAO.findAllCategories());
            req.getRequestDispatcher("/WEB-INF/views/admin/book-form.jsp").forward(req, resp);

        } else if ("add".equals(action)) {
            req.setAttribute("categories", bookDAO.findAllCategories());
            req.getRequestDispatcher("/WEB-INF/views/admin/book-form.jsp").forward(req, resp);

        } else if ("delete".equals(action)) {
            int id = Integer.parseInt(req.getParameter("id"));
            bookDAO.delete(id);
            SessionUtil.setSuccess(req, "Book deleted successfully.");
            resp.sendRedirect(ctx + "/admin/books");

        } else {
            // Default: list all with optional search
            String keyword = req.getParameter("q");
            if (keyword != null && !keyword.isBlank()) {
                req.setAttribute("books", bookDAO.search(keyword.trim()));
                req.setAttribute("keyword", keyword);
            } else {
                req.setAttribute("books", bookDAO.findAll());
            }
            req.setAttribute("categories", bookDAO.findAllCategories());
            SessionUtil.clearMessages(req);
            req.getRequestDispatcher("/WEB-INF/views/admin/books.jsp").forward(req, resp);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        User admin  = SessionUtil.getLoggedInUser(req);
        String ctx  = req.getContextPath();
        String idStr = req.getParameter("id");
        boolean isEdit = (idStr != null && !idStr.isBlank());

        Book book = isEdit ? bookDAO.findById(Integer.parseInt(idStr)) : new Book();
        if (book == null) { resp.sendRedirect(ctx + "/admin/books"); return; }

        book.setTitle(req.getParameter("title"));
        book.setAuthor(req.getParameter("author"));
        String isbn = req.getParameter("isbn");
        if (isbn == null || isbn.trim().isEmpty()) {
            isbn = "UNKNOWN-" + java.util.UUID.randomUUID().toString().substring(0, 8);
        }
        book.setIsbn(isbn);
        book.setCategory(req.getParameter("category"));
        book.setPublisher(req.getParameter("publisher"));
        String yearStr = req.getParameter("publishedYear");
        if (yearStr != null && yearStr.matches("\\d+")) {
            book.setPublishedYear(Integer.parseInt(yearStr));
        }
        book.setDescription(req.getParameter("description"));
        String qtyStr = req.getParameter("totalQty");
        if (qtyStr != null && qtyStr.matches("\\d+")) {
            book.setTotalQty(Integer.parseInt(qtyStr));
        }

        // Handle cover image upload or URL
        try {
            Part filePart = req.getPart("coverImage");
            if (filePart != null && filePart.getSize() > 0) {
                String fileName = saveUploadedFile(req, filePart);
                book.setCoverImage(fileName);
            } else {
                String coverUrl = req.getParameter("coverImageUrl");
                if (coverUrl != null && !coverUrl.isBlank()) {
                    book.setCoverImage(coverUrl);
                }
            }
        } catch (Exception e) {
            // No file uploaded – keep existing
        }

        boolean ok;
        if (isEdit) {
            ok = bookDAO.update(book);
            logDAO.log(req, admin.getId(), "BOOK_UPDATED", "Updated book: " + book.getTitle());
        } else {
            int newId = bookDAO.insert(book);
            ok = newId > 0;
            logDAO.log(req, admin.getId(), "BOOK_ADDED", "Added book: " + book.getTitle());
        }

        if (ok) {
            SessionUtil.setSuccess(req, isEdit ? "Book updated!" : "Book added!");
        } else {
            SessionUtil.setError(req, "Operation failed. Please check for duplicate ISBN.");
        }
        resp.sendRedirect(ctx + "/admin/books");
    }

    /**
     * Save a multipart file to /uploads/covers/ and return the filename.
     */
    private String saveUploadedFile(HttpServletRequest req, Part part) throws IOException {
        String appPath   = req.getServletContext().getRealPath("");
        String uploadDir = appPath + File.separator + "uploads" + File.separator + "covers";
        new File(uploadDir).mkdirs();

        // Sanitise original filename
        String original = Paths.get(part.getSubmittedFileName()).getFileName().toString();
        String ext = original.contains(".")
                ? original.substring(original.lastIndexOf('.'))
                : ".jpg";
        String uniqueName = UUID.randomUUID().toString() + ext;

        part.write(uploadDir + File.separator + uniqueName);
        return uniqueName;
    }
}
