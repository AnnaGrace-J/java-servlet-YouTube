package controller;

import java.io.IOException;
import java.util.List;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import model.UserBean;
import model.VideoBean;
import repository.VideoLikeRepository;

@WebServlet("/likedVideosServlet")
public class LikedVideosServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    
    public LikedVideosServlet() {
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
            List<VideoBean> likedVideos = VideoLikeRepository.getLikedVideos(user.getUser_id());
            request.setAttribute("likedVideos", likedVideos);
            request.getRequestDispatcher("liked_videos.jsp").forward(request, response);
            
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/userMainServlet");
        }
    }
    
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession();
        UserBean user = (UserBean) session.getAttribute("user");
        
        response.setContentType("application/json");
        
        if (user == null) {
            response.getWriter().write("{\"success\":false,\"error\":\"not_logged_in\"}");
            return;
        }
        
        try {
            String videoIdStr = request.getParameter("videoId");
            int videoId = Integer.parseInt(videoIdStr);
            
            // Unlike the video
            boolean result = VideoLikeRepository.toggleLike(videoId, user.getUser_id(), true);
            
            // toggleLike returns false when like is removed (which is what we want for unlike)
            if (!result) {
                response.getWriter().write("{\"success\":true,\"message\":\"Video unliked\"}");
            } else {
                response.getWriter().write("{\"success\":false,\"error\":\"Could not unlike video\"}");
            }
            
        } catch (Exception e) {
            e.printStackTrace();
            response.getWriter().write("{\"success\":false,\"error\":\"server_error\"}");
        }
    }
}