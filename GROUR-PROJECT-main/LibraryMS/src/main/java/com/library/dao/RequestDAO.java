package com.library.dao;

import com.library.model.BookRequest;
import com.library.utils.DBConnection;

import java.sql.*;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;
import java.util.logging.Level;
import java.util.logging.Logger;

/**
 * RequestDAO – all DB operations for the `requests` table.
 */
public class RequestDAO {

    private static final Logger LOGGER = Logger.getLogger(RequestDAO.class.getName());

    /** Insert a new PENDING request. Returns generated id or -1. */
    public int insert(int userId, int bookId) {
        // Prevent duplicate pending requests
        if (hasPendingRequest(userId, bookId)) return -2;

        String sql = "INSERT INTO requests (user_id, book_id, status) VALUES (?, ?, 'PENDING')";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {

            ps.setInt(1, userId);
            ps.setInt(2, bookId);
            ps.executeUpdate();
            try (ResultSet keys = ps.getGeneratedKeys()) {
                if (keys.next()) return keys.getInt(1);
            }
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Error inserting request", e);
        }
        return -1;
    }

    public boolean hasPendingRequest(int userId, int bookId) {
        String sql = "SELECT id FROM requests WHERE user_id=? AND book_id=? AND status='PENDING'";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ps.setInt(2, bookId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Error checking pending request", e);
        }
        return false;
    }

    public BookRequest findById(int id) {
        String sql = getJoinedSql() + " WHERE r.id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapRow(rs);
            }
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Error finding request: " + id, e);
        }
        return null;
    }

    /** All requests for a student. */
    public List<BookRequest> findByUser(int userId) {
        List<BookRequest> list = new ArrayList<>();
        String sql = getJoinedSql() + " WHERE r.user_id = ? ORDER BY r.request_date DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) list.add(mapRow(rs));
            }
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Error finding requests by user", e);
        }
        return list;
    }

    /** All PENDING requests (for admin panel). */
    public List<BookRequest> findPending() {
        return findByStatus(BookRequest.Status.PENDING);
    }

    public List<BookRequest> findByStatus(BookRequest.Status status) {
        List<BookRequest> list = new ArrayList<>();
        String sql = getJoinedSql() + " WHERE r.status = ? ORDER BY r.request_date DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, status.name());
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) list.add(mapRow(rs));
            }
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Error finding requests by status", e);
        }
        return list;
    }

    public List<BookRequest> findAll() {
        List<BookRequest> list = new ArrayList<>();
        String sql = getJoinedSql() + " ORDER BY r.request_date DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) list.add(mapRow(rs));
            }
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Error fetching all requests", e);
        }
        return list;
    }

    public boolean updateStatus(int requestId, BookRequest.Status status, String remarks) {
        String sql = "UPDATE requests SET status=?, remarks=? WHERE id=?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, status.name());
            ps.setString(2, remarks);
            ps.setInt(3, requestId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Error updating request status", e);
        }
        return false;
    }

    public int countPending() {
        String sql = "SELECT COUNT(*) FROM requests WHERE status='PENDING'";
        try (Connection conn = DBConnection.getConnection();
             Statement st = conn.createStatement();
             ResultSet rs = st.executeQuery(sql)) {
            if (rs.next()) return rs.getInt(1);
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Error counting pending requests", e);
        }
        return 0;
    }

    public boolean delete(int id) {
        String sql = "DELETE FROM requests WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Error deleting request", e);
        }
        return false;
    }

    // ── Helpers ───────────────────────────────────────────────

    private String getJoinedSql() {
        return "SELECT r.*, u.name AS user_name, u.email AS user_email, " +
               "b.title AS book_title, b.author AS book_author " +
               "FROM requests r " +
               "JOIN users u ON r.user_id = u.id " +
               "JOIN books b ON r.book_id = b.id ";
    }

    private BookRequest mapRow(ResultSet rs) throws SQLException {
        BookRequest req = new BookRequest();
        req.setId(rs.getInt("id"));
        req.setUserId(rs.getInt("user_id"));
        req.setBookId(rs.getInt("book_id"));
        req.setStatus(BookRequest.Status.valueOf(rs.getString("status")));
        req.setRemarks(rs.getString("remarks"));
        req.setUserName(rs.getString("user_name"));
        req.setUserEmail(rs.getString("user_email"));
        req.setBookTitle(rs.getString("book_title"));
        req.setBookAuthor(rs.getString("book_author"));
        Timestamp ts = rs.getTimestamp("request_date");
        if (ts != null) req.setRequestDate(ts.toLocalDateTime());
        return req;
    }
}
