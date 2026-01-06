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

@WebServlet("/deletePlaylistServlet")
public class DeletePlaylistServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    
    public DeletePlaylistServlet() {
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
        if (playlistIdStr == null || playlistIdStr.isEmpty()) {
            response.getWriter().write("no_playlist_id");
            return;
        }
        
        try {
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
            
            // Delete playlist
            boolean deleted = PlaylistRepository.deletePlaylist(playlistId);
            if (deleted) {
                response.getWriter().write("success");
            } else {
                response.getWriter().write("delete_failed");
            }
            
        } catch (Exception e) {
            System.out.println("Delete playlist error: " + e.getMessage());
            e.printStackTrace();
            response.getWriter().write("error");
        }
    }
}