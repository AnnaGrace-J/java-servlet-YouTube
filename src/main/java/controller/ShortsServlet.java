package controller;

import java.io.IOException;
import java.util.List;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import model.VideoBean;
import model.UserBean;
import repository.VideoRepository;

@WebServlet("/shortsServlet")
public class ShortsServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    
    public ShortsServlet() {
        super();
    }

    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String shortIdStr = request.getParameter("shortId");
        
        try {
            // Get all short videos
            List<VideoBean> shorts = VideoRepository.getShortVideos();
            request.setAttribute("shorts", shorts);
            
            // If specific short is requested
            if (shortIdStr != null && !shortIdStr.isEmpty()) {
                try {
                    int shortId = Integer.parseInt(shortIdStr);
                    VideoBean currentShort = null;
                    
                    // Find the requested short in the list
                    for (VideoBean s : shorts) {
                        if (s.getVideo_id() == shortId) {
                            currentShort = s;
                            break;
                        }
                    }
                    
                    if (currentShort != null) {
                        // Get user from session
                        HttpSession session = request.getSession();
                        UserBean user = (UserBean) session.getAttribute("user");
                        
                        // Check if user liked/disliked this video
                        if (user != null) {
                            // Simple check - you can add your like/dislike logic here
                            // For now, just pass user info
                            request.setAttribute("user", user);
                        }
                        
                        request.setAttribute("currentShort", currentShort);
                    }
                } catch (NumberFormatException e) {
                    // Invalid short ID, just show all shorts
                }
            }
            
            // Forward to shorts page
            request.getRequestDispatcher("shorts.jsp").forward(request, response);
            
        } catch (Exception e) {
            System.out.println("Shorts servlet error: " + e.getMessage());
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/videoDisplayServlet");
        }
    }
}