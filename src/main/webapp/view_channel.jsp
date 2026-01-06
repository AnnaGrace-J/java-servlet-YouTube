<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.ChannelBean" %>
<%@ page import="model.VideoBean" %>
<%@ page import="model.PlaylistBean" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Base64" %>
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
%>

<%
    ChannelBean channel = (ChannelBean) request.getAttribute("channel");
    List<VideoBean> regularVideos = (List<VideoBean>) request.getAttribute("regularVideos");
    List<VideoBean> shorts = (List<VideoBean>) request.getAttribute("shorts");
    List<PlaylistBean> playlists = (List<PlaylistBean>) request.getAttribute("playlists");
    Integer subscriptionCount = (Integer) request.getAttribute("subscriptionCount");
    Boolean isSubscribed = (Boolean) request.getAttribute("isSubscribed");
    Boolean isOwner = (Boolean) request.getAttribute("isOwner");
    
    if (channel == null) {
        response.sendRedirect(request.getContextPath() + "/mainServlet");
        return;
    }
    
    String profileImageBase64 = null;
    if (channel.getProfile_picture() != null) {
        profileImageBase64 = Base64.getEncoder().encodeToString(channel.getProfile_picture());
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><%= channel.getChannel_name() %> - YouTube</title>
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
        
        .channel-header {
            padding: 20px;
            background-color: white;
            border-bottom: 1px solid #e5e5e5;
        }
        
        .channel-avatar {
            width: 120px;
            height: 120px;
            border-radius: 50%;
            object-fit: cover;
            border: 4px solid white;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
        }
        
        .channel-name {
            font-size: 28px;
            font-weight: bold;
            margin: 10px 0 5px 0;
        }
        
        .channel-stats {
            color: #606060;
            font-size: 14px;
            margin-bottom: 10px;
        }
        
        .channel-category {
            display: inline-block;
            background-color: #f2f2f2;
            padding: 4px 12px;
            border-radius: 20px;
            font-size: 14px;
            color: #606060;
        }
        
        .btn-subscribe {
            background-color: var(--yt-red);
            color: white;
            border: none;
            padding: 10px 20px;
            border-radius: 20px;
            font-weight: bold;
            cursor: pointer;
            min-width: 140px;
            transition: background-color 0.2s;
        }
        
        .btn-subscribe:hover {
            background-color: #cc0000;
        }
        
        .btn-subscribe.subscribed {
            background-color: #606060;
        }
        
        .btn-subscribe.subscribed:hover {
            background-color: #404040;
        }
        
        .nav-tabs {
            border-bottom: 1px solid #e5e5e5;
            background-color: white;
            padding: 0 20px;
        }
        
        .nav-tabs .nav-link {
            color: #606060;
            font-weight: 500;
            border: none;
            padding: 15px 20px;
        }
        
        .nav-tabs .nav-link.active {
            color: var(--yt-red);
            border-bottom: 3px solid var(--yt-red);
        }
        
        .nav-tabs .nav-link:hover {
            color: var(--yt-dark);
            background-color: #f9f9f9;
        }
        
        .content-section {
            padding: 20px;
            background-color: white;
            margin-top: 20px;
            border-radius: 8px;
            box-shadow: 0 1px 3px rgba(0,0,0,0.1);
        }
        
        .section-title {
            font-size: 20px;
            font-weight: bold;
            margin-bottom: 20px;
        }
        
        .video-card {
            margin-bottom: 24px;
        }
        
        .video-thumbnail {
            width: 100%;
            border-radius: 8px;
            aspect-ratio: 16/9;
            object-fit: cover;
        }
        
        .video-title {
            font-weight: 500;
            margin-top: 8px;
            line-height: 1.3;
            overflow: hidden;
            display: -webkit-box;
            -webkit-line-clamp: 2;
            -webkit-box-orient: vertical;
        }
        
        .video-stats {
            font-size: 14px;
            color: #606060;
            margin-top: 4px;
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
        
        .view-all-shorts {
            margin-left: auto;
            color: var(--yt-red);
            text-decoration: none;
            font-weight: 500;
            cursor: pointer;
        }
        
        .view-all-shorts:hover {
            text-decoration: underline;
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
        
        .empty-state {
            text-align: center;
            padding: 60px 20px;
            color: #606060;
        }
        
        .empty-state i {
            font-size: 48px;
            margin-bottom: 20px;
            color: #ddd;
        }
        
        .video-thumbnail-fallback {
            width: 100%;
            border-radius: 8px;
            aspect-ratio: 16/9;
            background-color: #FF6B6B;
            display: flex;
            align-items: center;
            justify-content: center;
            color: white;
        }
        
        .playlist-card {
            margin-bottom: 20px;
        }
        
        .duration-badge {
            position: absolute;
            bottom: 8px;
            right: 8px;
            background-color: rgba(0, 0, 0, 0.8);
            color: white;
            padding: 2px 6px;
            border-radius: 4px;
            font-size: 12px;
            font-weight: 500;
        }
        
        .video-thumbnail-container {
            position: relative;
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
            <div class="d-flex align-items-center">
                <a href="${pageContext.request.contextPath}/mainServlet" class="btn btn-outline-secondary me-2">
                    <i class="fas fa-home me-1"></i>Home
                </a>
                
                <% 
                    HttpSession userSession = request.getSession(false);
                    if (userSession != null && userSession.getAttribute("user") != null) {
                %>
                    <%-- <a href="${pageContext.request.contextPath}/channelProfileServlet" class="btn btn-outline-primary me-2">
                        <i class="fas fa-user-circle me-1"></i>Your Channel
                    </a> --%>
                <% } else { %>
                    <a href="${pageContext.request.contextPath}/signInServlet" class="btn btn-outline-primary me-2">
                        <i class="fas fa-sign-in-alt me-1"></i>Sign In
                    </a>
                <% } %>
            </div>
        </div>
    </nav>

    <!-- Channel Header -->
    <div class="channel-header">
        <div class="container-fluid">
            <div class="row align-items-center">
                <div class="col-auto">
                    <% if (profileImageBase64 != null) { %>
                        <img src="data:image/jpeg;base64,<%= profileImageBase64 %>" 
                             class="channel-avatar" 
                             alt="<%= channel.getChannel_name() %>">
                    <% } else { %>
                        <div class="channel-avatar bg-secondary d-flex align-items-center justify-content-center">
                            <i class="fas fa-user fa-3x text-white"></i>
                        </div>
                    <% } %>
                </div>
                <div class="col">
                    <h1 class="channel-name"><%= channel.getChannel_name() %></h1>
                    <div class="channel-stats">
                        <span class="me-3"><strong><%= subscriptionCount != null ? subscriptionCount : 0 %></strong> subscribers</span>
                        <span class="me-3"><strong><%= channel.getVideo_count() %></strong> videos</span>
                        <span><strong><%= String.format("%,d", channel.getTotal_views()) %></strong> views</span>
                    </div>
                    <span class="channel-category">
                        <i class="fas fa-tag me-1"></i><%= channel.getCategory() %>
                    </span>
                    <div class="mt-3">
                        <% if (isOwner != null && isOwner) { %>
                            <a href="${pageContext.request.contextPath}/channelProfileServlet" class="btn btn-primary">
                                <i class="fas fa-cog me-1"></i>Manage Channel
                            </a>
                        <% } else { %>
                            <button class="btn-subscribe <%= isSubscribed != null && isSubscribed ? "subscribed" : "" %>" 
                                    id="subscribeBtn" 
                                    onclick="handleSubscribe(<%= channel.getChannel_id() %>)">
                                <i class="fas <%= isSubscribed != null && isSubscribed ? "fa-check" : "fa-bell" %> me-1"></i>
                                <span id="subscribeText">
                                    <%= isSubscribed != null && isSubscribed ? "Subscribed" : "Subscribe" %>
                                </span>
                            </button>
                            <span id="subscribeCount" class="ms-2">
                                <%= subscriptionCount != null ? subscriptionCount : 0 %>
                            </span>
                        <% } %>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <!-- Channel Navigation Tabs -->
    <div class="container-fluid px-0">
        <ul class="nav nav-tabs" id="channelTab" role="tablist">
            <!-- Videos Tab is now first and active -->
            <li class="nav-item" role="presentation">
                <button class="nav-link active" id="videos-tab" data-bs-toggle="tab" data-bs-target="#videos" type="button" role="tab">
                    <i class="fas fa-play-circle me-1"></i>Videos
                </button>
            </li>
            <li class="nav-item" role="presentation">
                <button class="nav-link" id="shorts-tab" data-bs-toggle="tab" data-bs-target="#shorts" type="button" role="tab">
                    <i class="fab fa-youtube text-danger me-1"></i>Shorts
                </button>
            </li>
            <li class="nav-item" role="presentation">
                <button class="nav-link" id="playlists-tab" data-bs-toggle="tab" data-bs-target="#playlists" type="button" role="tab">
                    <i class="fas fa-list me-1"></i>Playlists
                </button>
            </li>
            <li class="nav-item" role="presentation">
                <button class="nav-link" id="about-tab" data-bs-toggle="tab" data-bs-target="#about" type="button" role="tab">
                    <i class="fas fa-info-circle me-1"></i>About
                </button>
            </li>
        </ul>
    </div>

    <!-- Tab Content -->
    <div class="container mt-4">
        <div class="tab-content" id="channelTabContent">
            <!-- Videos Tab - Now the default active tab -->
            <div class="tab-pane fade show active" id="videos" role="tabpanel">
                <div class="content-section">
                    <h3 class="section-title">Uploaded Videos</h3>
                    
                    <% if (regularVideos != null && !regularVideos.isEmpty()) { %>
                        <div class="row">
                            <% for (VideoBean video : regularVideos) { 
                                String thumbnailBase64 = null;
                                if (video.getThumbnail() != null) {
                                    thumbnailBase64 = Base64.getEncoder().encodeToString(video.getThumbnail());
                                }
                            %>
                                <div class="col-md-4 col-sm-6 video-card">
                                    <a href="${pageContext.request.contextPath}/watchVideoServlet?videoId=<%= video.getVideo_id() %>" 
                                       style="text-decoration: none; color: inherit;">
                                        <div class="video-thumbnail-container">
                                            <% if (thumbnailBase64 != null) { %>
                                                <img src="data:image/jpeg;base64,<%= thumbnailBase64 %>" 
                                                     class="video-thumbnail" 
                                                     alt="<%= video.getTitle() %>">
                                            <% } else { %>
                                                <div class="video-thumbnail-fallback">
                                                    <i class="fas fa-play-circle fa-3x"></i>
                                                </div>
                                            <% } %>
                                            <% if (video.getDuration() > 0) { %>
                                                <span class="duration-badge"><%= formatDuration(video.getDuration()) %></span>
                                            <% } %>
                                        </div>
                                        <div class="video-title"><%= video.getTitle() %></div>
                                        <div class="video-stats">
                                            <%= String.format("%,d", video.getViews_count()) %> views • 
                                            <% if (video.getCreated_at() != null) { %>
                                                <%= getTimeAgo(video.getCreated_at().getTime()) %>
                                            <% } else { %>
                                                Recently
                                            <% } %>
                                        </div>
                                    </a>
                                </div>
                            <% } %>
                        </div>
                    <% } else { %>
                        <div class="empty-state">
                            <i class="fas fa-video"></i>
                            <h4>No videos uploaded yet</h4>
                            <p>This channel hasn't uploaded any videos yet.</p>
                        </div>
                    <% } %>
                </div>
            </div>
            
            <!-- Shorts Tab -->
            <div class="tab-pane fade" id="shorts" role="tabpanel">
                <div class="content-section">
                    <h3 class="section-title">YouTube Shorts</h3>
                    
                    <% if (shorts != null && !shorts.isEmpty()) { %>
                        <div class="shorts-section">
                            <div class="shorts-scroll-container">
                                <% for (VideoBean shortVideo : shorts) { 
                                    String shortThumbnailBase64 = null;
                                    if (shortVideo.getThumbnail() != null) {
                                        shortThumbnailBase64 = Base64.getEncoder().encodeToString(shortVideo.getThumbnail());
                                    }
                                %>
                                    <div class="shorts-item">
                                        <a href="${pageContext.request.contextPath}/shortsServlet?shortId=<%= shortVideo.getVideo_id() %>" 
                                           style="text-decoration: none;">
                                            <% if (shortThumbnailBase64 != null) { %>
                                                <img src="data:image/jpeg;base64,<%= shortThumbnailBase64 %>" 
                                                     class="shorts-thumbnail" 
                                                     alt="<%= shortVideo.getTitle() %>">
                                            <% } else { %>
                                                <div class="shorts-thumbnail-fallback">
                                                    <i class="fas fa-play-circle fa-2x"></i>
                                                </div>
                                            <% } %>
                                            <div class="shorts-info">
                                                <div class="shorts-title"><%= shortVideo.getTitle() %></div>
                                                <div class="shorts-stats">
                                                    <%= String.format("%,d", shortVideo.getViews_count()) %> views • 
                                                    <%= formatDuration(shortVideo.getDuration()) %>
                                                </div>
                                            </div>
                                        </a>
                                    </div>
                                <% } %>
                            </div>
                        </div>
                    <% } else { %>
                        <div class="empty-state">
                            <i class="fab fa-youtube text-danger fa-3x"></i>
                            <h4>No Shorts uploaded yet</h4>
                            <p>This channel hasn't uploaded any Shorts yet.</p>
                        </div>
                    <% } %>
                </div>
            </div>
            
            <!-- Playlists Tab -->
            <div class="tab-pane fade" id="playlists" role="tabpanel">
                <div class="content-section">
                    <h3 class="section-title">Public Playlists</h3>
                    
                    <% if (playlists != null && !playlists.isEmpty()) { %>
                        <div class="row">
                            <% for (PlaylistBean playlist : playlists) { %>
                                <div class="col-md-6 playlist-card">
                                    <div class="card">
                                        <div class="card-body">
                                            <h5 class="card-title">
                                                <i class="fas fa-list me-2 text-primary"></i>
                                                <%= playlist.getTitle() %>
                                            </h5>
                                            <p class="card-text text-muted small">
                                                <i class="fas fa-video me-1"></i><%= playlist.getVideo_count() %> videos
                                            </p>
                                            <% if (playlist.getDescription() != null && !playlist.getDescription().isEmpty()) { %>
                                                <p class="card-text">
                                                    <%= playlist.getDescription() %>
                                                </p>
                                            <% } %>
                                            <div class="mt-3">
                                                <a href="${pageContext.request.contextPath}/viewPlaylistServlet?playlistId=<%= playlist.getPlaylist_id() %>" 
                                                   class="btn btn-sm btn-outline-primary">
                                                    <i class="fas fa-eye me-1"></i>View Playlist
                                                </a>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                            <% } %>
                        </div>
                    <% } else { %>
                        <div class="empty-state">
                            <i class="fas fa-list"></i>
                            <h4>No public playlists</h4>
                            <p>This channel hasn't created any public playlists yet.</p>
                        </div>
                    <% } %>
                </div>
            </div>
            
            <!-- About Tab -->
            <div class="tab-pane fade" id="about" role="tabpanel">
                <div class="content-section">
                    <h3 class="section-title">About This Channel</h3>
                    
                    <div class="mb-4">
                        <h5>Channel Name</h5>
                        <p><%= channel.getChannel_name() %></p>
                    </div>
                    
                    <div class="mb-4">
                        <h5>Category</h5>
                        <p><%= channel.getCategory() %></p>
                    </div>
                    
                    <% if (channel.getChannel_description() != null && !channel.getChannel_description().isEmpty()) { %>
                        <div class="mb-4">
                            <h5>Description</h5>
                            <p><%= channel.getChannel_description() %></p>
                        </div>
                    <% } %>
                    
                    <div class="mb-4">
                        <h5>Channel Created</h5>
                        <p><%= channel.getCreated_at() != null ? channel.getCreated_at().toString() : "Unknown" %></p>
                    </div>
                    
                    <div class="mb-4">
                        <h5>Stats</h5>
                        <p>
                            <%= subscriptionCount != null ? subscriptionCount : 0 %> subscribers • 
                            <%= channel.getVideo_count() %> videos • 
                            <%= String.format("%,d", channel.getTotal_views()) %> views
                        </p>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/js/bootstrap.bundle.min.js"></script>
    <script>
    function handleSubscribe(channelId) {
        const subscribeBtn = document.getElementById('subscribeBtn');
        const subscribeText = document.getElementById('subscribeText');
        const subscribeCount = document.getElementById('subscribeCount');
        const isSubscribed = subscribeBtn.classList.contains('subscribed');
        
        // Show loading state
        const originalText = subscribeText.textContent;
        const originalIcon = subscribeBtn.querySelector('i').className;
        subscribeText.textContent = 'Loading...';
        subscribeBtn.disabled = true;
        
        // Send AJAX request to toggle subscription
        fetch('${pageContext.request.contextPath}/subscriptionServlet', {
            method: 'POST',
            headers: {
                'Content-Type': 'application/x-www-form-urlencoded',
            },
            body: 'channelId=' + channelId
        })
        .then(response => {
            // First check if response is JSON
            const contentType = response.headers.get('content-type');
            if (contentType && contentType.includes('application/json')) {
                return response.json();
            } else {
                return response.text();
            }
        })
        .then(data => {
            if (typeof data === 'string') {
                // Handle string responses (error cases)
                if (data === 'not_logged_in') {
                    alert('Please sign in to subscribe to channels');
                    window.location.href = '${pageContext.request.contextPath}/signInServlet';
                } else if (data === 'error') {
                    alert('Error processing subscription. Please try again.');
                    subscribeText.textContent = originalText;
                    subscribeBtn.querySelector('i').className = originalIcon;
                }
            } else if (typeof data === 'object' && data.success) {
                // Handle JSON response
                if (data.subscribed === true) {
                    // Now subscribed
                    subscribeBtn.classList.add('subscribed');
                    subscribeBtn.querySelector('i').className = 'fas fa-check me-1';
                    subscribeText.textContent = 'Subscribed';
                    subscribeCount.textContent = data.subscriptionCount || (parseInt(subscribeCount.textContent) + 1);
                } else {
                    // Now unsubscribed
                    subscribeBtn.classList.remove('subscribed');
                    subscribeBtn.querySelector('i').className = 'fas fa-bell me-1';
                    subscribeText.textContent = 'Subscribe';
                    subscribeCount.textContent = data.subscriptionCount || Math.max(0, parseInt(subscribeCount.textContent) - 1);
                }
            } else {
                // Unknown response format
                alert('Unexpected response. Please try again.');
                subscribeText.textContent = originalText;
                subscribeBtn.querySelector('i').className = originalIcon;
            }
            subscribeBtn.disabled = false;
        })
        .catch(error => {
            console.error('Error:', error);
            alert('Network error. Please try again.');
            subscribeText.textContent = originalText;
            subscribeBtn.querySelector('i').className = originalIcon;
            subscribeBtn.disabled = false;
        });
    }
        
        // Add YouTube favicon
        document.addEventListener('DOMContentLoaded', function() {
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
            
            // Update page title with channel name
            document.title = '<%= channel.getChannel_name() %> - YouTube';
        });
    </script>
</body>
</html>