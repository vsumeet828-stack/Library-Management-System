import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.Statement;

public class CreateTable {
    public static void main(String[] args) {
        String url = "jdbc:mysql://localhost:3306/library_ms?useSSL=false&serverTimezone=UTC&allowPublicKeyRetrieval=true";
        String user = "root";
        String password = "28224900";
        try {
            Connection conn = DriverManager.getConnection(url, user, password);
            Statement stmt = conn.createStatement();
            String sql = "CREATE TABLE IF NOT EXISTS acquisition_requests (" +
                         "id INT AUTO_INCREMENT PRIMARY KEY, " +
                         "user_id INT NOT NULL, " +
                         "title VARCHAR(255) NOT NULL, " +
                         "author VARCHAR(255), " +
                         "reason TEXT, " +
                         "status ENUM('PENDING', 'APPROVED', 'REJECTED') DEFAULT 'PENDING', " +
                         "created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP, " +
                         "FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE)";
            stmt.executeUpdate(sql);
            System.out.println("acquisition_requests table created or already exists.");
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}
