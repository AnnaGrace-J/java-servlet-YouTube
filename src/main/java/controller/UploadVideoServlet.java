package controller;

import java.io.File;
import java.io.IOException;
import java.io.InputStream;
import java.util.List;
import javax.servlet.ServletException;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import javax.servlet.http.Part;

import model.ChannelBean;
import model.UserBean;
import model.VideoBean;
import repository.CategoryRepository;
import repository.ChannelRepository;
import repository.VideoRepository;

@WebServlet("/uploadVideoServlet")
@MultipartConfig(
    fileSizeThreshold = 1024 * 1024 * 10, // 10 MB
    maxFileSize = 1024L * 1024L * 1024L * 2L,      // 2 GB for videos
    maxRequestSize = 1024L * 1024L * 1024L * 3L    // 3 GB total (2GB video + 1GB for other parts)
)
public class UploadVideoServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    
    // Configure your upload directory for videos
    private static final String UPLOAD_DIR = "C:/youtube_uploads/";
    
    public UploadVideoServlet() {
        super();
    }

    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession();
        UserBean user = (UserBean) session.getAttribute("user");
        
        if(user == null) {
            response.sendRedirect(request.getContextPath() + "/signInServlet");
            return;
        }
        
        try {
            // Check if user has a channel
            ChannelBean channel = ChannelRepository.getChannelByUserId(user.getUser_id());
            
            if (channel == null) {
                // User doesn't have a channel, redirect to create channel
                session.setAttribute("errorMessage", "You need to create a channel before uploading videos");
                response.sendRedirect(request.getContextPath() + "/channelServlet");
                return;
            }
            
            // User has channel, store it in session
            session.setAttribute("channel", channel);
            session.setAttribute("hasChannel", true);
            
            // Load categories from database
            try {
                List<String[]> categories = CategoryRepository.getAllCategories();
                request.setAttribute("categories", categories);
            } catch (Exception e) {
                System.out.println("Error loading categories: " + e.getMessage());
            }
            
            request.getRequestDispatcher("uploadVideo.jsp").forward(request, response);
            
        } catch (Exception e) {
            System.out.println("Upload video check error: " + e.getMessage());
            e.printStackTrace();
            session.setAttribute("errorMessage", "Error checking channel status");
            response.sendRedirect(request.getContextPath() + "/channelServlet");
        }
    }
    
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession();
        UserBean user = (UserBean) session.getAttribute("user");
        if(user == null) {
            response.sendRedirect(request.getContextPath() + "/signInServlet");
            return;
        }
        
        ChannelBean channel = (ChannelBean) session.getAttribute("channel");
        if(channel == null) {
            try {
                channel = ChannelRepository.getChannelByUserId(user.getUser_id());
                if(channel == null) {
                    request.setAttribute("errorMessage", "You need to create a channel first");
                    request.getRequestDispatcher("uploadVideo.jsp").forward(request, response);
                    return;
                }
                session.setAttribute("channel", channel);
            } catch(Exception e) {
                System.out.println("Channel fetch error: "+ e.getMessage());
                request.setAttribute("errorMessage", "Database error. Please try again.");
                request.getRequestDispatcher("uploadVideo.jsp").forward(request, response);
                return;
            }
        }
        
        try {
            String title = request.getParameter("title");
            String description = request.getParameter("description");
            String categoryIdStr = request.getParameter("category_id");
            
            // Validate required fields
            if(title == null || title.trim().isEmpty()) {
                request.setAttribute("errorMessage", "Video title is required");
                request.getRequestDispatcher("uploadVideo.jsp").forward(request, response);
                return;
            }
            
            // Get duration from form
            String durationStr = request.getParameter("duration");
            int duration = 0;
            try {
                duration = Integer.parseInt(durationStr);
            } catch (NumberFormatException e) {
                request.setAttribute("errorMessage", "Please enter a valid duration");
                request.getRequestDispatcher("uploadVideo.jsp").forward(request, response);
                return;
            }
            
            // Handle category
            int categoryId = 0;
            if(categoryIdStr != null && !categoryIdStr.trim().isEmpty()) {
                try {
                    categoryId = Integer.parseInt(categoryIdStr);
                } catch(NumberFormatException e) {
                    System.out.println("Invalid category ID format: " + categoryIdStr);
                }
            }
            
            // Validate video file
            Part videoPart = request.getPart("video_file");
            if(videoPart == null || videoPart.getSize() == 0) {
                request.setAttribute("errorMessage", "Video file is required");
                request.getRequestDispatcher("uploadVideo.jsp").forward(request, response);
                return;
            }
            
            // Validate video file size (2GB limit)
            long maxSize = 2L * 1024L * 1024L * 1024L; // 2GB
            if(videoPart.getSize() > maxSize) {
                request.setAttribute("errorMessage", "Video file is too large. Maximum size is 2GB.");
                request.getRequestDispatcher("uploadVideo.jsp").forward(request, response);
                return;
            }
            
            // Create upload directory if it doesn't exist
            File uploadDir = new File(UPLOAD_DIR);
            if (!uploadDir.exists()) {
                uploadDir.mkdirs();
            }
            
            // Generate unique filename for video
            String originalVideoName = videoPart.getSubmittedFileName();
            String fileExtension = "";
            if (originalVideoName != null && originalVideoName.contains(".")) {
                fileExtension = originalVideoName.substring(originalVideoName.lastIndexOf("."));
            }
            
            String videoFileName = "video_" + System.currentTimeMillis() + fileExtension;
            File videoFile = new File(uploadDir, videoFileName);
            
            // Save video file to filesystem
            try (InputStream videoStream = videoPart.getInputStream();
                 java.io.FileOutputStream fos = new java.io.FileOutputStream(videoFile)) {
                
                byte[] buffer = new byte[8192];
                int bytesRead;
                while ((bytesRead = videoStream.read(buffer)) != -1) {
                    fos.write(buffer, 0, bytesRead);
                }
            }
            
            System.out.println("Video saved to: " + videoFile.getAbsolutePath());
            
            // Handle thumbnail (store as BLOB)
            byte[] thumbnailBytes = null;
            Part thumbnailPart = request.getPart("thumbnail");
            if (thumbnailPart != null && thumbnailPart.getSize() > 0) {
                InputStream thumbnailStream = thumbnailPart.getInputStream();
                thumbnailBytes = thumbnailStream.readAllBytes();
                thumbnailStream.close();
                
                // Validate thumbnail size (10MB limit)
                if(thumbnailBytes.length > (10 * 1024 * 1024)) {
                    // Delete the saved video file since thumbnail is invalid
                    videoFile.delete();
                    
                    request.setAttribute("errorMessage", "Thumbnail file is too large. Maximum size is 10MB.");
                    request.getRequestDispatcher("uploadVideo.jsp").forward(request, response);
                    return;
                }
            }
            
            // Create video bean with hybrid storage
            VideoBean video = new VideoBean();
            video.setTitle(title);
            video.setDescription(description);
            video.setVideo_file("uploads/" + videoFileName);  // Store relative file path
            video.setThumbnail(thumbnailBytes);               // Store thumbnail as BLOB
            video.setDuration(duration);                       // Set duration from form input
            video.setChannel_id(channel.getChannel_id());
            video.setCategory_id(categoryId);
            
            // The VideoRepository.saveVideo() will automatically set is_short based on duration
            
            // Save to database
            int row = VideoRepository.saveVideo(video);
            
            if (row > 0) {
                // Update channel video count
                updateChannelVideoCount(channel.getChannel_id());
                
                request.setAttribute("successMessage", "Video uploaded successfully!");
                request.getRequestDispatcher("uploadVideo.jsp").forward(request, response);
            } else {
                // Clean up: delete the uploaded video file if database save failed
                videoFile.delete();
                
                request.setAttribute("errorMessage", "Failed to upload video. Please try again.");
                request.getRequestDispatcher("uploadVideo.jsp").forward(request, response);
            }
            
        } catch (Exception e) {
            System.out.println("Video upload error: " + e.getMessage());
            e.printStackTrace();
            request.setAttribute("errorMessage", "An error occurred: " + e.getMessage());
            request.getRequestDispatcher("uploadVideo.jsp").forward(request, response);
        }
    }
    
    private void updateChannelVideoCount(int channelId) {
        try {
            java.sql.Connection con = repository.DBConnection.getConnection();
            String sql = "UPDATE channel SET video_count = (SELECT COUNT(*) FROM videos WHERE channel_id = ?) WHERE channel_id = ?";
            java.sql.PreparedStatement ps = con.prepareStatement(sql);
            ps.setInt(1, channelId);
            ps.setInt(2, channelId);
            ps.executeUpdate();
        } catch (Exception e) {
            System.out.println("Update channel video count error: " + e.getMessage());
        }
    }
}