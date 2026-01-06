package service;

import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.security.SecureRandom;
import java.util.Base64;

public class PasswordService {
    
    // Use SHA-256 for hashing (you can change to bcrypt if preferred)
    private static final String ALGORITHM = "SHA-256";
    
    /**
     * Hash a password with salt
     */
    public static String hashPassword(String password) {
        try {
            // Generate random salt
            SecureRandom random = new SecureRandom();
            byte[] salt = new byte[16];
            random.nextBytes(salt);
            
            // Create MessageDigest instance
            MessageDigest md = MessageDigest.getInstance(ALGORITHM);
            
            // Add salt bytes to digest
            md.update(salt);
            
            // Get the hash bytes
            byte[] hashedBytes = md.digest(password.getBytes());
            
            // Combine salt and hash
            byte[] combined = new byte[salt.length + hashedBytes.length];
            System.arraycopy(salt, 0, combined, 0, salt.length);
            System.arraycopy(hashedBytes, 0, combined, salt.length, hashedBytes.length);
            
            // Return as Base64 string
            return Base64.getEncoder().encodeToString(combined);
            
        } catch (NoSuchAlgorithmException e) {
            System.err.println("Hashing algorithm not found: " + e.getMessage());
            throw new RuntimeException("Password hashing failed", e);
        }
    }
    
    /**
     * Verify a password against a stored hash
     */
    public static boolean verifyPassword(String password, String storedHash) {
        try {
            // Decode the stored hash
            byte[] combined = Base64.getDecoder().decode(storedHash);
            
            // Extract salt (first 16 bytes)
            byte[] salt = new byte[16];
            System.arraycopy(combined, 0, salt, 0, salt.length);
            
            // Extract stored hash (remaining bytes)
            byte[] storedHashBytes = new byte[combined.length - 16];
            System.arraycopy(combined, 16, storedHashBytes, 0, storedHashBytes.length);
            
            // Compute hash of input password with same salt
            MessageDigest md = MessageDigest.getInstance(ALGORITHM);
            md.update(salt);
            byte[] hashedInputBytes = md.digest(password.getBytes());
            
            // Compare hashes
            return MessageDigest.isEqual(hashedInputBytes, storedHashBytes);
            
        } catch (Exception e) {
            System.err.println("Password verification error: " + e.getMessage());
            return false;
        }
    }
    
    /**
     * Simple hash for OTP (no salt needed)
     */
    public static String hashOTP(int otp) {
        try {
            MessageDigest md = MessageDigest.getInstance("MD5");
            byte[] hash = md.digest(String.valueOf(otp).getBytes());
            
            // Convert to hex string
            StringBuilder hexString = new StringBuilder();
            for (byte b : hash) {
                String hex = Integer.toHexString(0xff & b);
                if (hex.length() == 1) hexString.append('0');
                hexString.append(hex);
            }
            return hexString.toString();
            
        } catch (NoSuchAlgorithmException e) {
            System.err.println("OTP hashing error: " + e.getMessage());
            return String.valueOf(otp); // Fallback
        }
    }
    
    /**
     * Check if a string looks like a hashed password
     * (Basic check - hashed passwords are longer and contain specific chars)
     */
    public static boolean isHashed(String password) {
        if (password == null || password.length() < 50) {
            return false;
        }
        // Hashed passwords are Base64 encoded (A-Z, a-z, 0-9, +, /, =)
        return password.matches("^[A-Za-z0-9+/]+=*$");
    }
}