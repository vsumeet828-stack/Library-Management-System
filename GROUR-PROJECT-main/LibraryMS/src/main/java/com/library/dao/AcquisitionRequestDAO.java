package com.library.dao;

import com.library.model.AcquisitionRequest;
import com.library.utils.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class AcquisitionRequestDAO {

    public boolean hasPendingRequest(int userId, String title, String author) {
        String query = "SELECT COUNT(*) FROM acquisition_requests WHERE user_id = ? AND title = ? AND author = ? AND status = 'PENDING'";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            stmt.setInt(1, userId);
            stmt.setString(2, title);
            stmt.setString(3, author != null ? author : "");
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1) > 0;
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    public boolean createRequest(int userId, String title, String author, String reason) {
        String query = "INSERT INTO acquisition_requests (user_id, title, author, reason, status) VALUES (?, ?, ?, ?, 'PENDING')";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            stmt.setInt(1, userId);
            stmt.setString(2, title);
            stmt.setString(3, author);
            stmt.setString(4, reason);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    public List<AcquisitionRequest> getAllRequests() {
        List<AcquisitionRequest> list = new ArrayList<>();
        String query = "SELECT a.*, u.name AS full_name FROM acquisition_requests a JOIN users u ON a.user_id = u.id ORDER BY a.created_at DESC";
        try (Connection conn = DBConnection.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(query)) {
            while (rs.next()) {
                list.add(mapRow(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public List<AcquisitionRequest> getRequestsByUser(int userId) {
        List<AcquisitionRequest> list = new ArrayList<>();
        String query = "SELECT a.*, u.name AS full_name FROM acquisition_requests a JOIN users u ON a.user_id = u.id WHERE a.user_id = ? ORDER BY a.created_at DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            stmt.setInt(1, userId);
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRow(rs));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public boolean updateStatus(int reqId, String status) {
        String query = "UPDATE acquisition_requests SET status = ? WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            stmt.setString(1, status);
            stmt.setInt(2, reqId);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    public boolean delete(int id) {
        String query = "DELETE FROM acquisition_requests WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            stmt.setInt(1, id);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    private AcquisitionRequest mapRow(ResultSet rs) throws SQLException {
        AcquisitionRequest req = new AcquisitionRequest();
        req.setId(rs.getInt("id"));
        req.setUserId(rs.getInt("user_id"));
        req.setTitle(rs.getString("title"));
        req.setAuthor(rs.getString("author"));
        req.setReason(rs.getString("reason"));
        req.setStatus(rs.getString("status"));
        
        Timestamp ts = rs.getTimestamp("created_at");
        if (ts != null) {
            req.setCreatedAt(ts.toLocalDateTime());
        }
        
        try {
            req.setUserName(rs.getString("full_name"));
        } catch (SQLException ignored) {}
        
        return req;
    }
}
