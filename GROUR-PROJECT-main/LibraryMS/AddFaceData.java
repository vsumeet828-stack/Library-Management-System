import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.Statement;

public class AddFaceData {
    public static void main(String[] args) {
        String url = "jdbc:mysql://localhost:3306/library_ms?useSSL=false&serverTimezone=UTC&allowPublicKeyRetrieval=true";
        String user = "root";
        String password = "28224900";
        try {
            Connection conn = DriverManager.getConnection(url, user, password);
            Statement stmt = conn.createStatement();
            stmt.executeUpdate("ALTER TABLE users ADD COLUMN face_data TEXT");
            System.out.println("Column face_data added successfully!");
            stmt.close();
            conn.close();
        } catch (Exception e) {
            System.err.println("Error adding column (maybe it already exists?): " + e.getMessage());
        }
    }
}
