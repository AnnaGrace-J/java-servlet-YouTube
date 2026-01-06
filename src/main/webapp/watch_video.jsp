<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.VideoBean" %>
<%@ page import="java.util.Base64" %>
<%@ page import="repository.VideoRepository" %>
<%@ page import="java.util.Date" %>
<%@ page import="model.UserBean" %>
<%@ page import="model.ChannelBean" %>
<%@ page import="repository.ChannelRepository" %>
<%@ page import="repository.VideoLikeRepository" %>
<%@ page import="java.util.List" %>
<%@ page import="repository.SubscriptionRepository" %>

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
    // Get video data
    VideoBean video = (VideoBean) request.getAttribute("video");
    String channelName = (String) request.getAttribute("channelName");
    
    if (video == null) {
        response.sendRedirect(request.getContextPath() + "/mainServlet");
        return;
    }
    
    // Get user from session
    UserBean user = (UserBean) session.getAttribute("user");
    
    // Get video thumbnail
    String thumbnailBase64 = null;
    byte[] thumbnailBytes = VideoRepository.getThumbnail(video.getVideo_id());
    if (thumbnailBytes != null) {
        thumbnailBase64 = Base64.getEncoder().encodeToString(thumbnailBytes);
    }
    
    // Get like/dislike data
    int likeCount = video.getLikes_count();
    int dislikeCount = video.getDislikes_count();
    boolean userLiked = false;
    boolean userDisliked = false;
    
    if (user != null) {
        try {
            // Get user's reaction
            Boolean userReaction = VideoLikeRepository.getUserReaction(video.getVideo_id(), user.getUser_id());
            if (userReaction != null) {
                if (userReaction) {
                    userLiked = true;
                } else {
                    userDisliked = true;
                }
            }
        } catch (Exception e) {
            System.out.println("Error getting user reaction: " + e.getMessage());
        }
    }
    
    // Get suggested videos
    List<VideoBean> suggestedVideos = null;
    try {
        suggestedVideos = VideoRepository.getAllPublicVideos();
    } catch (Exception e) {
        System.out.println("Error loading suggested videos: " + e.getMessage());
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><%= video.getTitle() %> - YouTube</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <style>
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
            color: #FF0000;
            font-size: 1.5rem;
            font-weight: bold;
        }
        
        .search-box {
            max-width: 500px;
        }
        
        .watch-container {
            max-width: 1300px;
            margin: 20px auto;
            padding: 0 15px;
        }
        
        .video-player-container {
            background-color: #000;
            border-radius: 12px;
            overflow: hidden;
            margin-bottom: 20px;
            position: relative;
            height: 0;
            padding-bottom: 56.25%; /* 16:9 aspect ratio */
        }
        
        .video-player {
            position: absolute;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            background-color: #000;
        }
        
        .video-thumbnail {
            position: absolute;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            object-fit: cover;
        }
        
        .play-overlay {
            position: absolute;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            display: flex;
            align-items: center;
            justify-content: center;
            background-color: rgba(0,0,0,0.3);
            cursor: pointer;
            z-index: 2;
        }
        
        .play-icon {
            color: white;
            font-size: 70px;
            opacity: 0.8;
        }
        
        .video-info {
            background-color: white;
            border-radius: 12px;
            padding: 20px;
            margin-bottom: 20px;
        }
        
        .video-title {
            font-size: 22px;
            font-weight: bold;
            margin-bottom: 15px;
        }
        
        .video-stats {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 15px;
            padding-bottom: 15px;
            border-bottom: 1px solid #e5e5e5;
        }
        
        .video-actions {
            display: flex;
            gap: 10px;
        }
        
        .btn-action {
            display: flex;
            align-items: center;
            gap: 8px;
            padding: 8px 16px;
            border-radius: 20px;
            background-color: #f2f2f2;
            border: none;
            cursor: pointer;
            font-size: 14px;
            font-weight: 500;
        }
        
        .btn-action:hover {
            background-color: #e5e5e5;
        }
        
        .btn-action.active {
            background-color: rgba(255, 0, 0, 0.1);
            color: #FF0000;
        }
        
        .btn-action.dislike.active {
            background-color: rgba(0, 0, 0, 0.1);
            color: #0f0f0f;
        }
        
        .channel-info {
            display: flex;
            align-items: center;
            gap: 15px;
            margin-bottom: 15px;
        }
        
        .channel-avatar {
            width: 50px;
            height: 50px;
            border-radius: 50%;
            background-color: #e5e5e5;
            display: flex;
            align-items: center;
            justify-content: center;
            font-weight: bold;
            font-size: 20px;
            color: #606060;
            text-decoration: none;
        }
        
        .channel-details {
            flex: 1;
        }
        
        .channel-name {
            font-weight: bold;
            font-size: 18px;
            margin-bottom: 5px;
        }
        
        .btn-subscribe {
            background-color: #FF0000;
            color: white;
            border: none;
            padding: 10px 20px;
            border-radius: 20px;
            font-weight: bold;
            cursor: pointer;
            min-width: 120px;
        }
        
        .video-description {
            background-color: #f2f2f2;
            border-radius: 12px;
            padding: 15px;
            margin-top: 20px;
            white-space: pre-wrap;
            line-height: 1.6;
        }
        
        .comments-section {
            background-color: white;
            border-radius: 12px;
            padding: 20px;
            margin-bottom: 20px;
        }
        
        .comments-title {
            font-size: 20px;
            font-weight: bold;
            margin-bottom: 20px;
        }
        
        .sidebar-videos {
            background-color: white;
            border-radius: 12px;
            padding: 20px;
        }
        
        .sidebar-title {
            font-size: 18px;
            font-weight: bold;
            margin-bottom: 15px;
        }
        
        .sidebar-video {
            display: flex;
            gap: 12px;
            margin-bottom: 15px;
            text-decoration: none;
            color: inherit;
        }
        
        .sidebar-video:hover {
            background-color: #f9f9f9;
        }
        
        .sidebar-thumbnail {
            width: 168px;
            height: 94px;
            border-radius: 8px;
            object-fit: cover;
            flex-shrink: 0;
        }
        
        .sidebar-video-info {
            flex: 1;
        }
        
        .sidebar-video-title {
            font-weight: 500;
            font-size: 14px;
            margin-bottom: 5px;
            line-height: 1.4;
            display: -webkit-box;
            -webkit-line-clamp: 2;
            -webkit-box-orient: vertical;
            overflow: hidden;
        }
        
        .sidebar-channel-name {
            color: #606060;
            font-size: 12px;
            margin-bottom: 3px;
        }
        
        .sidebar-video-stats {
            color: #606060;
            font-size: 12px;
        }
        
        .user-avatar-nav {
            width: 36px;
            height: 36px;
            border-radius: 50%;
            background-color: #FF0000;
            color: white;
            display: flex;
            align-items: center;
            justify-content: center;
            font-weight: bold;
            font-size: 16px;
        }
        
        .home-btn {
            padding: 8px 16px;
            font-size: 14px;
        }
        
        .btn-link {
            text-decoration: none;
        }
        
        @media (max-width: 768px) {
            .watch-container {
                padding: 0 10px;
            }
            
            .video-stats {
                flex-direction: column;
                align-items: flex-start;
                gap: 10px;
            }
            
            .sidebar-thumbnail {
                width: 120px;
                height: 68px;
            }
        }
        
        /* Update the existing .btn-subscribe styles or add these: */
