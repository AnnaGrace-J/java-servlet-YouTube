package repository;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

import model.VideoBean;

public class VideoRepository {
	public static int saveVideo(VideoBean video) throws ClassNotFoundException {
        int row = 0;
        Connection con = DBConnection.getConnection();
        // Update SQL to include is_short
        String sql = "INSERT INTO videos(title, description, video_file, thumbnail, duration, channel_id, category_id, is_short) VALUES (?, ?, ?, ?, ?, ?, ?, ?)";
        try {
            PreparedStatement ps = con.prepareStatement(sql);
            ps.setString(1, video.getTitle());
            ps.setString(2, video.getDescription());
            ps.setString(3, video.getVideo_file());    // File path (VARCHAR)
            ps.setBytes(4, video.getThumbnail());      // BLOB
            ps.setInt(5, video.getDuration());
            ps.setInt(6, video.getChannel_id());
            
            if (video.getCategory_id() > 0) {
                ps.setInt(7, video.getCategory_id());
            } else {
                ps.setNull(7, java.sql.Types.INTEGER);
            }
            
            // Set is_short based on duration (≤60 seconds = short)
            boolean isShort = video.getDuration() <= 60;
            ps.setBoolean(8, isShort);
            
            row = ps.executeUpdate();
        } catch (SQLException e) {
            System.out.print("Video insert error: " + e.getMessage());
            e.printStackTrace();
        }
        return row;
    }
	
	public static List<VideoBean> getVideoByChannelId(int channel_id) throws ClassNotFoundException{
	    List<VideoBean> videoList = new ArrayList<>();
	    Connection con = DBConnection.getConnection();
	    String sql = "SELECT * FROM videos WHERE channel_id = ? ORDER BY created_at DESC";
	    try {
	        PreparedStatement ps = con.prepareStatement(sql);
	        ps.setInt(1, channel_id);
	        ResultSet rs = ps.executeQuery();
	        while(rs.next()) {
	            VideoBean video = new VideoBean();
	            video.setVideo_id(rs.getInt("video_id"));
	            video.setTitle(rs.getString("title"));
	            video.setDescription(rs.getString("description"));
	            video.setVideo_file(rs.getString("video_file"));    // Add this
	            video.setThumbnail(rs.getBytes("thumbnail"));       // Add this
	            video.setDuration(rs.getInt("duration"));
	            video.setChannel_id(rs.getInt("channel_id"));
	            video.setCategory_id(rs.getInt("category_id"));
	            video.setViews_count(rs.getInt("views_count"));
	            video.setLikes_count(rs.getInt("likes_count"));
	            video.setDislikes_count(rs.getInt("dislikes_count"));
	            video.setComment_count(rs.getInt("comment_count"));
	            video.set_public(rs.getBoolean("is_public"));
	            video.setCreated_at(rs.getTimestamp("created_at"));
	            videoList.add(video);
	        }
	    } catch (SQLException e) {
	        System.out.println("Get videos by channel error: " + e.getMessage());
	        e.printStackTrace();
	    }
	    return videoList;
	}

	public static VideoBean getVideoById(int videoId) throws ClassNotFoundException {
	    VideoBean video = null;
	    Connection con = DBConnection.getConnection();
	    String sql = "SELECT * FROM videos WHERE video_id = ?";
	    try {
	        PreparedStatement ps = con.prepareStatement(sql);
	        ps.setInt(1, videoId);
	        ResultSet rs = ps.executeQuery();
	         if(rs.next()) {
	                video = new VideoBean();
	                video.setVideo_id(rs.getInt("video_id"));
	                video.setTitle(rs.getString("title"));
	                video.setDescription(rs.getString("description"));
	                video.setVideo_file(rs.getString("video_file"));  // Add this
	                video.setThumbnail(rs.getBytes("thumbnail"));     // Add this - CRITICAL!
	                video.setDuration(rs.getInt("duration"));
	                video.setChannel_id(rs.getInt("channel_id"));
	                video.setCategory_id(rs.getInt("category_id"));
	                video.setViews_count(rs.getInt("views_count"));
	                video.setLikes_count(rs.getInt("likes_count"));
	                video.setDislikes_count(rs.getInt("dislikes_count"));
	                video.setComment_count(rs.getInt("comment_count"));
	                video.set_public(rs.getBoolean("is_public"));
	                video.setCreated_at(rs.getTimestamp("created_at"));
	            }
	    } catch (SQLException e) {
	        System.out.println("Get video by ID error: " + e.getMessage());
	        e.printStackTrace();
	    }
	    return video;
	}
	
