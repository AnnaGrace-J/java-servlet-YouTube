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
import repository.PlaylistRepository;
import repository.ChannelRepository;

@WebServlet("/removeFromPlaylistServlet")
public class RemoveFromPlaylistServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    
    public RemoveFromPlaylistServlet() {
        super();
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession();
        UserBean user = (UserBean) session.getAttribute("user");
        
        if (user == null) {
            response.getWriter().write("not_logged_in");
            return;
        }
        
        String playlistIdStr = request.getParameter("playlistId");
        String videoIdStr = request.getParameter("videoId");
        
        if (playlistIdStr == null || playlistIdStr.isEmpty() || videoIdStr == null || videoIdStr.isEmpty()) {
            response.getWriter().write("missing_parameters");
            return;
        }
        
        try {
            int playlistId = Integer.parseInt(playlistIdStr);
            int videoId = Integer.parseInt(videoIdStr);
            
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
            
            // Remove video from playlist
            boolean removed = PlaylistRepository.removeVideoFromPlaylist(playlistId, videoId);
            if (removed) {
                response.getWriter().write("success");
            } else {
                response.getWriter().write("remove_failed");
            }
            
        } catch (Exception e) {
            System.out.println("Remove from playlist error: " + e.getMessage());
            e.printStackTrace();
            response.getWriter().write("error");
        }
    }
}