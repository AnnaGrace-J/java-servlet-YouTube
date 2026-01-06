package controller;

import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import model.PlaylistBean;
import model.UserBean;
import model.ChannelBean;
import repository.PlaylistRepository;
import repository.ChannelRepository;
import java.util.List;
import model.PlaylistItemBean;

@WebServlet("/viewPlaylistServlet")
public class ViewPlaylistServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    
    public ViewPlaylistServlet() {
        super();
    }

    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        System.out.println("ViewPlaylistServlet - doGet called");
        
        String playlistIdStr = request.getParameter("playlistId");
        
        if (playlistIdStr == null || playlistIdStr.isEmpty()) {
            System.out.println("No playlistId parameter");
            response.sendRedirect(request.getContextPath() + "/channelProfileServlet");
            return;
        }
        
        try {
            int playlistId = Integer.parseInt(playlistIdStr);
            System.out.println("Loading playlist ID: " + playlistId);
            
            // Get playlist
            PlaylistBean playlist = PlaylistRepository.getPlaylistById(playlistId);
            if (playlist == null) {
                System.out.println("Playlist not found with ID: " + playlistId);
                response.sendRedirect(request.getContextPath() + "/channelProfileServlet");
                return;
            }
            
            System.out.println("Found playlist: " + playlist.getTitle());
            
            // Get videos in playlist
            List<PlaylistItemBean> playlistVideos = PlaylistRepository.getPlaylistVideos(playlistId);
            System.out.println("Found " + (playlistVideos != null ? playlistVideos.size() : 0) + " videos in playlist");
            
            // Check if user is owner
            HttpSession session = request.getSession();
            UserBean user = (UserBean) session.getAttribute("user");
            boolean isOwner = false;
            
            if (user != null) {
                ChannelBean userChannel = ChannelRepository.getChannelByUserId(user.getUser_id());
                if (userChannel != null && userChannel.getChannel_id() == playlist.getChannel_id()) {
                    isOwner = true;
                    System.out.println("User is owner of playlist");
                }
            }
            
            request.setAttribute("playlist", playlist);
            request.setAttribute("playlistVideos", playlistVideos);
            request.setAttribute("isOwner", isOwner);
            request.getRequestDispatcher("view_playlist.jsp").forward(request, response);
            
        } catch (Exception e) {
            System.out.println("View playlist error: " + e.getMessage());
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/channelProfileServlet");
        }
    }
}