.btn-subscribe {
    background-color: #FF0000;
    color: white;
    border: none;
    padding: 10px 20px;
    border-radius: 20px;
    font-weight: bold;
    cursor: pointer;
    min-width: 140px;
    display: flex;
    align-items: center;
    justify-content: center;
    transition: all 0.3s;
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
    </style>
</head>
<body>

	<!-- Hidden field to store video ID for JavaScript -->
<input type="hidden" id="videoIdValue" value="<%= video.getVideo_id() %>">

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
                <!-- Home Button -->
                <a href="${pageContext.request.contextPath}/mainServlet" class="btn btn-outline-secondary home-btn me-2">
                    <i class="fas fa-home"></i>
                </a>
                
                <% if (user != null) { %>
                    <!-- User is logged in -->
                    <div class="user-avatar-nav me-2" title="<%= user.getUsername() %>">
                        <%= user.getUsername().substring(0, 1).toUpperCase() %>
                    </div>
                    
                    <!-- Upload Button -->
                    <a href="${pageContext.request.contextPath}/uploadVideo.jsp" class="btn btn-outline-secondary home-btn me-2">
                        <i class="fas fa-upload"></i>
                    </a>
                    
                <% } else { %>
                    <!-- Sign In Button -->
                    <a href="${pageContext.request.contextPath}/signInServlet" class="btn btn-primary btn-link me-2">
                        <i class="fas fa-sign-in-alt me-1"></i>Sign in
                    </a>
                <% } %>
            </div>
        </div>
    </nav>

    <!-- Main Content -->
    <div class="watch-container">
        <div class="row">
            <!-- Left Column: Video Player and Info -->
            <div class="col-lg-8">
                <!-- Video Player -->
           <!-- Video Player Container - FIXED VERSION -->
<div class="video-player-container">
    <!-- Thumbnail Background -->
    <div id="videoThumbnail" class="video-thumbnail" 
         style="<%= thumbnailBase64 != null ? "background-image: url('data:image/jpeg;base64," + thumbnailBase64 + "'); background-size: cover; background-position: center;" : "background-color: #000;" %>">
    </div>
    
    <!-- Play Overlay -->
    <div id="playOverlay" class="play-overlay">
        <i class="fas fa-play-circle play-icon"></i>
        <div style="color: white; margin-top: 20px; font-size: 14px;">Click to play video</div>
    </div>
    
    <!-- Video Player - SIMPLIFIED -->
    <video id="videoPlayer" class="video-player" 
           controls
           preload="none"
           style="display: none;">
        <source src="${pageContext.request.contextPath}/videoStreamServlet?videoId=<%= video.getVideo_id() %>" type="video/mp4">
        Your browser does not support HTML5 video.
    </video>
    
    <!-- Debug info (hidden by default) -->
    <div id="videoDebug" style="display: none; position: absolute; bottom: 10px; left: 10px; background: rgba(0,0,0,0.7); color: white; padding: 5px; font-size: 12px;">
        Video ID: <%= video.getVideo_id() %> | Size: <%= video.getViews_count() %> views
    </div>
</div>
                
                <!-- Video Info -->
                <div class="video-info">
                    <h1 class="video-title"><%= video.getTitle() %></h1>
                    
                    <div class="video-stats">
                        <div>
                            <span class="me-3"><strong id="viewsCount"><%= String.format("%,d", video.getViews_count()) %></strong> views</span>
                            <span><strong><%= video.getCreated_at() != null ? getTimeAgo(video.getCreated_at().getTime()) : "Recently" %></strong></span>
                        </div>
                        <div class="video-actions">
                           <button class="btn-action like <%= userLiked ? "active" : "" %>" 
        id="likeBtn" 
        onclick="handleLike(<%= video.getVideo_id() %>)">
    <i class="fas fa-thumbs-up"></i>
    <span id="likeCount"><%= String.format("%,d", likeCount) %></span>
</button>
<button class="btn-action dislike <%= userDisliked ? "active" : "" %>" 
        id="dislikeBtn" 
        onclick="handleDislike(<%= video.getVideo_id() %>)">
    <i class="fas fa-thumbs-down"></i>
    <span id="dislikeCount"><%= String.format("%,d", dislikeCount) %></span>
</button>
                            <button class="btn-action" id="shareBtn" onclick="handleShare()">
                                <i class="fas fa-share"></i>
                                <span>Share</span>
                            </button>
                        </div>
                    </div>
                    
                  <!-- In the channel-info section -->
<div class="channel-info">
    <a href="#" class="channel-avatar">
        <% if (channelName != null && !channelName.isEmpty()) { %>
            <%= channelName.substring(0, 1).toUpperCase() %>
        <% } else { %>
            <i class="fas fa-user"></i>
        <% } %>
    </a>
    <div class="channel-details">
    <a href="${pageContext.request.contextPath}/viewChannelServlet?channelName=<%= java.net.URLEncoder.encode(channelName != null ? channelName : "Unknown Channel", "UTF-8") %>" 
       class="text-decoration-none text-dark">
        <div class="channel-name">
            <%= channelName != null ? channelName : "Unknown Channel" %>
        </div>
    </a>
    <div style="color: #606060; font-size: 14px;">
        <span class="subscription-count">
            <% 
                Integer subCount = (Integer) request.getAttribute("subscriptionCount");
                if (subCount != null) {
                    out.print(String.format("%,d", subCount));
                } else {
                    out.print("0");
                }
            %>
        </span> subscribers
    </div>
</div>
    
    <!-- Subscribe Button -->
    <button class="btn-subscribe" id="subscribeBtn" onclick="handleSubscribe()">
        <%
            // Check if user is subscribed
            Boolean isSubscribed = (Boolean) request.getAttribute("isSubscribed");
            if (isSubscribed != null && isSubscribed) {
        %>
            <i class="fas fa-check me-1"></i> Subscribed
        <%
            } else {
        %>
            <i class="fas fa-bell me-1"></i> Subscribe
        <%
            }
        %>
    </button>
</div>
                    
                    <!-- Video Description -->
                    <div class="video-description">
                        <div style="color: #606060; font-size: 14px; margin-bottom: 10px;">
                            Published on <%= video.getCreated_at() != null ? video.getCreated_at() : "Unknown date" %>
                        </div>
                        <%= video.getDescription() != null && !video.getDescription().isEmpty() ? 
                            video.getDescription() : "No description available for this video." %>
                    </div>
                </div>
                
                <!-- Comments Section -->
                <div class="comments-section">
                    <div class="comments-title">
                        Comments (<span id="commentCount"><%= String.format("%,d", video.getComment_count()) %></span>)
                    </div>
                    
                    <% if (user != null) { %>
                        <!-- Comment Form -->
                        <div class="mb-4">
                            <div class="d-flex align-items-start">
                                <div class="user-avatar-nav me-3">
                                    <%= user.getUsername().substring(0, 1).toUpperCase() %>
                                </div>
                                <div class="flex-grow-1">
                                    <textarea class="form-control" id="commentText" 
                                              placeholder="Add a public comment..." 
                                              rows="2"></textarea>
                                    <div class="d-flex justify-content-end mt-2">
                                        <button class="btn btn-outline-secondary btn-sm me-2" 
                                                onclick="clearComment()">Cancel</button>
                                        <button class="btn btn-primary btn-sm" 
                                                onclick="handleComment()">Comment</button>
                                    </div>
                                </div>
                            </div>
                        </div>
                    <% } else { %>
                        <!-- Sign In Prompt -->
                        <div class="alert alert-info py-3">
                            <a href="${pageContext.request.contextPath}/signInServlet" 
                               class="text-decoration-none fw-bold">Sign in</a> to add a comment.
                        </div>
                    <% } %>
                </div>
            </div>
            
            <!-- Right Column: Suggested Videos -->
            <div class="col-lg-4">
                <div class="sidebar-videos">
                    <div class="sidebar-title">Suggested Videos</div>
                    
                    <% if (suggestedVideos != null && !suggestedVideos.isEmpty()) { 
                        int count = 0;
                        for (VideoBean suggestedVideo : suggestedVideos) {
                            if (suggestedVideo.getVideo_id() != video.getVideo_id() && count < 5) {
                                String suggestedChannelName = VideoRepository.getChannelName(suggestedVideo.getChannel_id());
                                String suggestedThumbnailBase64 = null;
                                byte[] suggestedThumbnailBytes = VideoRepository.getThumbnail(suggestedVideo.getVideo_id());
                                if (suggestedThumbnailBytes != null) {
                                    suggestedThumbnailBase64 = Base64.getEncoder().encodeToString(suggestedThumbnailBytes);
                                }
                    %>
                    <a href="${pageContext.request.contextPath}/watchVideoServlet?videoId=<%= suggestedVideo.getVideo_id() %>" 
                       class="sidebar-video">
                        <div class="sidebar-thumbnail-container">
                            <% if (suggestedThumbnailBase64 != null) { %>
                                <img src="data:image/jpeg;base64,<%= suggestedThumbnailBase64 %>" 
                                     class="sidebar-thumbnail" 
                                     alt="<%= suggestedVideo.getTitle() %>">
                            <% } else { %>
                                <div class="sidebar-thumbnail" 
                                     style="background-color: #FF6B6B; display: flex; align-items: center; justify-content: center;">
                                    <i class="fas fa-play-circle text-white fa-lg"></i>
                                </div>
                            <% } %>
                        </div>
                        <div class="sidebar-video-info">
                            <div class="sidebar-video-title"><%= suggestedVideo.getTitle() %></div>
                            <div class="sidebar-channel-name">
                                <%= suggestedChannelName != null ? suggestedChannelName : "Unknown Channel" %>
                            </div>
                            <div class="sidebar-video-stats">
                                <%= String.format("%,d", suggestedVideo.getViews_count()) %> views • 
                                <%= suggestedVideo.getCreated_at() != null ? 
                                    getTimeAgo(suggestedVideo.getCreated_at().getTime()) : "Recently" %>
                            </div>
                        </div>
                    </a>
                    <%
                                count++;
                            }
                        }
                    } else { %>
                        <p class="text-muted">No suggested videos available.</p>
                    <% } %>
                </div>
            </div>
        </div>
    </div>

   <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/js/bootstrap.bundle.min.js"></script>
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
    
    // Set page title
    document.title = '<%= video.getTitle() %> - YouTube';
    
    // Store IDs
    const currentVideoId = <%= video.getVideo_id() %>;
    const currentChannelId = <%= video.getChannel_id() %>;
    
    console.log("Page loaded. Video ID:", currentVideoId, "Channel ID:", currentChannelId);
    
    // Initialize when page loads
    document.addEventListener('DOMContentLoaded', function() {
        const videoPlayer = document.getElementById('videoPlayer');
        const playOverlay = document.getElementById('playOverlay');
        const videoThumbnail = document.getElementById('videoThumbnail');
        
        if (!videoPlayer) {
            console.error("Video player element not found!");
            return;
        }
        
        // Debug: Log video element state
        console.log("Video player element found:", videoPlayer);
        console.log("Video source:", videoPlayer.querySelector('source').src);
        
        // Add event listeners for debugging
        videoPlayer.addEventListener('loadeddata', function() {
            console.log("Video loaded - duration:", videoPlayer.duration, "seconds");
        });
        
        videoPlayer.addEventListener('canplay', function() {
            console.log("Video can play");
        });
        
        videoPlayer.addEventListener('error', function(e) {
            console.error("Video error:", e);
            console.error("Video error code:", videoPlayer.error ? videoPlayer.error.code : 'unknown');
            console.error("Video error message:", videoPlayer.error ? videoPlayer.error.message : 'unknown');
            
            // Show error to user
            alert('Error loading video. Please try another browser or video.');
            
            // Show thumbnail again
            if (videoThumbnail) videoThumbnail.style.display = 'block';
            if (playOverlay) playOverlay.style.display = 'flex';
            videoPlayer.style.display = 'none';
        });
        
        videoPlayer.addEventListener('play', function() {
            console.log("Video started playing");
            updateViewCount();
        });
        
        // Play overlay click handler - SIMPLIFIED
        if (playOverlay) {
            playOverlay.addEventListener('click', function() {
                console.log("Play button clicked");
                
                // Hide thumbnail and play overlay
                if (videoThumbnail) videoThumbnail.style.display = 'none';
                playOverlay.style.display = 'none';
                
                // Show and load video
                videoPlayer.style.display = 'block';
                
                // Try to play
                const playPromise = videoPlayer.play();
                
                if (playPromise !== undefined) {
                    playPromise.then(() => {
                        console.log('Video playing successfully');
                    }).catch(error => {
                        console.error('Auto-play failed:', error);
                        // Let user click play button manually
                        videoPlayer.controls = true;
                    });
                }
            });
        }
        
        // Initialize subscription button
        initializeSubscriptionButton();
    });
    
    // Update view count
 // Simple view count function
function updateViewCount() {
    console.log("Checking view count for video:", currentVideoId);
    
    fetch('${pageContext.request.contextPath}/updateViewCountServlet?videoId=' + currentVideoId)
        .then(response => response.text())
        .then(data => {
            console.log('View count response:', data);
            
            if (data === 'success') {
                // Update displayed count
                const viewsElement = document.getElementById('viewsCount');
                if (viewsElement) {
                    const current = parseInt(viewsElement.textContent.replace(/,/g, '')) || 0;
                    viewsElement.textContent = (current + 1).toLocaleString();
                }
            } else if (data === 'watch_started') {
                console.log('Watch timer started');
            } else if (data === 'not_enough_time') {
                console.log('User needs to watch more');
            } else if (data.startsWith('not_enough_time:')) {
                const seconds = data.split(':')[1];
                console.log('Watched ' + seconds + ' seconds, need more time');
            } else if (data === 'already_counted') {
                console.log('View already counted in this session');
            }
        })
        .catch(error => {
            console.error('Error updating view count:', error);
        });
}

// Simple interval to check view count periodically
let viewCheckInterval;

// Start checking when video starts playing
document.addEventListener('DOMContentLoaded', function() {
    const videoPlayer = document.getElementById('videoPlayer');
    const playOverlay = document.getElementById('playOverlay');
    
    if (!videoPlayer) return;
    
    // When play button is clicked
    if (playOverlay) {
        playOverlay.addEventListener('click', function() {
            // Start checking view count every 5 seconds
            viewCheckInterval = setInterval(updateViewCount, 5000); // Check every 5 seconds
            
            // Also check once immediately
            updateViewCount();
        });
    }
    
    // Also start checking when video plays via controls
    videoPlayer.addEventListener('play', function() {
        if (!viewCheckInterval) {
            viewCheckInterval = setInterval(updateViewCount, 5000);
            updateViewCount();
        }
    });
    
    // Stop checking when video pauses
    videoPlayer.addEventListener('pause', function() {
        if (viewCheckInterval) {
            clearInterval(viewCheckInterval);
            viewCheckInterval = null;
        }
    });
    
    // Stop checking when video ends
    videoPlayer.addEventListener('ended', function() {
        if (viewCheckInterval) {
            clearInterval(viewCheckInterval);
            viewCheckInterval = null;
        }
        // Final check
        updateViewCount();
    });
    
    // Clean up when leaving page
    window.addEventListener('beforeunload', function() {
        if (viewCheckInterval) {
            clearInterval(viewCheckInterval);
        }
    });
});

// Video time tracking variables
let maxWatchedTime = 0;
let viewCounted = false;
let timeUpdateInterval;

// Start tracking watch time
function startTimeTracking(videoPlayer) {
    if (!videoPlayer) return;
    
    console.log("Starting time tracking for video");
    
    // Reset tracking variables
    maxWatchedTime = 0;
    viewCounted = false;
    
    // Clear any existing interval
    if (timeUpdateInterval) {
        clearInterval(timeUpdateInterval);
    }
    
    // Track time every second
    timeUpdateInterval = setInterval(() => {
        if (!videoPlayer.paused && !videoPlayer.ended) {
            const currentTime = videoPlayer.currentTime;
            
            // Update max watched time
            if (currentTime > maxWatchedTime) {
                maxWatchedTime = currentTime;
                console.log("Max watched time updated to:", maxWatchedTime, "seconds");
                
                // Check if we should count view
                if (!viewCounted && videoPlayer.duration > 0) {
                    const oneThirdDuration = videoPlayer.duration / 3;
                    
                    if (maxWatchedTime >= oneThirdDuration) {
                        console.log("User watched 1/3 of video. Counting view.");
                        updateViewCount(maxWatchedTime, videoPlayer.duration);
                        viewCounted = true;
                        
                        // Stop tracking since view is counted
                        clearInterval(timeUpdateInterval);
                    }
                }
            }
        }
    }, 1000); // Check every second
    
    // Also track on video end
    videoPlayer.addEventListener('ended', function() {
        console.log("Video ended. Total watched:", maxWatchedTime, "seconds");
        
        if (!viewCounted && maxWatchedTime > 0) {
            const oneThirdDuration = videoPlayer.duration / 3;
            
            if (maxWatchedTime >= oneThirdDuration) {
                console.log("Video ended - counting view");
                updateViewCount(maxWatchedTime, videoPlayer.duration);
                viewCounted = true;
            }
        }
        
        // Clean up interval
        if (timeUpdateInterval) {
            clearInterval(timeUpdateInterval);
        }
    });
    
    // Clean up interval when leaving page
    window.addEventListener('beforeunload', function() {
        if (timeUpdateInterval) {
            clearInterval(timeUpdateInterval);
        }
    });
}

// Update the video player initialization in DOMContentLoaded
document.addEventListener('DOMContentLoaded', function() {
    const videoPlayer = document.getElementById('videoPlayer');
    const playOverlay = document.getElementById('playOverlay');
    const videoThumbnail = document.getElementById('videoThumbnail');
    
    if (!videoPlayer) {
        console.error("Video player element not found!");
        return;
    }
    
    // Debug: Log video element state
    console.log("Video player element found:", videoPlayer);
    console.log("Video source:", videoPlayer.querySelector('source').src);
    
    // Add event listeners for debugging
    videoPlayer.addEventListener('loadeddata', function() {
        console.log("Video loaded - duration:", videoPlayer.duration, "seconds");
    });
    
    videoPlayer.addEventListener('canplay', function() {
        console.log("Video can play");
    });
    
    videoPlayer.addEventListener('error', function(e) {
        console.error("Video error:", e);
        console.error("Video error code:", videoPlayer.error ? videoPlayer.error.code : 'unknown');
        console.error("Video error message:", videoPlayer.error ? videoPlayer.error.message : 'unknown');
        
        // Show error to user
        alert('Error loading video. Please try another browser or video.');
        
        // Show thumbnail again
        if (videoThumbnail) videoThumbnail.style.display = 'block';
        if (playOverlay) playOverlay.style.display = 'flex';
        videoPlayer.style.display = 'none';
    });
    
    // Play overlay click handler
    if (playOverlay) {
        playOverlay.addEventListener('click', function() {
            console.log("Play button clicked");
            
            // Hide thumbnail and play overlay
            if (videoThumbnail) videoThumbnail.style.display = 'none';
            playOverlay.style.display = 'none';
            
            // Show and load video
            videoPlayer.style.display = 'block';
            
            // Start time tracking when video starts playing
            startTimeTracking(videoPlayer);
            
            // Try to play
            const playPromise = videoPlayer.play();
            
            if (playPromise !== undefined) {
                playPromise.then(() => {
                    console.log('Video playing successfully');
                }).catch(error => {
                    console.error('Auto-play failed:', error);
                    // Let user click play button manually
                    videoPlayer.controls = true;
                });
            }
        });
    }
    
    // Also start tracking if user plays video using controls
    videoPlayer.addEventListener('play', function() {
        console.log("Video started playing");
        startTimeTracking(videoPlayer);
    });
    
    // Initialize subscription button
    initializeSubscriptionButton();
});
    
    // Update subscribe button
    function updateSubscribeButton(isSubscribed) {
        const btn = document.getElementById('subscribeBtn');
        if (!btn) {
            console.error("Subscribe button not found!");
            return;
        }
        
        if (isSubscribed) {
            btn.innerHTML = '<i class="fas fa-check me-1"></i> Subscribed';
            btn.classList.add('subscribed');
        } else {
            btn.innerHTML = '<i class="fas fa-bell me-1"></i> Subscribe';
            btn.classList.remove('subscribed');
        }
    }
    
    // Handle subscribe button click
    function handleSubscribe() {
        console.log("Subscribe button clicked");
        
        <% if (user == null) { %>
            alert('Please sign in to subscribe to channels');
            return;
        <% } %>
        
        // Simple fetch request
        fetch('${pageContext.request.contextPath}/subscriptionServlet', {
            method: 'POST',
            headers: {
                'Content-Type': 'application/x-www-form-urlencoded',
            },
            body: 'channelId=' + currentChannelId
        })
        .then(response => response.text())
        .then(data => {
            console.log("Subscribe response:", data);
            
            if (data === 'error') {
                alert('Error processing subscription');
                return;
            }
            
            try {
                const result = JSON.parse(data);
                if (result.success) {
                    updateSubscribeButton(result.subscribed);
                    alert(result.subscribed ? 'Subscribed!' : 'Unsubscribed!');
                }
            } catch (e) {
                console.error("Error parsing response:", e);
                alert('Subscription toggled');
                // Toggle button visually anyway
                const btn = document.getElementById('subscribeBtn');
                if (btn.classList.contains('subscribed')) {
                    updateSubscribeButton(false);
                } else {
                    updateSubscribeButton(true);
                }
            }
        })
        .catch(error => {
            console.error("Subscribe error:", error);
            alert('Network error');
        });
    }
    
    // Like/Dislike functions
    function handleLike() {
        sendReaction('like');
    }
    
    function handleDislike() {
        sendReaction('dislike');
    }
    
    function sendReaction(action) {
        <% if (user == null) { %>
            alert('Please sign in to react to videos');
            return;
        <% } %>
        
        console.log("Sending " + action + " for video:", currentVideoId);
        
        fetch('${pageContext.request.contextPath}/videoLikeServlet', {
            method: 'POST',
            headers: {
                'Content-Type': 'application/x-www-form-urlencoded',
            },
            body: 'videoId=' + currentVideoId + '&action=' + action
        })
        .then(response => response.text())
        .then(data => {
            console.log(action + " response:", data);
            
            if (data === 'not_logged_in') {
                alert('Please sign in to react to videos');
                return;
            }
            
            if (data === 'error') {
                alert('Error processing ' + action);
                return;
            }
            
            try {
                const result = JSON.parse(data);
                console.log('Parsed result:', result);
                
                if (result.success) {
                    // Update UI
                    const likeBtn = document.getElementById('likeBtn');
                    const dislikeBtn = document.getElementById('dislikeBtn');
                    const likeCountEl = document.getElementById('likeCount');
                    const dislikeCountEl = document.getElementById('dislikeCount');
                    
                    console.log('Found elements:', {
                        likeBtn: !!likeBtn,
                        dislikeBtn: !!dislikeBtn,
                        likeCountEl: !!likeCountEl,
                        dislikeCountEl: !!dislikeCountEl
                    });
                    
                    if (likeBtn && dislikeBtn && likeCountEl && dislikeCountEl) {
                        // Update button active states
                        if (action === 'like') {
                            if (result.userLiked) {
                                likeBtn.classList.add('active');
                                dislikeBtn.classList.remove('active');
                                console.log('User liked the video');
                            } else {
                                likeBtn.classList.remove('active');
                                console.log('User removed like');
                            }
                        } else if (action === 'dislike') {
                            if (result.userDisliked) {
                                dislikeBtn.classList.add('active');
                                likeBtn.classList.remove('active');
                                console.log('User disliked the video');
                            } else {
                                dislikeBtn.classList.remove('active');
                                console.log('User removed dislike');
                            }
                        }
                        
                        // Update counts
                        likeCountEl.textContent = result.likes.toLocaleString();
                        dislikeCountEl.textContent = result.dislikes.toLocaleString();
                        console.log('Updated counts - likes:', result.likes, 'dislikes:', result.dislikes);
                    } else {
                        console.error('Could not find all UI elements');
                    }
                }
            } catch (e) {
                console.error('Error parsing response:', e);
                console.log('Raw response was:', data);
            }
        })
        .catch(error => {
            console.error(action + " fetch error:", error);
        });
    }
    
    function handleShare() {
        console.log('Share button clicked');
        
        // Create share URL
        const contextPath = '${pageContext.request.contextPath}';
        const shareUrl = window.location.origin + contextPath + '/watchVideoServlet?videoId=' + currentVideoId;
        
        console.log('Share URL:', shareUrl);
        
        // Use the reliable copy method
        copyToClipboardReliable(shareUrl);
    }

    // Add this function to watch_video.jsp as well
    function copyToClipboardReliable(text) {
        console.log('Copying to clipboard:', text);
        
        // Method 1: Try navigator.clipboard first (modern browsers)
        if (navigator.clipboard && window.isSecureContext) {
            navigator.clipboard.writeText(text)
                .then(() => {
                    showCopySuccess(text);
                })
                .catch(err => {
                    console.log('Modern clipboard failed, trying fallback:', err);
                    copyToClipboardFallback(text);
                });
        } else {
            // Method 2: Use fallback for older browsers
            copyToClipboardFallback(text);
        }
    }

    function copyToClipboardFallback(text) {
        // Create a temporary textarea
        const textArea = document.createElement('textarea');
        textArea.value = text;
        
        // Make the textarea invisible
        textArea.style.position = 'fixed';
        textArea.style.left = '-999999px';
        textArea.style.top = '-999999px';
        document.body.appendChild(textArea);
        
        // Select and copy
        textArea.focus();
        textArea.select();
        
        let success = false;
        try {
            success = document.execCommand('copy');
            console.log('Fallback copy result:', success);
        } catch (err) {
            console.error('Fallback copy failed:', err);
        }
        
        // Clean up
        document.body.removeChild(textArea);
        
        if (success) {
            showCopySuccess(text);
        } else {
            // Last resort: show text for manual copy
            showCopyManual(text);
        }
    }

    function showCopySuccess(text) {
        // Create a nice notification
        const notification = document.createElement('div');
        notification.style.cssText = `
            position: fixed;
            top: 20px;
            right: 20px;
            background: #4CAF50;
            color: white;
            padding: 15px 20px;
            border-radius: 8px;
            box-shadow: 0 4px 12px rgba(0,0,0,0.3);
            z-index: 10000;
            animation: slideIn 0.3s ease-out;
            max-width: 400px;
            word-break: break-all;
        `;
        
        notification.innerHTML = `
            <div style="font-weight: bold; margin-bottom: 5px;">
                <i class="fas fa-check-circle" style="margin-right: 8px;"></i>
                Link Copied!
            </div>
            <div style="font-size: 12px; opacity: 0.9;">${text}</div>
        `;
        
        document.body.appendChild(notification);
        
        // Remove after 3 seconds
        setTimeout(() => {
            notification.style.animation = 'slideOut 0.3s ease-out';
            setTimeout(() => {
                if (notification.parentNode) {
                    document.body.removeChild(notification);
                }
            }, 300);
        }, 3000);
        
        // Add CSS animations if not already present
        if (!document.querySelector('#copy-animations')) {
            const style = document.createElement('style');
            style.id = 'copy-animations';
            style.textContent = `
                @keyframes slideIn {
                    from { transform: translateX(100%); opacity: 0; }
                    to { transform: translateX(0); opacity: 1; }
                }
                @keyframes slideOut {
                    from { transform: translateX(0); opacity: 1; }
                    to { transform: translateX(100%); opacity: 0; }
                }
            `;
            document.head.appendChild(style);
        }
    }

    function showCopyManual(text) {
        // Show text in a prompt for manual copy
        const manualText = `Please copy this link manually:\n\n${text}`;
        
        // Create modal for manual copy
        const modal = document.createElement('div');
        modal.style.cssText = `
            position: fixed;
            top: 0;
            left: 0;
            right: 0;
            bottom: 0;
            background: rgba(0,0,0,0.8);
            display: flex;
            align-items: center;
            justify-content: center;
            z-index: 10000;
        `;
        
        modal.innerHTML = `
            <div style="background: white; color: black; padding: 30px; border-radius: 12px; max-width: 500px; width: 90%;">
                <h3 style="margin-top: 0; color: #333;">Copy Link</h3>
                <div style="background: #f5f5f5; padding: 15px; border-radius: 6px; margin: 15px 0; font-family: monospace; word-break: break-all;">
                    ${text}
                </div>
                <div style="display: flex; justify-content: flex-end; gap: 10px;">
                    <button onclick="this.closest('div[style*=\"position: fixed\"]').remove()" 
                            style="padding: 10px 20px; background: #ccc; border: none; border-radius: 6px; cursor: pointer;">
                        Close
                    </button>
                </div>
            </div>
        `;
        
        document.body.appendChild(modal);
        
        // Auto-select the text
        setTimeout(() => {
            const textDiv = modal.querySelector('div[style*="background: #f5f5f5"]');
            if (textDiv) {
                const range = document.createRange();
                range.selectNodeContents(textDiv);
                const selection = window.getSelection();
                selection.removeAllRanges();
                selection.addRange(range);
            }
        }, 100);
    }
    
 // Track watch progress for history
    let progressInterval;
    let lastProgressUpdate = 0;

    function startProgressTracking(videoPlayer) {
        if (!videoPlayer || !currentVideoId) return;
        
        console.log("Starting progress tracking for history");
        
        // Clear existing interval
        if (progressInterval) {
            clearInterval(progressInterval);
        }
        
        // Track progress every 10 seconds
        progressInterval = setInterval(() => {
            if (!videoPlayer.paused && !videoPlayer.ended) {
                const currentTime = Math.floor(videoPlayer.currentTime);
                
                // Only send update if progress changed significantly (at least 10 seconds)
                if (currentTime >= lastProgressUpdate + 10) {
                    updateWatchProgress(currentTime);
                    lastProgressUpdate = currentTime;
                }
            }
        }, 10000); // Check every 10 seconds
        
        // Also update on video end
        videoPlayer.addEventListener('ended', function() {
            const currentTime = Math.floor(videoPlayer.currentTime);
            updateWatchProgress(currentTime);
            
            // Clear interval
            if (progressInterval) {
                clearInterval(progressInterval);
                progressInterval = null;
            }
        });
        
        // Clean up when leaving page
        window.addEventListener('beforeunload', function() {
            if (progressInterval) {
                clearInterval(progressInterval);
            }
        });
    }

    function updateWatchProgress(progressSeconds) {
        <% if (user != null) { %>
            console.log("Updating watch progress:", progressSeconds, "seconds");
            
            fetch('${pageContext.request.contextPath}/updateWatchHistoryServlet', {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/x-www-form-urlencoded',
                },
                body: 'videoId=' + currentVideoId + '&progress=' + progressSeconds
            })
            .then(response => response.text())
            .then(data => {
                console.log('Progress update response:', data);
            })
            .catch(error => {
                console.error('Progress update error:', error);
            });
        <% } else { %>
            console.log("User not logged in, not tracking progress");
        <% } %>
    }

    // Update the video player initialization to start progress tracking
    // Find where you start the video player and add:
    startProgressTracking(videoPlayer);
</script>
</body>
</html>