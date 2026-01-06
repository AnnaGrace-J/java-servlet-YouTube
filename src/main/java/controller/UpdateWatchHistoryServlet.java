package controller;

import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import model.UserBean;
import repository.HistoryRepository;

@WebServlet("/updateWatchHistoryServlet")
public class UpdateWatchHistoryServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    
    public UpdateWatchHistoryServlet() {
        super();
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession();
        UserBean user = (UserBean) session.getAttribute("user");
        
        // Only track for logged-in users
        if (user == null) {
            response.getWriter().write("not_logged_in");
            return;
        }
        
        String videoIdStr = request.getParameter("videoId");
        String progressStr = request.getParameter("progress");
        
        if (videoIdStr == null || progressStr == null) {
            response.getWriter().write("error");
            return;
        }
        
        try {
            int videoId = Integer.parseInt(videoIdStr);
            int progressSeconds = Integer.parseInt(progressStr);
            
            // Only record if user watched at least 30 seconds
            if (progressSeconds >= 30) {
                boolean success = HistoryRepository.addOrUpdateWatchHistory(videoId, user.getUser_id(), progressSeconds);
                response.getWriter().write(success ? "success" : "error");
            } else {
                response.getWriter().write("progress_too_low");
            }
            
        } catch (Exception e) {
            System.out.println("Update watch history error: " + e.getMessage());
            e.printStackTrace();
            response.getWriter().write("error");
        }
    }
}