package controller;

import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import model.UserBean;
import repository.UserRepository;
import model.ChannelBean;
import repository.ChannelRepository;

@WebServlet("/signInServlet")
public class SignInServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
       
    public SignInServlet() {
        super();
    }

    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        request.getRequestDispatcher("signin.jsp").forward(request, response);
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String email = request.getParameter("email");
        String password = request.getParameter("password");
        
        try {
            // Required field validation
            if (email == null || password == null || email.trim().isEmpty() || password.trim().isEmpty()) {
                request.setAttribute("errorMessage", "Email and password are required");
                request.getRequestDispatcher("signin.jsp").forward(request, response);
                return;
            }
            
            // Get user by email
            UserBean user = UserRepository.getUserByEmail(email);
            
            if (user == null) {
                request.setAttribute("errorMessage", "Invalid email or password");
                request.getRequestDispatcher("signin.jsp").forward(request, response);
                return;
            }
            
            // Check password using hashing verification
            boolean passwordValid = UserRepository.verifyCredentials(email, password);
            
            if (passwordValid) {
                System.out.println("Login successful (hashed): " + email);
                
                // Store user in session
                HttpSession session = request.getSession();
                session.setAttribute("user", user);
                
                // Check if user has a channel
                try {
                    ChannelBean channel = ChannelRepository.getChannelByUserId(user.getUser_id());
                    if (channel != null) {
                        session.setAttribute("hasChannel", true);
                        session.setAttribute("channel", channel);
                    } else {
                        session.setAttribute("hasChannel", false);
                        session.removeAttribute("channel");
                    }
                } catch (Exception e) {
                    System.out.println("Channel check error on login: " + e.getMessage());
                    session.setAttribute("hasChannel", false);
                    session.removeAttribute("channel");
                }
                
                // Redirect to user main view after successful login
                response.sendRedirect(request.getContextPath() + "/userMainServlet");
            } else {
                request.setAttribute("errorMessage", "Invalid email or password");
                request.getRequestDispatcher("signin.jsp").forward(request, response);
            }
            
        } catch (ClassNotFoundException e) {
            System.out.println("Database connection error " + e.getMessage());
            request.setAttribute("errorMessage", "Database error. Please try again.");
            request.getRequestDispatcher("signin.jsp").forward(request, response);
            e.printStackTrace();
        }
    }
}