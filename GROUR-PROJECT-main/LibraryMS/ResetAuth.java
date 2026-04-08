import com.library.utils.PasswordUtil;

public class ResetAuth {
    public static void main(String[] args) {
        System.out.println("HASH_SUPERADMIN=" + PasswordUtil.hash("SuperAdmin@123"));
        System.out.println("HASH_ADMIN=" + PasswordUtil.hash("Admin@123"));
    }
}
