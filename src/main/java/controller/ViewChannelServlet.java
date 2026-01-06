package controller;

import java.io.IOException;
import java.util.List;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import model.ChannelBean;
import model.UserBean;
import model.VideoBean;
import model.PlaylistBean;
import repository.ChannelRepository;
import repository.VideoRepository;
import repository.SubscriptionRepository;
import repository.PlaylistRepository;

@WebServlet("/viewChannelServlet")
public class ViewChannelServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    
    public ViewChannelServlet() {
        super();
    }

    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String channelIdStr = request.getParameter("channelId");
        String channelNameStr = request.getParameter("channelName");
        
        try {
            ChannelBean channel = null;
            
            // Get channel by ID or name
            if (channelIdStr != null && !channelIdStr.isEmpty()) {
                int channelId = Integer.parseInt(channelIdStr);
                channel = ChannelRepository.getChannelById(channelId);
            } else if (channelNameStr != null && !channelNameStr.isEmpty()) {
                channel = ChannelRepository.getChannelByName(channelNameStr);
            }
            
            if (channel == null) {
                response.sendRedirect(request.getContextPath() + "/mainServlet");
                return;
            }
            
            // Get channel's regular videos
            List<VideoBean> regularVideos = VideoRepository.getRegularVideosByChannelId(channel.getChannel_id());
            
            // Get channel's shorts
            List<VideoBean> shorts = VideoRepository.getShortVideosByChannelId(channel.getChannel_id());
            
            // Get channel's public playlists
            List<PlaylistBean> playlists = PlaylistRepository.getPublicPlaylistsByChannelId(channel.getChannel_id());
            
            // Get subscription count
            int subscriptionCount = SubscriptionRepository.getSubscriptionCount(channel.getChannel_id());
            
            // Check if current user is subscribed
            boolean isSubscribed = false;
            boolean isOwner = false;
            HttpSession session = request.getSession(false);
            if (session != null) {
                UserBean user = (UserBean) session.getAttribute("user");
                if (user != null) {
                    isSubscribed = SubscriptionRepository.isSubscribed(user.getUser_id(), channel.getChannel_id());
                    
                    // Check if user owns this channel
                    ChannelBean userChannel = ChannelRepository.getChannelByUserId(user.getUser_id());
                    if (userChannel != null && userChannel.getChannel_id() == channel.getChannel_id()) {
                        isOwner = true;
                        // Redirect to their own channel profile if they're viewing their own channel
                        response.sendRedirect(request.getContextPath() + "/channelProfileServlet");
                        return;
                    }
                }
            }
            
            // Set attributes
            request.setAttribute("channel", channel);
            request.setAttribute("regularVideos", regularVideos);
            request.setAttribute("shorts", shorts);
            request.setAttribute("playlists", playlists);
            request.setAttribute("subscriptionCount", subscriptionCount);
            request.setAttribute("isSubscribed", isSubscribed);
            request.setAttribute("isOwner", isOwner);
            
            // Forward to view
            request.getRequestDispatcher("view_channel.jsp").forward(request, response);
            
        } catch (Exception e) {
            System.out.println("View channel error: " + e.getMessage());
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/mainServlet");
        }
    }
}