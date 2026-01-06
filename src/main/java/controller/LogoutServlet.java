package controller;

import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet("/logoutServlet")
public class LogoutServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    
    public LogoutServlet() {
        super();
    }

    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        // Get current session
        HttpSession session = request.getSession(false);
        
        if (session != null) {
            // Clear all session attributes
            session.removeAttribute("user");
            session.removeAttribute("hasChannel");
            session.removeAttribute("channel");
            session.removeAttribute("userProfilePicture");
            session.removeAttribute("profileMessage");
            // Invalidate the session
            session.invalidate();
            System.out.println("User logged out successfully");
        }
        
        // Redirect directly to main_view.jsp (non-logged-in version)
        response.sendRedirect(request.getContextPath() + "/mainServlet");
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        // Handle POST requests the same way
        doGet(request, response);
    }
}