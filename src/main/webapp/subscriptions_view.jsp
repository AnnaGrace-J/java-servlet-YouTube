<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.ChannelBean" %>
<%@ page import="model.VideoBean" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Base64" %>
<%@ page import="model.UserBean" %>
<%@ page import="repository.VideoRepository" %>

<%!
    // Helper method to format time ago
    public String getTimeAgo(long time) {
        long now = System.currentTimeMillis();
        long diff = now - time;
        
        long seconds = diff / 1000;
        long minutes = seconds / 60;
        long hours = minutes / 60;
        long days = hours / 24;
        long months = days / 30;
        long years = days / 365;
        
        if (years > 0) return years + " year" + (years > 1 ? "s" : "") + " ago";
        if (months > 0) return months + " month" + (months > 1 ? "s" : "") + " ago";
        if (days > 0) return days + " day" + (days > 1 ? "s" : "") + " ago";
        if (hours > 0) return hours + " hour" + (hours > 1 ? "s" : "") + " ago";
        if (minutes > 0) return minutes + " minute" + (minutes > 1 ? "s" : "") + " ago";
        return "Just now";
    }
    
    // Helper method to format duration
    public String formatDuration(int seconds) {
        int minutes = seconds / 60;
        int remainingSeconds = seconds % 60;
        return String.format("%d:%02d", minutes, remainingSeconds);
    }
    
    // Helper method to format large numbers
    public String formatNumber(int number) {
        if (number >= 1000000) {
            return String.format("%.1fM", number / 1000000.0);
        } else if (number >= 1000) {
            return String.format("%.1fK", number / 1000.0);
        }
        return String.valueOf(number);
    }
%>

