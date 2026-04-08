import com.library.utils.PasswordUtil;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;

public class ResetPasswords {
    public static void main(String[] args) {
        String url = "jdbc:mysql://localhost:3306/library_ms?useSSL=false&serverTimezone=UTC&allowPublicKeyRetrieval=true";
        String user = "root";
        String dbpassword = "28224900";
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            Connection conn = DriverManager.getConnection(url, user, dbpassword);

            String superAdminHash = PasswordUtil.hash("SuperAdmin@123");
            String adminHash = PasswordUtil.hash("Admin@123");

            PreparedStatement stmt1 = conn.prepareStatement("UPDATE users SET password = ? WHERE email = 'superadmin@library.com'");
            stmt1.setString(1, superAdminHash);
            int suUpdated = stmt1.executeUpdate();

            PreparedStatement stmt2 = conn.prepareStatement("UPDATE users SET password = ? WHERE email = 'admin@library.com'");
            stmt2.setString(1, adminHash);
            int adUpdated = stmt2.executeUpdate();

            System.out.println("SuperAdmin reset: " + suUpdated + " rows. New hash: " + superAdminHash);
            System.out.println("Admin reset: " + adUpdated + " rows. New hash: " + adminHash);

            conn.close();
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}
