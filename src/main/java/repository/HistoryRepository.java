package repository;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

import model.HistoryBean;
import model.VideoBean;

public class HistoryRepository {
    
    // Add or update watch history
    public static boolean addOrUpdateWatchHistory(int videoId, int userId, int progressSeconds) throws ClassNotFoundException {
        Connection con = DBConnection.getConnection();
        String sql = "INSERT INTO watch_history (user_id, video_id, progress_seconds) VALUES (?, ?, ?) " +
                     "ON DUPLICATE KEY UPDATE progress_seconds = ?, watched_at = CURRENT_TIMESTAMP";
        try {
            PreparedStatement ps = con.prepareStatement(sql);
            ps.setInt(1, userId);
            ps.setInt(2, videoId);
            ps.setInt(3, progressSeconds);
            ps.setInt(4, progressSeconds);
            
            int row = ps.executeUpdate();
            return row > 0;
        } catch (SQLException e) {
            System.out.println("Add/update watch history error: " + e.getMessage());
            e.printStackTrace();
            return false;
        }
    }
    
    // Add watch history for non-logged-in users (using session ID or similar)
    public static boolean addWatchHistoryForAnon(int videoId, String sessionId, int progressSeconds) throws ClassNotFoundException {
        // For anonymous users, you might want to use a different approach
        // Since your table requires user_id, we need to handle this differently
        // Option 1: Create a temporary user for anonymous tracking
        // Option 2: Use a different table structure
        // For now, I'll assume you want to track logged-in users only
        System.out.println("Anonymous watch history not implemented in current schema");
        return false;
    }
    
    // Get watch history for a user
    public static List<HistoryBean> getWatchHistoryByUserId(int userId) throws ClassNotFoundException {
        List<HistoryBean> historyList = new ArrayList<>();
        Connection con = DBConnection.getConnection();
        String sql = "SELECT h.*, v.title as video_title, v.thumbnail, v.duration, v.views_count, " +
                     "c.channel_name FROM watch_history h " +
                     "JOIN videos v ON h.video_id = v.video_id " +
                     "JOIN channel c ON v.channel_id = c.channel_id " +
                     "WHERE h.user_id = ? ORDER BY h.watched_at DESC";
        try {
            PreparedStatement ps = con.prepareStatement(sql);
            ps.setInt(1, userId);
            ResultSet rs = ps.executeQuery();
            
            while (rs.next()) {
                HistoryBean history = new HistoryBean();
                history.setHistory_id(rs.getInt("history_id"));
                history.setUser_id(rs.getInt("user_id"));
                history.setVideo_id(rs.getInt("video_id"));
                history.setWatched_at(rs.getTimestamp("watched_at"));
                history.setProgress_seconds(rs.getInt("progress_seconds"));
                history.setVideo_title(rs.getString("video_title"));
                history.setThumbnail(rs.getString("thumbnail"));
                history.setDuration(rs.getInt("duration"));
                history.setViews_count(rs.getInt("views_count"));
                history.setChannel_name(rs.getString("channel_name"));
                
                historyList.add(history);
            }
        } catch (SQLException e) {
            System.out.println("Get watch history error: " + e.getMessage());
            e.printStackTrace();
        }
        return historyList;
    }
    
    // Delete a single watch history item
    public static boolean deleteWatchHistory(int historyId, int userId) throws ClassNotFoundException {
        Connection con = DBConnection.getConnection();
        String sql = "DELETE FROM watch_history WHERE history_id = ? AND user_id = ?";
        try {
            PreparedStatement ps = con.prepareStatement(sql);
            ps.setInt(1, historyId);
            ps.setInt(2, userId);
            
            int row = ps.executeUpdate();
            return row > 0;
        } catch (SQLException e) {
            System.out.println("Delete watch history error: " + e.getMessage());
            e.printStackTrace();
            return false;
        }
    }
    
