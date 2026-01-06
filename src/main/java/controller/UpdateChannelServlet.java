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

import model.ChannelBean;
import model.UserBean;
import repository.CategoryRepository;
import repository.ChannelRepository;

@WebServlet("/updateChannelServlet")
@MultipartConfig(
    fileSizeThreshold = 1024 * 1024 * 1, // 1 MB
    maxFileSize = 1024 * 1024 * 10,      // 10 MB
    maxRequestSize = 1024 * 1024 * 100   // 100 MB
)
public class UpdateChannelServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    
    public UpdateChannelServlet() {
        super();
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        System.out.println("UpdateChannelServlet - doPost called");
        
        HttpSession session = request.getSession();
        UserBean user = (UserBean) session.getAttribute("user");
        
        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/signInServlet");
            return;
        }
        
        try {
            // Get current channel first
            ChannelBean currentChannel = ChannelRepository.getChannelByUserId(user.getUser_id());
            if (currentChannel == null) {
                response.sendRedirect(request.getContextPath() + "/channelServlet");
                return;
            }
            
            // Parse multipart request
            String channel_name = null;
            String category = null;
            String channel_description = null;
            byte[] profilePictureBytes = null;
            boolean removeProfilePicture = false;
            
            Collection<Part> parts = request.getParts();
            
            for (Part part : parts) {
                String partName = part.getName();
                System.out.println("Processing part: " + partName);
                
                if (partName.equals("channel_name")) {
                    channel_name = readParameterValue(part);
                } 
                else if (partName.equals("category")) {
                    category = readParameterValue(part);
                } 
                else if (partName.equals("channel_description")) {
                    channel_description = readParameterValue(part);
                }
                else if (partName.equals("profile_picture") && part.getSize() > 0) {
                    InputStream inputStream = part.getInputStream();
                    profilePictureBytes = inputStream.readAllBytes();
                    inputStream.close();
                    System.out.println("New profile picture size: " + profilePictureBytes.length + " bytes");
                    
                    // Validate file size (3MB = 3 * 1024 * 1024)
                    if (profilePictureBytes.length > (3 * 1024 * 1024)) {
                        request.setAttribute("errorMessage", "Profile picture is too large. Maximum size is 3MB.");
                        request.getRequestDispatcher("channel_customization.jsp").forward(request, response);
                        return;
                    }
                }
                else if (partName.equals("remove_profile_picture")) {
                    removeProfilePicture = true;
                }
            }
            
            // Validation
            if (channel_name == null || channel_name.trim().isEmpty()) {
                request.setAttribute("errorMessage", "Channel name is required");
                forwardWithCurrentData(request, response, currentChannel);
                return;
            }
            
            if (category == null || category.trim().isEmpty()) {
                request.setAttribute("errorMessage", "Category is required");
                forwardWithCurrentData(request, response, currentChannel);
                return;
            }
            
            // Check if channel name already exists (excluding current channel)
            if (!channel_name.equals(currentChannel.getChannel_name())) {
                if (ChannelRepository.isChannelNameExists(channel_name)) {
                    request.setAttribute("errorMessage", "Channel name already exists. Please choose a different name.");
                    forwardWithCurrentData(request, response, currentChannel);
                    return;
                }
            }
            
            // Prepare updated channel bean
            ChannelBean updatedChannel = new ChannelBean();
            updatedChannel.setChannel_id(currentChannel.getChannel_id());
            updatedChannel.setUser_id(currentChannel.getUser_id());
            updatedChannel.setChannel_name(channel_name);
            updatedChannel.setCategory(category);
            updatedChannel.setChannel_description(channel_description);
            
            // Handle profile picture
            if (removeProfilePicture) {
                updatedChannel.setProfile_picture(null);
            } else if (profilePictureBytes != null && profilePictureBytes.length > 0) {
                updatedChannel.setProfile_picture(profilePictureBytes);
            } else {
                // Keep current profile picture
                updatedChannel.setProfile_picture(currentChannel.getProfile_picture());
            }
            
            // Update in database
            boolean success = ChannelRepository.updateChannel(updatedChannel);
            
            if (success) {
                System.out.println("Channel updated successfully!");
                
                // Get the updated channel and store in session
                ChannelBean newChannel = ChannelRepository.getChannelByUserId(user.getUser_id());
                if (newChannel != null) {
                    session.setAttribute("channel", newChannel);
                }
                
                response.sendRedirect(request.getContextPath() + "/channelProfileServlet");
            } else {
                request.setAttribute("errorMessage", "Failed to update channel. Please try again.");
                forwardWithCurrentData(request, response, currentChannel);
            }
            
        } catch (Exception e) {
            System.out.println("Channel update error: " + e.getMessage());
            e.printStackTrace();
            request.setAttribute("errorMessage", "An error occurred: " + e.getMessage());
            request.getRequestDispatcher("channel_customization.jsp").forward(request, response);
        }
    }
    
    private void forwardWithCurrentData(HttpServletRequest request, HttpServletResponse response, ChannelBean channel) 
            throws ServletException, IOException {
        try {
            java.util.List<String[]> categories = CategoryRepository.getAllCategories();
            request.setAttribute("channel", channel);
            request.setAttribute("categories", categories);
        } catch (Exception e) {
            System.out.println("Error loading categories: " + e.getMessage());
        }
        request.getRequestDispatcher("channel_customization.jsp").forward(request, response);
    }
    
    // Helper method to read parameter value from a part
    private String readParameterValue(Part part) throws IOException {
        InputStream inputStream = part.getInputStream();
        byte[] bytes = inputStream.readAllBytes();
        inputStream.close();
        return new String(bytes);
    }
}