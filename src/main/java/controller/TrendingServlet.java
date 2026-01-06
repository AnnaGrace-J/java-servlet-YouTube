package controller;

import java.io.IOException;
import java.util.List;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import model.UserBean;
import model.VideoBean;
import repository.VideoRepository;

@WebServlet("/trendingServlet")
public class TrendingServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    
    public TrendingServlet() {
        super();
    }

    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        try {
            // Get trending regular videos (50 most viewed)
            List<VideoBean> trendingRegularVideos = VideoRepository.getTrendingRegularVideos(50);
            
            // Get trending shorts (50 most viewed)
            List<VideoBean> trendingShorts = VideoRepository.getTrendingShorts(50);
            
            // Set in request attribute
            request.setAttribute("trendingRegularVideos", trendingRegularVideos);
            request.setAttribute("trendingShorts", trendingShorts);
            
            // Always forward to the single trending view JSP
            request.getRequestDispatcher("trending_view.jsp").forward(request, response);
            
        } catch (Exception e) {
            System.out.println("Error loading trending videos: " + e.getMessage());
            e.printStackTrace();
            
            HttpSession session = request.getSession();
            UserBean user = (UserBean) session.getAttribute("user");
            
            if (user != null) {
                response.sendRedirect(request.getContextPath() + "/userMainServlet");
            } else {
                response.sendRedirect(request.getContextPath() + "/mainServlet");
            }
        }
    }
}