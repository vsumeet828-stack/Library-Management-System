package com.library.dao;

import com.library.utils.DBConnection;
import jakarta.servlet.http.HttpServletRequest;

import java.sql.*;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.logging.Level;
import java.util.logging.Logger;

/**
 * SystemLogDAO – writes and reads from `system_logs`.
 */
public class SystemLogDAO {

    private static final Logger LOGGER = Logger.getLogger(SystemLogDAO.class.getName());

    public void log(Integer userId, String action, String description, String ipAddress) {
        String sql = "INSERT INTO system_logs (user_id, action, description, ip_address) " +
                     "VALUES (?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            if (userId != null) ps.setInt(1, userId); else ps.setNull(1, Types.INTEGER);
            ps.setString(2, action);
            ps.setString(3, description);
            ps.setString(4, ipAddress);
            ps.executeUpdate();
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Error writing system log", e);
        }
    }

    /** Convenience: log directly from a servlet request. */
    public void log(HttpServletRequest request, Integer userId, String action, String description) {
        String ip = request.getRemoteAddr();
        log(userId, action, description, ip);
    }

    public List<Map<String, Object>> findRecent(int limit) {
        List<Map<String, Object>> list = new ArrayList<>();
        String sql = "SELECT sl.*, u.name AS user_name " +
                     "FROM system_logs sl LEFT JOIN users u ON sl.user_id = u.id " +
                     "ORDER BY sl.created_at DESC LIMIT ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, limit);
            try (ResultSet rs = ps.executeQuery()) {
                ResultSetMetaData meta = rs.getMetaData();
                int cols = meta.getColumnCount();
                while (rs.next()) {
                    Map<String, Object> row = new LinkedHashMap<>();
                    for (int i = 1; i <= cols; i++) {
                        row.put(meta.getColumnLabel(i), rs.getObject(i));
                    }
                    list.add(row);
                }
            }
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Error fetching system logs", e);
        }
        return list;
    }

    public boolean delete(int id) {
        String sql = "DELETE FROM system_logs WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Error deleting system log", e);
        }
        return false;
    }

    public boolean deleteAll() {
        String sql = "DELETE FROM system_logs";
        try (Connection conn = DBConnection.getConnection();
             Statement stmt = conn.createStatement()) {
            return stmt.executeUpdate(sql) >= 0;
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Error clearing system logs", e);
        }
        return false;
    }
}
