/**
package controller;

import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import model.UserBean;
import repository.SubscriptionRepository;

@WebServlet("/subscriptionServlet")
public class SubscriptionServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    
    public SubscriptionServlet() {
        super();
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession();
        UserBean user = (UserBean) session.getAttribute("user");
        
        if (user == null) {
            response.getWriter().write("not_logged_in");
            return;
        }
        
        String channelIdStr = request.getParameter("channelId");
        
        if (channelIdStr == null || channelIdStr.isEmpty()) {
            response.getWriter().write("error");
            return;
        }
        
        try {
            int channelId = Integer.parseInt(channelIdStr);
            int subscriberId = user.getUser_id();
            
            // Toggle subscription
            boolean subscribed = SubscriptionRepository.toggleSubscription(subscriberId, channelId);
            
            // Get updated subscription count
            int subscriptionCount = SubscriptionRepository.getSubscriptionCount(channelId);
            
            // Return JSON response
            response.setContentType("application/json");
            response.getWriter().write(String.format(
                "{\"success\": true, \"subscribed\": %s, \"subscriptionCount\": %d}",
                subscribed ? "true" : "false", subscriptionCount
            ));
            
        } catch (Exception e) {
            System.out.println("Subscription servlet error: " + e.getMessage());
            e.printStackTrace();
            response.getWriter().write("error");
        }
    }
    
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String channelIdStr = request.getParameter("channelId");
        HttpSession session = request.getSession();
        UserBean user = (UserBean) session.getAttribute("user");
        
        if (user == null || channelIdStr == null) {
            response.getWriter().write("false");
            return;
        }
        
        try {
            int channelId = Integer.parseInt(channelIdStr);
            boolean isSubscribed = SubscriptionRepository.isSubscribed(user.getUser_id(), channelId);
            
            response.setContentType("application/json");
            response.getWriter().write(String.format(
                "{\"subscribed\": %s}",
                isSubscribed ? "true" : "false"
            ));
            
        } catch (Exception e) {
            System.out.println("Check subscription error: " + e.getMessage());
            e.printStackTrace();
            response.getWriter().write("false");
        }
    }
}**/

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
import model.ChannelBean;
import model.VideoBean;
import repository.SubscriptionRepository;
import repository.VideoRepository;

@WebServlet("/subscriptionServlet")
public class SubscriptionServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    
    public SubscriptionServlet() {
        super();
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession();
        UserBean user = (UserBean) session.getAttribute("user");
        
        if (user == null) {
            response.getWriter().write("not_logged_in");
            return;
        }
        
        String channelIdStr = request.getParameter("channelId");
        
        if (channelIdStr == null || channelIdStr.isEmpty()) {
            response.getWriter().write("error");
            return;
        }
        
        try {
            int channelId = Integer.parseInt(channelIdStr);
            int subscriberId = user.getUser_id();
            
            // Toggle subscription
            boolean subscribed = SubscriptionRepository.toggleSubscription(subscriberId, channelId);
            
            // Get updated subscription count
            int subscriptionCount = SubscriptionRepository.getSubscriptionCount(channelId);
            
            // Return JSON response
            response.setContentType("application/json");
            response.getWriter().write(String.format(
                "{\"success\": true, \"subscribed\": %s, \"subscriptionCount\": %d}",
                subscribed ? "true" : "false", subscriptionCount
            ));
            
        } catch (Exception e) {
            System.out.println("Subscription servlet error: " + e.getMessage());
            e.printStackTrace();
            response.getWriter().write("error");
        }
    }
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession();
        UserBean user = (UserBean) session.getAttribute("user");
        String channelIdStr = request.getParameter("channelId");
        String action = request.getParameter("action");
        
        // Check if it's a subscription status check
        if (channelIdStr != null && action == null) {
            handleSubscriptionStatusCheck(request, response, user, channelIdStr);
            return;
        }
        
        // Check if it's the subscriptions page request
        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/signInServlet");
            return;
        }
        
        // Default: load subscriptions page
        try {
            // Get subscribed channels
            List<ChannelBean> subscribedChannels = SubscriptionRepository.getSubscribedChannelsWithDetails(user.getUser_id());
            
            // Get latest videos from subscriptions
            List<VideoBean> latestVideos = SubscriptionRepository.getLatestVideosFromSubscriptions(user.getUser_id(), 20);
            
            // Get subscription count
            int subscriptionCount = SubscriptionRepository.getUserSubscriptionCount(user.getUser_id());
            
            // Set attributes
            request.setAttribute("subscribedChannels", subscribedChannels);
            request.setAttribute("latestVideos", latestVideos);
            request.setAttribute("subscriptionCount", subscriptionCount);
            
            // Forward to JSP
            request.getRequestDispatcher("subscriptions_view.jsp").forward(request, response);
            
        } catch (Exception e) {
            System.out.println("Error loading subscriptions: " + e.getMessage());
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/userMainServlet");
        }
    }
    
    private void handleSubscriptionStatusCheck(HttpServletRequest request, HttpServletResponse response, UserBean user, String channelIdStr) throws IOException {
        if (user == null) {
            response.getWriter().write("false");
            return;
        }
        
        try {
            int channelId = Integer.parseInt(channelIdStr);
            boolean isSubscribed = SubscriptionRepository.isSubscribed(user.getUser_id(), channelId);
            
            response.setContentType("application/json");
            response.getWriter().write(String.format(
                "{\"subscribed\": %s}",
                isSubscribed ? "true" : "false"
            ));
            
        } catch (Exception e) {
            System.out.println("Check subscription error: " + e.getMessage());
            e.printStackTrace();
            response.getWriter().write("false");
        }
    }
}