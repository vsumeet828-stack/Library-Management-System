package com.library.dao;

import com.library.model.IssuedBook;
import com.library.utils.DBConnection;

import java.math.BigDecimal;
import java.sql.*;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;
import java.util.logging.Level;
import java.util.logging.Logger;

/**
 * IssuedBookDAO – all DB operations for `issued_books`.
 */
public class IssuedBookDAO {

    private static final Logger LOGGER = Logger.getLogger(IssuedBookDAO.class.getName());
    private static final int    LOAN_DAYS = 14; // 2-week loan period

    // ── Issue ─────────────────────────────────────────────────

    /**
     * Issue a book: insert into issued_books and decrement available_qty atomically.
     *
     * @return generated issued_books id, or -1 on failure
     */
    public int issue(int userId, int bookId, Integer requestId, int issuedBy) {
        String issueSql =
            "INSERT INTO issued_books (user_id, book_id, request_id, issue_date, due_date, " +
            "status, issued_by) VALUES (?, ?, ?, ?, ?, 'ISSUED', ?)";
        String decrementSql =
            "UPDATE books SET available_qty = available_qty - 1 " +
            "WHERE id = ? AND available_qty > 0";

        try (Connection conn = DBConnection.getConnection()) {
            conn.setAutoCommit(false);
            try {
                LocalDate today  = LocalDate.now();
                LocalDate dueDate = today.plusDays(LOAN_DAYS);

                // 1) Insert issue record
                int issuedId = -1;
                try (PreparedStatement ps = conn.prepareStatement(issueSql,
                        Statement.RETURN_GENERATED_KEYS)) {
                    ps.setInt(1, userId);
                    ps.setInt(2, bookId);
                    if (requestId != null) ps.setInt(3, requestId); else ps.setNull(3, Types.INTEGER);
                    ps.setDate(4, Date.valueOf(today));
                    ps.setDate(5, Date.valueOf(dueDate));
                    ps.setInt(6, issuedBy);
                    ps.executeUpdate();
                    try (ResultSet keys = ps.getGeneratedKeys()) {
                        if (keys.next()) issuedId = keys.getInt(1);
                    }
                }

                // 2) Decrement available_qty
                try (PreparedStatement ps2 = conn.prepareStatement(decrementSql)) {
                    ps2.setInt(1, bookId);
                    int rows = ps2.executeUpdate();
                    if (rows == 0) {
                        conn.rollback();
                        return -1; // Book not available
                    }
                }

                conn.commit();
                return issuedId;

            } catch (SQLException e) {
                conn.rollback();
                throw e;
            } finally {
                conn.setAutoCommit(true);
            }
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Error issuing book", e);
        }
        return -1;
    }

    // ── Return ────────────────────────────────────────────────

    /**
     * Return a book: update issued_books and increment available_qty atomically.
     * Calculates fine automatically.
     *
     * @return final fine amount, or null on failure
     */
    public BigDecimal returnBook(int issuedId) {
        String returnSql =
            "UPDATE issued_books SET return_date=?, status=?, fine_amount=? WHERE id=?";
        String incrementSql =
            "UPDATE books SET available_qty = available_qty + 1 " +
            "WHERE id = (SELECT book_id FROM issued_books WHERE id = ?)";

        IssuedBook ib = findById(issuedId);
        if (ib == null) return null;

        BigDecimal fine = ib.calculateFine();
        LocalDate today = LocalDate.now();

        try (Connection conn = DBConnection.getConnection()) {
            conn.setAutoCommit(false);
            try {
                try (PreparedStatement ps = conn.prepareStatement(returnSql)) {
                    ps.setDate(1, Date.valueOf(today));
                    ps.setString(2, "RETURNED");
                    ps.setBigDecimal(3, fine);
                    ps.setInt(4, issuedId);
                    ps.executeUpdate();
                }
                try (PreparedStatement ps2 = conn.prepareStatement(incrementSql)) {
                    ps2.setInt(1, issuedId);
                    ps2.executeUpdate();
                }
                conn.commit();
                return fine;
            } catch (SQLException e) {
                conn.rollback();
                throw e;
            } finally {
                conn.setAutoCommit(true);
            }
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Error returning book: " + issuedId, e);
        }
        return null;
    }

    // ── Queries ───────────────────────────────────────────────

