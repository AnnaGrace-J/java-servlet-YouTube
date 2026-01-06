package controller;

import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import repository.UserRepository;
import repository.OTPRepository;

@WebServlet("/resetPasswordServlet")
public class ResetPasswordServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    
    public ResetPasswordServlet() {
        super();
    }

    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        // Check if user has valid session and OTP is verified
        HttpSession session = request.getSession(false);
        
        // Debug: Print session attributes
        if (session != null) {
            System.out.println("DEBUG ResetPasswordServlet - Session attributes:");
            System.out.println("  resetEmail: " + session.getAttribute("resetEmail"));
            System.out.println("  otpVerified: " + session.getAttribute("otpVerified"));
            System.out.println("  otpGeneratedTime: " + session.getAttribute("otpGeneratedTime"));
        }
        
        if (session == null || session.getAttribute("resetEmail") == null || 
            session.getAttribute("otpVerified") == null) {
            // Redirect to forget password page if no valid session or OTP not verified
            System.out.println("DEBUG: Redirecting to forget password - session invalid or OTP not verified");
            response.sendRedirect(request.getContextPath() + "/forgetPasswordServlet");
            return;
        }
        
        // Check if OTP verification flag is true
        Boolean otpVerified = (Boolean) session.getAttribute("otpVerified");
        if (otpVerified == null || !otpVerified) {
            System.out.println("DEBUG: OTP not verified, redirecting to OTP verification");
            response.sendRedirect(request.getContextPath() + "/otpVerificationServlet");
            return;
        }
        
        // Check OTP expiry (2 minutes) from session time
        Long otpGeneratedTime = (Long) session.getAttribute("otpGeneratedTime");
        String email = (String) session.getAttribute("resetEmail");
        
        if (otpGeneratedTime != null) {
            long currentTime = System.currentTimeMillis();
            long twoMinutesInMillis = 2 * 60 * 1000; // 2 minutes in milliseconds
            
            // Calculate remaining time
            long elapsedTime = currentTime - otpGeneratedTime;
            long remainingTime = twoMinutesInMillis - elapsedTime;
            
            if (remainingTime <= 0) {
                // OTP expired
                System.out.println("DEBUG: OTP expired, clearing session");
                try {
                    OTPRepository.clearOTP(email);
                } catch (Exception e) {
                    System.out.println("Error clearing expired OTP: " + e.getMessage());
                }
                session.invalidate();
                request.setAttribute("errorMessage", 
                    "❌ OTP has expired (2 minutes limit). Please request a new one.");
                request.getRequestDispatcher("forgot-password.jsp").forward(request, response);
                return;
            } else {
                // Convert remaining time to minutes and seconds
                long remainingSeconds = remainingTime / 1000;
                long minutes = remainingSeconds / 60;
                long seconds = remainingSeconds % 60;
                
                request.setAttribute("timeRemaining", 
                    String.format("⏰ Time remaining: %d minute(s) %d second(s)", minutes, seconds));
            }
        }
        
        request.getRequestDispatcher("reset-password.jsp").forward(request, response);
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        String newPassword = request.getParameter("newPassword");
        String confirmPassword = request.getParameter("confirmPassword");
        
        HttpSession session = request.getSession(false);
        if (session == null) {
            System.out.println("DEBUG: No session in doPost, redirecting to forget password");
            response.sendRedirect(request.getContextPath() + "/forgetPasswordServlet");
            return;
        }
        
        String email = (String) session.getAttribute("resetEmail");
        Boolean otpVerified = (Boolean) session.getAttribute("otpVerified");
        
        // Check if OTP is verified
        if (otpVerified == null || !otpVerified) {
            System.out.println("DEBUG: OTP not verified in doPost, redirecting to OTP verification");
            response.sendRedirect(request.getContextPath() + "/otpVerificationServlet");
            return;
        }
        
        try {
            // Validate inputs
            if (newPassword == null || confirmPassword == null ||
                newPassword.trim().isEmpty() || confirmPassword.trim().isEmpty()) {
                request.setAttribute("errorMessage", "All fields are required");
                request.getRequestDispatcher("reset-password.jsp").forward(request, response);
                return;
            }
            
            // Trim inputs
            newPassword = newPassword.trim();
            confirmPassword = confirmPassword.trim();
            
            // Check password match
            if (!newPassword.equals(confirmPassword)) {
                request.setAttribute("errorMessage", "Passwords do not match");
                request.getRequestDispatcher("reset-password.jsp").forward(request, response);
                return;
            }
            
            // Validate password strength
            if (!UserRepository.validatePassword(newPassword)) {
                request.setAttribute("errorMessage", 
                    "Password must contain at least one uppercase letter, one lowercase letter, " +
                    "one digit, one special character, and be 6-24 characters long");
                request.getRequestDispatcher("reset-password.jsp").forward(request, response);
                return;
            }
            
            // Check if OTP has expired based on session time
            Long otpGeneratedTime = (Long) session.getAttribute("otpGeneratedTime");
            if (otpGeneratedTime != null) {
                long currentTime = System.currentTimeMillis();
                long twoMinutesInMillis = 2 * 60 * 1000;
                
                if (currentTime - otpGeneratedTime > twoMinutesInMillis) {
                    // OTP expired
                    OTPRepository.clearOTP(email);
                    session.invalidate();
                    request.setAttribute("errorMessage", 
                        "❌ OTP has expired (2 minutes limit). Please request a new one.");
                    request.getRequestDispatcher("forgot-password.jsp").forward(request, response);
                    return;
                }
            }
            
            // Check if OTP still exists in database (extra security)
            boolean otpExists = OTPRepository.hasOTP(email);
            if (!otpExists) {
                session.invalidate();
                request.setAttribute("errorMessage", 
                    "❌ OTP verification expired. Please start the process again.");
                request.getRequestDispatcher("forgot-password.jsp").forward(request, response);
                return;
            }
            
            System.out.println("DEBUG: Updating password for email: " + email);
            
            // Update password in database
            boolean passwordUpdated = UserRepository.updatePassword(email, newPassword);
            
            if (passwordUpdated) {
                // Clear OTP from database
                OTPRepository.clearOTP(email);
                
                // Invalidate session
                session.invalidate();
                
                // Set success message
                request.setAttribute("successMessage", 
                    "✅ Password reset successfully! You can now sign in with your new password.");
                request.getRequestDispatcher("signin.jsp").forward(request, response);
            } else {
                request.setAttribute("errorMessage", 
                    "Failed to reset password. Please try again or contact support.");
                request.getRequestDispatcher("reset-password.jsp").forward(request, response);
            }
            
        } catch (ClassNotFoundException e) {
            System.out.println("Database error in ResetPasswordServlet: " + e.getMessage());
            request.setAttribute("errorMessage", "Database error. Please try again.");
            request.getRequestDispatcher("reset-password.jsp").forward(request, response);
            e.printStackTrace();
        } catch (Exception e) {
            System.out.println("Unexpected error in ResetPasswordServlet: " + e.getMessage());
            request.setAttribute("errorMessage", "An unexpected error occurred. Please try again.");
            request.getRequestDispatcher("reset-password.jsp").forward(request, response);
            e.printStackTrace();
        }
    }
}