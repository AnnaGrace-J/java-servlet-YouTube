package controller;

import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import model.UserBean;
import repository.ChannelRepository;

@WebServlet("/deleteChannelServlet")
public class DeleteChannelServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    
    public DeleteChannelServlet() {
        super();
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession();
        UserBean user = (UserBean) session.getAttribute("user");
        
        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/signInServlet");
            return;
        }
        
        try {
            // Delete channel from database
            boolean deleted = ChannelRepository.deleteChannelByUserId(user.getUser_id());
            
            if (deleted) {
                System.out.println("Channel deleted successfully!");
                
                // Remove channel from session
                session.removeAttribute("channel");
                session.setAttribute("hasChannel", false);
                
                // Redirect to channel creation page
                response.sendRedirect(request.getContextPath() + "/channelServlet");
            } else {
                request.setAttribute("errorMessage", "Failed to delete channel. Please try again.");
                request.getRequestDispatcher("channel_customization.jsp").forward(request, response);
            }
            
        } catch (Exception e) {
            System.out.println("Channel deletion error: " + e.getMessage());
            e.printStackTrace();
            request.setAttribute("errorMessage", "An error occurred: " + e.getMessage());
            request.getRequestDispatcher("channel_customization.jsp").forward(request, response);
        }
    }
}