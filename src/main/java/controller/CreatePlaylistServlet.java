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

@WebServlet("/createPlaylistServlet")
public class CreatePlaylistServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    
    public CreatePlaylistServlet() {
        super();
    }

    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession();
        UserBean user = (UserBean) session.getAttribute("user");
        
        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/signInServlet");
            return;
        }
        
        try {
            // Check if user has a channel
            ChannelBean channel = ChannelRepository.getChannelByUserId(user.getUser_id());
            if (channel == null) {
                response.sendRedirect(request.getContextPath() + "/channelServlet");
                return;
            }
            
            request.getRequestDispatcher("create_playlist.jsp").forward(request, response);
            
        } catch (Exception e) {
            System.out.println("Create playlist page error: " + e.getMessage());
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/channelProfileServlet");
        }
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession();
        UserBean user = (UserBean) session.getAttribute("user");
        
        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/signInServlet");
            return;
        }
        
        try {
            // Get channel
            ChannelBean channel = ChannelRepository.getChannelByUserId(user.getUser_id());
            if (channel == null) {
                response.sendRedirect(request.getContextPath() + "/channelServlet");
                return;
            }
            
            // Get form parameters
            String title = request.getParameter("title");
            String description = request.getParameter("description");
            String isPublic = request.getParameter("is_public");
            
            // Validation
            if (title == null || title.trim().isEmpty()) {
                request.setAttribute("errorMessage", "Playlist title is required");
                request.getRequestDispatcher("create_playlist.jsp").forward(request, response);
                return;
            }
            
            // Create playlist bean
            PlaylistBean playlist = new PlaylistBean();
            playlist.setChannel_id(channel.getChannel_id());
            playlist.setTitle(title);
            playlist.setDescription(description != null ? description : "");
            playlist.set_public(isPublic != null && isPublic.equals("1"));
            
            // Save to database
            int playlistId = PlaylistRepository.createPlaylist(playlist);
            
            if (playlistId > 0) {
                System.out.println("Playlist created successfully! ID: " + playlistId);
                response.sendRedirect(request.getContextPath() + "/viewPlaylistServlet?playlistId=" + playlistId);
            } else {
                request.setAttribute("errorMessage", "Failed to create playlist. Please try again.");
                request.getRequestDispatcher("create_playlist.jsp").forward(request, response);
            }
            
        } catch (Exception e) {
            System.out.println("Create playlist error: " + e.getMessage());
            e.printStackTrace();
            request.setAttribute("errorMessage", "An error occurred: " + e.getMessage());
            request.getRequestDispatcher("create_playlist.jsp").forward(request, response);
        }
    }
}