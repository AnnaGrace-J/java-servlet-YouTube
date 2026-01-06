package controller;

import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import model.UserBean;
import model.ChannelBean;
import model.VideoBean;
import repository.PlaylistRepository;
import repository.ChannelRepository;
import repository.VideoRepository;
import java.util.List;

@WebServlet("/addToPlaylistServlet")
public class AddToPlaylistServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    
    public AddToPlaylistServlet() {
        super();
    }

    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        System.out.println("AddToPlaylistServlet - doGet called");
        
        HttpSession session = request.getSession();
        UserBean user = (UserBean) session.getAttribute("user");
        
        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/signInServlet");
            return;
        }
        
        String videoIdStr = request.getParameter("videoId");
        String playlistIdStr = request.getParameter("playlistId");
        
        try {
            ChannelBean channel = ChannelRepository.getChannelByUserId(user.getUser_id());
            if (channel == null) {
                response.sendRedirect(request.getContextPath() + "/channelServlet");
                return;
            }
            
            // Get user's playlists
            List<model.PlaylistBean> playlists = PlaylistRepository.getPlaylistsByChannelId(channel.getChannel_id());
            
            if (videoIdStr != null && !videoIdStr.isEmpty()) {
                // Adding a specific video
                int videoId = Integer.parseInt(videoIdStr);
                VideoBean video = VideoRepository.getVideoById(videoId);
                
                if (video != null) {
                    request.setAttribute("video", video);
                }
            }
            
            request.setAttribute("playlists", playlists);
            request.setAttribute("videoId", videoIdStr);
            request.setAttribute("playlistId", playlistIdStr);
            request.getRequestDispatcher("add_to_playlist.jsp").forward(request, response);
            
        } catch (Exception e) {
            System.out.println("Add to playlist error: " + e.getMessage());
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/channelProfileServlet");
        }
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        System.out.println("AddToPlaylistServlet - doPost called");
        
        HttpSession session = request.getSession();
        UserBean user = (UserBean) session.getAttribute("user");
        
        if (user == null) {
            response.getWriter().write("not_logged_in");
            return;
        }
        
        String videoIdStr = request.getParameter("videoId");
        String playlistIdStr = request.getParameter("playlistId");
        String action = request.getParameter("action");
        
        if (videoIdStr == null || videoIdStr.isEmpty() || playlistIdStr == null || playlistIdStr.isEmpty()) {
            response.getWriter().write("missing_parameters");
            return;
        }
        
        try {
            int videoId = Integer.parseInt(videoIdStr);
            int playlistId = Integer.parseInt(playlistIdStr);
            
            // Get user's channel
            ChannelBean userChannel = ChannelRepository.getChannelByUserId(user.getUser_id());
            if (userChannel == null) {
                response.getWriter().write("no_channel");
                return;
            }
            
            // Check if playlist belongs to user's channel
            model.PlaylistBean playlist = PlaylistRepository.getPlaylistById(playlistId);
            if (playlist == null) {
                response.getWriter().write("playlist_not_found");
                return;
            }
            
            if (playlist.getChannel_id() != userChannel.getChannel_id()) {
                response.getWriter().write("not_owner");
                return;
            }
            
            boolean success = false;
            String message = "";
            
            if ("add".equals(action)) {
                // Add video to playlist
                success = PlaylistRepository.addVideoToPlaylist(playlistId, videoId);
                if (success) {
                    message = "Video added to playlist!";
                } else {
                    message = "Video is already in the playlist";
                }
            } else if ("remove".equals(action)) {
                // Remove video from playlist
                success = PlaylistRepository.removeVideoFromPlaylist(playlistId, videoId);
                if (success) {
                    message = "Video removed from playlist!";
                } else {
                    message = "Failed to remove video";
                }
            }
            
            // Return response - FIXED: Only write response once
            if (success) {
                response.getWriter().write("success:" + message);
            } else {
                response.getWriter().write("error:" + message);
            }
            
        } catch (Exception e) {
            System.out.println("Add/remove video error: " + e.getMessage());
            e.printStackTrace();
            response.getWriter().write("error:An error occurred: " + e.getMessage());
        }
    }
}