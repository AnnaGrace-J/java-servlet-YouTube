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

@WebServlet("/editPlaylistServlet")
public class EditPlaylistServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    
    public EditPlaylistServlet() {
        super();
    }

    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        System.out.println("EditPlaylistServlet - doGet called");
        
        HttpSession session = request.getSession();
        UserBean user = (UserBean) session.getAttribute("user");
        
        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/signInServlet");
            return;
        }
        
        String playlistIdStr = request.getParameter("playlistId");
        if (playlistIdStr == null || playlistIdStr.isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/channelProfileServlet");
            return;
        }
        
        try {
            int playlistId = Integer.parseInt(playlistIdStr);
            
            // Get user's channel
            ChannelBean userChannel = ChannelRepository.getChannelByUserId(user.getUser_id());
            if (userChannel == null) {
                response.sendRedirect(request.getContextPath() + "/channelServlet");
                return;
            }
            
            // Get playlist
            PlaylistBean playlist = PlaylistRepository.getPlaylistById(playlistId);
            if (playlist == null) {
                response.sendRedirect(request.getContextPath() + "/channelProfileServlet");
                return;
            }
            
            // Check if user owns this playlist
            if (playlist.getChannel_id() != userChannel.getChannel_id()) {
                response.sendRedirect(request.getContextPath() + "/viewPlaylistServlet?playlistId=" + playlistId);
                return;
            }
            
            request.setAttribute("playlist", playlist);
            request.getRequestDispatcher("edit_playlist.jsp").forward(request, response);
            
        } catch (Exception e) {
            System.out.println("Edit playlist error: " + e.getMessage());
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/channelProfileServlet");
        }
    }
}