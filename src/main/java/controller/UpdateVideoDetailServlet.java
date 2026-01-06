package controller;

import java.io.IOException;
import java.io.InputStream;
import java.util.Collection;

import javax.servlet.ServletException;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import javax.servlet.http.Part;

import model.VideoBean;
import model.UserBean;
import repository.VideoRepository;

@WebServlet("/updateVideoServlet")
@MultipartConfig(
    fileSizeThreshold = 1024 * 1024 * 1, // 1 MB
    maxFileSize = 1024 * 1024 * 10,      // 10 MB
    maxRequestSize = 1024 * 1024 * 100   // 100 MB
)
public class UpdateVideoDetailServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    
    public UpdateVideoDetailServlet() {
        super();
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        System.out.println("UpdateVideoServlet - doPost called");
        
        HttpSession session = request.getSession();
        UserBean user = (UserBean) session.getAttribute("user");
        
        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/signInServlet");
            return;
        }
        
        String videoIdStr = request.getParameter("videoId");
        if (videoIdStr == null || videoIdStr.isEmpty()) {
            request.setAttribute("errorMessage", "Video ID is required");
            response.sendRedirect(request.getContextPath() + "/channelProfileServlet");
            return;
        }
        
        try {
            int videoId = Integer.parseInt(videoIdStr);
            
            // Check if user owns this video
            boolean isOwner = VideoRepository.isVideoOwnedByUser(videoId, user.getUser_id());
            if (!isOwner) {
                request.setAttribute("errorMessage", "You don't have permission to edit this video");
                response.sendRedirect(request.getContextPath() + "/channelProfileServlet");
                return;
            }
            
            // Parse multipart request
            String title = null;
            String description = null;
            byte[] thumbnailBytes = null;
            boolean removeThumbnail = false;
            
            Collection<Part> parts = request.getParts();
            
            for (Part part : parts) {
                String partName = part.getName();
                System.out.println("Processing part: " + partName);
                
                if (partName.equals("title")) {
                    title = readParameterValue(part);
                } 
                else if (partName.equals("description")) {
                    description = readParameterValue(part);
                }
                else if (partName.equals("thumbnail") && part.getSize() > 0) {
                    InputStream inputStream = part.getInputStream();
                    thumbnailBytes = inputStream.readAllBytes();
                    inputStream.close();
                    System.out.println("New thumbnail size: " + thumbnailBytes.length + " bytes");
                    
                    // Validate file size (2MB = 2 * 1024 * 1024)
                    if (thumbnailBytes.length > (2 * 1024 * 1024)) {
                        request.setAttribute("errorMessage", "Thumbnail is too large. Maximum size is 2MB.");
                        forwardToEditPage(request, response, videoId);
                        return;
                    }
                }
                else if (partName.equals("remove_thumbnail")) {
                    removeThumbnail = true;
                }
            }
            
            // Validation
            if (title == null || title.trim().isEmpty()) {
                request.setAttribute("errorMessage", "Title is required");
                forwardToEditPage(request, response, videoId);
                return;
            }
            
            // Get current video
            VideoBean currentVideo = VideoRepository.getVideoById(videoId);
            if (currentVideo == null) {
                request.setAttribute("errorMessage", "Video not found");
                response.sendRedirect(request.getContextPath() + "/channelProfileServlet");
                return;
            }
            
            // Prepare updated video bean
            VideoBean updatedVideo = new VideoBean();
            updatedVideo.setVideo_id(videoId);
            updatedVideo.setTitle(title);
            updatedVideo.setDescription(description);
            
            // Handle thumbnail
            if (removeThumbnail) {
                updatedVideo.setThumbnail(null);
            } else if (thumbnailBytes != null && thumbnailBytes.length > 0) {
                updatedVideo.setThumbnail(thumbnailBytes);
            } else {
                // Keep current thumbnail
                updatedVideo.setThumbnail(currentVideo.getThumbnail());
            }
            
            // Copy other fields
            updatedVideo.setVideo_file(currentVideo.getVideo_file());
            updatedVideo.setDuration(currentVideo.getDuration());
            updatedVideo.setChannel_id(currentVideo.getChannel_id());
            updatedVideo.setCategory_id(currentVideo.getCategory_id());
            updatedVideo.setViews_count(currentVideo.getViews_count());
            updatedVideo.setLikes_count(currentVideo.getLikes_count());
            updatedVideo.setDislikes_count(currentVideo.getDislikes_count());
            updatedVideo.setComment_count(currentVideo.getComment_count());
            updatedVideo.set_public(currentVideo.is_public());
            updatedVideo.setCreated_at(currentVideo.getCreated_at());
            
            // Update in database
            boolean success = VideoRepository.updateVideoDetail(updatedVideo);
            
            if (success) {
                System.out.println("Video updated successfully!");
                response.sendRedirect(request.getContextPath() + "/channelProfileServlet");
            } else {
                request.setAttribute("errorMessage", "Failed to update video. Please try again.");
                forwardToEditPage(request, response, videoId);
            }
            
        } catch (Exception e) {
            System.out.println("Video update error: " + e.getMessage());
            e.printStackTrace();
            request.setAttribute("errorMessage", "An error occurred: " + e.getMessage());
            forwardToEditPage(request, response, Integer.parseInt(videoIdStr));
        }
    }
    
    private void forwardToEditPage(HttpServletRequest request, HttpServletResponse response, int videoId) 
            throws ServletException, IOException {
        try {
            VideoBean video = VideoRepository.getVideoById(videoId);
            request.setAttribute("video", video);
        } catch (Exception e) {
            System.out.println("Error loading video: " + e.getMessage());
        }
        request.getRequestDispatcher("edit_video.jsp").forward(request, response);
    }
    
    // Helper method to read parameter value from a part
    private String readParameterValue(Part part) throws IOException {
        InputStream inputStream = part.getInputStream();
        byte[] bytes = inputStream.readAllBytes();
        inputStream.close();
        return new String(bytes);
    }
}