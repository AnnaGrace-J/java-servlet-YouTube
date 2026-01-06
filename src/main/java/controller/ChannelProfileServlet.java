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
import model.ChannelBean;

@WebServlet("/channelProfileServlet")
public class ChannelProfileServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    
    public ChannelProfileServlet() {
        super();
    }

    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession();
        UserBean user = (UserBean) session.getAttribute("user");
        
        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/signInServlet");
            return;
        }
        
        try {
            // Check if user already has a channel
            ChannelBean channel = ChannelRepository.getChannelByUserId(user.getUser_id());
            
            if (channel != null) {
                // User has a channel, store it in session
                session.setAttribute("hasChannel", true);
                session.setAttribute("channel", channel);
                
                // Set channel data in request
                request.setAttribute("channel", channel);
                
                // Forward to channel profile page
                request.getRequestDispatcher("channel_profile.jsp").forward(request, response);
            } else {
                // No channel exists
                session.setAttribute("hasChannel", false);
                response.sendRedirect(request.getContextPath() + "/channelServlet");
            }
            
        } catch (Exception e) {
            System.out.println("Channel profile error: " + e.getMessage());
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/main_view_user.jsp");
        }
    }
}