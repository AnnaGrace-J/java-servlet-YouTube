package controller;

import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet("/updateViewCountServlet")
public class UpdateViewCountServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    
    public UpdateViewCountServlet() {
        super();
    }

    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String videoIdStr = request.getParameter("videoId");
        
        if (videoIdStr == null || videoIdStr.isEmpty()) {
            response.getWriter().write("error");
            return;
        }
        
        try {
            int videoId = Integer.parseInt(videoIdStr);
            
            // Get session
            HttpSession session = request.getSession();
            
            // Create session keys
            String viewCountedKey = "video_viewed_" + videoId;
            String watchStartKey = "video_watch_start_" + videoId;
            
            // Check if view already counted in this session
            if (session.getAttribute(viewCountedKey) != null) {
                response.getWriter().write("already_counted");
                return;
            }
            
            // Get or create watch start time
            Long watchStartTime = (Long) session.getAttribute(watchStartKey);
            long currentTime = System.currentTimeMillis();
            
            if (watchStartTime == null) {
                // First time watching - set start time
                session.setAttribute(watchStartKey, currentTime);
                response.getWriter().write("watch_started");
                return;
            }
            
            // Calculate how long user has been watching (in seconds)
            long watchDurationSeconds = (currentTime - watchStartTime) / 1000;
            
            // Get video duration from database
            int videoDuration = getVideoDuration(videoId);
            
            if (videoDuration <= 0) {
                // If we can't get duration, count view anyway
                countView(videoId, session, viewCountedKey);
                response.getWriter().write("success");
                return;
            }
            
            // Check if user watched at least 1/3 of the video
            int oneThirdDuration = videoDuration / 3;
            
            System.out.println("DEBUG: Watch duration: " + watchDurationSeconds + 
                             "s, Video duration: " + videoDuration + 
                             "s, Required: " + oneThirdDuration + "s");
            
            if (watchDurationSeconds >= oneThirdDuration) {
                // User watched enough - count the view
                countView(videoId, session, viewCountedKey);
                // Remove watch start time since view is counted
                session.removeAttribute(watchStartKey);
                response.getWriter().write("success");
            } else {
                // Not enough time yet
                response.getWriter().write("not_enough_time:" + watchDurationSeconds);
            }
            
        } catch (Exception e) {
            System.out.println("Update view count error: " + e.getMessage());
            e.printStackTrace();
            response.getWriter().write("error");
        }
    }
    
    // Helper method to get video duration
    private int getVideoDuration(int videoId) throws Exception {
        java.sql.Connection con = null;
        java.sql.PreparedStatement ps = null;
        java.sql.ResultSet rs = null;
        
        try {
            con = repository.DBConnection.getConnection();
            String sql = "SELECT duration FROM videos WHERE video_id = ?";
            ps = con.prepareStatement(sql);
            ps.setInt(1, videoId);
            rs = ps.executeQuery();
            
            if (rs.next()) {
                return rs.getInt("duration");
            }
            return 0;
            
        } finally {
            if (rs != null) try { rs.close(); } catch (Exception e) {}
            if (ps != null) try { ps.close(); } catch (Exception e) {}
            if (con != null) try { con.close(); } catch (Exception e) {}
        }
    }
    
    // Helper method to count view
    private void countView(int videoId, HttpSession session, String viewCountedKey) throws Exception {
        // Mark as viewed in this session
        session.setAttribute(viewCountedKey, true);
        
        // Update view count in database
        java.sql.Connection con = repository.DBConnection.getConnection();
        
        try {
            // Update video views
            String sql = "UPDATE videos SET views_count = views_count + 1 WHERE video_id = ?";
            java.sql.PreparedStatement ps = con.prepareStatement(sql);
            ps.setInt(1, videoId);
            ps.executeUpdate();
            ps.close();
            
            // Update channel total views
            String updateChannelSql = "UPDATE channel c " +
                                     "SET total_views = (SELECT SUM(views_count) FROM videos WHERE channel_id = c.channel_id) " +
                                     "WHERE channel_id = (SELECT channel_id FROM videos WHERE video_id = ?)";
            java.sql.PreparedStatement ps2 = con.prepareStatement(updateChannelSql);
            ps2.setInt(1, videoId);
            ps2.executeUpdate();
            ps2.close();
            
        } finally {
            if (con != null) try { con.close(); } catch (Exception e) {}
        }
    }
}