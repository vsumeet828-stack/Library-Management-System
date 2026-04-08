package com.library.config;

import com.library.utils.DBConnection;
import jakarta.servlet.ServletContextEvent;
import jakarta.servlet.ServletContextListener;
import jakarta.servlet.annotation.WebListener;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.SQLException;
import java.util.concurrent.Executors;
import java.util.concurrent.ScheduledExecutorService;
import java.util.concurrent.TimeUnit;
import java.util.logging.Level;
import java.util.logging.Logger;

/**
 * Runs a background scheduled task that automatically cleans up old system records.
 * The job runs every hour and deletes target records that are older than 48 hours.
 */
@WebListener
public class BackgroundCleanupJob implements ServletContextListener {

    private static final Logger LOGGER = Logger.getLogger(BackgroundCleanupJob.class.getName());
    private ScheduledExecutorService scheduler;

    @Override
    public void contextInitialized(ServletContextEvent sce) {
        scheduler = Executors.newSingleThreadScheduledExecutor();
        // Start running in 1 minute, and repeat every 1 hour
        scheduler.scheduleAtFixedRate(this::performCleanup, 1, 60, TimeUnit.MINUTES);
        LOGGER.info("Background cleanup job scheduled to run every hour.");
    }

    private void performCleanup() {
        LOGGER.info("Executing 48-hour automated data cleanup task...");
        try (Connection conn = DBConnection.getConnection()) {
            
            // 1. Delete notifications older than 48 hours
            executeSql(conn, "DELETE FROM notifications WHERE created_at < NOW() - INTERVAL 48 HOUR", "notifications");
            
            // 2. Delete system logs older than 48 hours
            executeSql(conn, "DELETE FROM system_logs WHERE created_at < NOW() - INTERVAL 48 HOUR", "system_logs");
            
            // 3. Delete processed book requests older than 48 hours
            executeSql(conn, "DELETE FROM requests WHERE status != 'PENDING' AND request_date < NOW() - INTERVAL 48 HOUR", "requests");
            
            // 4. Delete processed acquisition requests older than 48 hours
            executeSql(conn, "DELETE FROM acquisition_requests WHERE status != 'PENDING' AND created_at < NOW() - INTERVAL 48 HOUR", "acquisition_requests");
            
            // 5. Delete returned issued_books records older than 48 hours
            // Using return_date as the basis, wait 48 hours after they returned it to wipe from history
            executeSql(conn, "DELETE FROM issued_books WHERE status = 'RETURNED' AND return_date < NOW() - INTERVAL 48 HOUR", "issued_books");

        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Failed to connect to DB during background cleanup", e);
        }
    }

    private void executeSql(Connection conn, String sql, String tableName) {
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            int rowsDeleted = ps.executeUpdate();
            if (rowsDeleted > 0) {
                LOGGER.info("Auto-deleted " + rowsDeleted + " old records from " + tableName);
            }
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Failed to cleanup " + tableName, e);
        }
    }

    @Override
    public void contextDestroyed(ServletContextEvent sce) {
        if (scheduler != null) {
            scheduler.shutdownNow();
            LOGGER.info("Background cleanup job forcefully shutdown upon container exit.");
        }
    }
}