	public static byte[] getThumbnail(int videoId) throws ClassNotFoundException {
		byte[] thumbnailBytes = null;
		Connection con = DBConnection.getConnection();
		 String sql = "SELECT thumbnail FROM videos WHERE video_id = ?";
		 try {
			PreparedStatement ps = con.prepareStatement(sql);
			ps.setInt(1, videoId);
			ResultSet rs = ps.executeQuery();
			if(rs.next()) {
				thumbnailBytes= rs.getBytes("thumbnail");
			}
		} catch (SQLException e) {
			System.out.println("Get thumbnail error: " + e.getMessage());
			e.printStackTrace();
		}
		return thumbnailBytes;
	}
	
	public static List<VideoBean> getVideosByUserId(int userId) throws ClassNotFoundException{
	    List<VideoBean> videoList = new ArrayList<>();
	     Connection con = DBConnection.getConnection();
	       String sql = "SELECT v.* FROM videos v INNER JOIN channel c ON v.channel_id = c.channel_id WHERE c.user_id = ? ORDER BY v.created_at DESC";
	       try {
	        PreparedStatement ps = con.prepareStatement(sql);
	        ps.setInt(1, userId);
	        ResultSet rs = ps.executeQuery();
	         while(rs.next()) {
	                VideoBean video = new VideoBean();
	                video.setVideo_id(rs.getInt("video_id"));
	                video.setTitle(rs.getString("title"));
	                video.setDescription(rs.getString("description"));
	                video.setVideo_file(rs.getString("video_file"));    // Add this
	                video.setThumbnail(rs.getBytes("thumbnail"));       // Add this
	                video.setDuration(rs.getInt("duration"));
	                video.setChannel_id(rs.getInt("channel_id"));
	                video.setCategory_id(rs.getInt("category_id"));
	                video.setViews_count(rs.getInt("views_count"));
	                video.setLikes_count(rs.getInt("likes_count"));
	                video.setDislikes_count(rs.getInt("dislikes_count"));
	                video.setComment_count(rs.getInt("comment_count"));
	                video.set_public(rs.getBoolean("is_public"));
	                video.setCreated_at(rs.getTimestamp("created_at"));
	                videoList.add(video);
	            }
	    } catch (SQLException e) {
	        System.out.println("Get videos by user error: " + e.getMessage());
	        e.printStackTrace();
	    }
	    return videoList;
	}	

	public static List<VideoBean> getTrendingVideos() throws ClassNotFoundException {
	    List<VideoBean> videoList = new ArrayList<>();
	    Connection con = DBConnection.getConnection();
	    String sql = "SELECT v.*, c.channel_name FROM videos v " +
	                 "INNER JOIN channel c ON v.channel_id = c.channel_id " +
	                 "WHERE v.is_public = 1 " +
	                 "ORDER BY v.views_count DESC, v.created_at DESC " +
	                 "LIMIT 10";
	    
	    try {
	        PreparedStatement ps = con.prepareStatement(sql);
	        ResultSet rs = ps.executeQuery();
	        while(rs.next()) {
	            VideoBean video = new VideoBean();
	            video.setVideo_id(rs.getInt("video_id"));
	            video.setTitle(rs.getString("title"));
	            video.setDescription(rs.getString("description"));
	            video.setVideo_file(rs.getString("video_file"));    // Add this
	            video.setThumbnail(rs.getBytes("thumbnail"));       // Add this
	            video.setDuration(rs.getInt("duration"));
	            video.setChannel_id(rs.getInt("channel_id"));
	            video.setCategory_id(rs.getInt("category_id"));
	            video.setViews_count(rs.getInt("views_count"));
	            video.setLikes_count(rs.getInt("likes_count"));
	            video.setDislikes_count(rs.getInt("dislikes_count"));
	            video.setComment_count(rs.getInt("comment_count"));
	            video.set_public(rs.getBoolean("is_public"));
	            video.setCreated_at(rs.getTimestamp("created_at"));
	            
	            videoList.add(video);
	        }
	    } catch (SQLException e) {
	        System.out.println("Get trending videos error: " + e.getMessage());
	        e.printStackTrace();
	    }
	    return videoList;
	}

	/**public static String getChannelName(int channelId) throws ClassNotFoundException {
	    String channelName = null;
	    Connection con = DBConnection.getConnection();
	    String sql = "SELECT channel_name FROM channel WHERE channel_id = ?";
	    try {
	        PreparedStatement ps = con.prepareStatement(sql);
	        ps.setInt(1, channelId);
	        ResultSet rs = ps.executeQuery();
	        if(rs.next()) {
	            channelName = rs.getString("channel_name");
	        }
	    } catch (SQLException e) {
	        System.out.println("Get channel name error: " + e.getMessage());
	        e.printStackTrace();
	    }
	    return channelName;
	}
	**/
	
