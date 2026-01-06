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
import repository.VideoRepository;
import repository.ChannelRepository;

@WebServlet("/deleteVideoServlet")
public class DeleteVideoServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    
    public DeleteVideoServlet() {
        super();
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        System.out.println("DeleteVideoServlet - doPost called");
        
        HttpSession session = request.getSession();
        UserBean user = (UserBean) session.getAttribute("user");
        
        if (user == null) {
            response.getWriter().write("not_logged_in");
            return;
        }
        
        String videoIdStr = request.getParameter("videoId");
        if (videoIdStr == null || videoIdStr.isEmpty()) {
            response.getWriter().write("no_video_id");
            return;
        }
        
        try {
            int videoId = Integer.parseInt(videoIdStr);
            
            // Get user's channel
            ChannelBean userChannel = ChannelRepository.getChannelByUserId(user.getUser_id());
            if (userChannel == null) {
                response.getWriter().write("no_channel");
                return;
            }
            
            // Check if video belongs to user's channel
            boolean isVideoOwner = VideoRepository.isVideoOwnedByUser(videoId, user.getUser_id());
            if (!isVideoOwner) {
                response.getWriter().write("not_owner");
                return;
            }
            
            // Delete the video
            boolean deleted = VideoRepository.deleteVideo(videoId);
            
            if (deleted) {
                // Update channel video count
                ChannelRepository.updateVideoCount(userChannel.getChannel_id());
                response.getWriter().write("success");
            } else {
                response.getWriter().write("delete_failed");
            }
            
        } catch (Exception e) {
            System.out.println("Delete video error: " + e.getMessage());
            e.printStackTrace();
            response.getWriter().write("error:" + e.getMessage());
        }
    }
}