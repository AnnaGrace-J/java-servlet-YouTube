package controller;

import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import model.ChannelBean;
import model.UserBean;
import repository.ChannelRepository;
import repository.CategoryRepository;

@WebServlet("/channelCustomizationServlet")
public class ChannelCustomizationServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    
    public ChannelCustomizationServlet() {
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
            // Get current channel
            ChannelBean channel = ChannelRepository.getChannelByUserId(user.getUser_id());
            
            if (channel == null) {
                response.sendRedirect(request.getContextPath() + "/channelServlet");
                return;
            }
            
            // Get categories for dropdown
            java.util.List<String[]> categories = CategoryRepository.getAllCategories();
            
            // Set attributes for JSP
            request.setAttribute("channel", channel);
            request.setAttribute("categories", categories);
            
            // Forward to customization page
            request.getRequestDispatcher("channel_customization.jsp").forward(request, response);
            
        } catch (Exception e) {
            System.out.println("Channel customization error: " + e.getMessage());
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/channelProfileServlet");
        }
    }
}