	public static byte[] getVideoFile(int videoId) throws ClassNotFoundException {
	    byte[] videoBytes = null;
	    Connection con = DBConnection.getConnection();
	    String sql = "SELECT video_file FROM videos WHERE video_id = ?";
	    try {
	        PreparedStatement ps = con.prepareStatement(sql);
	        ps.setInt(1, videoId);
	        ResultSet rs = ps.executeQuery();
	        if(rs.next()) {
	            videoBytes = rs.getBytes("video_file");
	            System.out.println("DEBUG: Retrieved video ID " + videoId + 
	                             ", size: " + (videoBytes != null ? videoBytes.length : 0) + " bytes");
	            
	            // Check if it's actually a video file
	            if (videoBytes != null && videoBytes.length > 0) {
	                // Check first few bytes for MP4 signature
	                if (videoBytes.length > 8) {
	                    boolean isMP4 = (videoBytes[4] == 'f' && videoBytes[5] == 't' && 
	                                    videoBytes[6] == 'y' && videoBytes[7] == 'p');
	                    System.out.println("DEBUG: File appears to be MP4: " + isMP4);
	                }
	            }
	        } else {
	            System.out.println("DEBUG: No video found with ID: " + videoId);
	        }
	    } catch (SQLException e) {
	        System.out.println("Get video file error: " + e.getMessage());
	        e.printStackTrace();
	    }
	    return videoBytes;
	}
	