    public IssuedBook findById(int id) {
        String sql = getJoinedSql() + " WHERE ib.id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapRow(rs);
            }
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Error finding issued book: " + id, e);
        }
        return null;
    }

    /** Currently issued books for a student. */
    public List<IssuedBook> findActiveByUser(int userId) {
        List<IssuedBook> list = new ArrayList<>();
        String sql = getJoinedSql() +
                     " WHERE ib.user_id = ? AND ib.status != 'RETURNED' " +
                     "ORDER BY ib.due_date";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) list.add(mapRow(rs));
            }
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Error fetching issued books by user", e);
        }
        return list;
    }

    /** All issued books (admin view). */
    public List<IssuedBook> findAll() {
        List<IssuedBook> list = new ArrayList<>();
        String sql = getJoinedSql() + " ORDER BY ib.issue_date DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) list.add(mapRow(rs));
            }
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Error fetching all issued books", e);
        }
        return list;
    }

    /** Books currently issued (not returned). */
    public List<IssuedBook> findActive() {
        List<IssuedBook> list = new ArrayList<>();
        String sql = getJoinedSql() +
                     " WHERE ib.status != 'RETURNED' ORDER BY ib.due_date";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) list.add(mapRow(rs));
            }
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Error fetching active issued books", e);
        }
        return list;
    }

    /** Update overdue statuses in bulk. */
    public void updateOverdueStatuses() {
        String sql = "UPDATE issued_books SET status='OVERDUE' " +
                     "WHERE status='ISSUED' AND due_date < CURDATE()";
        try (Connection conn = DBConnection.getConnection();
             Statement st = conn.createStatement()) {
            st.executeUpdate(sql);
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Error updating overdue statuses", e);
        }
    }

    // ── Analytics / Reports ───────────────────────────────────

    public int countActive() {
        String sql = "SELECT COUNT(*) FROM issued_books WHERE status != 'RETURNED'";
        try (Connection conn = DBConnection.getConnection();
             Statement st = conn.createStatement();
             ResultSet rs = st.executeQuery(sql)) {
            if (rs.next()) return rs.getInt(1);
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Error counting active issues", e);
        }
        return 0;
    }

    public int countOverdue() {
        String sql = "SELECT COUNT(*) FROM issued_books " +
                     "WHERE status != 'RETURNED' AND due_date < CURDATE()";
        try (Connection conn = DBConnection.getConnection();
             Statement st = conn.createStatement();
             ResultSet rs = st.executeQuery(sql)) {
            if (rs.next()) return rs.getInt(1);
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Error counting overdue books", e);
        }
        return 0;
    }

    /** Total fines collected (paid). */
    public BigDecimal totalFinesCollected() {
        String sql = "SELECT COALESCE(SUM(fine_amount), 0) FROM issued_books WHERE fine_paid = 1";
        try (Connection conn = DBConnection.getConnection();
             Statement st = conn.createStatement();
             ResultSet rs = st.executeQuery(sql)) {
            if (rs.next()) return rs.getBigDecimal(1);
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Error summing fines", e);
        }
        return BigDecimal.ZERO;
    }

    public boolean delete(int id) {
        String sql = "DELETE FROM issued_books WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Error deleting issued book", e);
        }
        return false;
    }

    // ── Helpers ───────────────────────────────────────────────

    private String getJoinedSql() {
        return "SELECT ib.*, u.name AS user_name, u.email AS user_email, " +
               "b.title AS book_title, b.author AS book_author, b.cover_image AS book_cover, " +
               "a.name AS issued_by_name " +
               "FROM issued_books ib " +
               "JOIN users u ON ib.user_id = u.id " +
               "JOIN books b ON ib.book_id = b.id " +
               "LEFT JOIN users a ON ib.issued_by = a.id ";
    }

    private IssuedBook mapRow(ResultSet rs) throws SQLException {
        IssuedBook ib = new IssuedBook();
        ib.setId(rs.getInt("id"));
        ib.setUserId(rs.getInt("user_id"));
        ib.setBookId(rs.getInt("book_id"));
        int reqId = rs.getInt("request_id");
        if (!rs.wasNull()) ib.setRequestId(reqId);
        Date issued = rs.getDate("issue_date");
        if (issued != null) ib.setIssueDate(issued.toLocalDate());
        Date due = rs.getDate("due_date");
        if (due != null) ib.setDueDate(due.toLocalDate());
        Date ret = rs.getDate("return_date");
        if (ret != null) ib.setReturnDate(ret.toLocalDate());
        ib.setFineAmount(rs.getBigDecimal("fine_amount"));
        ib.setFinePaid(rs.getBoolean("fine_paid"));
        ib.setStatus(IssuedBook.Status.valueOf(rs.getString("status")));
        ib.setIssuedBy(rs.getInt("issued_by"));
        ib.setUserName(rs.getString("user_name"));
        ib.setUserEmail(rs.getString("user_email"));
        ib.setBookTitle(rs.getString("book_title"));
        ib.setBookAuthor(rs.getString("book_author"));
        ib.setBookCover(rs.getString("book_cover"));
        ib.setIssuedByName(rs.getString("issued_by_name"));
        return ib;
    }
}
