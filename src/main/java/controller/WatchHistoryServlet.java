package controller;

import java.io.IOException;
import java.util.List;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import model.HistoryBean;
import model.UserBean;
import repository.HistoryRepository;

@WebServlet("/watchHistoryServlet")
public class WatchHistoryServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    
    public WatchHistoryServlet() {
        super();
    }

    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession();
        UserBean user = (UserBean) session.getAttribute("user");
        
        if (user == null) {
            // For anonymous users, you might want to show a message or redirect
            request.setAttribute("error", "Please sign in to view watch history");
            request.getRequestDispatcher("signin.jsp").forward(request, response);
            return;
        }
        
        try {
            List<HistoryBean> historyList = HistoryRepository.getWatchHistoryByUserId(user.getUser_id());
            request.setAttribute("historyList", historyList);
            request.getRequestDispatcher("watch_history.jsp").forward(request, response);
            
        } catch (Exception e) {
            System.out.println("Watch history error: " + e.getMessage());
            e.printStackTrace();
            request.setAttribute("error", "Error loading watch history");
            request.getRequestDispatcher("main_view_user.jsp").forward(request, response);
        }
    }
    
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession();
        UserBean user = (UserBean) session.getAttribute("user");
        
        if (user == null) {
            response.sendError(HttpServletResponse.SC_UNAUTHORIZED, "Please sign in");
            return;
        }
        
        String action = request.getParameter("action");
        
        try {
            if ("delete".equals(action)) {
                // Delete single history item
                String historyIdStr = request.getParameter("historyId");
                if (historyIdStr != null && !historyIdStr.isEmpty()) {
                    int historyId = Integer.parseInt(historyIdStr);
                    boolean success = HistoryRepository.deleteWatchHistory(historyId, user.getUser_id());
                    
                    if (success) {
                        session.setAttribute("message", "History item deleted successfully");
                    } else {
                        session.setAttribute("error", "Failed to delete history item");
                    }
                }
                
            } else if ("clearAll".equals(action)) {
                // Clear all history
                boolean success = HistoryRepository.clearAllWatchHistory(user.getUser_id());
                
                if (success) {
                    session.setAttribute("message", "Watch history cleared successfully");
                } else {
                    session.setAttribute("error", "Failed to clear watch history");
                }
            }
            
            response.sendRedirect(request.getContextPath() + "/watchHistoryServlet");
            
        } catch (Exception e) {
            System.out.println("Watch history action error: " + e.getMessage());
            e.printStackTrace();
            session.setAttribute("error", "Error processing request");
            response.sendRedirect(request.getContextPath() + "/watchHistoryServlet");
        }
    }
}