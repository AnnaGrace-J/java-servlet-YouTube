<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Base64" %>
<%@ page import="model.VideoBean" %>
<%@ page import="repository.VideoRepository" %>
<%@ page import="java.util.Date" %>
<%@ page import="model.UserBean" %>
<%@ page import="model.ChannelBean" %>
<%@ page import="repository.ChannelRepository" %>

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
    // Check if user is logged in
    UserBean user = (UserBean) session.getAttribute("user");
    ChannelBean channel = (ChannelBean) session.getAttribute("channel");
    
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
<%!
    // Helper method to get user profile picture
    private byte[] getUserProfilePicture(int userId) {
        try {
            java.sql.Connection con = repository.DBConnection.getConnection();
            String sql = "SELECT profile_photo FROM users WHERE user_id = ?";
            java.sql.PreparedStatement ps = con.prepareStatement(sql);
            ps.setInt(1, userId);
            java.sql.ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                return rs.getBytes("profile_photo");
            }
        } catch (Exception e) {
            System.out.println("Get user profile picture error: " + e.getMessage());
        }
        return null;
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
        
        body.dark-mode .view-all-shorts {
            color: #3ea6ff;
        }
        
        /* Profile Circle */
        .profile-circle {
            width: 38px;
            height: 38px;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            background-size: cover;
            background-position: center;
            border: 2px solid white;
            box-shadow: 0 2px 8px rgba(0,0,0,0.15);
            cursor: pointer;
            position: relative;
            transition: all 0.2s;
        }

        .profile-circle:hover {
            transform: scale(1.05);
            box-shadow: 0 4px 12px rgba(0,0,0,0.2);
        }

        .profile-initial {
            color: white;
            font-weight: bold;
            font-size: 16px;
            text-shadow: 1px 1px 2px rgba(0,0,0,0.3);
        }

        /* Channel Badge */
        .channel-badge {
            position: absolute;
            bottom: -2px;
            right: -2px;
            background: #FF0000;
            color: white;
            border-radius: 50%;
            width: 16px;
            height: 16px;
            font-size: 10px;
            display: flex;
            align-items: center;
            justify-content: center;
            border: 2px solid white;
            font-weight: bold;
        }

        .channel-badge-lg {
            position: absolute;
            bottom: 5px;
            right: 5px;
            background: #FF0000;
            color: white;
            border-radius: 50%;
            width: 24px;
            height: 24px;
            font-size: 12px;
            display: flex;
            align-items: center;
            justify-content: center;
            border: 3px solid white;
            font-weight: bold;
        }

        /* Large profile circle for dropdown */
        .profile-circle-lg {
            width: 80px;
            height: 80px;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            background-size: cover;
            background-position: center;
            border: 3px solid white;
            box-shadow: 0 4px 15px rgba(0,0,0,0.15);
            margin: 0 auto;
            position: relative;
        }

        .profile-initial-lg {
            color: white;
            font-weight: bold;
            font-size: 32px;
            text-shadow: 2px 2px 4px rgba(0,0,0,0.3);
        }

        /* Dropdown Menu */
        .profile-dropdown-menu {
            min-width: 250px;
            border: none;
            box-shadow: 0 5px 20px rgba(0,0,0,0.15);
            border-radius: 10px;
            padding: 5px 0;
        }

        .profile-header {
            text-align: center;
            background: linear-gradient(135deg, #f5f7fa 0%, #c3cfe2 100%);
            margin: -5px 0 5px 0;
            border-radius: 10px 10px 0 0;
        }
        
        body.dark-mode .profile-header {
            background: linear-gradient(135deg, #333 0%, #555 100%);
        }

        .profile-dropdown-menu .dropdown-item {
            padding: 10px 15px;
            border-radius: 6px;
            margin: 2px 8px;
            transition: all 0.2s;
        }

        .profile-dropdown-menu .dropdown-item:hover {
            background-color: #f0f0f0;
        }
        
        body.dark-mode .profile-dropdown-menu .dropdown-item:hover {
            background-color: #383838;
        }

        .profile-dropdown-menu .dropdown-item.disabled {
            opacity: 0.7;
            cursor: not-allowed;
        }
        
        /* Dark Mode Styles */
        body.dark-mode {
            background-color: #0f0f0f;
            color: #f1f1f1;
        }

        body.dark-mode .navbar {
            background-color: #212121;
            border-bottom: 1px solid #303030;
        }

        body.dark-mode .sidebar {
            background-color: #212121;
            border-right: 1px solid #303030;
        }

        body.dark-mode .sidebar-item {
            color: #f1f1f1;
        }

        body.dark-mode .sidebar-item:hover,
        body.dark-mode .sidebar-item.active {
            background-color: #383838;
        }

        body.dark-mode .main-content {
            background-color: #0f0f0f;
        }

        body.dark-mode .category-chip {
            background-color: #383838;
            color: #f1f1f1;
        }

        body.dark-mode .category-chip:hover {
            background-color: #4a4a4a;
        }

        body.dark-mode .category-chip.active {
            background-color: #f1f1f1;
            color: #0f0f0f;
        }

        body.dark-mode .section-title {
            color: #f1f1f1;
        }

        body.dark-mode .channel-name,
        body.dark-mode .video-stats {
            color: #aaa;
        }

        body.dark-mode .btn-outline-secondary {
            border-color: #606060;
            color: #f1f1f1;
        }

        body.dark-mode .btn-outline-secondary:hover {
            background-color: #383838;
            border-color: #aaa;
        }
        
        body.dark-mode .profile-dropdown-menu {
            background-color: #212121;
            border: 1px solid #333;
        }
        
        body.dark-mode .profile-dropdown-menu .dropdown-item {
            color: #f1f1f1;
        }
        
        body.dark-mode .profile-dropdown-menu .dropdown-item.disabled {
            color: #666;
        }
        
        body.dark-mode .modal-content {
            background-color: #212121;
            color: #f1f1f1;
        }

        body.dark-mode .form-control {
            background-color: #383838;
            border-color: #606060;
            color: #f1f1f1;
        }

        body.dark-mode .form-control:focus {
            background-color: #383838;
            border-color: var(--yt-red);
            color: #f1f1f1;
        }

        body.dark-mode .text-muted {
            color: #aaa !important;
        }
        
        /* Alert Message */
        .alert-message {
            position: fixed;
            top: 70px;
            right: 20px;
            z-index: 1000;
            min-width: 300px;
            animation: slideInRight 0.3s ease-out;
        }
        
        @keyframes slideInRight {
            from {
                transform: translateX(100%);
                opacity: 0;
            }
            to {
                transform: translateX(0);
                opacity: 1;
            }
        }
        
        /* Badge styles */
        .badge {
            font-size: 0.7rem;
            padding: 0.25rem 0.5rem;
            font-weight: 500;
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
    </style>
</head>
<body>

<!-- Profile Update Message -->
<%
    String profileMessage = (String) session.getAttribute("profileMessage");
    if (profileMessage != null) {
%>
<div class="alert alert-info alert-dismissible fade show alert-message" role="alert">
    <i class="fas fa-info-circle me-2"></i>
    <%= profileMessage %>
    <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
</div>
<%
        // Remove message from session after displaying
        session.removeAttribute("profileMessage");
    }
%>

<!-- Navigation Bar -->
<nav class="navbar navbar-expand-lg fixed-top">
    <div class="container-fluid">
        <!-- Logo -->
        <a class="navbar-brand" href="${pageContext.request.contextPath}/userMainServlet">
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

     <!-- Right Icons with Simple Profile Dropdown -->
<div class="d-flex align-items-center">
    <!-- Check if user has channel -->
    <% 
    Boolean hasChannel = (Boolean) session.getAttribute("hasChannel");
    String channelProfileBase64 = null;
    if (hasChannel == null) {
        // Check database
        try {
            ChannelBean userChannel = ChannelRepository.getChannelByUserId(user.getUser_id());
            hasChannel = (userChannel != null);
            session.setAttribute("hasChannel", hasChannel);
            
            // Get channel profile picture
            if (userChannel != null && userChannel.getProfile_picture() != null) {
                channelProfileBase64 = java.util.Base64.getEncoder().encodeToString(userChannel.getProfile_picture());
            }
        } catch (Exception e) {
            hasChannel = false;
        }
    } else if (hasChannel) {
        // If already has channel, get profile picture
        try {
            ChannelBean userChannel = ChannelRepository.getChannelByUserId(user.getUser_id());
            if (userChannel != null && userChannel.getProfile_picture() != null) {
                channelProfileBase64 = java.util.Base64.getEncoder().encodeToString(userChannel.getProfile_picture());
            }
        } catch (Exception e) {
            // Ignore error
        }
    }
    
    // Check for user profile picture in session (recently uploaded)
    byte[] userProfilePicture = (byte[]) session.getAttribute("userProfilePicture");
    String userProfileBase64 = null;
    
    if (userProfilePicture != null) {
        userProfileBase64 = java.util.Base64.getEncoder().encodeToString(userProfilePicture);
    } else if (user != null) {
        // Try to get profile picture from database
        try {
            java.sql.Connection con = repository.DBConnection.getConnection();
            String sql = "SELECT profile_photo FROM users WHERE user_id = ?";
            java.sql.PreparedStatement ps = con.prepareStatement(sql);
            ps.setInt(1, user.getUser_id());
            java.sql.ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                byte[] profileBytes = rs.getBytes("profile_photo");
                if (profileBytes != null) {
                    userProfileBase64 = java.util.Base64.getEncoder().encodeToString(profileBytes);
                }
            }
        } catch (Exception e) {
            System.out.println("Get user profile picture error: " + e.getMessage());
        }
    }
    %>
    
    <!-- Upload Button (only if user has channel) -->
    <% if (hasChannel != null && hasChannel) { %>
        <a href="${pageContext.request.contextPath}/uploadVideo.jsp" class="btn btn-primary btn-link me-2">
            <i class="fas fa-upload me-1"></i>Upload
        </a>
    <% } %>
    
    <!-- Create Channel Button (only if no channel) -->
    <% if (hasChannel != null && !hasChannel) { %>
        <a href="${pageContext.request.contextPath}/channelServlet" class="btn btn-primary btn-link me-2">
            <i class="fas fa-plus me-1"></i>Create Channel
        </a>
    <% } %>
    
    <!-- Dark Mode Toggle Button -->
    <a href="#" class="btn btn-outline-secondary me-2" id="darkModeToggle" title="Toggle Dark Mode" onclick="toggleDarkMode()">
        <i class="fas fa-moon" id="darkModeIcon"></i>
    </a>
    
    <!-- Notification Bell -->
   <!--  <a href="#" class="btn btn-outline-secondary btn-link me-2">
        <i class="fas fa-bell"></i>
    </a>
     -->
    <!-- Profile Dropdown -->
    <div class="dropdown">
        <!-- Profile Picture/Circle Placeholder -->
        <button class="btn p-0 border-0" type="button" id="profileDropdown" data-bs-toggle="dropdown" aria-expanded="false" style="background: none;">
            <% 
                // Priority: Channel profile > User profile > Initial
                String displayProfileBase64 = null;
                boolean isChannelProfile = false;
                
                if (channelProfileBase64 != null) {
                    displayProfileBase64 = channelProfileBase64;
                    isChannelProfile = true;
                } else if (userProfileBase64 != null) {
                    displayProfileBase64 = userProfileBase64;
                    isChannelProfile = false;
                }
            %>
            
            <% if (displayProfileBase64 != null) { %>
                <!-- Has profile picture (channel or user) -->
                <div class="profile-circle me-3" style="background-image: url('data:image/jpeg;base64,<%= displayProfileBase64 %>');">
                    <% if (isChannelProfile) { %>
                        <div class="channel-badge" title="Channel Profile">C</div>
                    <% } %>
                </div>
            <% } else { %>
                <!-- No profile picture - show colorful initial -->
                <div class="profile-circle me-3" style="background: linear-gradient(45deg, #FF6B6B, #4ECDC4);">
                    <% if (user != null && user.getUsername() != null && !user.getUsername().isEmpty()) { %>
                        <span class="profile-initial"><%= user.getUsername().substring(0, 1).toUpperCase() %></span>
                    <% } else { %>
                        <span class="profile-initial"><i class="fas fa-user"></i></span>
                    <% } %>
                </div>
            <% } %>
        </button>
        
        <!-- Enhanced Dropdown Menu -->
        <ul class="dropdown-menu dropdown-menu-end profile-dropdown-menu" aria-labelledby="profileDropdown">
            <!-- Profile Header -->
            <li>
                <div class="profile-header px-3 py-3">
                    <div class="profile-header-circle">
                        <% if (displayProfileBase64 != null) { %>
                            <div class="profile-circle-lg" style="background-image: url('data:image/jpeg;base64,<%= displayProfileBase64 %>');">
                                <% if (isChannelProfile) { %>
                                    <div class="channel-badge-lg" title="Channel Profile">C</div>
                                <% } %>
                            </div>
                        <% } else { %>
                            <div class="profile-circle-lg" style="background: linear-gradient(45deg, #FF6B6B, #4ECDC4);">
                                <% if (user != null && user.getUsername() != null && !user.getUsername().isEmpty()) { %>
                                    <span class="profile-initial-lg"><%= user.getUsername().substring(0, 1).toUpperCase() %></span>
                                <% } else { %>
                                    <span class="profile-initial-lg"><i class="fas fa-user"></i></span>
                                <% } %>
                            </div>
                        <% } %>
                    </div>
                    <div class="profile-info mt-2">
                        <h6 class="mb-0 fw-bold"><%= user != null ? user.getUsername() : "User" %></h6>
                        <p class="text-muted small mb-0"><%= user != null ? user.getEmail() : "" %></p>
                        <% if (hasChannel != null && hasChannel) { %>
                            <span class="badge bg-success mt-1">
                                <i class="fas fa-check-circle me-1"></i>Has Channel
                            </span>
                        <% } else { %>
                            <span class="badge bg-warning text-dark mt-1">
                                <i class="fas fa-plus-circle me-1"></i>No Channel
                            </span>
                        <% } %>
                    </div>
                </div>
            </li>
            
            <li><hr class="dropdown-divider"></li>
            
            <!-- Menu Items -->
            <% if (hasChannel != null && hasChannel) { %>
                <!-- User HAS channel -->
                <li>
                    <a class="dropdown-item" href="${pageContext.request.contextPath}/channelProfileServlet">
                        <i class="fas fa-user-circle me-2 text-primary"></i>
                        <span>Your Channel</span>
                    </a>
                </li>
                <li>
                    <a class="dropdown-item" href="${pageContext.request.contextPath}/uploadVideo.jsp">
                        <i class="fas fa-video me-2 text-success"></i>
                        <span>Your Videos</span>
                    </a>
                </li>
                <li>
                    <a class="dropdown-item disabled text-muted" href="#">
                        <i class="fas fa-camera me-2"></i>
                        <span>Change Profile Picture</span>
                        <small class="ms-2">(Edit in channel settings)</small>
                    </a>
                </li>
            <% } else { %>
                <!-- User DOESN'T have channel -->
                <li>
                    <a class="dropdown-item" href="#" data-bs-toggle="modal" data-bs-target="#profilePictureModal">
                        <i class="fas fa-camera me-2 text-info"></i>
                        <span>Change Profile Picture</span>
                    </a>
                </li>
                <li>
                    <a class="dropdown-item" href="${pageContext.request.contextPath}/channelServlet">
                        <i class="fas fa-plus-circle me-2 text-warning"></i>
                        <span>Create Channel</span>
                    </a>
                </li>
            <% } %>
            
           <!--  <li>
                <a class="dropdown-item" href="#">
                    <i class="fas fa-cog me-2 text-secondary"></i>
                    <span>Settings</span>
                </a>
            </li> -->
            
            <!-- Dark Mode Toggle -->
            <li>
                <div class="dropdown-item d-flex justify-content-between align-items-center">
                  <!--  <div>
                        <i class="fas fa-moon me-2"></i>
                        <span>Dark Mode</span>
                    </div>
                    <div class="form-check form-switch">
                        <input class="form-check-input" type="checkbox" id="darkModeSwitch" onclick="toggleDarkMode()">
                    </div> -->
                </div>
            </li>
            
            <li><hr class="dropdown-divider"></li>
            
            <!-- Logout -->
            <li>
                <a class="dropdown-item text-danger" href="${pageContext.request.contextPath}/logoutServlet">
                    <i class="fas fa-sign-out-alt me-2"></i>
                    <span>Logout</span>
                </a>
            </li>
        </ul>
    </div>
</div>
</div></nav>

<!-- Sidebar - Updated for logged in user -->
<div class="sidebar d-none d-md-block">
    <!-- Home Section -->
    <a href="${pageContext.request.contextPath}/userMainServlet" class="sidebar-item active">
        <i class="fas fa-home"></i>
        <span>Home</span>
    </a>
    <a href="${pageContext.request.contextPath}/shortsServlet" class="sidebar-item">
        <i class="fab fa-youtube text-danger"></i>
        <span>Shorts</span>
    </a>
    <!-- Only show "Your Channel" and "Your Videos" if user has a channel -->
    <% if (hasChannel != null && hasChannel) { %>
        <a href="${pageContext.request.contextPath}/channelProfileServlet" class="sidebar-item">
            <i class="fas fa-user-circle"></i>
            <span>Your channel</span>
        </a>
        <!-- FIXED: Changed from shortsServlet to uploadVideo.jsp for "Your videos" -->
        <a href="${pageContext.request.contextPath}/uploadVideo.jsp" class="sidebar-item">
            <i class="fas fa-play-circle"></i>
            <span>Your videos</span>
        </a>
    <% } else { %>
        <!-- If no channel, show "Create Channel" option -->
        <a href="${pageContext.request.contextPath}/channelServlet" class="sidebar-item">
            <i class="fas fa-plus-circle"></i>
            <span>Create Channel</span>
        </a>
    <% } %>
    
  <a href="${pageContext.request.contextPath}/watchHistoryServlet" class="sidebar-item">
    <i class="fas fa-history"></i>
    <span>History</span>
</a>
   <!--  <a href="#" class="sidebar-item">
        <i class="fas fa-clock"></i>
        <span>Watch later</span>
    </a> -->
 <a href="${pageContext.request.contextPath}/likedVideosServlet" class="sidebar-item">
    <i class="fas fa-thumbs-up"></i>
    <span>Liked videos</span>
</a>

<a href="${pageContext.request.contextPath}/subscriptionServlet" class="sidebar-item">
    <i class="fas fa-newspaper"></i>
    <span>Subscriptions</span>
</a>

    <div class="sidebar-divider"></div>
    
   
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
        </a>-->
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
                        <p class="text-muted">Upload your first video!</p>
                        <a href="${pageContext.request.contextPath}/uploadVideo.jsp" class="btn btn-primary mt-2">
                            <i class="fas fa-upload me-2"></i>Upload Video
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
        
        // Dark Mode Toggle Function (minimal)
        function toggleDarkMode() {
            const isDarkMode = document.body.classList.toggle('dark-mode');
            localStorage.setItem('darkMode', isDarkMode);
            
            // Update icon
            const darkModeIcon = document.getElementById('darkModeIcon');
            if (darkModeIcon) {
                if (isDarkMode) {
                    darkModeIcon.classList.replace('fa-moon', 'fa-sun');
                } else {
                    darkModeIcon.classList.replace('fa-sun', 'fa-moon');
                }
            }
            
            // Update switch
            const darkModeSwitch = document.getElementById('darkModeSwitch');
            if (darkModeSwitch) darkModeSwitch.checked = isDarkMode;
        }

        // Initialize dark mode on page load
        document.addEventListener('DOMContentLoaded', function() {
            // Check saved dark mode preference
            const isDarkMode = localStorage.getItem('darkMode') === 'true';
            if (isDarkMode) {
                document.body.classList.add('dark-mode');
                const darkModeIcon = document.getElementById('darkModeIcon');
                const darkModeSwitch = document.getElementById('darkModeSwitch');
                if (darkModeIcon) darkModeIcon.classList.replace('fa-moon', 'fa-sun');
                if (darkModeSwitch) darkModeSwitch.checked = true;
            }
            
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
        });
    </script>
    
<!-- Simple Profile Picture Modal -->
<div class="modal fade" id="profilePictureModal" tabindex="-1" aria-labelledby="profilePictureModalLabel" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content">
            <div class="modal-header">
                <h5 class="modal-title" id="profilePictureModalLabel">
                    <i class="fas fa-camera me-2"></i>Change Profile Picture
                </h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
            </div>
            <div class="modal-body">
                <form action="${pageContext.request.contextPath}/uploadProfileServlet" method="post" enctype="multipart/form-data" id="profilePictureForm">
                    <!-- Simple File Input -->
                    <div class="mb-3">
                        <label for="profileImage" class="form-label">Select Profile Picture</label>
                        <input class="form-control" type="file" id="profileImage" name="profileImage" accept="image/*" required>
                        <div class="form-text">JPG, PNG or GIF, max 5MB</div>
                    </div>
                    
                    <div class="d-flex justify-content-between mt-4">
                        <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">
                            Cancel
                        </button>
                        <button type="submit" class="btn btn-primary">
                            <i class="fas fa-save me-1"></i>Save
                        </button>
                    </div>
                </form>
            </div>
        </div>
    </div>
</div>
</body>
</html>