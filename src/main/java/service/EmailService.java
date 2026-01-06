package service;

import java.io.FileWriter;
import java.io.PrintWriter;
import java.text.SimpleDateFormat;
import java.util.Date;

public class EmailService {
    
    // Email validation regex pattern
    private static final String EMAIL_REGEX = "^[A-Za-z0-9+_.-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$";
    
    public static boolean isValidEmail(String email) {
        if (email == null || email.trim().isEmpty()) {
            return false;
        }
        return email.matches(EMAIL_REGEX);
    }
    
    public static boolean sendEmail(String toEmail, String subject, String message) {
        // For development/testing, simulate email sending
        String otp = extractOTP(message);
        
        System.out.println("\n" + "=".repeat(70));
        System.out.println("📧 EMAIL SIMULATION - OTP GENERATED");
        System.out.println("=".repeat(70));
        System.out.println("📨 To: " + toEmail);
        System.out.println("🔢 OTP CODE: " + otp);
        System.out.println("⏰ Generated at: " + new Date());
        System.out.println("⏰ Valid for: 2 minutes");
        System.out.println("=".repeat(70));
        System.out.println("\n⚠️  FOR DEVELOPMENT: Use this OTP: " + otp);
        System.out.println("=".repeat(70) + "\n");
        
        // Save OTP to a file for easy access
        saveOTPToFile(toEmail, otp);
        
        // Also save to a simple text file in webapp root
        saveSimpleOTPFile(toEmail, otp);
        
        return true; // Always return true for testing
    }
    
    private static String extractOTP(String message) {
        // Extract 6-digit OTP from message
        String[] words = message.split(" ");
        for (String word : words) {
            if (word.matches("\\d{6}")) {
                return word;
            }
        }
        // If not found, generate a random 6-digit OTP
        return String.format("%06d", new Random().nextInt(999999));
    }
    
    private static void saveOTPToFile(String email, String otp) {
        try {
            SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss");
            String timestamp = sdf.format(new Date());
            
            FileWriter writer = new FileWriter("otp_log.txt", true);
            writer.write("========================================\n");
            writer.write("Timestamp: " + timestamp + "\n");
            writer.write("Email: " + email + "\n");
            writer.write("OTP: " + otp + "\n");
            writer.write("========================================\n\n");
            writer.close();
            
            System.out.println("✅ OTP saved to otp_log.txt");
            
        } catch (Exception e) {
            System.out.println("❌ Could not save OTP to file: " + e.getMessage());
        }
    }
    
    private static void saveSimpleOTPFile(String email, String otp) {
        try {
            // Save to webapp root directory for easy access
            String webappPath = System.getProperty("catalina.base") + "/webapps/ROOT/";
            String filePath = webappPath + "LATEST_OTP.txt";
            
            PrintWriter writer = new PrintWriter(filePath);
            writer.println("=== YouTube Clone - Latest OTP ===");
            writer.println("Email: " + email);
            writer.println("OTP: " + otp);
            writer.println("Time: " + new Date());
            writer.println("Valid for 2 minutes");
            writer.println("================================");
            writer.close();
            
            System.out.println("✅ OTP saved to: " + filePath);
            
        } catch (Exception e) {
            // If above fails, save to current directory
            try {
                PrintWriter writer = new PrintWriter("LATEST_OTP.txt");
                writer.println("=== YouTube Clone - Latest OTP ===");
                writer.println("Email: " + email);
                writer.println("OTP: " + otp);
                writer.println("Time: " + new Date());
                writer.println("Valid for 2 minutes");
                writer.println("================================");
                writer.close();
                System.out.println("✅ OTP saved to LATEST_OTP.txt in project directory");
            } catch (Exception ex) {
                System.out.println("❌ Could not save simple OTP file");
            }
        }
    }
    
    // Inner class for Random if not imported
    static class Random {
        java.util.Random random = new java.util.Random();
        public int nextInt(int bound) {
            return random.nextInt(bound);
        }
    }
}