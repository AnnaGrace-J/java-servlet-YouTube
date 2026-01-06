package controller;

import java.io.IOException;
import java.util.List;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import model.VideoBean;
import repository.VideoRepository;

@WebServlet("/videoServlet")
public class VideoServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    
    public VideoServlet() {
        super();
    }

    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        try {
            // Get all public videos for the main page
            List<VideoBean> videos = getAllPublicVideos();
            
            // Set videos in request attribute
            request.setAttribute("videos", videos);
            
            // Forward to appropriate JSP based on user login status
            String referer = request.getHeader("referer");
            if (referer != null && referer.contains("main_view_user.jsp")) {
                request.getRequestDispatcher("main_view_user.jsp").forward(request, response);
            } else {
                request.getRequestDispatcher("main_view.jsp").forward(request, response);
            }
            
        } catch (Exception e) {
            System.out.println("Error loading videos: " + e.getMessage());
            e.printStackTrace();
            request.getRequestDispatcher("main_view.jsp").forward(request, response);
        }
    }
    
    private List<VideoBean> getAllPublicVideos() throws Exception {
        // You need to create this method in VideoRepository
        return VideoRepository.getAllPublicVideos();
    }
}