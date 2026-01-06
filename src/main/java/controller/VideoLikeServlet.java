package controller;

import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import model.UserBean;
import repository.VideoLikeRepository;

@WebServlet("/videoLikeServlet")
public class VideoLikeServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    
    public VideoLikeServlet() {
        super();
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession();
        UserBean user = (UserBean) session.getAttribute("user");
        
        // Check if user is logged in
        if (user == null) {
            response.setContentType("application/json");
            response.getWriter().write("{\"success\":false,\"error\":\"not_logged_in\"}");
            return;
        }
        
        String videoIdStr = request.getParameter("videoId");
        String action = request.getParameter("action"); // "like" or "dislike"
        
        if (videoIdStr == null || action == null) {
            response.setContentType("application/json");
            response.getWriter().write("{\"success\":false,\"error\":\"missing_parameters\"}");
            return;
        }
        
        try {
            int videoId = Integer.parseInt(videoIdStr);
            boolean isLike = "like".equals(action);
            
            // Toggle the like/dislike
            boolean result = VideoLikeRepository.toggleLike(videoId, user.getUser_id(), isLike);
            
            // Get updated counts
            int[] counts = VideoLikeRepository.getLikeDislikeCounts(videoId);
            
            // Check user's current reaction
            Boolean userReaction = VideoLikeRepository.getUserReaction(videoId, user.getUser_id());
            boolean userLiked = userReaction != null && userReaction;
            boolean userDisliked = userReaction != null && !userReaction;
            
            // Return SIMPLE JSON response
            response.setContentType("application/json");
            String jsonResponse = String.format(
                "{\"success\":true,\"likes\":%d,\"dislikes\":%d,\"userLiked\":%s,\"userDisliked\":%s}",
                counts[0], counts[1], 
                userLiked,  // This will be "true" or "false"
                userDisliked // This will be "true" or "false"
            );
            
            response.getWriter().write(jsonResponse);
            
        } catch (NumberFormatException e) {
            response.setContentType("application/json");
            response.getWriter().write("{\"success\":false,\"error\":\"invalid_video_id\"}");
        } catch (Exception e) {
            e.printStackTrace();
            response.setContentType("application/json");
            response.getWriter().write("{\"success\":false,\"error\":\"server_error\"}");
        }
    }
    
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        doPost(request, response);
    }
}