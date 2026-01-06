package repository;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;

public class OTPRepository {
    
    // Store OTP in database
    public static void storeOTP(String email, int otp) throws ClassNotFoundException {
        Connection con = DBConnection.getConnection();
        
        // First, delete any existing OTP for this email
        String deleteSql = "DELETE FROM password_reset_otp WHERE email = ?";
        String insertSql = "INSERT INTO password_reset_otp (email, otp_code) VALUES (?, ?)";
        
        try {
            // Delete existing OTP
            PreparedStatement deletePs = con.prepareStatement(deleteSql);
            deletePs.setString(1, email);
            deletePs.executeUpdate();
            
            // Insert new OTP
            PreparedStatement insertPs = con.prepareStatement(insertSql);
            insertPs.setString(1, email);
            insertPs.setInt(2, otp);
            insertPs.executeUpdate();
            
            System.out.println("OTP stored for email: " + email + " | OTP: " + otp);
            System.out.println("OTP will expire in 2 minutes");
            
        } catch (SQLException e) {
            System.out.println("Store OTP error: " + e.getMessage());
            e.printStackTrace();
        }
    }
    
    // Verify OTP with 2-minute expiry
    public static boolean verifyOTP(String email, int otp) throws ClassNotFoundException {
        Connection con = DBConnection.getConnection();
        String sql = "SELECT otp_code, created_at FROM password_reset_otp WHERE email = ?";
        
        try {
            PreparedStatement ps = con.prepareStatement(sql);
            ps.setString(1, email);
            ResultSet rs = ps.executeQuery();
            
            if (rs.next()) {
                int storedOTP = rs.getInt("otp_code");
                Timestamp createdAt = rs.getTimestamp("created_at");
                
                // Check if OTP matches and is within 2 minutes
                long otpTime = createdAt.getTime();
                long currentTime = System.currentTimeMillis();
                long twoMinutesInMillis = 2 * 60 * 1000; // 2 minutes
                
                if (storedOTP == otp) {
                    if (currentTime - otpTime <= twoMinutesInMillis) {
                        System.out.println("OTP verified successfully for: " + email);
                        return true;
                    } else {
                        System.out.println("OTP expired for: " + email);
                        // Auto-clear expired OTP
                        clearOTP(email);
                        return false;
                    }
                }
            }
        } catch (SQLException e) {
            System.out.println("Verify OTP error: " + e.getMessage());
            e.printStackTrace();
        }
        return false;
    }
    
    // Clear OTP for a specific email - THIS IS THE MISSING METHOD
    public static void clearOTP(String email) throws ClassNotFoundException {
        Connection con = DBConnection.getConnection();
        String sql = "DELETE FROM password_reset_otp WHERE email = ?";
        
        try {
            PreparedStatement ps = con.prepareStatement(sql);
            ps.setString(1, email);
            int rows = ps.executeUpdate();
            if (rows > 0) {
                System.out.println("OTP cleared for email: " + email);
            } else {
                System.out.println("No OTP found to clear for email: " + email);
            }
        } catch (SQLException e) {
            System.out.println("Clear OTP error: " + e.getMessage());
            e.printStackTrace();
        }
    }
    
    // Check if OTP exists for email
    public static boolean hasOTP(String email) throws ClassNotFoundException {
        Connection con = DBConnection.getConnection();
        String sql = "SELECT COUNT(*) FROM password_reset_otp WHERE email = ?";
        
        try {
            PreparedStatement ps = con.prepareStatement(sql);
            ps.setString(1, email);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                return rs.getInt(1) > 0;
            }
        } catch (SQLException e) {
            System.out.println("Check OTP exists error: " + e.getMessage());
            e.printStackTrace();
        }
        return false;
    }
    
    // Get OTP creation time
    public static Timestamp getOTPCreatedTime(String email) throws ClassNotFoundException {
        Connection con = DBConnection.getConnection();
        String sql = "SELECT created_at FROM password_reset_otp WHERE email = ?";
        
        try {
            PreparedStatement ps = con.prepareStatement(sql);
            ps.setString(1, email);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                return rs.getTimestamp("created_at");
            }
        } catch (SQLException e) {
            System.out.println("Get OTP time error: " + e.getMessage());
            e.printStackTrace();
        }
        return null;
    }
    
    // Clean up all expired OTPs (older than 2 minutes)
    public static void cleanupExpiredOTPs() throws ClassNotFoundException {
        Connection con = DBConnection.getConnection();
        String sql = "DELETE FROM password_reset_otp WHERE created_at < DATE_SUB(NOW(), INTERVAL 2 MINUTE)";
        
        try {
            PreparedStatement ps = con.prepareStatement(sql);
            int rows = ps.executeUpdate();
            if (rows > 0) {
                System.out.println("Cleaned up " + rows + " expired OTP(s)");
            }
        } catch (SQLException e) {
            System.out.println("Cleanup OTPs error: " + e.getMessage());
            e.printStackTrace();
        }
    }
    
    // Get OTP code (for debugging)
    public static Integer getOTPCode(String email) throws ClassNotFoundException {
        Connection con = DBConnection.getConnection();
        String sql = "SELECT otp_code FROM password_reset_otp WHERE email = ?";
        
        try {
            PreparedStatement ps = con.prepareStatement(sql);
            ps.setString(1, email);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                return rs.getInt("otp_code");
            }
        } catch (SQLException e) {
            System.out.println("Get OTP code error: " + e.getMessage());
            e.printStackTrace();
        }
        return null;
    }
    
    
}