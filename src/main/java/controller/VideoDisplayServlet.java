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
import repository.CategoryRepository;

@WebServlet("/videoDisplayServlet")
public class VideoDisplayServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    
    public VideoDisplayServlet() {
        super();
    }

    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        try {
            // Get regular videos (non-shorts)
            List<VideoBean> regularVideos = VideoRepository.getRegularVideos();
            
            // Get short videos
            List<VideoBean> shorts = VideoRepository.getShortVideos();
            
            // Set videos in request attribute
            request.setAttribute("regularVideos", regularVideos);
            request.setAttribute("shorts", shorts);
            
            // Check if user is logged in to decide which page to show
            Boolean isLoggedIn = request.getSession().getAttribute("user") != null;
            
            if (isLoggedIn) {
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
}