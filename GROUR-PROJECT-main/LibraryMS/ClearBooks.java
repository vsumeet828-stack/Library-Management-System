import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.Statement;

public class ClearBooks {
    public static void main(String[] args) {
        String url = "jdbc:mysql://localhost:3306/library_ms?useSSL=false&serverTimezone=UTC&allowPublicKeyRetrieval=true";
        String user = "root";
        String password = "28224900";
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            Connection conn = DriverManager.getConnection(url, user, password);
            Statement stmt = conn.createStatement();

            // Delete dependent records first, ignore errors if tables don't exist
            try { stmt.executeUpdate("DELETE FROM issued_books"); } catch (Exception e) {}
            try { stmt.executeUpdate("DELETE FROM requests"); } catch (Exception e) {}
            try { stmt.executeUpdate("DELETE FROM reviews"); } catch (Exception e) {}

            // Now delete all books
            int booksDeleted = stmt.executeUpdate("DELETE FROM books");
            System.out.println("Deleted " + booksDeleted + " books successfully!");
            System.out.println("Library is now empty. Add fresh books via Admin panel.");

            conn.close();
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}