    // Clear all watch history for a user
    public static boolean clearAllWatchHistory(int userId) throws ClassNotFoundException {
        Connection con = DBConnection.getConnection();
        String sql = "DELETE FROM watch_history WHERE user_id = ?";
        try {
            PreparedStatement ps = con.prepareStatement(sql);
            ps.setInt(1, userId);
            
            int row = ps.executeUpdate();
            return row > 0;
        } catch (SQLException e) {
            System.out.println("Clear all watch history error: " + e.getMessage());
            e.printStackTrace();
            return false;
        }
    }
    
    // Check if user has watched a video
    public static HistoryBean getWatchHistoryByVideo(int userId, int videoId) throws ClassNotFoundException {
        Connection con = DBConnection.getConnection();
        String sql = "SELECT * FROM watch_history WHERE user_id = ? AND video_id = ?";
        try {
            PreparedStatement ps = con.prepareStatement(sql);
            ps.setInt(1, userId);
            ps.setInt(2, videoId);
            ResultSet rs = ps.executeQuery();
            
            if (rs.next()) {
                HistoryBean history = new HistoryBean();
                history.setHistory_id(rs.getInt("history_id"));
                history.setUser_id(rs.getInt("user_id"));
                history.setVideo_id(rs.getInt("video_id"));
                history.setWatched_at(rs.getTimestamp("watched_at"));
                history.setProgress_seconds(rs.getInt("progress_seconds"));
                return history;
            }
        } catch (SQLException e) {
            System.out.println("Get watch history by video error: " + e.getMessage());
            e.printStackTrace();
        }
        return null;
    }
    
    // Update progress when user watches more of a video
    public static boolean updateWatchProgress(int userId, int videoId, int progressSeconds) throws ClassNotFoundException {
        Connection con = DBConnection.getConnection();
        String sql = "UPDATE watch_history SET progress_seconds = ?, watched_at = CURRENT_TIMESTAMP " +
                     "WHERE user_id = ? AND video_id = ?";
        try {
            PreparedStatement ps = con.prepareStatement(sql);
            ps.setInt(1, progressSeconds);
            ps.setInt(2, userId);
            ps.setInt(3, videoId);
            
            int row = ps.executeUpdate();
            return row > 0;
        } catch (SQLException e) {
            System.out.println("Update watch progress error: " + e.getMessage());
            e.printStackTrace();
            return false;
        }
    }
    
    // Get recently watched videos
    public static List<VideoBean> getRecentlyWatchedVideos(int userId, int limit) throws ClassNotFoundException {
        List<VideoBean> videoList = new ArrayList<>();
        Connection con = DBConnection.getConnection();
        String sql = "SELECT v.* FROM videos v " +
                     "JOIN watch_history h ON v.video_id = h.video_id " +
                     "WHERE h.user_id = ? ORDER BY h.watched_at DESC LIMIT ?";
        try {
            PreparedStatement ps = con.prepareStatement(sql);
            ps.setInt(1, userId);
            ps.setInt(2, limit);
            ResultSet rs = ps.executeQuery();
            
            while (rs.next()) {
                VideoBean video = new VideoBean();
                video.setVideo_id(rs.getInt("video_id"));
                video.setTitle(rs.getString("title"));
                video.setDescription(rs.getString("description"));
                video.setVideo_file(rs.getString("video_file"));
                video.setThumbnail(rs.getBytes("thumbnail"));
                video.setDuration(rs.getInt("duration"));
                video.setChannel_id(rs.getInt("channel_id"));
                video.setCategory_id(rs.getInt("category_id"));
                video.setViews_count(rs.getInt("views_count"));
                video.setLikes_count(rs.getInt("likes_count"));
                video.setDislikes_count(rs.getInt("dislikes_count"));
                video.setComment_count(rs.getInt("comment_count"));
                video.set_public(rs.getBoolean("is_public"));
                video.setCreated_at(rs.getTimestamp("created_at"));
                video.set_short(rs.getBoolean("is_short"));
                
                videoList.add(video);
            }
        } catch (SQLException e) {
            System.out.println("Get recently watched videos error: " + e.getMessage());
            e.printStackTrace();
        }
        return videoList;
    }
}