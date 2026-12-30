
package dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.security.GeneralSecurityException;

import util.DBConnection;
import util.PasswordUtil;

public class LoginDAO {

    public static class LoginAccount {

        private String userId;
        private String userName;
        private String role;

        public LoginAccount(String userId, String userName,
                String role) {
            this.userId = userId;
            this.userName = userName;
            this.role = role;
        }

        public String getUserId() {
            return userId;
        }

        public String getUserName() {
            return userName;
        }

        public String getRole() {
            return role;
        }
    }

    public LoginAccount authenticate(String role,
            String loginId, String password)
            throws SQLException, GeneralSecurityException {

        if (loginId == null || password == null) {
            return null;
        }

        String sql;

        if ("student".equals(role)) {

            sql = "SELECT studentID, studentName, "
                    + "studentPassword FROM STUDENT "
                    + "WHERE studentID = ? OR studentEmail = ?";

        } else if ("organizer".equals(role)) {

            sql = "SELECT organizerID, organizerName, "
                    + "organizerPassword, accessStatus "
                    + "FROM ORGANIZER WHERE organizerEmail = ?";

        } else if ("admin".equals(role)) {

            sql = "SELECT adminID, adminName, adminPassword "
                    + "FROM SYSTEM_ADMIN WHERE adminEmail = ?";

        } else {
            return null;
        }

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, loginId);

            if ("student".equals(role)) {
                ps.setString(2, loginId);
            }

            try (ResultSet rs = ps.executeQuery()) {

                if (!rs.next()) {
                    return null;
                }

                String storedPassword;
                String userId;
                String userName;

                if ("student".equals(role)) {

                    storedPassword =
                            rs.getString("studentPassword");

                    userId = rs.getString("studentID");
                    userName = rs.getString("studentName");

                } else if ("organizer".equals(role)) {

                    storedPassword =
                            rs.getString("organizerPassword");

                    userId = rs.getString("organizerID");
                    userName = rs.getString("organizerName");

                } else {

                    storedPassword =
                            rs.getString("adminPassword");

                    userId = rs.getString("adminID");
                    userName = rs.getString("adminName");
                }

                // Check password based on user role
                boolean passwordMatch;

                if ("admin".equals(role)|| "organizer".equals(role)) {

                    // Plain password for local demo only
                    passwordMatch = password.equals(storedPassword);

                } else {

                    // Hashed password for Student and Organizer
                    passwordMatch = PasswordUtil.verifyPassword(
                            password, storedPassword);
                }

                if (!passwordMatch) {
                    return null;
                }

                // Organizer must be granted access by Admin
                if ("organizer".equals(role)) {

                    String accessStatus =
                            rs.getString("accessStatus");

                    if (!"Granted".equalsIgnoreCase(accessStatus)) {
                        return null;
                    }
                }

                return new LoginAccount(userId, userName, role);
            }
        }
    }
}
