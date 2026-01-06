<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Base64" %>
<%@ page import="model.VideoBean" %>
<%@ page import="repository.VideoRepository" %>
<%@ page import="java.util.Date" %>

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
    // Get videos from request attributes (set by VideoDisplayServlet)
    List<VideoBean> regularVideos = (List<VideoBean>) request.getAttribute("regularVideos");
    List<VideoBean> shorts = (List<VideoBean>) request.getAttribute("shorts");
    
    // If attributes are null, try to get from repository directly (fallback)
    if (regularVideos == null) {
        try {
            regularVideos = VideoRepository.getRegularVideos();
        } catch (Exception e) {
            regularVideos = new java.util.ArrayList<>();
        }
    }
    if (shorts == null) {
        try {
            shorts = VideoRepository.getShortVideos();
        } catch (Exception e) {
            shorts = new java.util.ArrayList<>();
        }
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>YouTube</title>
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
        
        .category-chip {
            display: inline-block;
            background-color: #f2f2f2;
            padding: 6px 12px;
            border-radius: 8px;
            margin-right: 12px;
            margin-bottom: 12px;
            font-size: 14px;
            cursor: pointer;
            transition: background-color 0.2s;
        }
        
        .category-chip:hover {
            background-color: #e5e5e5;
        }
        
        .category-chip.active {
            background-color: #0f0f0f;
            color: white;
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
        
        .shorts-stats {
            color: #606060;
            font-size: 12px;
        }
        
        .short-card {
            width: 140px;
            margin-right: 16px;
        }
        
        .short-thumbnail {
            width: 100%;
            height: 240px;
            border-radius: 8px;
            object-fit: cover;
        }
        
        .short-title {
            font-weight: 500;
            margin-top: 8px;
            margin-bottom: 4px;
            font-size: 14px;
        }
        
        .short-stats {
            color: #606060;
            font-size: 12px;
        }
        
        .avatar {
            width: 36px;
            height: 36px;
            border-radius: 50%;
            background-color: #e5e5e5;
            display: flex;
            align-items: center;
            justify-content: center;
            font-weight: bold;
            color: #606060;
        }
        
        .chase-card {
            width: 100%;
            aspect-ratio: 16/9;
            border-radius: 12px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-weight: bold;
            font-size: 24px;
            color: white;
            margin-bottom: 8px;
        }
        
        /* Style for anchor tags to look like buttons */
        .btn-link {
            text-decoration: none;
            display: inline-block;
        }
        
        .btn-link:hover {
            text-decoration: none;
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
        
        /* View All Shorts Button */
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
    </style>
</head>
<body>
    <!-- Navigation Bar -->
    <nav class="navbar navbar-expand-lg fixed-top">
        <div class="container-fluid">
            <!-- Logo -->
            <a class="navbar-brand" href="${pageContext.request.contextPath}/mainServlet">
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

            <!-- Right Icons -->
            <div class="d-flex">
                <a href="${pageContext.request.contextPath}/signInServlet" class="btn btn-primary btn-link">
                    <i class="fas fa-user-circle me-1"></i>
                    Sign in
                </a>
            </div>
        </div>
    </nav>

      <!-- Sidebar -->
    <div class="sidebar d-none d-md-block">
        <!-- Home Section -->
        <a href="${pageContext.request.contextPath}/mainServlet" class="sidebar-item active">
            <i class="fas fa-home"></i>
            <span>Home</span>
        </a>
        <a href="${pageContext.request.contextPath}/shortsServlet" class="sidebar-item">
            <i class="fab fa-youtube text-danger"></i>
            <span>Shorts</span>
        </a>
       <a href="${pageContext.request.contextPath}/watchHistoryServlet" class="sidebar-item">
    <i class="fas fa-history"></i>
    <span>History</span>
</a>

        <div class="sidebar-divider"></div>

        <!-- Sign in prompt -->
        <div class="px-3 py-2">
            <p class="small text-muted mb-2">Sign in to like videos, comment, and subscribe.</p>
            <a href="${pageContext.request.contextPath}/signInServlet" class="btn btn-outline-primary btn-sm w-100 btn-link">
                <i class="fas fa-user-circle me-1"></i>
                Sign in
            </a>
        </div>

        <div class="sidebar-divider"></div>

        <!-- Explore Section -->
        <div class="px-3 py-2">
            <p class="small text-muted mb-2">EXPLORE</p>
          <a href="${pageContext.request.contextPath}/trendingServlet" class="sidebar-item">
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
            <a href="#" class="sidebar-item">
                <i class="fas fa-broadcast-tower"></i>
                <span>Live</span>
            </a> -->
        </div>
    </div>

        <!-- Main Content -->
    <div class="main-content">
        <!-- Categories Navigation -->
        <div class="categories mb-4">
            <div class="category-chip active">All</div>
            <div class="category-chip">Music</div>
            <div class="category-chip">Gaming</div>
            <div class="category-chip">Live</div>
            <div class="category-chip">Mixes</div>
            <div class="category-chip">Comedy</div>
            <div class="category-chip">Recently uploaded</div>
        </div>

        <!-- YouTube Shorts Section -->
        <% if (shorts != null && !shorts.isEmpty()) { %>
        <div class="shorts-section">
            <div class="shorts-header">
                <i class="fab fa-youtube text-danger fa-lg"></i>
                <h3>YouTube Shorts</h3>
                <a href="${pageContext.request.contextPath}/shortsServlet" class="view-all-shorts">
                    View all <i class="fas fa-arrow-right ms-1"></i>
                </a>
            </div>
            
            <div class="shorts-scroll-container">
                <% for (VideoBean shortVideoItem : shorts) { 
                    String shortThumbnailBase64 = null;
                    byte[] shortThumbnailBytes = VideoRepository.getThumbnail(shortVideoItem.getVideo_id());
                    if (shortThumbnailBytes != null) {
                        shortThumbnailBase64 = java.util.Base64.getEncoder().encodeToString(shortThumbnailBytes);
                    }
                    String shortChannelName = VideoRepository.getChannelName(shortVideoItem.getChannel_id());
                %>
                    <div class="shorts-item">
                        <!-- FIXED: Using shortVideoItem instead of shortVideo -->
                        <a href="${pageContext.request.contextPath}/shortsServlet?shortId=<%= shortVideoItem.getVideo_id() %>" style="text-decoration: none;">
                            <% if (shortThumbnailBase64 != null) { %>
                                <img src="data:image/jpeg;base64,<%= shortThumbnailBase64 %>" 
                                     class="shorts-thumbnail" 
                                     alt="<%= shortVideoItem.getTitle() %>"
                                     title="<%= shortVideoItem.getTitle() %>">
                            <% } else { %>
                                <div class="shorts-thumbnail-fallback">
                                    <i class="fas fa-play-circle fa-2x"></i>
                                </div>
                            <% } %>
                            <div class="shorts-info">
                                <div class="shorts-title" title="<%= shortVideoItem.getTitle() %>">
                                    <%= shortVideoItem.getTitle() %>
                                </div>
                                <div class="shorts-stats">
                                    <%= String.format("%,d", shortVideoItem.getViews_count()) %> views
                                    <% if (shortVideoItem.getDuration() > 0) { %>
                                        • <%= formatDuration(shortVideoItem.getDuration()) %>
                                    <% } %>
                                </div>
                            </div>
                        </a>
                    </div>
                <% } %>
            </div>
        </div>
        <% } %>

        <!-- Recommended Videos Section -->
        <div class="section-title">Recommended Videos</div>
        
        <div class="row" id="videos-container">
            <% 
                if (regularVideos != null && !regularVideos.isEmpty()) { 
                    for (VideoBean video : regularVideos) {
                        String channelName = VideoRepository.getChannelName(video.getChannel_id());
                        String thumbnailBase64 = null;
                        byte[] thumbnailBytes = VideoRepository.getThumbnail(video.getVideo_id());
                        if (thumbnailBytes != null) {
                            thumbnailBase64 = java.util.Base64.getEncoder().encodeToString(thumbnailBytes);
                        }
            %>
                    <div class="col-md-3 col-sm-6 video-card">
                        <a href="${pageContext.request.contextPath}/watchVideoServlet?videoId=<%= video.getVideo_id() %>" style="text-decoration: none; color: inherit;">
                            <% if (thumbnailBase64 != null) { %>
                                <img src="data:image/jpeg;base64,<%= thumbnailBase64 %>" class="video-thumbnail" alt="<%= video.getTitle() %>">
                            <% } else { %>
                                <div class="video-thumbnail-fallback">
                                    <i class="fas fa-play-circle fa-3x"></i>
                                </div>
                            <% } %>
                            <div class="video-title"><%= video.getTitle() %></div>
                          <div class="channel-name">
    <a href="${pageContext.request.contextPath}/viewChannelServlet?channelName=<%= java.net.URLEncoder.encode(channelName != null ? channelName : "Unknown Channel", "UTF-8") %>" 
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
                        <i class="fas fa-video-slash fa-3x text-muted mb-3"></i>
                        <h4>No videos available</h4>
                        <p class="text-muted">No videos have been uploaded yet.</p>
                        <a href="${pageContext.request.contextPath}/signUpServlet" class="btn btn-primary mt-2">
                            <i class="fas fa-user-plus me-2"></i>Sign up to upload
                        </a>
                    </div>
            <% 
                }
            %>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/js/bootstrap.bundle.min.js"></script>
    <script>
        // Create canvas element for YouTube logo (properly rectangular)
        const canvas = document.createElement('canvas');
        canvas.width = 20;  // Wider width for clear rectangle
        canvas.height = 14; // Shorter height
        const ctx = canvas.getContext('2d');
        
        // Draw red background rectangle
        ctx.fillStyle = '#FF0000';
        ctx.fillRect(0, 0, 20, 14);
        
        // Draw white play button
        ctx.fillStyle = '#FFFFFF';
        ctx.beginPath();
        ctx.moveTo(7, 4);    // Left point
        ctx.lineTo(7, 10);   // Bottom point
        ctx.lineTo(13, 7);   // Right point
        ctx.closePath();
        ctx.fill();
        
        // Convert to data URL and set as favicon
        const favicon = document.createElement('link');
        favicon.rel = 'icon';
        favicon.href = canvas.toDataURL('image/png');
        document.head.appendChild(favicon);
        
        // Set title with YouTube text
        document.title = 'YouTube';
        
        // Make category chips clickable
        document.querySelectorAll('.category-chip').forEach(chip => {
            chip.addEventListener('click', function() {
                // Remove active class from all chips
                document.querySelectorAll('.category-chip').forEach(c => {
                    c.classList.remove('active');
                });
                // Add active class to clicked chip
                this.classList.add('active');
            });
        });
        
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