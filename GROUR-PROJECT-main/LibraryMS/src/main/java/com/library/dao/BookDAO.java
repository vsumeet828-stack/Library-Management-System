package com.library.dao;

import com.library.model.Book;
import com.library.utils.DBConnection;

import java.sql.*;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;
import java.util.logging.Level;
import java.util.logging.Logger;

/**
 * BookDAO – all DB operations for the `books` table.
 */
public class BookDAO {

    private static final Logger LOGGER = Logger.getLogger(BookDAO.class.getName());

    // ── Retrieval ─────────────────────────────────────────────

    public List<Book> findAll() {
        return findAll(0, Integer.MAX_VALUE);
    }

    /** Paginated list of all books. */
    public List<Book> findAll(int offset, int limit) {
        List<Book> list = new ArrayList<>();
        String sql = "SELECT * FROM books ORDER BY title LIMIT ? OFFSET ?";
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, limit);
            ps.setInt(2, offset);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next())
                    list.add(mapRow(rs));
            }
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Error fetching all books", e);
        }
        return list;
    }

    public Book findById(int id) {
        String sql = "SELECT * FROM books WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next())
                    return mapRow(rs);
            }
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Error finding book: " + id, e);
        }
        return null;
    }

    /**
     * Smart keyword search across title, author, category, description.
     * Supports partial / keyword matching.
     */
    public List<Book> search(String keyword) {
        List<Book> list = new ArrayList<>();
        String sql = "SELECT * FROM books WHERE " +
                "title LIKE ? OR author LIKE ? OR category LIKE ? " +
                "OR description LIKE ? OR isbn LIKE ? " +
                "ORDER BY title";
        String kw = "%" + keyword + "%";
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql)) {

            for (int i = 1; i <= 5; i++)
                ps.setString(i, kw);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next())
                    list.add(mapRow(rs));
            }
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Error searching books: " + keyword, e);
        }
        return list;
    }

    /** Filter by exact category. */
    public List<Book> findByCategory(String category) {
        List<Book> list = new ArrayList<>();
        String sql = "SELECT * FROM books WHERE category = ? ORDER BY title";
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, category);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next())
                    list.add(mapRow(rs));
            }
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Error filtering by category", e);
        }
        return list;
    }

    /** All distinct categories (for filter dropdowns). */
    public List<String> findAllCategories() {
        List<String> cats = new ArrayList<>();
        String sql = "SELECT DISTINCT category FROM books ORDER BY category";
        try (Connection conn = DBConnection.getConnection();
                Statement st = conn.createStatement();
                ResultSet rs = st.executeQuery(sql)) {
            while (rs.next())
                cats.add(rs.getString(1));
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Error fetching categories", e);
        }
        return cats;
    }

    // ── Mutation ──────────────────────────────────────────────

    public int insert(Book book) {
        String sql = "INSERT INTO books (title, author, isbn, category, publisher, " +
                "published_year, description, cover_image, total_qty, available_qty) " +
                "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {

            ps.setString(1, book.getTitle());
            ps.setString(2, book.getAuthor());
            ps.setString(3, book.getIsbn());
            ps.setString(4, book.getCategory());
            ps.setString(5, book.getPublisher());
            ps.setInt(6, book.getPublishedYear());
            ps.setString(7, book.getDescription());
            ps.setString(8, book.getCoverImage() != null ? book.getCoverImage() : "book_default.png");
            ps.setInt(9, book.getTotalQty());
            ps.setInt(10, book.getTotalQty()); // available = total on insert
            ps.executeUpdate();
            try (ResultSet keys = ps.getGeneratedKeys()) {
                if (keys.next())
                    return keys.getInt(1);
            }
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Error inserting book", e);
        }
        return -1;
    }

    public boolean update(Book book) {
        String sql = "UPDATE books SET title=?, author=?, isbn=?, category=?, publisher=?, " +
                "published_year=?, description=?, cover_image=?, " +
                "available_qty = GREATEST(0, available_qty + (? - total_qty)), " +
                "total_qty=? WHERE id=?";
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, book.getTitle());
            ps.setString(2, book.getAuthor());
            ps.setString(3, book.getIsbn());
            ps.setString(4, book.getCategory());
            ps.setString(5, book.getPublisher());
            ps.setInt(6, book.getPublishedYear());
            ps.setString(7, book.getDescription());
            ps.setString(8, book.getCoverImage() != null ? book.getCoverImage() : "book_default.png");
            ps.setInt(9, book.getTotalQty());
            ps.setInt(10, book.getTotalQty());
            ps.setInt(11, book.getId());
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Error updating book: " + book.getId(), e);
        }
        return false;
    }

    public boolean updateCoverImage(int bookId, String filename) {
        String sql = "UPDATE books SET cover_image = ? WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, filename);
            ps.setInt(2, bookId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Error updating cover image", e);
        }
        return false;
    }

    public boolean delete(int id) {
        String sql = "DELETE FROM books WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Error deleting book: " + id, e);
        }
        return false;
    }

    /** Decrement available_qty by 1 (when issuing). */
    public boolean decrementAvailable(int bookId) {
        String sql = "UPDATE books SET available_qty = available_qty - 1 " +
                "WHERE id = ? AND available_qty > 0";
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, bookId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Error decrementing available_qty", e);
        }
        return false;
    }

    /** Increment available_qty by 1 (when returning). */
    public boolean incrementAvailable(int bookId) {
        String sql = "UPDATE books SET available_qty = available_qty + 1 " +
                "WHERE id = ? AND available_qty < total_qty";
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, bookId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Error incrementing available_qty", e);
        }
        return false;
    }

    // ── Analytics ─────────────────────────────────────────────

    public int countAll() {
        return countSingle("SELECT COUNT(*) FROM books");
    }

    public int countAvailable() {
        return countSingle("SELECT COUNT(*) FROM books WHERE available_qty > 0");
    }

    /**
     * Most borrowed books (AI analytics).
     */
    public List<Book> findMostBorrowed(int limit) {
        List<Book> list = new ArrayList<>();
        String sql = "SELECT b.*, COUNT(ib.id) AS borrow_count " +
                "FROM books b LEFT JOIN issued_books ib ON b.id = ib.book_id " +
                "GROUP BY b.id ORDER BY borrow_count DESC LIMIT ?";
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, limit);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next())
                    list.add(mapRow(rs));
            }
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Error finding most borrowed", e);
        }
        return list;
    }

    /**
     * AI Recommendation: books in the same category as student's borrow history,
     * that they haven't read yet.
     */
    public List<Book> recommend(int userId, int limit) {
        List<Book> list = new ArrayList<>();
        String sql = "SELECT b.* FROM books b " +
                "WHERE b.available_qty > 0 " +
                "AND b.category IN (" +
                "  SELECT DISTINCT bk.category FROM issued_books ib " +
                "  JOIN books bk ON ib.book_id = bk.id WHERE ib.user_id = ?" +
                ") " +
                "AND b.id NOT IN (" +
                "  SELECT book_id FROM issued_books WHERE user_id = ?" +
                ") " +
                "ORDER BY b.available_qty DESC LIMIT ?";
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ps.setInt(2, userId);
            ps.setInt(3, limit);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next())
                    list.add(mapRow(rs));
            }
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Error getting recommendations", e);
        }
        return list;
    }

    // ── Helpers ───────────────────────────────────────────────

    private int countSingle(String sql) {
        try (Connection conn = DBConnection.getConnection();
                Statement st = conn.createStatement();
                ResultSet rs = st.executeQuery(sql)) {
            if (rs.next())
                return rs.getInt(1);
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Error running count query", e);
        }
        return 0;
    }

    private Book mapRow(ResultSet rs) throws SQLException {
        Book b = new Book();
        b.setId(rs.getInt("id"));
        b.setTitle(rs.getString("title"));
        b.setAuthor(rs.getString("author"));
        b.setIsbn(rs.getString("isbn"));
        b.setCategory(rs.getString("category"));
        b.setPublisher(rs.getString("publisher"));
        b.setPublishedYear(rs.getInt("published_year"));
        b.setDescription(rs.getString("description"));
        b.setCoverImage(rs.getString("cover_image"));
        b.setTotalQty(rs.getInt("total_qty"));
        b.setAvailableQty(rs.getInt("available_qty"));
        Timestamp ca = rs.getTimestamp("created_at");
        if (ca != null)
            b.setCreatedAt(ca.toLocalDateTime());
        Timestamp ua = rs.getTimestamp("updated_at");
        if (ua != null)
            b.setUpdatedAt(ua.toLocalDateTime());
        return b;
    }
}