	  public static boolean updateVideoDetail(VideoBean video) throws ClassNotFoundException {
	        Connection con = null;
	        PreparedStatement ps = null;
	        
	        try {
	            con = DBConnection.getConnection();
	            String sql = "UPDATE videos SET title = ?, description = ?, thumbnail = ? WHERE video_id = ?";
	            
	            ps = con.prepareStatement(sql);
	            ps.setString(1, video.getTitle());
	            ps.setString(2, video.getDescription());
	            
	            if (video.getThumbnail() != null) {
	                ps.setBytes(3, video.getThumbnail());
	            } else {
	                ps.setNull(3, java.sql.Types.BLOB);
	            }
	            
	            ps.setInt(4, video.getVideo_id());
	            
	            int rowsAffected = ps.executeUpdate();
	            return rowsAffected > 0;
	            
	        } catch (SQLException e) {
	            System.out.println("Video update error: " + e.getMessage());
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
	    
	  public static boolean isVideoOwnedByUser(int videoId, int userId) throws ClassNotFoundException {
		    Connection con = null;
		    PreparedStatement ps = null;
		    ResultSet rs = null;
		    
		    try {
		        con = DBConnection.getConnection();
		        String sql = "SELECT COUNT(*) as count FROM videos v " +
		                    "INNER JOIN channel c ON v.channel_id = c.channel_id " +
		                    "WHERE v.video_id = ? AND c.user_id = ?";
		        
		        ps = con.prepareStatement(sql);
		        ps.setInt(1, videoId);
		        ps.setInt(2, userId);
		        rs = ps.executeQuery();
		        
		        if (rs.next()) {
		            return rs.getInt("count") > 0;
		        }
		        return false;
		        
		    } catch (SQLException e) {
		        System.out.println("Check video ownership error: " + e.getMessage());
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
	    public static boolean deleteVideo(int videoId) throws ClassNotFoundException {
	        Connection con = null;
	        PreparedStatement ps = null;
	        
	        try {
	            con = DBConnection.getConnection();
	            
	            // First, get the video file path before deleting (for filesystem cleanup)
	            String getFilePathSql = "SELECT video_file FROM videos WHERE video_id = ?";
	            ps = con.prepareStatement(getFilePathSql);
	            ps.setInt(1, videoId);
	            var rs = ps.executeQuery();
	            String videoFilePath = null;
	            if (rs.next()) {
	                videoFilePath = rs.getString("video_file");
	            }
	            ps.close();
	            
	            // Now delete the video from database
	            String sql = "DELETE FROM videos WHERE video_id = ?";
	            ps = con.prepareStatement(sql);
	            ps.setInt(1, videoId);
	            
	            int rowsAffected = ps.executeUpdate();
	            
	            // If video was deleted from database, also delete from filesystem
	            if (rowsAffected > 0 && videoFilePath != null) {
	                deleteVideoFile(videoFilePath);
	            }
	            
	            return rowsAffected > 0;
	            
	        } catch (SQLException e) {
	            System.out.println("Delete video error: " + e.getMessage());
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
	    
	    // Helper method to delete video file from filesystem
	    private static void deleteVideoFile(String filePath) {
	        if (filePath == null || filePath.isEmpty()) {
	            return;
	        }
	        
	        try {
	            java.io.File videoFile = new java.io.File(filePath);
	            if (videoFile.exists()) {
	                if (videoFile.delete()) {
	                    System.out.println("Deleted video file: " + filePath);
	                } else {
	                    System.out.println("Failed to delete video file: " + filePath);
	                }
	            }
	        } catch (Exception e) {
	            System.out.println("Error deleting video file: " + e.getMessage());
	        }
	    }
	    
	    public static List<VideoBean> getShortVideos() throws ClassNotFoundException {
	        List<VideoBean> shortsList = new ArrayList<>();
	        Connection con = null;
	        PreparedStatement ps = null;
	        ResultSet rs = null;
	        
	        try {
	            con = DBConnection.getConnection();
	            String sql = "SELECT v.*, c.channel_name FROM videos v " +
	                        "INNER JOIN channel c ON v.channel_id = c.channel_id " +
	                        "WHERE (v.is_short = 1 OR v.duration <= 60) AND v.is_public = 1 " +
	                        "ORDER BY v.created_at DESC " +
	                        "LIMIT 50";
	            
	            ps = con.prepareStatement(sql);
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
	                video.set_short(rs.getBoolean("is_short") || rs.getInt("duration") <= 60);
	                video.setCreated_at(rs.getTimestamp("created_at"));
	                
	                shortsList.add(video);
	            }
	            
	        } catch (SQLException e) {
	            System.out.println("Get short videos error: " + e.getMessage());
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
	        return shortsList;
	    }
	    
	    
	    public static List<VideoBean> getRegularVideos() throws ClassNotFoundException {
	        List<VideoBean> regularList = new ArrayList<>();
	        Connection con = null;
	        PreparedStatement ps = null;
	        ResultSet rs = null;
	        
	        try {
	            con = DBConnection.getConnection();
	            String sql = "SELECT v.*, c.channel_name FROM videos v " +
	                        "INNER JOIN channel c ON v.channel_id = c.channel_id " +
	                        "WHERE (v.is_short = 0 OR v.duration > 60) AND v.is_public = 1 " +
	                        "ORDER BY v.created_at DESC " +
	                        "LIMIT 50";
	            
	            ps = con.prepareStatement(sql);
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
	                video.set_short(rs.getBoolean("is_short") || rs.getInt("duration") <= 60);
	                video.setCreated_at(rs.getTimestamp("created_at"));
	                
	                regularList.add(video);
	            }
	            
	        } catch (SQLException e) {
	            System.out.println("Get regular videos error: " + e.getMessage());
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
	        return regularList;
	    }
	    
	    public static List<VideoBean> getAllPublicVideos() throws ClassNotFoundException {
	        List<VideoBean> videoList = new ArrayList<>();
	        Connection con = DBConnection.getConnection();
	        String sql = "SELECT v.* FROM videos v " +
	                     "WHERE v.is_public = 1 " +
	                     "ORDER BY v.created_at DESC " +
	                     "LIMIT 20";
	        
	        try {
	            PreparedStatement ps = con.prepareStatement(sql);
	            ResultSet rs = ps.executeQuery();
	            while(rs.next()) {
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
	                video.set_short(rs.getBoolean("is_short") || rs.getInt("duration") <= 60);
	                video.setCreated_at(rs.getTimestamp("created_at"));
	                
	                videoList.add(video);
	            }
	        } catch (SQLException e) {
	            System.out.println("Get all public videos error: " + e.getMessage());
	            e.printStackTrace();
	        }
	        return videoList;
	    }
	    
	 // Add this method to your existing VideoRepository.java:
	    public static String getChannelName(int channelId) {
	        try {
	            Connection con = DBConnection.getConnection();
	            String sql = "SELECT channel_name FROM channel WHERE channel_id = ?";
	            PreparedStatement ps = con.prepareStatement(sql);
	            ps.setInt(1, channelId);
	            ResultSet rs = ps.executeQuery();
	            
	            if (rs.next()) {
	                return rs.getString("channel_name");
	            }
	        } catch (Exception e) {
	            System.out.println("Get channel name error: " + e.getMessage());
	            e.printStackTrace();
	        }
	        return "Unknown Channel";
	    }
	    
	    public static List<VideoBean> getRegularVideosByChannelId(int channelId) {
	        List<VideoBean> videos = new ArrayList<>();
	        try {
	            Connection con = DBConnection.getConnection();
	            String sql = "SELECT * FROM videos WHERE channel_id = ? AND is_short = 0 AND is_public = 1 ORDER BY created_at DESC";
	            PreparedStatement ps = con.prepareStatement(sql);
	            ps.setInt(1, channelId);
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
	                videos.add(video);
	            }
	        } catch (Exception e) {
	            System.out.println("Get regular videos by channel error: " + e.getMessage());
	            e.printStackTrace();
	        }
	        return videos;
	    }

	    public static List<VideoBean> getShortVideosByChannelId(int channelId) {
	        List<VideoBean> videos = new ArrayList<>();
	        try {
	            Connection con = DBConnection.getConnection();
	            String sql = "SELECT * FROM videos WHERE channel_id = ? AND is_short = 1 AND is_public = 1 ORDER BY created_at DESC";
	            PreparedStatement ps = con.prepareStatement(sql);
	            ps.setInt(1, channelId);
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
	                videos.add(video);
	            }
	        } catch (Exception e) {
	            System.out.println("Get short videos by channel error: " + e.getMessage());
	            e.printStackTrace();
	        }
	        return videos;
	    }
	    public static List<VideoBean> getTrendingVideos(int limit) throws ClassNotFoundException {
	        List<VideoBean> trendingList = new ArrayList<>();
	        Connection con = null;
	        PreparedStatement ps = null;
	        ResultSet rs = null;
	        
	        try {
	            con = DBConnection.getConnection();
	            String sql = "SELECT v.*, c.channel_name FROM videos v " +
	                        "INNER JOIN channel c ON v.channel_id = c.channel_id " +
	                        "WHERE v.is_public = 1 " +
	                        "ORDER BY v.views_count DESC, v.created_at DESC " +
	                        "LIMIT ?";
	            
	            ps = con.prepareStatement(sql);
	            ps.setInt(1, limit);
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
	                
	                trendingList.add(video);
	            }
	            
	        } catch (SQLException e) {
	            System.out.println("Get trending videos error: " + e.getMessage());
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
	        return trendingList;
	    }
	    
	 // Get trending regular videos (non-shorts, sorted by views)
	    public static List<VideoBean> getTrendingRegularVideos(int limit) throws ClassNotFoundException {
	        List<VideoBean> trendingList = new ArrayList<>();
	        Connection con = null;
	        PreparedStatement ps = null;
	        ResultSet rs = null;
	        
	        try {
	            con = DBConnection.getConnection();
	            String sql = "SELECT v.*, c.channel_name FROM videos v " +
	                        "INNER JOIN channel c ON v.channel_id = c.channel_id " +
	                        "WHERE v.is_public = 1 AND (v.is_short = 0 OR v.duration > 60) " +
	                        "ORDER BY v.views_count DESC, v.created_at DESC " +
	                        "LIMIT ?";
	            
	            ps = con.prepareStatement(sql);
	            ps.setInt(1, limit);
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
	                video.set_short(rs.getBoolean("is_short") || rs.getInt("duration") <= 60);
	                
	                trendingList.add(video);
	            }
	            
	        } catch (SQLException e) {
	            System.out.println("Get trending regular videos error: " + e.getMessage());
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
	        return trendingList;
	    }

	    // Get trending shorts (≤60 seconds, sorted by views)
	    public static List<VideoBean> getTrendingShorts(int limit) throws ClassNotFoundException {
	        List<VideoBean> trendingList = new ArrayList<>();
	        Connection con = null;
	        PreparedStatement ps = null;
	        ResultSet rs = null;
	        
	        try {
	            con = DBConnection.getConnection();
	            String sql = "SELECT v.*, c.channel_name FROM videos v " +
	                        "INNER JOIN channel c ON v.channel_id = c.channel_id " +
	                        "WHERE v.is_public = 1 AND (v.is_short = 1 OR v.duration <= 60) " +
	                        "ORDER BY v.views_count DESC, v.created_at DESC " +
	                        "LIMIT ?";
	            
	            ps = con.prepareStatement(sql);
	            ps.setInt(1, limit);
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
	                video.set_short(true); // Always true for shorts
	                
	                trendingList.add(video);
	            }
	            
	        } catch (SQLException e) {
	            System.out.println("Get trending shorts error: " + e.getMessage());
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
	        return trendingList;
	    }
}
