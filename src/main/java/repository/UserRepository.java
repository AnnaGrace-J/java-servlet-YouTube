package repository;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

import model.UserBean;
import service.PasswordService;

public class UserRepository {

	public static int saveUser(UserBean user) throws ClassNotFoundException {
        int row = 0;
        Connection con = DBConnection.getConnection();
        
        // Hash the password before storing
        String hashedPassword = PasswordService.hashPassword(user.getPassword());
        
        String sql = "INSERT INTO users(username, email, password) VALUES(?, ?, ?)";
        try {
            PreparedStatement ps = con.prepareStatement(sql);
            ps.setString(1, user.getUsername());
            ps.setString(2, user.getEmail());
            ps.setString(3, hashedPassword); // Store hashed password
            row = ps.executeUpdate();
            
            System.out.println("User registered with hashed password");
            
        } catch (SQLException e) {
            System.out.println("Inserting error: " + e.getMessage());
            e.printStackTrace();
        }
        return row;
    }
    
	public static UserBean getUserByEmail(String email) throws ClassNotFoundException {
        UserBean user = null;
        Connection con = DBConnection.getConnection();
        String sql = "SELECT * FROM users WHERE email = ?";
        
        try {
            PreparedStatement ps = con.prepareStatement(sql);
            ps.setString(1, email);
            ResultSet rs = ps.executeQuery();
            
            if (rs.next()) {
                user = new UserBean();
                user.setUser_id(rs.getInt("user_id"));
                user.setUsername(rs.getString("username"));
                user.setEmail(rs.getString("email"));
                user.setPassword(rs.getString("password")); // This is now hashed
            }
        } catch (SQLException e) {
            System.out.println("User selection error by email: " + e.getMessage());
            e.printStackTrace();
        }
        return user;
    }
    
    public static boolean isEmailExists(String email) throws ClassNotFoundException {
        boolean exists = false;
        Connection con = DBConnection.getConnection();
        String sql = "select count(*) from users where email=?";
        PreparedStatement ps;
        try {
            ps = con.prepareStatement(sql);
            ps.setString(1, email);  // CHANGED FROM 0 TO 1
            ResultSet rs = ps.executeQuery();
            if(rs.next()) {
                exists = rs.getInt(1)>0;
            }
        } catch (SQLException e) {
            System.out.println("Email check error " + e.getMessage());
            e.printStackTrace();
        }
        return exists;
    }
    
    public static boolean isUsernameExists(String username) throws ClassNotFoundException {
        boolean exists = false;
        Connection con = DBConnection.getConnection();
        String sql = "select count(*) from users where username = ?";
        
        try {
            PreparedStatement ps = con.prepareStatement(sql);
            ps.setString(1, username);
            ResultSet rs = ps.executeQuery();
            if(rs.next()) {
                exists = rs.getInt(1)>0;
            }
        } catch (SQLException e) {
            System.out.println("Username check error " + e.getMessage());
            e.printStackTrace();
        }
        return exists;
    }
    
    public static boolean validatePassword(String password) {
        if(password == null || password.length() < 6 || password.length()> 24) {
            return false;
        }
        boolean hasUpperCase = false;
        boolean hasLowerCase = false;
        boolean hasDigit = false;
        boolean hasSpecialChar = false;
        
        for(char c : password.toCharArray()) {
            if(Character.isUpperCase(c)) {
                hasUpperCase = true;
            }else if(Character.isLowerCase(c)) {
                hasLowerCase = true;
            }else if(Character.isDigit(c)) {
                hasDigit = true;
            }else if(!Character.isLetterOrDigit(c)) {
                hasSpecialChar = true;
            }
        }
        return hasUpperCase && hasLowerCase && hasDigit && hasSpecialChar;
    }
    public static byte[] getVideoFile(int videoId) throws ClassNotFoundException {
        byte[] videoBytes = null;
        Connection con = DBConnection.getConnection();
        String sql = "SELECT video_file FROM videos WHERE video_id = ?";
        try {
            PreparedStatement ps = con.prepareStatement(sql);
            ps.setInt(1, videoId);
            ResultSet rs = ps.executeQuery();
            if(rs.next()) {
                videoBytes = rs.getBytes("video_file");
                System.out.println("DEBUG: Retrieved video ID " + videoId + 
                                 ", size: " + (videoBytes != null ? videoBytes.length : 0) + " bytes");
                
                // Check if it's actually a video file
                if (videoBytes != null && videoBytes.length > 0) {
                    // Check first few bytes for MP4 signature
                    if (videoBytes.length > 8) {
                        boolean isMP4 = (videoBytes[4] == 'f' && videoBytes[5] == 't' && 
                                        videoBytes[6] == 'y' && videoBytes[7] == 'p');
                        System.out.println("DEBUG: File appears to be MP4: " + isMP4);
                    }
                }
            } else {
                System.out.println("DEBUG: No video found with ID: " + videoId);
            }
        } catch (SQLException e) {
            System.out.println("Get video file error: " + e.getMessage());
            e.printStackTrace();
        }
        return videoBytes;
    }
    
    public static boolean updateProfilePicture(int userId, byte[] profilePhoto) throws ClassNotFoundException {
        boolean updated = false;
        Connection con = DBConnection.getConnection();
        String sql = "UPDATE users SET profile_photo = ? WHERE user_id = ?";
        try {
            PreparedStatement ps = con.prepareStatement(sql);
            ps.setBytes(1, profilePhoto);
            ps.setInt(2, userId);
            int rows = ps.executeUpdate();
            updated = rows > 0;
        } catch (SQLException e) {
            System.out.println("Update profile picture error: " + e.getMessage());
            e.printStackTrace();
        }
        return updated;
    }
    
    public static boolean updatePassword(String email, String newPassword) throws ClassNotFoundException {
        boolean updated = false;
        Connection con = DBConnection.getConnection();
        
        // Hash the new password
        String hashedPassword = PasswordService.hashPassword(newPassword);
        
        String sql = "UPDATE users SET password = ? WHERE email = ?";
        
        try {
            PreparedStatement ps = con.prepareStatement(sql);
            ps.setString(1, hashedPassword);
            ps.setString(2, email);
            int rows = ps.executeUpdate();
            updated = rows > 0;
            
            if (updated) {
                System.out.println("Password updated with hashing for: " + email);
            } else {
                System.out.println("No user found with email: " + email);
            }
        } catch (SQLException e) {
            System.out.println("Update password error: " + e.getMessage());
            e.printStackTrace();
        }
        return updated;
    }
    
    public static boolean verifyCredentials(String email, String password) throws ClassNotFoundException {
        UserBean user = getUserByEmail(email);
        if (user == null) {
            return false;
        }
        
        // Get stored hash from database
        String storedHash = user.getPassword();
        
        // Verify password against hash
        return PasswordService.verifyPassword(password, storedHash);
    }
}