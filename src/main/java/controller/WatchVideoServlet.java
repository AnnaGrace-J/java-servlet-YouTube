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
import repository.SubscriptionRepository;
import repository.VideoLikeRepository;
import repository.HistoryRepository;

@WebServlet("/watchVideoServlet")
public class WatchVideoServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    
    public WatchVideoServlet() {
        super();
    }

    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String videoIdStr = request.getParameter("videoId");
        
        if (videoIdStr == null || videoIdStr.isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/videoServlet");
            return;
        }
        
        try {
            int videoId = Integer.parseInt(videoIdStr);
            VideoBean video = VideoRepository.getVideoById(videoId);
            
            if (video == null) {
                response.sendRedirect(request.getContextPath() + "/videoServlet");
                return;
            }
            
            // Get user from session
            HttpSession session = request.getSession();
            UserBean user = (UserBean) session.getAttribute("user");
            
            // Record watch history if user is logged in
            if (user != null) {
                try {
                    // Record initial watch (will be updated as user watches)
                    HistoryRepository.addOrUpdateWatchHistory(videoId, user.getUser_id(), 0);
                } catch (Exception e) {
                    System.out.println("Error recording watch history: " + e.getMessage());
                    e.printStackTrace();
                }
            }
            
            // Get channel name
            String channelName = VideoRepository.getChannelName(video.getChannel_id());
            
            // Get like/dislike data
            int[] counts = VideoLikeRepository.getLikeDislikeCounts(videoId);
            int likeCount = counts[0];
            int dislikeCount = counts[1];
            
            // Get user's reaction if logged in
            Boolean userLiked = null;
            Boolean userDisliked = null;
            
            if (user != null) {
                try {
                    Boolean userReaction = VideoLikeRepository.getUserReaction(videoId, user.getUser_id());
                    if (userReaction != null) {
                        if (userReaction) {
                            userLiked = true;
                            userDisliked = false;
                        } else {
                            userLiked = false;
                            userDisliked = true;
                        }
                    }
                } catch (Exception e) {
                    System.out.println("Error getting user reaction: " + e.getMessage());
                    e.printStackTrace();
                }
            }
            
            // Get subscription data
            boolean isSubscribed = false;
            int subscriptionCount = 0;
            
            if (user != null) {
                try {
                    isSubscribed = SubscriptionRepository.isSubscribed(user.getUser_id(), video.getChannel_id());
                } catch (Exception e) {
                    System.out.println("Error checking subscription: " + e.getMessage());
                    e.printStackTrace();
                }
            }
            
            try {
                subscriptionCount = SubscriptionRepository.getSubscriptionCount(video.getChannel_id());
            } catch (Exception e) {
                System.out.println("Error getting subscription count: " + e.getMessage());
                e.printStackTrace();
            }
            
            // Check if user has previous watch history for this video
            int progressSeconds = 0;
            if (user != null) {
                try {
                    model.HistoryBean history = HistoryRepository.getWatchHistoryByVideo(user.getUser_id(), videoId);
                    if (history != null && history.getProgress_seconds() > 0) {
                        progressSeconds = history.getProgress_seconds();
                        // Don't set to more than 95% of video duration
                        if (video.getDuration() > 0 && progressSeconds > video.getDuration() * 0.95) {
                            progressSeconds = (int) (video.getDuration() * 0.95);
                        }
                    }
                } catch (Exception e) {
                    System.out.println("Error getting watch progress: " + e.getMessage());
                    e.printStackTrace();
                }
            }
            
            // Set all attributes for JSP
            request.setAttribute("video", video);
            request.setAttribute("channelName", channelName);
            request.setAttribute("likeCount", likeCount);
            request.setAttribute("dislikeCount", dislikeCount);
            request.setAttribute("userLiked", userLiked);
            request.setAttribute("userDisliked", userDisliked);
            request.setAttribute("isSubscribed", isSubscribed);
            request.setAttribute("subscriptionCount", subscriptionCount);
            request.setAttribute("progressSeconds", progressSeconds); // Add progress for resume watching
            
            request.getRequestDispatcher("watch_video.jsp").forward(request, response);
            
        } catch (Exception e) {
            System.out.println("Watch video error: " + e.getMessage());
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/videoServlet");
        }
    }
}