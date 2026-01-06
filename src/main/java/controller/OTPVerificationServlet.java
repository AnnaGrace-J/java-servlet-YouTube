package controller;

import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import repository.OTPRepository;

@WebServlet("/otpVerificationServlet")
public class OTPVerificationServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    
    public OTPVerificationServlet() {
        super();
    }
    
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        // Check if user has valid email session
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("resetEmail") == null) {
            response.sendRedirect(request.getContextPath() + "/forgetPasswordServlet");
            return;
        }
        
        request.getRequestDispatcher("otp-verification.jsp").forward(request, response);
    }
    
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        String otp = request.getParameter("otp");
        
        HttpSession session = request.getSession(false);
        if (session == null) {
            response.sendRedirect(request.getContextPath() + "/forgetPasswordServlet");
            return;
        }
        
        String email = (String) session.getAttribute("resetEmail");
        
        try {
            // Validate OTP
            if (otp == null || otp.trim().isEmpty()) {
                request.setAttribute("errorMessage", "Please enter the OTP");
                request.getRequestDispatcher("otp-verification.jsp").forward(request, response);
                return;
            }
            
            otp = otp.trim();
            
            // Check OTP format
            if (!otp.matches("\\d{6}")) {
                request.setAttribute("errorMessage", "OTP must be 6 digits");
                request.getRequestDispatcher("otp-verification.jsp").forward(request, response);
                return;
            }
            
            int otpValue = Integer.parseInt(otp);
            
            // Verify OTP with database
            boolean isOTPValid = OTPRepository.verifyOTP(email, otpValue);
            
            if (isOTPValid) {
                // Store OTP verification flag in session
                session.setAttribute("otpVerified", true);
                
                // Redirect to password reset page
                response.sendRedirect(request.getContextPath() + "/resetPasswordServlet");
            } else {
                request.setAttribute("errorMessage", "Invalid OTP. Please check and try again.");
                request.getRequestDispatcher("otp-verification.jsp").forward(request, response);
            }
            
        } catch (Exception e) {
            System.out.println("OTP verification error: " + e.getMessage());
            request.setAttribute("errorMessage", "Error verifying OTP. Please try again.");
            request.getRequestDispatcher("otp-verification.jsp").forward(request, response);
            e.printStackTrace();
        }
    }
}