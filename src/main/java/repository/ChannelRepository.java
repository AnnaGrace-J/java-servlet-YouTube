package repository;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;


import model.ChannelBean;

public class ChannelRepository {
	public static int saveChannel(ChannelBean channel) throws ClassNotFoundException {
		int row = 0;
		Connection con = DBConnection.getConnection();
		String sql = "insert into channel(user_id, channel_name, category, profile_picture) values(?,?,?,?)";
		try {
			PreparedStatement ps = con.prepareStatement(sql);
			ps.setInt(1, channel.getUser_id());
			ps.setString(2, channel.getChannel_name());
			ps.setString(3, channel.getCategory());
			ps.setBytes(4, channel.getProfile_picture());
			row = ps.executeUpdate();
		} catch (SQLException e) {
			System.out.println("Channel insert error: " + e.getMessage());
			e.printStackTrace();
		}
		return row;
	}
	
	public static boolean isChannelNameExists(String channel_name) throws ClassNotFoundException {
		boolean exists = false;
		
		Connection con = DBConnection.getConnection();
		String sql = "select count(*) from channel where channel_name=?";
		try {
			PreparedStatement ps = con.prepareStatement(sql);
			ps.setString(1, channel_name);
			ResultSet rs = ps.executeQuery();
			if(rs.next()) {
				exists = rs.getInt(1)>0;
			}
		} catch (SQLException e) {
			System.out.println("Channel name check error: " + e.getMessage());
			e.printStackTrace();
		}
		return exists;
	}
	
	public static byte[] getProfilePicture(int channel_id) throws ClassNotFoundException {
		byte[] imageBytes = null;
		Connection con = DBConnection.getConnection();
		String sql = "select profile_picture from channel where channel_id=?";
		PreparedStatement ps;
		try {
			ps = con.prepareStatement(sql);
			ps.setInt(1, channel_id);
			ResultSet rs = ps.executeQuery();
			if(rs.next()) {
				imageBytes = rs.getBytes("profile_picture");
			}
		} catch (SQLException e) {
			System.out.println("Profile picture retrieval error: " + e.getMessage());
			e.printStackTrace();
		}
		return imageBytes;
	}
	
