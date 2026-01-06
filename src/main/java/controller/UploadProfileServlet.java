package controller;

import java.io.IOException;
import java.io.InputStream;
import javax.servlet.ServletException;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import javax.servlet.http.Part;

import model.UserBean;
import repository.UserRepository;

@WebServlet("/uploadProfileServlet")
@MultipartConfig(
    fileSizeThreshold = 1024 * 1024, // 1MB
    maxFileSize = 1024 * 1024 * 5,      // 5MB
    maxRequestSize = 1024 * 1024 * 10   // 10MB
)
public class UploadProfileServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    
    public UploadProfileServlet() {
        super();
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession();
        UserBean user = (UserBean) session.getAttribute("user");
        
        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/signInServlet");
            return;
        }
        
        try {
            // Get the uploaded file
            Part filePart = request.getPart("profileImage");
            
            if (filePart == null || filePart.getSize() == 0) {
                session.setAttribute("profileMessage", "Please select a profile picture");
                response.sendRedirect(request.getContextPath() + "/userMainServlet");
                return;
            }
            
            // Validate file size (5MB max)
            if (filePart.getSize() > (5 * 1024 * 1024)) {
                session.setAttribute("profileMessage", "File is too large. Maximum size is 5MB.");
                response.sendRedirect(request.getContextPath() + "/userMainServlet");
                return;
            }
            
            // Validate file type
            String contentType = filePart.getContentType();
            if (!contentType.startsWith("image/")) {
                session.setAttribute("profileMessage", "Please upload an image file (JPG, PNG, GIF)");
                response.sendRedirect(request.getContextPath() + "/userMainServlet");
                return;
            }
            
            // Read the image bytes
            InputStream fileContent = filePart.getInputStream();
            byte[] imageBytes = fileContent.readAllBytes();
            fileContent.close();
            
            // Update user profile picture in database
            // Note: You need to add a method in UserRepository to update profile picture
            boolean updated = updateUserProfilePicture(user.getUser_id(), imageBytes);
            
            if (updated) {
                session.setAttribute("profileMessage", "Profile picture updated successfully!");
                session.setAttribute("userProfilePicture", imageBytes); // Store in session for immediate display
            } else {
                session.setAttribute("profileMessage", "Failed to update profile picture");
            }
            
            // Redirect back to main page
            response.sendRedirect(request.getContextPath() + "/userMainServlet");
            
        } catch (Exception e) {
            System.out.println("Profile upload error: " + e.getMessage());
            e.printStackTrace();
            session.setAttribute("profileMessage", "Error uploading profile picture");
            response.sendRedirect(request.getContextPath() + "/userMainServlet");
        }
    }
    
    private boolean updateUserProfilePicture(int userId, byte[] imageBytes) {
        try {
            java.sql.Connection con = repository.DBConnection.getConnection();
            String sql = "UPDATE users SET profile_photo = ? WHERE user_id = ?";
            java.sql.PreparedStatement ps = con.prepareStatement(sql);
            ps.setBytes(1, imageBytes);
            ps.setInt(2, userId);
            int rows = ps.executeUpdate();
            return rows > 0;
        } catch (Exception e) {
            System.out.println("Update profile picture error: " + e.getMessage());
            return false;
        }
    }
}