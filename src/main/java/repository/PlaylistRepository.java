package repository;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

import model.PlaylistBean;
import model.PlaylistItemBean;
import model.VideoBean;

public class PlaylistRepository {
    
    // Create a new playlist
    public static int createPlaylist(PlaylistBean playlist) throws ClassNotFoundException {
        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        
        try {
            con = DBConnection.getConnection();
            String sql = "INSERT INTO playlists (channel_id, title, description, is_public) VALUES (?, ?, ?, ?)";
            
            ps = con.prepareStatement(sql, PreparedStatement.RETURN_GENERATED_KEYS);
            ps.setInt(1, playlist.getChannel_id());
            ps.setString(2, playlist.getTitle());
            ps.setString(3, playlist.getDescription());
            ps.setBoolean(4, playlist.is_public());
            
            int rowsAffected = ps.executeUpdate();
            
            if (rowsAffected > 0) {
                rs = ps.getGeneratedKeys();
                if (rs.next()) {
                    return rs.getInt(1); // Return the generated playlist_id
                }
            }
            return -1;
            
        } catch (SQLException e) {
            System.out.println("Create playlist error: " + e.getMessage());
            e.printStackTrace();
            return -1;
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
    
    // Get playlists by channel ID
    public static List<PlaylistBean> getPlaylistsByChannelId(int channelId) throws ClassNotFoundException {
        List<PlaylistBean> playlists = new ArrayList<>();
        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        
        try {
            con = DBConnection.getConnection();
            String sql = "SELECT p.*, c.channel_name, " +
                        "(SELECT COUNT(*) FROM playlist_items pi WHERE pi.playlist_id = p.playlist_id) as video_count " +
                        "FROM playlists p " +
                        "INNER JOIN channel c ON p.channel_id = c.channel_id " +
                        "WHERE p.channel_id = ? " +
                        "ORDER BY p.created_at DESC";
            
            ps = con.prepareStatement(sql);
            ps.setInt(1, channelId);
            rs = ps.executeQuery();
            
            while (rs.next()) {
                PlaylistBean playlist = new PlaylistBean();
                playlist.setPlaylist_id(rs.getInt("playlist_id"));
                playlist.setChannel_id(rs.getInt("channel_id"));
                playlist.setTitle(rs.getString("title"));
                playlist.setDescription(rs.getString("description"));
                playlist.set_public(rs.getBoolean("is_public"));
                playlist.setCreated_at(rs.getTimestamp("created_at"));
                playlist.setUpdated_at(rs.getTimestamp("updated_at"));
                playlist.setChannel_name(rs.getString("channel_name"));
                playlist.setVideo_count(rs.getInt("video_count"));
                
                playlists.add(playlist);
            }
            
        } catch (SQLException e) {
            System.out.println("Get playlists by channel error: " + e.getMessage());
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
        return playlists;
    }
    
    // Get playlist by ID
    public static PlaylistBean getPlaylistById(int playlistId) throws ClassNotFoundException {
        PlaylistBean playlist = null;
        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        
        try {
            con = DBConnection.getConnection();
            String sql = "SELECT p.*, c.channel_name, " +
                        "(SELECT COUNT(*) FROM playlist_items pi WHERE pi.playlist_id = p.playlist_id) as video_count " +
                        "FROM playlists p " +
                        "INNER JOIN channel c ON p.channel_id = c.channel_id " +
                        "WHERE p.playlist_id = ?";
            
            ps = con.prepareStatement(sql);
            ps.setInt(1, playlistId);
            rs = ps.executeQuery();
            
            if (rs.next()) {
                playlist = new PlaylistBean();
                playlist.setPlaylist_id(rs.getInt("playlist_id"));
                playlist.setChannel_id(rs.getInt("channel_id"));
                playlist.setTitle(rs.getString("title"));
                playlist.setDescription(rs.getString("description"));
                playlist.set_public(rs.getBoolean("is_public"));
                playlist.setCreated_at(rs.getTimestamp("created_at"));
                playlist.setUpdated_at(rs.getTimestamp("updated_at"));
                playlist.setChannel_name(rs.getString("channel_name"));
                playlist.setVideo_count(rs.getInt("video_count"));
            }
            
        } catch (SQLException e) {
            System.out.println("Get playlist by ID error: " + e.getMessage());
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
        return playlist;
    }
    
    // Get videos in a playlist
    public static List<PlaylistItemBean> getPlaylistVideos(int playlistId) throws ClassNotFoundException {
        List<PlaylistItemBean> playlistItems = new ArrayList<>();
        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        
        try {
            con = DBConnection.getConnection();
            String sql = "SELECT pi.*, v.title as video_title, v.duration, v.views_count, c.channel_name " +
                        "FROM playlist_items pi " +
                        "INNER JOIN videos v ON pi.video_id = v.video_id " +
                        "INNER JOIN channel c ON v.channel_id = c.channel_id " +
                        "WHERE pi.playlist_id = ? " +
                        "ORDER BY pi.position ASC, pi.added_at ASC";
            
            ps = con.prepareStatement(sql);
            ps.setInt(1, playlistId);
            rs = ps.executeQuery();
            
            while (rs.next()) {
                PlaylistItemBean item = new PlaylistItemBean();
                item.setItem_id(rs.getInt("item_id"));
                item.setPlaylist_id(rs.getInt("playlist_id"));
                item.setVideo_id(rs.getInt("video_id"));
                item.setPosition(rs.getInt("position"));
                item.setAdded_at(rs.getTimestamp("added_at"));
                item.setVideo_title(rs.getString("video_title"));
                item.setDuration(rs.getInt("duration"));
                item.setChannel_name(rs.getString("channel_name"));
                item.setViews_count(rs.getInt("views_count"));
                
                playlistItems.add(item);
            }
            
        } catch (SQLException e) {
            System.out.println("Get playlist videos error: " + e.getMessage());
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
        return playlistItems;
    }
    
    // Add video to playlist
    public static boolean addVideoToPlaylist(int playlistId, int videoId) throws ClassNotFoundException {
        Connection con = null;
        PreparedStatement ps = null;
        
        try {
            // First check if video already exists in playlist
            if (isVideoInPlaylist(playlistId, videoId)) {
                return false; // Video already in playlist
            }
            
            // Get next position
            int nextPosition = getNextPosition(playlistId);
            
            con = DBConnection.getConnection();
            String sql = "INSERT INTO playlist_items (playlist_id, video_id, position) VALUES (?, ?, ?)";
            
            ps = con.prepareStatement(sql);
            ps.setInt(1, playlistId);
            ps.setInt(2, videoId);
            ps.setInt(3, nextPosition);
            
            int rowsAffected = ps.executeUpdate();
            return rowsAffected > 0;
            
        } catch (SQLException e) {
            System.out.println("Add video to playlist error: " + e.getMessage());
            e.printStackTrace();
            return false;
        } finally {
            try {
                if (ps != null) ps.close();
                if (con != null) con.close();
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
    }
    
    // Remove video from playlist
    public static boolean removeVideoFromPlaylist(int playlistId, int videoId) throws ClassNotFoundException {
        Connection con = null;
        PreparedStatement ps = null;
        
        try {
            con = DBConnection.getConnection();
            String sql = "DELETE FROM playlist_items WHERE playlist_id = ? AND video_id = ?";
            
            ps = con.prepareStatement(sql);
            ps.setInt(1, playlistId);
            ps.setInt(2, videoId);
            
            int rowsAffected = ps.executeUpdate();
            return rowsAffected > 0;
            
        } catch (SQLException e) {
            System.out.println("Remove video from playlist error: " + e.getMessage());
            e.printStackTrace();
            return false;
        } finally {
            try {
                if (ps != null) ps.close();
                if (con != null) con.close();
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
    }
    
    // Update playlist
    public static boolean updatePlaylist(PlaylistBean playlist) throws ClassNotFoundException {
        Connection con = null;
        PreparedStatement ps = null;
        
        try {
            con = DBConnection.getConnection();
            String sql = "UPDATE playlists SET title = ?, description = ?, is_public = ? WHERE playlist_id = ?";
            
            ps = con.prepareStatement(sql);
            ps.setString(1, playlist.getTitle());
            ps.setString(2, playlist.getDescription());
            ps.setBoolean(3, playlist.is_public());
            ps.setInt(4, playlist.getPlaylist_id());
            
            int rowsAffected = ps.executeUpdate();
            return rowsAffected > 0;
            
        } catch (SQLException e) {
            System.out.println("Update playlist error: " + e.getMessage());
            e.printStackTrace();
            return false;
        } finally {
            try {
                if (ps != null) ps.close();
                if (con != null) con.close();
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
    }
    
    // Delete playlist
    public static boolean deletePlaylist(int playlistId) throws ClassNotFoundException {
        Connection con = null;
        PreparedStatement ps = null;
        
        try {
            con = DBConnection.getConnection();
            String sql = "DELETE FROM playlists WHERE playlist_id = ?";
            
            ps = con.prepareStatement(sql);
            ps.setInt(1, playlistId);
            
            int rowsAffected = ps.executeUpdate();
            return rowsAffected > 0;
            
        } catch (SQLException e) {
            System.out.println("Delete playlist error: " + e.getMessage());
            e.printStackTrace();
            return false;
        } finally {
            try {
                if (ps != null) ps.close();
                if (con != null) con.close();
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
    }
    
    // Helper method: Check if video is already in playlist
    private static boolean isVideoInPlaylist(int playlistId, int videoId) throws ClassNotFoundException {
        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        
        try {
            con = DBConnection.getConnection();
            String sql = "SELECT COUNT(*) as count FROM playlist_items WHERE playlist_id = ? AND video_id = ?";
            
            ps = con.prepareStatement(sql);
            ps.setInt(1, playlistId);
            ps.setInt(2, videoId);
            rs = ps.executeQuery();
            
            if (rs.next()) {
                return rs.getInt("count") > 0;
            }
            return false;
            
        } catch (SQLException e) {
            System.out.println("Check video in playlist error: " + e.getMessage());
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
    
    // Helper method: Get next position in playlist
    private static int getNextPosition(int playlistId) throws ClassNotFoundException {
        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        
        try {
            con = DBConnection.getConnection();
            String sql = "SELECT MAX(position) as max_position FROM playlist_items WHERE playlist_id = ?";
            
            ps = con.prepareStatement(sql);
            ps.setInt(1, playlistId);
            rs = ps.executeQuery();
            
            if (rs.next()) {
                int maxPos = rs.getInt("max_position");
                return maxPos + 1;
            }
            return 1; // First item
            
        } catch (SQLException e) {
            System.out.println("Get next position error: " + e.getMessage());
            e.printStackTrace();
            return 1;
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
    
    // Get user's playlists (for sidebar)
    public static List<PlaylistBean> getUserPlaylists(int userId) throws ClassNotFoundException {
        List<PlaylistBean> playlists = new ArrayList<>();
        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        
        try {
            con = DBConnection.getConnection();
            String sql = "SELECT p.*, c.channel_name, " +
                        "(SELECT COUNT(*) FROM playlist_items pi WHERE pi.playlist_id = p.playlist_id) as video_count " +
                        "FROM playlists p " +
                        "INNER JOIN channel c ON p.channel_id = c.channel_id " +
                        "WHERE c.user_id = ? AND p.is_public = 1 " +
                        "ORDER BY p.created_at DESC " +
                        "LIMIT 10";
            
            ps = con.prepareStatement(sql);
            ps.setInt(1, userId);
            rs = ps.executeQuery();
            
            while (rs.next()) {
                PlaylistBean playlist = new PlaylistBean();
                playlist.setPlaylist_id(rs.getInt("playlist_id"));
                playlist.setChannel_id(rs.getInt("channel_id"));
                playlist.setTitle(rs.getString("title"));
                playlist.setDescription(rs.getString("description"));
                playlist.set_public(rs.getBoolean("is_public"));
                playlist.setCreated_at(rs.getTimestamp("created_at"));
                playlist.setUpdated_at(rs.getTimestamp("updated_at"));
                playlist.setChannel_name(rs.getString("channel_name"));
                playlist.setVideo_count(rs.getInt("video_count"));
                
                playlists.add(playlist);
            }
            
        } catch (SQLException e) {
            System.out.println("Get user playlists error: " + e.getMessage());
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
        return playlists;
    }
    
    public static List<PlaylistBean> getPublicPlaylistsByChannelId(int channelId) throws ClassNotFoundException {
        List<PlaylistBean> playlists = new ArrayList<>();
        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        
        try {
            con = DBConnection.getConnection();
            String sql = "SELECT p.*, c.channel_name, " +
                        "(SELECT COUNT(*) FROM playlist_items pi WHERE pi.playlist_id = p.playlist_id) as video_count " +
                        "FROM playlists p " +
                        "INNER JOIN channel c ON p.channel_id = c.channel_id " +
                        "WHERE p.channel_id = ? AND p.is_public = 1 " +
                        "ORDER BY p.created_at DESC";
            
            ps = con.prepareStatement(sql);
            ps.setInt(1, channelId);
            rs = ps.executeQuery();
            
            while (rs.next()) {
                PlaylistBean playlist = new PlaylistBean();
                playlist.setPlaylist_id(rs.getInt("playlist_id"));
                playlist.setChannel_id(rs.getInt("channel_id"));
                playlist.setTitle(rs.getString("title"));
                playlist.setDescription(rs.getString("description"));
                playlist.set_public(rs.getBoolean("is_public"));
                playlist.setCreated_at(rs.getTimestamp("created_at"));
                playlist.setUpdated_at(rs.getTimestamp("updated_at"));
                playlist.setChannel_name(rs.getString("channel_name"));
                playlist.setVideo_count(rs.getInt("video_count"));
                
                playlists.add(playlist);
            }
            
        } catch (SQLException e) {
            System.out.println("Get public playlists by channel error: " + e.getMessage());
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
        return playlists;
    }
}