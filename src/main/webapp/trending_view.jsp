<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.VideoBean" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Base64" %>
<%@ page import="repository.VideoRepository" %>
<%@ page import="model.UserBean" %>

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
%>

<%
    UserBean user = (UserBean) session.getAttribute("user");
    List<VideoBean> trendingRegularVideos = (List<VideoBean>) request.getAttribute("trendingRegularVideos");
    List<VideoBean> trendingShorts = (List<VideoBean>) request.getAttribute("trendingShorts");
    
    if (trendingRegularVideos == null) {
        if (user != null) {
            response.sendRedirect(request.getContextPath() + "/userMainServlet");
        } else {
            response.sendRedirect(request.getContextPath() + "/mainServlet");
        }
        return;
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Trending - YouTube</title>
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
        
        .search-box {
            max-width: 600px;
        }
        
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
        
        .sidebar-divider {
            height: 1px;
            background-color: #e5e5e5;
            margin: 12px 0;
        }
        
        .main-content {
            margin-left: 240px;
            padding: 20px;
        }
        
        .section-title {
            font-size: 20px;
            font-weight: bold;
            margin: 24px 0 16px 0;
            display: flex;
            align-items: center;
        }
        
        .video-card {
            margin-bottom: 24px;
        }
        
        .video-thumbnail {
            width: 100%;
            border-radius: 12px;
            aspect-ratio: 16/9;
            object-fit: cover;
        }
        
        .video-title {
            font-weight: 500;
            margin-top: 12px;
            margin-bottom: 4px;
            display: -webkit-box;
            -webkit-line-clamp: 2;
            -webkit-box-orient: vertical;
            overflow: hidden;
        }
        
        .channel-name {
            color: #606060;
            font-size: 14px;
            margin-bottom: 4px;
        }
        
        .video-stats {
            color: #606060;
            font-size: 14px;
        }
        
        /* Shorts Section Styles */
        .shorts-section {
            background: linear-gradient(135deg, #f8f8f8 0%, #f0f0f0 100%);
            border-radius: 12px;
            padding: 20px;
            margin: 30px 0;
        }
        
        body.dark-mode .shorts-section {
            background: linear-gradient(135deg, #1a1a1a 0%, #2a2a2a 100%);
        }
        
        .shorts-header {
            display: flex;
            align-items: center;
            margin-bottom: 20px;
        }
        
        .shorts-header i {
            color: #FF0000;
            font-size: 24px;
            margin-right: 10px;
        }
        
        .shorts-header h3 {
            color: #0f0f0f;
            margin: 0;
            font-weight: bold;
        }
        
        body.dark-mode .shorts-header h3 {
            color: white;
        }
        
        .shorts-scroll-container {
            display: flex;
            overflow-x: auto;
            gap: 16px;
            padding: 10px 0;
            scrollbar-width: none;
            -ms-overflow-style: none;
        }
        
        .shorts-scroll-container::-webkit-scrollbar {
            display: none;
        }
        
        .shorts-item {
            flex: 0 0 auto;
            width: 160px;
            cursor: pointer;
        }
        
        .shorts-thumbnail {
            width: 100%;
            height: 280px;
            border-radius: 10px;
            object-fit: cover;
            background-color: #333;
        }
        
        .shorts-thumbnail-fallback {
            width: 100%;
            height: 280px;
            border-radius: 10px;
            background: linear-gradient(45deg, #FF6B6B, #4ECDC4);
            display: flex;
            align-items: center;
            justify-content: center;
            color: white;
        }
        
        .shorts-info {
            padding: 8px 4px;
        }
        
        .shorts-title {
            color: #0f0f0f;
            font-size: 14px;
            font-weight: 500;
            margin-bottom: 4px;
            display: -webkit-box;
            -webkit-line-clamp: 2;
            -webkit-box-orient: vertical;
            overflow: hidden;
        }
        
        body.dark-mode .shorts-title {
            color: white;
        }
        
        .shorts-stats {
            color: #606060;
            font-size: 12px;
        }
        
        body.dark-mode .shorts-stats {
            color: #aaa;
        }
        
        /* Video thumbnail fallback */
        .video-thumbnail-fallback {
            width: 100%;
            border-radius: 12px;
            aspect-ratio: 16/9;
            background-color: #FF6B6B;
            display: flex;
            align-items: center;
            justify-content: center;
            color: white;
        }
        
        /* View All Button */
        .view-all-shorts {
            display: inline-flex;
            align-items: center;
            margin-left: auto;
            color: #065fd4;
            text-decoration: none;
            font-size: 14px;
            font-weight: 500;
        }
        
        .view-all-shorts:hover {
            text-decoration: underline;
        }
        
        body.dark-mode .view-all-shorts {
            color: #3ea6ff;
        }
        
        /* Trending Badge */
        .trending-badge {
            position: absolute;
            top: 10px;
            left: 10px;
            background: rgba(255, 0, 0, 0.9);
            color: white;
            padding: 4px 8px;
            border-radius: 4px;
            font-size: 12px;
            font-weight: bold;
            z-index: 2;
        }
        
        .video-thumbnail-container {
            position: relative;
        }
        
        /* Responsive adjustments */
        @media (max-width: 768px) {
            .sidebar {
                display: none;
            }
            
            .main-content {
                margin-left: 0;
            }
        }
    </style>
</head>
<body>

<!-- Navigation Bar - Dynamic based on login status -->
<nav class="navbar navbar-expand-lg fixed-top">
    <div class="container-fluid">
        <!-- Logo -->
        <a class="navbar-brand" href="<%= user != null ? request.getContextPath() + "/userMainServlet" : request.getContextPath() + "/mainServlet" %>">
            <i class="fab fa-youtube text-danger me-2"></i>
            <span class="logo">YouTube</span>
        </a>

        <!-- Search Bar -->
        <div class="d-flex search-box mx-auto">
            <input class="form-control" type="search" placeholder="Search">
            <button class="btn btn-outline-secondary" type="button">
                <i class="fas fa-search"></i>
            </button>
        </div>

        <!-- Right Icons - Dynamic based on login status -->
        <div class="d-flex align-items-center">
            <% if (user != null) { %>
                <!-- User is logged in - Show user menu -->
                <a href="${pageContext.request.contextPath}/userMainServlet" class="btn btn-outline-secondary home-btn me-2">
                    <i class="fas fa-home"></i>
                </a>
                <div class="dropdown">
                    <button class="btn btn-outline-secondary dropdown-toggle" type="button" data-bs-toggle="dropdown">
                        <i class="fas fa-user-circle me-1"></i>
                        <%= user.getUsername() %>
                    </button>
                    <ul class="dropdown-menu dropdown-menu-end">
                        <li><a class="dropdown-item" href="${pageContext.request.contextPath}/userMainServlet">Home</a></li>
                        <li><a class="dropdown-item" href="${pageContext.request.contextPath}/trendingServlet">Trending</a></li>
                        <li><a class="dropdown-item" href="${pageContext.request.contextPath}/likedVideosServlet">Liked Videos</a></li>
                        <li><a class="dropdown-item" href="${pageContext.request.contextPath}/watchHistoryServlet">History</a></li>
                        <li><hr class="dropdown-divider"></li>
                        <li><a class="dropdown-item text-danger" href="${pageContext.request.contextPath}/logoutServlet">Logout</a></li>
                    </ul>
                </div>
            <% } else { %>
                <!-- User is not logged in - Show sign in button -->
                <%-- <a href="${pageContext.request.contextPath}/signInServlet" class="btn btn-primary btn-link">
                    <i class="fas fa-user-circle me-1"></i>
                    Sign in
                </a> --%>
            <% } %>
        </div>
    </div>
</nav>

<!-- Sidebar - Dynamic based on login status -->
<div class="sidebar d-none d-md-block">
    <!-- Home Section -->
    <a href="<%= user != null ? request.getContextPath() + "/userMainServlet" : request.getContextPath() + "/mainServlet" %>" class="sidebar-item">
        <i class="fas fa-home"></i>
        <span>Home</span>
    </a>
    <a href="${pageContext.request.contextPath}/trendingServlet" class="sidebar-item active">
        <i class="fas fa-fire text-danger"></i>
        <span>Trending</span>
    </a>
    <a href="${pageContext.request.contextPath}/shortsServlet" class="sidebar-item">
        <i class="fab fa-youtube text-danger"></i>
        <span>Shorts</span>
    </a>
    
    <% if (user != null) { %>
        <!-- Logged in user options -->
        <a href="${pageContext.request.contextPath}/watchHistoryServlet" class="sidebar-item">
            <i class="fas fa-history"></i>
            <span>History</span>
        </a>
        <a href="${pageContext.request.contextPath}/likedVideosServlet" class="sidebar-item">
            <i class="fas fa-thumbs-up"></i>
            <span>Liked videos</span>
        </a>
    <% } else { %>
        <!-- Non-logged in user options -->
        <div class="sidebar-divider"></div>
        <div class="px-3 py-2">
            <p class="small text-muted mb-2">Sign in to like videos, comment, and subscribe.</p>
            <a href="${pageContext.request.contextPath}/signInServlet" class="btn btn-outline-primary btn-sm w-100">
                <i class="fas fa-user-circle me-1"></i>
                Sign in
            </a>
        </div>
    <% } %>
    
    <div class="sidebar-divider"></div>
    
    <!-- Explore Section -->
    <div class="px-3 py-2">
        <p class="small text-muted mb-2">EXPLORE</p>
        <a href="${pageContext.request.contextPath}/trendingServlet" class="sidebar-item active">
            <i class="fas fa-fire"></i>
            <span>Trending</span>
        </a>
        <!-- <a href="#" class="sidebar-item">
            <i class="fas fa-shopping-bag"></i>
            <span>Shopping</span>
        </a>
        <a href="#" class="sidebar-item">
            <i class="fas fa-music"></i>
            <span>Music</span>
        </a>
        <a href="#" class="sidebar-item">
            <i class="fas fa-film"></i>
            <span>Movies & TV</span>
        </a>
 -->   
  </div>
</div>

<!-- Main Content -->
<div class="main-content">
    <!-- Page Header -->
    <div class="d-flex align-items-center mb-4">
        <i class="fas fa-fire text-danger fa-2x me-3"></i>
        <div>
            <h1 class="mb-1">Trending Now</h1>
            <p class="text-muted mb-0">The most viewed videos on YouTube</p>
        </div>
    </div>
    
    <!-- Trending Shorts Section -->
    <% if (trendingShorts != null && !trendingShorts.isEmpty()) { %>
    <div class="shorts-section">
        <div class="shorts-header">
            <i class="fab fa-youtube text-danger fa-lg"></i>
            <h3>Trending Shorts</h3>
        </div>
        
        <div class="shorts-scroll-container">
            <% 
            int shortRank = 0;
            for (VideoBean shortVideo : trendingShorts) { 
                shortRank++;
                String channelName = VideoRepository.getChannelName(shortVideo.getChannel_id());
                String thumbnailBase64 = null;
                byte[] thumbnailBytes = VideoRepository.getThumbnail(shortVideo.getVideo_id());
                if (thumbnailBytes != null) {
                    thumbnailBase64 = java.util.Base64.getEncoder().encodeToString(thumbnailBytes);
                }
            %>
                <div class="shorts-item">
                    <a href="${pageContext.request.contextPath}/shortsServlet?shortId=<%= shortVideo.getVideo_id() %>" style="text-decoration: none;">
                        <% if (thumbnailBase64 != null) { %>
                            <img src="data:image/jpeg;base64,<%= thumbnailBase64 %>" 
                                 class="shorts-thumbnail" 
                                 alt="<%= shortVideo.getTitle() %>"
                                 title="<%= shortVideo.getTitle() %>">
                        <% } else { %>
                            <div class="shorts-thumbnail-fallback">
                                <i class="fas fa-play-circle fa-2x"></i>
                            </div>
                        <% } %>
                        <div class="shorts-info">
                            <div class="shorts-title" title="<%= shortVideo.getTitle() %>">
                                #<%= shortRank %> <%= shortVideo.getTitle() %>
                            </div>
                            <div class="shorts-stats">
                                <i class="fas fa-eye text-danger me-1"></i>
                                <%= String.format("%,d", shortVideo.getViews_count()) %> views
                            </div>
                        </div>
                    </a>
                </div>
            <% } %>
        </div>
    </div>
    <% } %>
    
    <!-- Trending Videos Section -->
    <div class="section-title">
        <i class="fas fa-video text-danger me-2"></i>
        Trending Videos
    </div>
    
    <div class="row" id="videos-container">
        <% 
            if (trendingRegularVideos != null && !trendingRegularVideos.isEmpty()) { 
                int videoRank = 0;
                for (VideoBean video : trendingRegularVideos) {
                    videoRank++;
                    String channelName = VideoRepository.getChannelName(video.getChannel_id());
                    String thumbnailBase64 = null;
                    byte[] thumbnailBytes = VideoRepository.getThumbnail(video.getVideo_id());
                    if (thumbnailBytes != null) {
                        thumbnailBase64 = java.util.Base64.getEncoder().encodeToString(thumbnailBytes);
                    }
        %>
                <div class="col-md-3 col-sm-6 video-card">
                    <a href="${pageContext.request.contextPath}/watchVideoServlet?videoId=<%= video.getVideo_id() %>" style="text-decoration: none; color: inherit;">
                        <div class="video-thumbnail-container">
                            <% if (thumbnailBase64 != null) { %>
                                <img src="data:image/jpeg;base64,<%= thumbnailBase64 %>" class="video-thumbnail" alt="<%= video.getTitle() %>">
                            <% } else { %>
                                <div class="video-thumbnail-fallback">
                                    <i class="fas fa-play-circle fa-3x"></i>
                                </div>
                            <% } %>
                            <%-- <div class="trending-badge">#<%= videoRank %></div> --%>
                        </div>
                        <div class="video-title"><%= video.getTitle() %></div>
                        <div class="channel-name">
                            <a href="${pageContext.request.contextPath}/viewChannelServlet?channelName=<%= java.net.URLEncoder.encode(channelName != null ? channelName : "Unknown Channel", "UTF-8") %>" 
                               class="text-decoration-none text-dark">
                                <%= channelName != null ? channelName : "Unknown Channel" %>
                            </a>
                        </div>
                        <div class="video-stats">
                            <i class="fas fa-eye text-danger me-1"></i>
                            <%= String.format("%,d", video.getViews_count()) %> views • 
                            <% if (video.getCreated_at() != null) { %>
                                <%= getTimeAgo(video.getCreated_at().getTime()) %>
                            <% } else { %>
                                Recently
                            <% } %>
                            <% if (video.getDuration() > 0) { %>
                                • <%= formatDuration(video.getDuration()) %>
                            <% } %>
                        </div>
                    </a>
                </div>
        <% 
                } 
            } else { 
        %>
                <div class="col-12 text-center py-5">
                    <i class="fas fa-fire fa-3x text-muted mb-3"></i>
                    <h4>No trending videos yet</h4>
                    <p class="text-muted">Check back later for trending content</p>
                    <a href="<%= user != null ? request.getContextPath() + "/userMainServlet" : request.getContextPath() + "/mainServlet" %>" class="btn btn-primary">
                        <i class="fas fa-home me-2"></i>
                        Go to Home
                    </a>
                </div>
        <% 
            }
        %>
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
    document.title = 'Trending - YouTube';
    
    // Auto-scroll shorts on hover for better UX
    const shortsContainer = document.querySelector('.shorts-scroll-container');
    if (shortsContainer) {
        let autoScrollInterval;
        
        function startAutoScroll() {
            autoScrollInterval = setInterval(() => {
                if (shortsContainer.scrollLeft + shortsContainer.clientWidth >= shortsContainer.scrollWidth) {
                    shortsContainer.scrollLeft = 0;
                } else {
                    shortsContainer.scrollLeft += 1;
                }
            }, 50);
        }
        
        function stopAutoScroll() {
            clearInterval(autoScrollInterval);
        }
        
        shortsContainer.addEventListener('mouseenter', stopAutoScroll);
        shortsContainer.addEventListener('mouseleave', startAutoScroll);
        
        // Start auto-scroll initially
        startAutoScroll();
    }
</script>
</body>
</html>