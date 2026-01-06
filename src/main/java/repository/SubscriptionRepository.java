package repository;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

public class SubscriptionRepository {
    
    // Check if user is subscribed to a channel
    public static boolean isSubscribed(int subscriberId, int channelId) throws ClassNotFoundException {
        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        
        try {
            con = DBConnection.getConnection();
            String sql = "SELECT subscription_id FROM subscriptions WHERE subscriber_id = ? AND channel_id = ?";
            ps = con.prepareStatement(sql);
            ps.setInt(1, subscriberId);
            ps.setInt(2, channelId);
            rs = ps.executeQuery();
            
            return rs.next(); // If there's a result, user is subscribed
        } catch (SQLException e) {
            System.out.println("Check subscription error: " + e.getMessage());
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
    
    // Toggle subscription (subscribe/unsubscribe)
    public static boolean toggleSubscription(int subscriberId, int channelId) throws ClassNotFoundException {
        Connection con = null;
        PreparedStatement checkPs = null;
        PreparedStatement insertPs = null;
        PreparedStatement deletePs = null;
        PreparedStatement updateChannelPs = null;
        ResultSet rs = null;
        
        try {
            con = DBConnection.getConnection();
            
            // Check if already subscribed
            String checkSql = "SELECT subscription_id FROM subscriptions WHERE subscriber_id = ? AND channel_id = ?";
            checkPs = con.prepareStatement(checkSql);
            checkPs.setInt(1, subscriberId);
            checkPs.setInt(2, channelId);
            rs = checkPs.executeQuery();
            
            if (rs.next()) {
                // Already subscribed - unsubscribe
                int subscriptionId = rs.getInt("subscription_id");
                String deleteSql = "DELETE FROM subscriptions WHERE subscription_id = ?";
                deletePs = con.prepareStatement(deleteSql);
                deletePs.setInt(1, subscriptionId);
                deletePs.executeUpdate();
                
                // Decrement channel subscriber count
                String updateSql = "UPDATE channel SET subscriber_count = GREATEST(subscriber_count - 1, 0) WHERE channel_id = ?";
                updateChannelPs = con.prepareStatement(updateSql);
                updateChannelPs.setInt(1, channelId);
                updateChannelPs.executeUpdate();
                
                return false; // Unsubscribed
            } else {
                // Not subscribed - subscribe
                String insertSql = "INSERT INTO subscriptions (subscriber_id, channel_id) VALUES (?, ?)";
                insertPs = con.prepareStatement(insertSql);
                insertPs.setInt(1, subscriberId);
                insertPs.setInt(2, channelId);
                insertPs.executeUpdate();
                
                // Increment channel subscriber count
                String updateSql = "UPDATE channel SET subscriber_count = subscriber_count + 1 WHERE channel_id = ?";
                updateChannelPs = con.prepareStatement(updateSql);
                updateChannelPs.setInt(1, channelId);
                updateChannelPs.executeUpdate();
                
                return true; // Subscribed
            }
            
        } catch (SQLException e) {
            System.out.println("Toggle subscription error: " + e.getMessage());
            e.printStackTrace();
            return false;
        } finally {
            try {
                if (rs != null) rs.close();
                if (checkPs != null) checkPs.close();
                if (insertPs != null) insertPs.close();
                if (deletePs != null) deletePs.close();
                if (updateChannelPs != null) updateChannelPs.close();
                if (con != null) con.close();
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
    }
    
    // Get subscription count for a channel
    public static int getSubscriptionCount(int channelId) throws ClassNotFoundException {
        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        
        try {
            con = DBConnection.getConnection();
            String sql = "SELECT COUNT(*) as count FROM subscriptions WHERE channel_id = ?";
            ps = con.prepareStatement(sql);
            ps.setInt(1, channelId);
            rs = ps.executeQuery();
            
            if (rs.next()) {
                return rs.getInt("count");
            }
            return 0;
        } catch (SQLException e) {
            System.out.println("Get subscription count error: " + e.getMessage());
            e.printStackTrace();
            return 0;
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
    
    // Get user's subscriptions
    public static java.util.List<Integer> getUserSubscriptions(int userId) throws ClassNotFoundException {
        java.util.List<Integer> subscriptions = new java.util.ArrayList<>();
        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        
        try {
            con = DBConnection.getConnection();
            String sql = "SELECT channel_id FROM subscriptions WHERE subscriber_id = ?";
            ps = con.prepareStatement(sql);
            ps.setInt(1, userId);
            rs = ps.executeQuery();
            
            while (rs.next()) {
                subscriptions.add(rs.getInt("channel_id"));
            }
            
        } catch (SQLException e) {
            System.out.println("Get user subscriptions error: " + e.getMessage());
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
        return subscriptions;
    }
    
 // Get subscribed channels with channel details and latest video
    public static java.util.List<model.ChannelBean> getSubscribedChannelsWithDetails(int userId) throws ClassNotFoundException {
        java.util.List<model.ChannelBean> channels = new java.util.ArrayList<>();
        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        
        try {
            con = DBConnection.getConnection();
            String sql = "SELECT c.*, " +
                        "(SELECT COUNT(*) FROM subscriptions WHERE channel_id = c.channel_id) as subscriber_count, " +
                        "(SELECT COUNT(*) FROM videos WHERE channel_id = c.channel_id AND is_public = 1) as video_count, " +
                        "s.created_at as subscribed_date " +
                        "FROM subscriptions s " +
                        "INNER JOIN channel c ON s.channel_id = c.channel_id " +
                        "WHERE s.subscriber_id = ? " +
                        "ORDER BY s.created_at DESC";
            
            ps = con.prepareStatement(sql);
            ps.setInt(1, userId);
            rs = ps.executeQuery();
            
            while (rs.next()) {
                model.ChannelBean channel = new model.ChannelBean();
                channel.setChannel_id(rs.getInt("channel_id"));
                channel.setChannel_name(rs.getString("channel_name"));
                channel.setChannel_description(rs.getString("description"));
                channel.setProfile_picture(rs.getBytes("profile_picture"));
                channel.setUser_id(rs.getInt("user_id"));
                channel.setCreated_at(rs.getTimestamp("created_at"));
                channel.setSubscriber_count(rs.getInt("subscriber_count"));
                
                channels.add(channel);
            }
            
        } catch (SQLException e) {
            System.out.println("Get subscribed channels with details error: " + e.getMessage());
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
        return channels;
    }

    // Get latest videos from subscribed channels
    public static java.util.List<model.VideoBean> getLatestVideosFromSubscriptions(int userId, int limit) throws ClassNotFoundException {
        java.util.List<model.VideoBean> videos = new java.util.ArrayList<>();
        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        
        try {
            con = DBConnection.getConnection();
            String sql = "SELECT v.*, c.channel_name " +
                        "FROM videos v " +
                        "INNER JOIN channel c ON v.channel_id = c.channel_id " +
                        "WHERE v.channel_id IN (SELECT channel_id FROM subscriptions WHERE subscriber_id = ?) " +
                        "AND v.is_public = 1 " +
                        "ORDER BY v.created_at DESC " +
                        "LIMIT ?";
            
            ps = con.prepareStatement(sql);
            ps.setInt(1, userId);
            ps.setInt(2, limit);
            rs = ps.executeQuery();
            
            while (rs.next()) {
                model.VideoBean video = new model.VideoBean();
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
                video.set_short(rs.getBoolean("is_short") || rs.getInt("duration") <= 60);
                
                videos.add(video);
            }
            
        } catch (SQLException e) {
            System.out.println("Get latest videos from subscriptions error: " + e.getMessage());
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
        return videos;
    }

    // Get subscription count for a user
    public static int getUserSubscriptionCount(int userId) throws ClassNotFoundException {
        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        
        try {
            con = DBConnection.getConnection();
            String sql = "SELECT COUNT(*) as count FROM subscriptions WHERE subscriber_id = ?";
            ps = con.prepareStatement(sql);
            ps.setInt(1, userId);
            rs = ps.executeQuery();
            
            if (rs.next()) {
                return rs.getInt("count");
            }
            return 0;
        } catch (SQLException e) {
            System.out.println("Get user subscription count error: " + e.getMessage());
            e.printStackTrace();
            return 0;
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