<%
    UserBean user = (UserBean) session.getAttribute("user");
    List<ChannelBean> subscribedChannels = (List<ChannelBean>) request.getAttribute("subscribedChannels");
    List<VideoBean> latestVideos = (List<VideoBean>) request.getAttribute("latestVideos");
    Integer subscriptionCount = (Integer) request.getAttribute("subscriptionCount");
    
    if (user == null) {
        response.sendRedirect(request.getContextPath() + "/signInServlet");
        return;
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Subscriptions - YouTube</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <style>
        :root {
            --yt-red: #FF0000;
            --yt-dark: #0F0F0F;
            --yt-gray: #272727;
            --yt-light-gray: #f1f1f1;
        }
        
        body {
            background-color: #f9f9f9;
            font-family: 'Roboto', Arial, sans-serif;
            padding-top: 56px;
        }
        
        .navbar {
            background-color: white;
            box-shadow: 0 1px 3px rgba(0,0,0,0.1);
        }
        
        .logo {
            color: var(--yt-red);
            font-size: 1.5rem;
            font-weight: bold;
        }
        
        .subscriptions-container {
            max-width: 1200px;
            margin: 0 auto;
            padding: 20px;
        }
        
        .subscriptions-header {
            margin-bottom: 30px;
        }
        
        .subscriptions-title {
            font-size: 28px;
            font-weight: bold;
            color: #0f0f0f;
            margin-bottom: 10px;
        }
        
        .subscriptions-count {
            color: #606060;
            font-size: 16px;
        }
        
        /* Channels Grid */
        .channels-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(200px, 1fr));
            gap: 20px;
            margin-bottom: 40px;
        }
        
        .channel-card {
            background-color: white;
            border-radius: 12px;
            padding: 20px;
            text-align: center;
            box-shadow: 0 2px 8px rgba(0,0,0,0.1);
            transition: transform 0.2s, box-shadow 0.2s;
            text-decoration: none;
            color: inherit;
            display: block;
        }
        
        .channel-card:hover {
            transform: translateY(-5px);
            box-shadow: 0 8px 20px rgba(0,0,0,0.15);
            text-decoration: none;
            color: inherit;
        }
        
        .channel-avatar {
            width: 80px;
            height: 80px;
            border-radius: 50%;
            margin: 0 auto 15px;
            background-size: cover;
            background-position: center;
            border: 3px solid white;
            box-shadow: 0 2px 8px rgba(0,0,0,0.15);
        }
        
        .channel-avatar-fallback {
            width: 80px;
            height: 80px;
            border-radius: 50%;
            margin: 0 auto 15px;
            background: linear-gradient(45deg, #FF6B6B, #4ECDC4);
            display: flex;
            align-items: center;
            justify-content: center;
            color: white;
            font-weight: bold;
            font-size: 24px;
            border: 3px solid white;
            box-shadow: 0 2px 8px rgba(0,0,0,0.15);
        }
        
        .channel-name {
            font-size: 16px;
            font-weight: 500;
            margin-bottom: 8px;
            color: #0f0f0f;
        }
        
        .channel-stats {
            color: #606060;
            font-size: 14px;
            margin-bottom: 5px;
        }
        
        /* Videos Section */
        .section-title {
            font-size: 22px;
            font-weight: bold;
            margin: 40px 0 20px 0;
            color: #0f0f0f;
            display: flex;
            align-items: center;
        }
        
        .section-title i {
            margin-right: 10px;
            color: var(--yt-red);
        }
        
        .video-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(300px, 1fr));
            gap: 20px;
            margin-bottom: 40px;
        }
        
        .video-card {
            background-color: white;
            border-radius: 12px;
            overflow: hidden;
            box-shadow: 0 2px 8px rgba(0,0,0,0.1);
            transition: transform 0.2s, box-shadow 0.2s;
        }
        
        .video-card:hover {
            transform: translateY(-5px);
            box-shadow: 0 8px 20px rgba(0,0,0,0.15);
        }
        
        .video-thumbnail-container {
            position: relative;
            width: 100%;
            aspect-ratio: 16/9;
            overflow: hidden;
        }
        
        .video-thumbnail {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }
        
        .video-thumbnail-fallback {
            width: 100%;
            height: 100%;
            background: linear-gradient(45deg, #FF6B6B, #4ECDC4);
            display: flex;
            align-items: center;
            justify-content: center;
            color: white;
        }
        
        .video-duration {
            position: absolute;
            bottom: 8px;
            right: 8px;
            background: rgba(0,0,0,0.8);
            color: white;
            padding: 2px 6px;
            border-radius: 4px;
            font-size: 12px;
            font-weight: 500;
        }
        
        .video-info {
            padding: 15px;
        }
        
        .video-title {
            font-size: 16px;
            font-weight: 500;
            margin-bottom: 8px;
            color: #0f0f0f;
            display: -webkit-box;
            -webkit-line-clamp: 2;
            -webkit-box-orient: vertical;
            overflow: hidden;
            line-height: 1.4;
        }
        
        .channel-name-small {
            color: #606060;
            font-size: 14px;
            margin-bottom: 8px;
        }
        
        .video-stats {
            color: #606060;
            font-size: 14px;
        }
        
        /* Empty State */
        .empty-state {
            text-align: center;
            padding: 60px 20px;
            color: #606060;
        }
        
        .empty-state i {
            font-size: 64px;
            margin-bottom: 20px;
            color: #e5e5e5;
        }
        
        .empty-state h3 {
            font-size: 24px;
            margin-bottom: 10px;
            color: #0f0f0f;
        }
        
        .empty-state p {
            font-size: 16px;
            margin-bottom: 20px;
        }
        
        /* Sidebar */
        .sidebar {
            position: fixed;
            top: 56px;
            left: 0;
            width: 240px;
            height: calc(100vh - 56px);
            background-color: white;
            overflow-y: auto;
            padding: 12px 0;
            border-right: 1px solid #e5e5e5;
        }
        
        .sidebar-item {
            display: flex;
            align-items: center;
            padding: 10px 24px;
            text-decoration: none;
            color: #0f0f0f;
            font-size: 14px;
        }
        
        .sidebar-item:hover {
            background-color: #f2f2f2;
        }
        
        .sidebar-item.active {
            background-color: #f2f2f2;
            font-weight: 500;
        }
        
        .sidebar-item i {
            margin-right: 24px;
            font-size: 18px;
        }
        
        .main-content {
            margin-left: 240px;
            padding: 0;
        }
        
        @media (max-width: 768px) {
            .sidebar {
                display: none;
            }
            
            .main-content {
                margin-left: 0;
            }
            
            .channels-grid {
                grid-template-columns: repeat(auto-fill, minmax(150px, 1fr));
                gap: 15px;
            }
            
            .video-grid {
                grid-template-columns: repeat(auto-fill, minmax(280px, 1fr));
                gap: 16px;
            }
        }
    </style>
</head>
<body>
    <!-- Use your existing user navbar from main_view_user.jsp -->
    <!-- Copy the navbar from your main_view_user.jsp here -->
    
    <!-- Sidebar -->
    <div class="sidebar d-none d-md-block">
        <a href="${pageContext.request.contextPath}/userMainServlet" class="sidebar-item">
            <i class="fas fa-home"></i>
            <span>Home</span>
        </a>
        <a href="${pageContext.request.contextPath}/subscriptionsServlet" class="sidebar-item active">
            <i class="fas fa-newspaper text-danger"></i>
            <span>Subscriptions</span>
        </a>
        <a href="${pageContext.request.contextPath}/trendingServlet" class="sidebar-item">
            <i class="fas fa-fire"></i>
            <span>Trending</span>
        </a>
        <a href="${pageContext.request.contextPath}/shortsServlet" class="sidebar-item">
            <i class="fab fa-youtube text-danger"></i>
            <span>Shorts</span>
        </a>
        <a href="${pageContext.request.contextPath}/likedVideosServlet" class="sidebar-item">
            <i class="fas fa-thumbs-up"></i>
            <span>Liked videos</span>
        </a>
        <a href="${pageContext.request.contextPath}/watchHistoryServlet" class="sidebar-item">
            <i class="fas fa-history"></i>
            <span>History</span>
        </a>
    </div>

    <!-- Main Content -->
    <div class="main-content">
        <div class="subscriptions-container">
            <!-- Header -->
            <div class="subscriptions-header">
                <h1 class="subscriptions-title">
                    <i class="fas fa-newspaper text-danger me-2"></i>
                    Subscriptions
                </h1>
                <div class="subscriptions-count">
                    <%= subscriptionCount != null ? subscriptionCount : 0 %> channels
                </div>
            </div>
            
            <!-- Subscribed Channels -->
            <% if (subscribedChannels != null && !subscribedChannels.isEmpty()) { %>
                <div class="channels-grid">
                    <% for (ChannelBean channel : subscribedChannels) { 
                        String channelProfileBase64 = null;
                        if (channel.getProfile_picture() != null) {
                            channelProfileBase64 = Base64.getEncoder().encodeToString(channel.getProfile_picture());
                        }
                        
                        // Get video count for this channel
                        int videoCount = 0;
                        try {
                            List<model.VideoBean> channelVideos = VideoRepository.getVideoByChannelId(channel.getChannel_id());
                            videoCount = channelVideos != null ? channelVideos.size() : 0;
                        } catch (Exception e) {
                            // Ignore
                        }
                    %>
                        <a href="${pageContext.request.contextPath}/viewChannelServlet?channelId=<%= channel.getChannel_id() %>" class="channel-card">
                            <% if (channelProfileBase64 != null) { %>
                                <div class="channel-avatar" style="background-image: url('data:image/jpeg;base64,<%= channelProfileBase64 %>');"></div>
                            <% } else { %>
                                <div class="channel-avatar-fallback">
                                    <%= channel.getChannel_name() != null && !channel.getChannel_name().isEmpty() ? 
                                        channel.getChannel_name().substring(0, 1).toUpperCase() : "C" %>
                                </div>
                            <% } %>
                            <div class="channel-name">
                                <%= channel.getChannel_name() != null ? channel.getChannel_name() : "Unknown Channel" %>
                            </div>
                            <div class="channel-stats">
                                <%= formatNumber(channel.getSubscriber_count()) %> subscribers
                            </div>
                            <div class="channel-stats">
                                <%= videoCount %> videos
                            </div>
                        </a>
                    <% } %>
                </div>
            <% } else { %>
                <!-- No Subscriptions -->
                <div class="empty-state">
                    <i class="fas fa-newspaper fa-3x"></i>
                    <h3>No subscriptions yet</h3>
                    <p>Subscribe to channels to see their latest videos here</p>
                    <a href="${pageContext.request.contextPath}/trendingServlet" class="btn btn-primary">
                        <i class="fas fa-fire me-2"></i>
                        Explore Trending Channels
                    </a>
                </div>
            <% } %>
            
            <!-- Latest Videos from Subscriptions -->
            <% if (latestVideos != null && !latestVideos.isEmpty()) { %>
                <h2 class="section-title">
                    <i class="fas fa-video"></i>
                    Latest from your subscriptions
                </h2>
                
                <div class="video-grid">
                    <% for (VideoBean video : latestVideos) { 
                        String channelName = VideoRepository.getChannelName(video.getChannel_id());
                        String thumbnailBase64 = null;
                        if (video.getThumbnail() != null) {
                            thumbnailBase64 = Base64.getEncoder().encodeToString(video.getThumbnail());
                        }
                    %>
                        <div class="video-card">
                            <!-- Thumbnail -->
                            <a href="${pageContext.request.contextPath}/watchVideoServlet?videoId=<%= video.getVideo_id() %>" 
                               class="video-thumbnail-container">
                                <% if (thumbnailBase64 != null) { %>
                                    <img src="data:image/jpeg;base64,<%= thumbnailBase64 %>" 
                                         class="video-thumbnail" 
                                         alt="<%= video.getTitle() %>">
                                <% } else { %>
                                    <div class="video-thumbnail-fallback">
                                        <i class="fas fa-play-circle fa-2x"></i>
                                    </div>
                                <% } %>
                                
                                <% if (video.getDuration() > 0) { %>
                                    <div class="video-duration">
                                        <%= formatDuration(video.getDuration()) %>
                                    </div>
                                <% } %>
                            </a>
                            
                            <!-- Video Info -->
                            <div class="video-info">
                                <a href="${pageContext.request.contextPath}/watchVideoServlet?videoId=<%= video.getVideo_id() %>" 
                                   class="video-title">
                                    <%= video.getTitle() %>
                                </a>
                                
                                <div class="channel-name-small">
                                    <a href="${pageContext.request.contextPath}/viewChannelServlet?channelId=<%= video.getChannel_id() %>" 
                                       class="text-decoration-none text-dark">
                                        <%= channelName != null ? channelName : "Unknown Channel" %>
                                    </a>
                                </div>
                                
                                <div class="video-stats">
                                    <%= String.format("%,d", video.getViews_count()) %> views • 
                                    <% if (video.getCreated_at() != null) { %>
                                        <%= getTimeAgo(video.getCreated_at().getTime()) %>
                                    <% } else { %>
                                        Recently
                                    <% } %>
                                </div>
                            </div>
                        </div>
                    <% } %>
                </div>
            <% } %>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/js/bootstrap.bundle.min.js"></script>
    <script>
        // Create YouTube favicon
        const canvas = document.createElement('canvas');
        canvas.width = 20;
        canvas.height = 14;
        const ctx = canvas.getContext('2d');
        ctx.fillStyle = '#FF0000';
        ctx.fillRect(0, 0, 20, 14);
        ctx.fillStyle = '#FFFFFF';
        ctx.beginPath();
        ctx.moveTo(7, 4);
        ctx.lineTo(7, 10);
        ctx.lineTo(13, 7);
        ctx.closePath();
        ctx.fill();
        
        const favicon = document.createElement('link');
        favicon.rel = 'icon';
        favicon.href = canvas.toDataURL('image/png');
        document.head.appendChild(favicon);
        
        // Set page title
        document.title = 'Subscriptions - YouTube';
        
        // Initialize when page loads
        document.addEventListener('DOMContentLoaded', function() {
            console.log('Subscriptions page loaded');
            console.log('Channel count:', <%= subscribedChannels != null ? subscribedChannels.size() : 0 %>);
            console.log('Video count:', <%= latestVideos != null ? latestVideos.size() : 0 %>);
        });
    </script>
</body>
</html>