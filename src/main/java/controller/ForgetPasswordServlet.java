package controller;

import java.io.IOException;
import java.util.Random;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import model.UserBean;
import repository.UserRepository;
import service.EmailService;
import repository.OTPRepository;

@WebServlet("/forgetPasswordServlet")
public class ForgetPasswordServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    
    public ForgetPasswordServlet() {
        super();
    }

    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        request.getRequestDispatcher("forgot-password.jsp").forward(request, response);
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        String email = request.getParameter("email");
        
        try {
            // Validate email format
            if (email == null || email.trim().isEmpty()) {
                request.setAttribute("errorMessage", "Email is required");
                request.getRequestDispatcher("forgot-password.jsp").forward(request, response);
                return;
            }
            
            // Check email format
            if (!EmailService.isValidEmail(email)) {
                request.setAttribute("errorMessage", "Please enter a valid email address");
                request.getRequestDispatcher("forgot-password.jsp").forward(request, response);
                return;
            }
            
            // Check if email exists in database
            UserBean user = UserRepository.getUserByEmail(email);
            if (user == null) {
                // Don't reveal that email doesn't exist for security
                request.setAttribute("successMessage", "If this email exists in our system, you will receive an OTP shortly.");
                request.getRequestDispatcher("forgot-password.jsp").forward(request, response);
                return;
            }
            
            // Generate 6-digit OTP
            Random random = new Random();
            int otp = 100000 + random.nextInt(900000);
            
            // Store OTP in database with 2-minute expiry
            OTPRepository.storeOTP(email, otp);
            
            // Send OTP via email
            String subject = "YouTube Clone - Password Reset OTP";
            String message = "Your password reset OTP is: " + otp + 
                           "\n\n⏰ This OTP is valid for 2 minutes only." +
                           "\n\nGenerated at: " + new java.util.Date() +
                           "\n\nIf you didn't request this, please ignore this email.";
            
            boolean emailSent = EmailService.sendEmail(email, subject, message);
            
         // In the doPost method of ForgetPasswordServlet, change this part:
            if (emailSent) {
                // Store email in session for verification
                HttpSession session = request.getSession();
                session.setAttribute("resetEmail", email);
                session.setAttribute("otpGeneratedTime", System.currentTimeMillis());
                
                // Redirect to OTP verification page (NOT password reset)
                response.sendRedirect(request.getContextPath() + "/otpVerificationServlet");
            } else {
                request.setAttribute("errorMessage", "Failed to send OTP. Please try again.");
                request.getRequestDispatcher("forgot-password.jsp").forward(request, response);
            }
            
        } catch (Exception e) {
            System.out.println("Forget password error: " + e.getMessage());
            request.setAttribute("errorMessage", "An error occurred. Please try again.");
            request.getRequestDispatcher("forgot-password.jsp").forward(request, response);
            e.printStackTrace();
        }
    }
}