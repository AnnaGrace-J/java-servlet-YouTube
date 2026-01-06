<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.ChannelBean" %>
<%@ page import="model.VideoBean" %>
<%@ page import="repository.VideoRepository" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Base64" %>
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
%>

<%
    ChannelBean channel = (ChannelBean) request.getAttribute("channel");
    if (channel == null) {
        response.sendRedirect(request.getContextPath() + "/createChannelServlet");
        return;
    }
    
    String profileImageBase64 = null;
    if (channel.getProfile_picture() != null) {
        profileImageBase64 = Base64.getEncoder().encodeToString(channel.getProfile_picture());
    }
    
    // Get videos for this channel
    List<VideoBean> videos = null;
    if (channel.getChannel_id() > 0) {
        try {
            videos = VideoRepository.getVideoByChannelId(channel.getChannel_id());
        } catch (Exception e) {
            System.out.println("Error loading videos: " + e.getMessage());
        }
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
        
        /* Sidebar Styles */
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
            z-index: 100;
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
        
        .avatar {
            width: 24px;
            height: 24px;
            border-radius: 50%;
            background-color: #e5e5e5;
            display: flex;
            align-items: center;
            justify-content: center;
            font-weight: bold;
            color: #606060;
            font-size: 12px;
        }
        
        /* Channel Header */
        .channel-header {
            padding: 20px;
            background-color: white;
            border-bottom: 1px solid #e5e5e5;
            margin-left: 240px; /* Account for sidebar */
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
        
        .channel-actions {
            margin-top: 15px;
        }
        
        .btn-customize {
            background-color: #f2f2f2;
            border: 1px solid #ddd;
            color: #0f0f0f;
        }
        
        .btn-customize:hover {
            background-color: #e5e5e5;
        }
        
        /* Channel Navigation Tabs */
        .nav-tabs {
            border-bottom: 1px solid #e5e5e5;
            background-color: white;
            padding: 0 20px;
            margin-left: 240px; /* Account for sidebar */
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
        
        /* Tab Content */
        .container {
            margin-left: 240px; /* Account for sidebar */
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
        
        .stat-card {
            text-align: center;
            padding: 20px;
            background-color: #f9f9f9;
            border-radius: 8px;
            margin-bottom: 15px;
        }
        
        .stat-number {
            font-size: 24px;
            font-weight: bold;
            color: var(--yt-dark);
        }
        
        .stat-label {
            color: #606060;
            font-size: 14px;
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
        
        .video-card {
            margin-bottom: 24px;
        }
        
        .video-thumbnail {
            width: 100%;
            border-radius: 8px;
            aspect-ratio: 16/9;
            object-fit: cover;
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
            border-radius: 8px;
            aspect-ratio: 16/9;
            background-color: #FF6B6B;
            display: flex;
            align-items: center;
            justify-content: center;
            color: white;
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
    </style>
</head>
<body>
    <!-- Navigation Bar -->
    <nav class="navbar navbar-expand-lg fixed-top">
        <div class="container-fluid">
            <!-- Logo -->
            <a class="navbar-brand" href="${pageContext.request.contextPath}/main_view_user.jsp">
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

            <!-- Right Icons - Updated for Channel Profile -->
            <div class="d-flex align-items-center">
                <!-- Upload Video Button -->
                <a href="${pageContext.request.contextPath}/uploadVideo.jsp" class="btn btn-primary btn-link me-3">
                    <i class="fas fa-upload me-1"></i>
                    Upload Video
                </a>
                
                <!-- Notification Bell -->
                <a href="#" class="btn btn-outline-secondary btn-link me-2">
                    <i class="fas fa-bell"></i>
                </a>
            </div>
        </div>
    </nav>

    <!-- Sidebar -->
    <div class="sidebar d-none d-md-block">
        <!-- Home Section -->
        <a href="${pageContext.request.contextPath}/main_view_user.jsp" class="sidebar-item">
            <i class="fas fa-home"></i>
            <span>Home</span>
        </a>
       <a href="${pageContext.request.contextPath}/shortsServlet" class="sidebar-item">
    <i class="fab fa-youtube text-danger"></i> <!-- Or use a shorts icon -->
    <span>Shorts</span>
</a>
        <a href="${pageContext.request.contextPath}/channelProfileServlet" class="sidebar-item active">
            <i class="fas fa-user-circle"></i>
            <span>Your channel</span>
        </a>
        <a href="#" class="sidebar-item">
            <i class="fas fa-history"></i>
            <span>History</span>
        </a>
        <a href="${pageContext.request.contextPath}/uploadVideo.jsp" class="sidebar-item">
            <i class="fas fa-play-circle"></i>
            <span>Your videos</span>
        </a>
        <a href="#" class="sidebar-item">
            <i class="fas fa-clock"></i>
            <span>Watch later</span>
        </a>
        <a href="#" class="sidebar-item">
            <i class="fas fa-thumbs-up"></i>
            <span>Liked videos</span>
        </a>

        <div class="sidebar-divider"></div>

        <!-- Subscriptions Section -->
        <div class="px-3 py-2">
            <p class="small text-muted mb-2">SUBSCRIPTIONS</p>
            <a href="#" class="sidebar-item">
                <div class="avatar me-2">C</div>
                <span>Channel 1</span>
            </a>
            <a href="#" class="sidebar-item">
                <div class="avatar me-2">M</div>
                <span>Music Channel</span>
            </a>
        </div>
    </div>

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
                        <span class="me-3"><strong><%= channel.getSubscriber_count() %></strong> subscribers</span>
                        <span class="me-3"><strong><%= channel.getVideo_count() %></strong> videos</span>
                        <span><strong><%= String.format("%,d", channel.getTotal_views()) %></strong> views</span>
                    </div>
                    <span class="channel-category">
                        <i class="fas fa-tag me-1"></i><%= channel.getCategory() %>
                    </span>
                    <div class="channel-actions">
                        <button class="btn btn-danger me-2">
                            <i class="fas fa-bell me-1"></i>Subscribe
                        </button>
                        <a href="${pageContext.request.contextPath}/channelCustomizationServlet" class="btn btn-customize">
                            <i class="fas fa-cog me-1"></i>Customize channel
                        </a>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <!-- Channel Navigation Tabs -->
    <div class="container-fluid px-0">
        <ul class="nav nav-tabs" id="channelTab" role="tablist">
            <li class="nav-item" role="presentation">
                <button class="nav-link active" id="home-tab" data-bs-toggle="tab" data-bs-target="#home" type="button" role="tab">
                    <i class="fas fa-home me-1"></i>Home
                </button>
            </li>
            <li class="nav-item" role="presentation">
                <button class="nav-link" id="videos-tab" data-bs-toggle="tab" data-bs-target="#videos" type="button" role="tab">
                    <i class="fas fa-play-circle me-1"></i>Videos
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
            <!-- Home Tab -->
            <div class="tab-pane fade show active" id="home" role="tabpanel">
                <div class="content-section">
                    <h3 class="section-title">Channel Overview</h3>
                    
                    <div class="row">
                        <div class="col-md-4">
                            <div class="stat-card">
                                <div class="stat-number"><%= channel.getSubscriber_count() %></div>
                                <div class="stat-label">Subscribers</div>
                            </div>
                        </div>
                        <div class="col-md-4">
                            <div class="stat-card">
                                <div class="stat-number"><%= channel.getVideo_count() %></div>
                                <div class="stat-label">Videos</div>
                            </div>
                        </div>
                        <div class="col-md-4">
                            <div class="stat-card">
                                <div class="stat-number"><%= String.format("%,d", channel.getTotal_views()) %></div>
                                <div class="stat-label">Total Views</div>
                            </div>
                        </div>
                    </div>
                    
                    <div class="mt-4">
                        <h4>Channel Created</h4>
                        <p><%= channel.getCreated_at() != null ? channel.getCreated_at().toString() : "N/A" %></p>
                    </div>
                </div>
            </div>
            
            <!-- Videos Tab - UPDATED VERSION -->
<div class="tab-pane fade" id="videos" role="tabpanel">
    <div class="content-section">
        <h3 class="section-title">Uploaded Videos</h3>
        
        <!-- Playlist Context Notification -->
        <% 
            String playlistIdParam = request.getParameter("playlistId");
            if (playlistIdParam != null && !playlistIdParam.isEmpty()) {
                try {
                    model.PlaylistBean currentPlaylist = repository.PlaylistRepository.getPlaylistById(Integer.parseInt(playlistIdParam));
                    if (currentPlaylist != null) {
        %>
                        <div class="alert alert-info mb-4">
                            <div class="d-flex align-items-center">
                                <i class="fas fa-info-circle me-3 fa-2x"></i>
                                <div class="flex-grow-1">
                                    <h5 class="alert-heading mb-1">Adding videos to: <%= currentPlaylist.getTitle() %></h5>
                                    <p class="mb-0">Click "Add to Playlist" on videos below to add them to your playlist.</p>
                                </div>
                                <a href="${pageContext.request.contextPath}/viewPlaylistServlet?playlistId=<%= playlistIdParam %>" 
                                   class="btn btn-outline-primary">
                                    <i class="fas fa-arrow-left me-1"></i>Back to Playlist
                                </a>
                            </div>
                        </div>
        <%
                    }
                } catch (Exception e) {
                    System.out.println("Error loading playlist info: " + e.getMessage());
                }
            }
        %>
        
        <% 
            if (videos != null && !videos.isEmpty()) { 
        %>
            <div class="row">
                <% for (VideoBean video : videos) { %>
                    <div class="col-md-4 video-card">
                       <% 
                            String thumbnailBase64 = null;
                            if (video.getThumbnail() != null) {
                                thumbnailBase64 = Base64.getEncoder().encodeToString(video.getThumbnail());
                            }
                        %>
                        
                        <!-- Make thumbnail clickable to watch video -->
                        <a href="${pageContext.request.contextPath}/watchVideoServlet?videoId=<%= video.getVideo_id() %>" 
                           style="text-decoration: none; color: inherit;">
                            <% if (thumbnailBase64 != null) { %>
                                <img src="data:image/jpeg;base64,<%= thumbnailBase64 %>" 
                                     class="video-thumbnail" 
                                     alt="<%= video.getTitle() %>">
                            <% } else { %>
                                <div class="video-thumbnail-fallback">
                                    <i class="fas fa-play-circle fa-2x"></i>
                                </div>
                            <% } %>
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
                        
                        <!-- Action Buttons -->
                        <div class="mt-2">
                            <!-- Watch Button -->
                            <a href="${pageContext.request.contextPath}/watchVideoServlet?videoId=<%= video.getVideo_id() %>" 
                               class="btn btn-sm btn-outline-primary">
                                <i class="fas fa-play me-1"></i>Watch
                            </a>
                            
                            <!-- Add to Playlist Button (shown when playlistId parameter exists) -->
                            <% if (playlistIdParam != null && !playlistIdParam.isEmpty()) { %>
                                <button class="btn btn-sm btn-outline-success" 
                                        onclick="addVideoToPlaylist(<%= video.getVideo_id() %>, <%= playlistIdParam %>, this)">
                                    <i class="fas fa-plus me-1"></i>Add to Playlist
                                </button>
                            <% } %>
                            
                            <!-- Edit Button -->
                            <a href="${pageContext.request.contextPath}/editVideoServlet?videoId=<%= video.getVideo_id() %>" 
                               class="btn btn-sm btn-outline-warning">
                                <i class="fas fa-edit me-1"></i>Edit
                            </a>
                            
                            <!-- Delete Button -->
                            <button class="btn btn-sm btn-outline-danger" 
                                    onclick="deleteVideo(<%= video.getVideo_id() %>, '<%= video.getTitle() %>')">
                                <i class="fas fa-trash me-1"></i>Delete
                            </button>
                        </div>
                    </div>
                <% } %>
            </div>
            
            <!-- Upload More Button -->
            <div class="text-center mt-4">
                <a href="${pageContext.request.contextPath}/uploadVideo.jsp" class="btn btn-primary">
                    <i class="fas fa-upload me-2"></i>Upload More Videos
                </a>
            </div>
            
        <% } else { %>
            <div class="empty-state">
                <i class="fas fa-video"></i>
                <h4>No videos yet</h4>
                <p>Upload your first video to get started</p>
                <a href="${pageContext.request.contextPath}/uploadVideo.jsp" class="btn btn-primary mt-3">
                    <i class="fas fa-upload me-2"></i>Upload Video
                </a>
            </div>
        <% } %>
    </div>
</div>
            
            <!-- Playlists Tab -->
<div class="tab-pane fade" id="playlists" role="tabpanel">
    <div class="content-section">
        <h3 class="section-title">Playlists</h3>
        
        <% 
            // Get playlists for this channel
            java.util.List<model.PlaylistBean> playlists = null;
            try {
                playlists = repository.PlaylistRepository.getPlaylistsByChannelId(channel.getChannel_id());
            } catch (Exception e) {
                System.out.println("Error loading playlists: " + e.getMessage());
            }
        %>
        
        <% if (playlists != null && !playlists.isEmpty()) { %>
            <div class="row">
                <% for (model.PlaylistBean playlist : playlists) { %>
                    <div class="col-md-6 mb-4">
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
                                <div class="d-flex justify-content-between mt-3">
                                    <a href="${pageContext.request.contextPath}/viewPlaylistServlet?playlistId=<%= playlist.getPlaylist_id() %>" 
                                       class="btn btn-sm btn-outline-primary">
                                        <i class="fas fa-eye me-1"></i>View Playlist
                                    </a>
                                    <button class="btn btn-sm btn-outline-danger" 
                                            onclick="deletePlaylist(<%= playlist.getPlaylist_id() %>, '<%= playlist.getTitle() %>')">
                                        <i class="fas fa-trash"></i>
                                    </button>
                                </div>
                            </div>
                        </div>
                    </div>
                <% } %>
            </div>
            
            <!-- Create New Playlist Button -->
            <div class="text-center mt-4">
                <a href="${pageContext.request.contextPath}/createPlaylistServlet" class="btn btn-primary">
                    <i class="fas fa-plus-circle me-2"></i>Create New Playlist
                </a>
            </div>
            
        <% } else { %>
            <div class="empty-state">
                <i class="fas fa-list"></i>
                <h4>No playlists yet</h4>
                <p>Create your first playlist to organize your videos</p>
                <a href="${pageContext.request.contextPath}/createPlaylistServlet" class="btn btn-primary mt-3">
                    <i class="fas fa-plus me-2"></i>Create Playlist
                </a>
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
                    
                    <div class="mb-4">
                        <h5>Channel Created</h5>
                        <p><%= channel.getCreated_at() != null ? channel.getCreated_at().toString() : "N/A" %></p>
                    </div>
                    
                    <div class="mb-4">
                        <h5>Stats</h5>
                        <p><%= channel.getSubscriber_count() %> subscribers • <%= channel.getVideo_count() %> videos • <%= String.format("%,d", channel.getTotal_views()) %> views</p>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/js/bootstrap.bundle.min.js"></script>
    <script>
        // YouTube favicon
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
        document.title = '<%= channel.getChannel_name() %> - YouTube';
        
        // Auto-select videos tab if there are videos
        <% if (videos != null && !videos.isEmpty()) { %>
            // Uncomment this line if you want to automatically switch to videos tab
            // document.getElementById('videos-tab').click();
        <% } %>
        
        // Add video to playlist function
        function addVideoToPlaylist(videoId, playlistId, button) {
            // Show loading
            const originalHTML = button.innerHTML;
            button.innerHTML = '<i class="fas fa-spinner fa-spin me-1"></i>Adding...';
            button.disabled = true;
            
            // Send request to add video to playlist
            fetch('${pageContext.request.contextPath}/addToPlaylistServlet', {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/x-www-form-urlencoded',
                },
                body: 'videoId=' + videoId + '&playlistId=' + playlistId + '&action=add'
            })
            .then(response => response.text())
            .then(data => {
                console.log('Response:', data);
                
                if (data.startsWith('success:')) {
                    const message = data.substring(8);
                    
                    // Update button to show success
                    button.innerHTML = '<i class="fas fa-check me-1"></i>Added';
                    button.classList.remove('btn-outline-success');
                    button.classList.add('btn-success');
                    button.disabled = true;
                    
                    // Show success message
                    alert(message);
                    
                } else {
                    const errorMsg = data.startsWith('error:') ? data.substring(6) : data;
                    button.innerHTML = originalHTML;
                    button.disabled = false;
                    alert('Error: ' + errorMsg);
                }
            })
            .catch(error => {
                console.error('Error:', error);
                button.innerHTML = originalHTML;
                button.disabled = false;
                alert('Network error. Please try again.');
            });
        }
        
     // Delete video function
        function deleteVideo(videoId, videoTitle) {
            if (confirm('Are you sure you want to delete "' + videoTitle + '"? This action cannot be undone.')) {
                fetch('${pageContext.request.contextPath}/deleteVideoServlet?videoId=' + videoId, {
                    method: 'POST'
                })
                .then(response => response.text())
                .then(data => {
                    console.log('Delete response:', data);
                    
                    if (data === 'success') {
                        alert('Video deleted successfully!');
                        location.reload(); // Refresh the page
                    } else if (data === 'not_logged_in') {
                        alert('Please sign in to delete videos');
                        window.location.href = '${pageContext.request.contextPath}/signInServlet';
                    } else if (data === 'no_channel') {
                        alert('You need a channel to delete videos');
                        window.location.href = '${pageContext.request.contextPath}/channelServlet';
                    } else if (data === 'not_owner') {
                        alert('You do not own this video');
                    } else if (data === 'delete_failed') {
                        alert('Failed to delete video. Please try again.');
                    } else {
                        alert('Error deleting video: ' + data);
                    }
                })
                .catch(error => {
                    console.error('Error:', error);
                    alert('Network error deleting video');
                });
            }
        }
        
        // Delete playlist function
        function deletePlaylist(playlistId, playlistTitle) {
            if (confirm('Are you sure you want to delete "' + playlistTitle + '"? This action cannot be undone.')) {
                fetch('${pageContext.request.contextPath}/deletePlaylistServlet?playlistId=' + playlistId, {
                    method: 'POST'
                })
                .then(response => response.text())
                .then(data => {
                    if (data === 'success') {
                        alert('Playlist deleted successfully!');
                        location.reload(); // Refresh the page
                    } else {
                        alert('Error deleting playlist: ' + data);
                    }
                })
                .catch(error => {
                    console.error('Error:', error);
                    alert('Network error deleting playlist');
                });
            }
        }
        
        // Auto-switch to videos tab if playlistId parameter exists
        document.addEventListener('DOMContentLoaded', function() {
            const urlParams = new URLSearchParams(window.location.search);
            const playlistId = urlParams.get('playlistId');
            
            if (playlistId) {
                // Switch to videos tab
                const videosTab = document.getElementById('videos-tab');
                if (videosTab) {
                    videosTab.click();
                }
            }
        });
    </script>
</body>
</html>