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
import repository.ChannelRepository;

@WebServlet("/channelServlet")
@MultipartConfig(
    fileSizeThreshold = 1024 * 1024 * 1, // 1 MB
    maxFileSize = 1024 * 1024 * 10,      // 10 MB
    maxRequestSize = 1024 * 1024 * 100   // 100 MB
)
public class ChannelServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    
    public ChannelServlet() {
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
            // Check if user already has a channel
            ChannelBean existingChannel = ChannelRepository.getChannelByUserId(user.getUser_id());
            
            if (existingChannel != null) {
                // User already has a channel, redirect to upload video page
                session.setAttribute("hasChannel", true);
                session.setAttribute("channel", existingChannel);
                response.sendRedirect(request.getContextPath() + "/uploadVideo.jsp");
                return;
            }
            
            // User doesn't have a channel, show create form
            session.setAttribute("hasChannel", false);
            request.getRequestDispatcher("create_channel.jsp").forward(request, response);
            
        } catch (Exception e) {
            System.out.println("Channel check error: " + e.getMessage());
            e.printStackTrace();
            request.getRequestDispatcher("create_channel.jsp").forward(request, response);
        }
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        System.out.println("ChannelServlet - doPost called");
        
        // Get user from session
        HttpSession session = request.getSession();
        UserBean user = (UserBean) session.getAttribute("user");
        
        System.out.println("User from session: " + (user != null ? user.getEmail() : "NULL"));
        
        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/signInServlet");
            return;
        }
        
        String channel_name = null;
        String category = null;
        byte[] profilePictureBytes = null;
        
        try {
            // Parse multipart request
            Collection<Part> parts = request.getParts();
            
            for (Part part : parts) {
                String partName = part.getName();
                System.out.println("Processing part: " + partName);
                
                if (partName.equals("channel_name")) {
                    // Read text field
                    channel_name = readParameterValue(part);
                    System.out.println("Channel Name: " + channel_name);
                } 
                else if (partName.equals("category")) {
                    // Read text field
                    category = readParameterValue(part);
                    System.out.println("Category: " + category);
                } 
                else if (partName.equals("profile_picture") && part.getSize() > 0) {
                    // Read file
                    InputStream inputStream = part.getInputStream();
                    profilePictureBytes = inputStream.readAllBytes();
                    inputStream.close();
                    System.out.println("Profile picture size: " + profilePictureBytes.length + " bytes");
                    
                    // Validate file size (3MB = 3 * 1024 * 1024)
                    if (profilePictureBytes.length > (3 * 1024 * 1024)) {
                        request.setAttribute("errorMessage", "Profile picture is too large. Maximum size is 3MB.");
                        request.getRequestDispatcher("create_channel.jsp").forward(request, response);
                        return;
                    }
                }
            }
            
            // Validation
            if (channel_name == null || channel_name.trim().isEmpty()) {
                request.setAttribute("errorMessage", "Channel name is required");
                request.getRequestDispatcher("create_channel.jsp").forward(request, response);
                return;
            }
            
            if (category == null || category.trim().isEmpty()) {
                request.setAttribute("errorMessage", "Category is required");
                request.getRequestDispatcher("create_channel.jsp").forward(request, response);
                return;
            }
            
            // Check if channel name already exists
            if (ChannelRepository.isChannelNameExists(channel_name)) {
                request.setAttribute("errorMessage", "Channel name already exists. Please choose a different name.");
                request.getRequestDispatcher("create_channel.jsp").forward(request, response);
                return;
            }
            
            // Create channel bean
            ChannelBean channel = new ChannelBean();
            channel.setUser_id(user.getUser_id());
            channel.setChannel_name(channel_name);
            channel.setCategory(category);
            channel.setProfile_picture(profilePictureBytes);
            
            // Save to database
            int row = ChannelRepository.saveChannel(channel);
            
            System.out.println("Rows affected: " + row);
            
            if (row > 0) {
                System.out.println("Channel created successfully!");
                
                // Get the newly created channel and store in session
                ChannelBean newChannel = ChannelRepository.getChannelByUserId(user.getUser_id());
                if (newChannel != null) {
                    session.setAttribute("hasChannel", true);
                    session.setAttribute("channel", newChannel);
                }
                
                // Redirect to channel profile page after successful creation
                response.sendRedirect(request.getContextPath() + "/channelProfileServlet");
            } else {
                request.setAttribute("errorMessage", "Failed to create channel. Please try again.");
                request.getRequestDispatcher("create_channel.jsp").forward(request, response);
            }
            
        } catch (Exception e) {
            System.out.println("Channel creation error: " + e.getMessage());
            e.printStackTrace();
            request.setAttribute("errorMessage", "An error occurred: " + e.getMessage());
            request.getRequestDispatcher("create_channel.jsp").forward(request, response);
        }
    }
    
    // Helper method to read parameter value from a part
    private String readParameterValue(Part part) throws IOException {
        InputStream inputStream = part.getInputStream();
        byte[] bytes = inputStream.readAllBytes();
        inputStream.close();
        return new String(bytes);
    }
}