	public static ChannelBean getChannelByUserId(int userId) throws ClassNotFoundException {
		ChannelBean channel = null;
		Connection con = DBConnection.getConnection();
		String sql = "select * from channel where user_id=?";
		try {
			PreparedStatement ps = con.prepareStatement(sql);
			ps.setInt(1, userId);
			ResultSet rs = ps.executeQuery();
			if(rs.next()) {
				channel = new ChannelBean();
				channel.setChannel_id(rs.getInt("channel_id"));
				channel.setUser_id(rs.getInt("user_id"));
				channel.setChannel_name(rs.getString("channel_name"));
				channel.setCategory(rs.getString("category"));
				channel.setProfile_picture(rs.getBytes("profile_picture"));
				channel.setSubscriber_count(rs.getInt("subscriber_count"));
				channel.setVideo_count(rs.getInt("video_count"));
				channel.setTotal_views(rs.getLong("total_views"));
				channel.setCreated_at(rs.getTimestamp("created_at"));
			}
		} catch (SQLException e) {
			System.out.println("Get channel by user ID error: " + e.getMessage());
			e.printStackTrace();
		}
		return channel;
	}
	/**
	public static ChannelBean getChannelById(int channel_id) throws ClassNotFoundException {
		ChannelBean channel = null;
		Connection con = DBConnection.getConnection();
		String sql = "select * from channel where channel_id=?";
		try {
			PreparedStatement ps = con.prepareStatement(sql);
			ps.setInt(1, channel_id);
			ResultSet rs = ps.executeQuery();
			 if(rs.next()) {
		            channel = new ChannelBean();
		            channel.setChannel_id(rs.getInt("channel_id"));
		            channel.setUser_id(rs.getInt("user_id"));
		            channel.setChannel_name(rs.getString("channel_name"));
		            channel.setCategory(rs.getString("category"));
		            channel.setProfile_picture(rs.getBytes("profile_picture"));
		            channel.setSubscriber_count(rs.getInt("subscriber_count"));
		            channel.setVideo_count(rs.getInt("video_count"));
		            channel.setTotal_views(rs.getLong("total_views"));
		            channel.setCreated_at(rs.getTimestamp("created_at"));
		        }
		} catch (SQLException e) {
			System.out.println("Get channel by ID error: " + e.getMessage());
			e.printStackTrace();
		}
		return channel;
	}
	**/
	  public static boolean updateVideoCount(int channel_id) throws ClassNotFoundException {
	        Connection con = null;
	        PreparedStatement ps = null;
	        
	        try {
	            con = DBConnection.getConnection();
	            String sql = "UPDATE channel SET video_count = (SELECT COUNT(*) FROM videos WHERE channel_id = ?) WHERE channel_id = ?";
	            
	            ps = con.prepareStatement(sql);
	            ps.setInt(1, channel_id);
	            ps.setInt(2, channel_id);
	            
	            int rowsAffected = ps.executeUpdate();
	            return rowsAffected > 0;
	            
	        } catch (SQLException e) {
	            System.out.println("Update video count error: " + e.getMessage());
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
	
	public static boolean updateChannel(ChannelBean channel) throws ClassNotFoundException {
        Connection con = null;
        PreparedStatement ps = null;
        
        try {
            con = DBConnection.getConnection();
            String sql = "UPDATE channel SET channel_name = ?, category = ?, profile_picture = ?, channel_description = ? WHERE channel_id = ?";
            
            ps = con.prepareStatement(sql);
            ps.setString(1, channel.getChannel_name());
            ps.setString(2, channel.getCategory());
            
            if (channel.getProfile_picture() != null) {
                ps.setBytes(3, channel.getProfile_picture());
            } else {
                ps.setNull(3, java.sql.Types.BLOB);
            }
            
            ps.setString(4, channel.getChannel_description());
            ps.setInt(5, channel.getChannel_id());
            
            int rowsAffected = ps.executeUpdate();
            return rowsAffected > 0;
            
        } catch (SQLException e) {
            System.out.println("Channel update error: " + e.getMessage());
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
    
    public static boolean deleteChannelByUserId(int userId) throws ClassNotFoundException {
        Connection con = null;
        PreparedStatement ps = null;
        
        try {
            con = DBConnection.getConnection();
            String sql = "DELETE FROM channel WHERE user_id = ?";
            
            ps = con.prepareStatement(sql);
            ps.setInt(1, userId);
            
            int rowsAffected = ps.executeUpdate();
            return rowsAffected > 0;
            
        } catch (SQLException e) {
            System.out.println("Channel deletion error: " + e.getMessage());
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
    
 // Add this method to your existing ChannelRepository.java file:
    public static ChannelBean getChannelById(int channelId) {
        try {
            Connection con = DBConnection.getConnection();
            String sql = "SELECT * FROM channel WHERE channel_id = ?";
            PreparedStatement ps = con.prepareStatement(sql);
            ps.setInt(1, channelId);
            ResultSet rs = ps.executeQuery();
            
            if (rs.next()) {
                ChannelBean channel = new ChannelBean();
                channel.setChannel_id(rs.getInt("channel_id"));
                channel.setUser_id(rs.getInt("user_id"));
                channel.setChannel_name(rs.getString("channel_name"));
                channel.setCategory(rs.getString("category"));
                channel.setProfile_picture(rs.getBytes("profile_picture"));
                channel.setChannel_description(rs.getString("channel_description"));
                channel.setSubscriber_count(rs.getInt("subscriber_count"));
                channel.setVideo_count(rs.getInt("video_count"));
                channel.setTotal_views(rs.getLong("total_views"));
                channel.setCreated_at(rs.getTimestamp("created_at"));
                return channel;
            }
        } catch (Exception e) {
            System.out.println("Get channel by ID error: " + e.getMessage());
            e.printStackTrace();
        }
        return null;
    }

    public static ChannelBean getChannelByName(String channelName) {
        try {
            Connection con = DBConnection.getConnection();
            String sql = "SELECT * FROM channel WHERE channel_name = ?";
            PreparedStatement ps = con.prepareStatement(sql);
            ps.setString(1, channelName);
            ResultSet rs = ps.executeQuery();
            
            if (rs.next()) {
                ChannelBean channel = new ChannelBean();
                channel.setChannel_id(rs.getInt("channel_id"));
                channel.setUser_id(rs.getInt("user_id"));
                channel.setChannel_name(rs.getString("channel_name"));
                channel.setCategory(rs.getString("category"));
                channel.setProfile_picture(rs.getBytes("profile_picture"));
                channel.setChannel_description(rs.getString("channel_description"));
                channel.setSubscriber_count(rs.getInt("subscriber_count"));
                channel.setVideo_count(rs.getInt("video_count"));
                channel.setTotal_views(rs.getLong("total_views"));
                channel.setCreated_at(rs.getTimestamp("created_at"));
                return channel;
            }
        } catch (Exception e) {
            System.out.println("Get channel by name error: " + e.getMessage());
            e.printStackTrace();
        }
        return null;
    }
}
