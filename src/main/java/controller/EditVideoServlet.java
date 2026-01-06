package controller;

import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import model.VideoBean;
import model.UserBean;
import repository.VideoRepository;

@WebServlet("/editVideoServlet")
public class EditVideoServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    
    public EditVideoServlet() {
        super();
    }

    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession();
        UserBean user = (UserBean) session.getAttribute("user");
        
        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/signInServlet");
            return;
        }
        
        String videoIdStr = request.getParameter("videoId");
        if (videoIdStr == null || videoIdStr.isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/channelProfileServlet");
            return;
        }
        
        try {
            int videoId = Integer.parseInt(videoIdStr);
            
            // Check if user owns this video
            boolean isOwner = VideoRepository.isVideoOwnedByUser(videoId, user.getUser_id());
            if (!isOwner) {
                response.sendRedirect(request.getContextPath() + "/channelProfileServlet");
                return;
            }
            
            // Get video
            VideoBean video = VideoRepository.getVideoById(videoId);
            if (video == null) {
                response.sendRedirect(request.getContextPath() + "/channelProfileServlet");
                return;
            }
            
            request.setAttribute("video", video);
            request.getRequestDispatcher("edit_video.jsp").forward(request, response);
            
        } catch (Exception e) {
            System.out.println("Edit video error: " + e.getMessage());
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/channelProfileServlet");
        }
    }
}