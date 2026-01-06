package repository;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

import model.VideoBean;

public class VideoLikeRepository {
    
    public static boolean toggleLike(int videoId, int userId, boolean isLike) throws ClassNotFoundException {
        System.out.println("DEBUG: toggleLike called with videoId=" + videoId + 
                         ", userId=" + userId + ", isLike=" + isLike);
        
        Connection con = null;
        PreparedStatement checkPs = null;
        PreparedStatement updatePs = null;
        PreparedStatement deletePs = null;
        PreparedStatement insertPs = null;
        PreparedStatement updateVideoPs = null;
        ResultSet rs = null;
        
        try {
            con = DBConnection.getConnection();
            System.out.println("DEBUG: Database connection established");
            
            // Check if user already liked/disliked this video
            String checkSql = "SELECT like_id, is_like FROM video_likes WHERE video_id = ? AND user_id = ?";
            System.out.println("DEBUG: Executing check query: " + checkSql);
            checkPs = con.prepareStatement(checkSql);
            checkPs.setInt(1, videoId);
            checkPs.setInt(2, userId);
            rs = checkPs.executeQuery();
            
            if (rs.next()) {
                // User already has a reaction
                int existingLikeId = rs.getInt("like_id");
                boolean existingIsLike = rs.getBoolean("is_like");
                System.out.println("DEBUG: Existing reaction found - like_id=" + existingLikeId + 
                                 ", is_like=" + existingIsLike);
                
                if (existingIsLike == isLike) {
                    // Remove the like/dislike (toggle off)
                    System.out.println("DEBUG: Removing existing reaction (same type)");
                    String deleteSql = "DELETE FROM video_likes WHERE like_id = ?";
                    deletePs = con.prepareStatement(deleteSql);
                    deletePs.setInt(1, existingLikeId);
                    deletePs.executeUpdate();
                    
                    // Update video counts
                    String updateVideoSql = isLike ? 
                        "UPDATE videos SET likes_count = GREATEST(likes_count - 1, 0) WHERE video_id = ?" :
                        "UPDATE videos SET dislikes_count = GREATEST(dislikes_count - 1, 0) WHERE video_id = ?";
                    updateVideoPs = con.prepareStatement(updateVideoSql);
                    updateVideoPs.setInt(1, videoId);
                    updateVideoPs.executeUpdate();
                    
                    return false; // Removed reaction
                } else {
                    // Change from like to dislike or vice versa
                    System.out.println("DEBUG: Changing reaction type");
                    String updateSql = "UPDATE video_likes SET is_like = ? WHERE like_id = ?";
                    updatePs = con.prepareStatement(updateSql);
                    updatePs.setBoolean(1, isLike);
                    updatePs.setInt(2, existingLikeId);
                    updatePs.executeUpdate();
                    
                    // Update video counts (decrement old, increment new)
                    String decrementSql = existingIsLike ?
                        "UPDATE videos SET likes_count = GREATEST(likes_count - 1, 0) WHERE video_id = ?" :
                        "UPDATE videos SET dislikes_count = GREATEST(dislikes_count - 1, 0) WHERE video_id = ?";
                    updateVideoPs = con.prepareStatement(decrementSql);
                    updateVideoPs.setInt(1, videoId);
                    updateVideoPs.executeUpdate();
                    
                    String incrementSql = isLike ?
                        "UPDATE videos SET likes_count = likes_count + 1 WHERE video_id = ?" :
                        "UPDATE videos SET dislikes_count = dislikes_count + 1 WHERE video_id = ?";
                    updateVideoPs = con.prepareStatement(incrementSql);
                    updateVideoPs.setInt(1, videoId);
                    updateVideoPs.executeUpdate();
                    
                    return true; // Changed reaction
                }
            } else {
                // User hasn't reacted yet - add new reaction
                System.out.println("DEBUG: No existing reaction - adding new one");
                String insertSql = "INSERT INTO video_likes (video_id, user_id, is_like) VALUES (?, ?, ?)";
                insertPs = con.prepareStatement(insertSql);
                insertPs.setInt(1, videoId);
                insertPs.setInt(2, userId);
                insertPs.setBoolean(3, isLike);
                insertPs.executeUpdate();
                
                // Update video counts
                String updateVideoSql = isLike ?
                    "UPDATE videos SET likes_count = likes_count + 1 WHERE video_id = ?" :
                    "UPDATE videos SET dislikes_count = dislikes_count + 1 WHERE video_id = ?";
                updateVideoPs = con.prepareStatement(updateVideoSql);
                updateVideoPs.setInt(1, videoId);
                updateVideoPs.executeUpdate();
                
                return true; // Added reaction
            }
            
        } catch (SQLException e) {
            System.out.println("DEBUG: SQL Exception in toggleLike: " + e.getMessage());
            System.out.println("DEBUG: SQL State: " + e.getSQLState());
            System.out.println("DEBUG: Error Code: " + e.getErrorCode());
            e.printStackTrace();
            return false;
        } finally {
            // Close resources
            try {
                if (rs != null) rs.close();
                if (checkPs != null) checkPs.close();
                if (updatePs != null) updatePs.close();
                if (deletePs != null) deletePs.close();
                if (insertPs != null) insertPs.close();
                if (updateVideoPs != null) updateVideoPs.close();
                if (con != null) con.close();
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
    }
    
    public static boolean getUserReaction(int videoId, int userId) throws ClassNotFoundException {
        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        
        try {
            con = DBConnection.getConnection();
            String sql = "SELECT is_like FROM video_likes WHERE video_id = ? AND user_id = ?";
            ps = con.prepareStatement(sql);
            ps.setInt(1, videoId);
            ps.setInt(2, userId);
            rs = ps.executeQuery();
            
            if (rs.next()) {
                return rs.getBoolean("is_like"); // true for like, false for dislike
            }
            return false; // No reaction
        } catch (SQLException e) {
            System.out.println("Get user reaction error: " + e.getMessage());
            e.printStackTrace();
            return false;
        } finally {
            try {
                if (rs != null) rs.close();
                if (ps != null) ps.close();
                if (con != null) con.close();
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
    }
    
    public static int[] getLikeDislikeCounts(int videoId) throws ClassNotFoundException {
        int[] counts = new int[2]; // [likes, dislikes]
        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        
        try {
            con = DBConnection.getConnection();
            
            // Get likes count from video_likes table
            String likesSql = "SELECT COUNT(*) as likes FROM video_likes WHERE video_id = ? AND is_like = true";
            ps = con.prepareStatement(likesSql);
            ps.setInt(1, videoId);
            rs = ps.executeQuery();
            if (rs.next()) {
                counts[0] = rs.getInt("likes");
            }
            rs.close();
            ps.close();
            
            // Get dislikes count
            String dislikesSql = "SELECT COUNT(*) as dislikes FROM video_likes WHERE video_id = ? AND is_like = false";
            ps = con.prepareStatement(dislikesSql);
            ps.setInt(1, videoId);
            rs = ps.executeQuery();
            if (rs.next()) {
                counts[1] = rs.getInt("dislikes");
            }
            
        } catch (SQLException e) {
            System.out.println("Get like/dislike counts error: " + e.getMessage());
            e.printStackTrace();
        } finally {
            try {
                if (rs != null) rs.close();
                if (ps != null) ps.close();
                if (con != null) con.close();
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
        return counts;
    }
    
 // Get all videos liked by a user
    public static List<VideoBean> getLikedVideos(int userId) throws ClassNotFoundException {
        List<VideoBean> likedVideos = new ArrayList<>();
        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        
        try {
            con = DBConnection.getConnection();
            String sql = "SELECT v.*, c.channel_name FROM videos v " +
                        "INNER JOIN video_likes vl ON v.video_id = vl.video_id " +
                        "INNER JOIN channel c ON v.channel_id = c.channel_id " +
                        "WHERE vl.user_id = ? AND vl.is_like = true " +
                        "ORDER BY vl.created_at DESC";
            
            ps = con.prepareStatement(sql);
            ps.setInt(1, userId);
            rs = ps.executeQuery();
            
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
                
                likedVideos.add(video);
            }
            
        } catch (SQLException e) {
            System.out.println("Get liked videos error: " + e.getMessage());
            e.printStackTrace();
        } finally {
            try {
                if (rs != null) rs.close();
                if (ps != null) ps.close();
                if (con != null) con.close();
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
        return likedVideos;
    }

    // Check if a video is liked by user
    public static boolean isVideoLiked(int videoId, int userId) throws ClassNotFoundException {
        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        
        try {
            con = DBConnection.getConnection();
            String sql = "SELECT COUNT(*) as count FROM video_likes WHERE video_id = ? AND user_id = ? AND is_like = true";
            ps = con.prepareStatement(sql);
            ps.setInt(1, videoId);
            ps.setInt(2, userId);
            rs = ps.executeQuery();
            
            if (rs.next()) {
                return rs.getInt("count") > 0;
            }
            return false;
            
        } catch (SQLException e) {
            System.out.println("Check if video liked error: " + e.getMessage());
            e.printStackTrace();
            return false;
        } finally {
            try {
                if (rs != null) rs.close();
                if (ps != null) ps.close();
                if (con != null) con.close();
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
    }
}