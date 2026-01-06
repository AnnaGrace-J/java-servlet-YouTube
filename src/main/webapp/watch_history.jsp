<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.HistoryBean" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Base64" %>
<%@ page import="model.UserBean" %>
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
        if (minutes > 60) {
            int hours = minutes / 60;
            minutes = minutes % 60;
            return String.format("%d:%02d:%02d", hours, minutes, remainingSeconds);
        }
        return String.format("%d:%02d", minutes, remainingSeconds);
    }
    
    // Helper method to format progress
    public String formatProgress(int progressSeconds, int totalDuration) {
        if (totalDuration == 0) return "0%";
        int percentage = (int) ((progressSeconds * 100.0) / totalDuration);
        return percentage + "%";
    }
%>

<%
    UserBean user = (UserBean) session.getAttribute("user");
    List<HistoryBean> historyList = (List<HistoryBean>) request.getAttribute("historyList");
    
    if (user == null) {
        response.sendRedirect(request.getContextPath() + "/signInServlet");
        return;
    }
    
    String message = (String) session.getAttribute("message");
    String error = (String) session.getAttribute("error");
    
    if (message != null) {
        session.removeAttribute("message");
    }
    if (error != null) {
        session.removeAttribute("error");
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Watch History - YouTube</title>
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
        
        .history-container {
            max-width: 1200px;
            margin: 20px auto;
            padding: 0 15px;
        }
        
        .history-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 20px;
            padding-bottom: 15px;
            border-bottom: 1px solid #e5e5e5;
        }
        
        .history-title {
            font-size: 24px;
            font-weight: bold;
            color: #0f0f0f;
        }
        
        .history-actions {
            display: flex;
            gap: 10px;
        }
        
        .btn-clear-all {
            background-color: #f2f2f2;
            color: #0f0f0f;
            border: none;
            padding: 8px 16px;
            border-radius: 20px;
            font-weight: 500;
            cursor: pointer;
            display: flex;
            align-items: center;
            gap: 8px;
        }
        
        .btn-clear-all:hover {
            background-color: #e5e5e5;
        }
        
        .history-item {
            background-color: white;
            border-radius: 12px;
            padding: 15px;
            margin-bottom: 15px;
            display: flex;
            gap: 15px;
            transition: background-color 0.2s;
        }
        
        .history-item:hover {
            background-color: #f9f9f9;
        }
        
        .history-thumbnail {
            width: 200px;
            height: 120px;
            border-radius: 8px;
            object-fit: cover;
            flex-shrink: 0;
        }
        
        .history-thumbnail-fallback {
            width: 200px;
            height: 120px;
            border-radius: 8px;
            background: linear-gradient(45deg, #FF6B6B, #4ECDC4);
            display: flex;
            align-items: center;
            justify-content: center;
            color: white;
            flex-shrink: 0;
        }
        
        .history-info {
            flex: 1;
        }
        
        .history-video-title {
            font-size: 18px;
            font-weight: 500;
            margin-bottom: 8px;
            color: #0f0f0f;
            text-decoration: none;
            display: block;
        }
        
        .history-video-title:hover {
            color: #FF0000;
        }
        
        .history-channel-name {
            color: #606060;
            font-size: 14px;
            margin-bottom: 8px;
        }
        
        .history-stats {
            color: #606060;
            font-size: 14px;
            margin-bottom: 10px;
        }
        
        .history-progress {
            margin-bottom: 10px;
        }
        
        .progress-text {
            font-size: 12px;
            color: #606060;
            margin-bottom: 4px;
        }
        
        .progress-bar {
            height: 4px;
            background-color: #e5e5e5;
            border-radius: 2px;
            overflow: hidden;
        }
        
        .progress-fill {
            height: 100%;
            background-color: #FF0000;
        }
        
        .history-actions-row {
            display: flex;
            gap: 10px;
            margin-top: 10px;
        }
        
        .btn-watch-again {
            background-color: #FF0000;
            color: white;
            border: none;
            padding: 6px 12px;
            border-radius: 6px;
            font-size: 14px;
            cursor: pointer;
            display: flex;
            align-items: center;
            gap: 5px;
        }
        
        .btn-watch-again:hover {
            background-color: #cc0000;
        }
        
        .btn-remove {
            background-color: #f2f2f2;
            color: #0f0f0f;
            border: none;
            padding: 6px 12px;
            border-radius: 6px;
            font-size: 14px;
            cursor: pointer;
            display: flex;
            align-items: center;
            gap: 5px;
        }
        
        .btn-remove:hover {
            background-color: #e5e5e5;
        }
        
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
        
        .alert {
            border-radius: 8px;
            border: none;
            margin-bottom: 20px;
        }
        
        .search-box {
            max-width: 500px;
        }
    </style>
</head>
<body>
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

            <!-- Right Icons -->
            <div class="d-flex align-items-center">
                <!-- Home Button -->
                <a href="${pageContext.request.contextPath}/userMainServlet" class="btn btn-outline-secondary home-btn me-2">
                    <i class="fas fa-home"></i>
                </a>
                
                <!-- Back to main -->
                <a href="${pageContext.request.contextPath}/userMainServlet" class="btn btn-outline-secondary me-2">
                    <i class="fas fa-arrow-left me-1"></i>Back
                </a>
            </div>
        </div>
    </nav>

    <!-- Main Content -->
    <div class="history-container">
        <!-- Messages -->
        <% if (message != null) { %>
            <div class="alert alert-success alert-dismissible fade show" role="alert">
                <i class="fas fa-check-circle me-2"></i>
                <%= message %>
                <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
            </div>
        <% } %>
        
        <% if (error != null) { %>
            <div class="alert alert-danger alert-dismissible fade show" role="alert">
                <i class="fas fa-exclamation-circle me-2"></i>
                <%= error %>
                <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
            </div>
        <% } %>
        
        <!-- Header -->
        <div class="history-header">
            <h1 class="history-title">
                <i class="fas fa-history me-2"></i>Watch History
            </h1>
            
            <div class="history-actions">
                <% if (historyList != null && !historyList.isEmpty()) { %>
                    <form method="post" action="${pageContext.request.contextPath}/watchHistoryServlet" 
                          onsubmit="return confirm('Are you sure you want to clear all watch history? This action cannot be undone.');">
                        <input type="hidden" name="action" value="clearAll">
                        <button type="submit" class="btn-clear-all">
                            <i class="fas fa-trash-alt"></i>
                            Clear all watch history
                        </button>
                    </form>
                <% } %>
            </div>
        </div>
        
        <!-- History List -->
        <% if (historyList != null && !historyList.isEmpty()) { %>
            <div class="history-list">
                <% for (HistoryBean history : historyList) { %>
                    <div class="history-item">
                        <!-- Thumbnail -->
                        <a href="${pageContext.request.contextPath}/watchVideoServlet?videoId=<%= history.getVideo_id() %>">
                            <% if (history.getThumbnail() != null && !history.getThumbnail().isEmpty()) { 
                                // Convert blob to base64 if needed
                                byte[] thumbnailBytes = null;
                                try {
                                    thumbnailBytes = repository.VideoRepository.getThumbnail(history.getVideo_id());
                                } catch (Exception e) {
                                    // Ignore
                                }
                                if (thumbnailBytes != null) {
                                    String thumbnailBase64 = java.util.Base64.getEncoder().encodeToString(thumbnailBytes);
                            %>
                                <img src="data:image/jpeg;base64,<%= thumbnailBase64 %>" 
                                     class="history-thumbnail" 
                                     alt="<%= history.getVideo_title() %>">
                            <% } else { %>
                                <div class="history-thumbnail-fallback">
                                    <i class="fas fa-play-circle fa-2x"></i>
                                </div>
                            <% } } else { %>
                                <div class="history-thumbnail-fallback">
                                    <i class="fas fa-play-circle fa-2x"></i>
                                </div>
                            <% } %>
                        </a>
                        
                        <!-- Info -->
                        <div class="history-info">
                            <a href="${pageContext.request.contextPath}/watchVideoServlet?videoId=<%= history.getVideo_id() %>" 
                               class="history-video-title">
                                <%= history.getVideo_title() %>
                            </a>
                            
                            <div class="history-channel-name">
                                <%= history.getChannel_name() != null ? history.getChannel_name() : "Unknown Channel" %>
                            </div>
                            
                            <div class="history-stats">
                                <%= String.format("%,d", history.getViews_count()) %> views • 
                                <%= history.getDuration() > 0 ? formatDuration(history.getDuration()) : "N/A" %> •
                                Watched <%= history.getWatched_at() != null ? getTimeAgo(history.getWatched_at().getTime()) : "recently" %>
                            </div>
                            
                            <!-- Progress -->
                            <% if (history.getDuration() > 0 && history.getProgress_seconds() > 0) { %>
                                <div class="history-progress">
                                    <div class="progress-text">
                                        Watched <%= formatProgress(history.getProgress_seconds(), history.getDuration()) %> 
                                        (<%= formatDuration(history.getProgress_seconds()) %> of <%= formatDuration(history.getDuration()) %>)
                                    </div>
                                    <div class="progress-bar">
                                        <div class="progress-fill" 
                                             style="width: <%= (history.getProgress_seconds() * 100.0) / history.getDuration() %>%;">
                                        </div>
                                    </div>
                                </div>
                            <% } %>
                            
                            <!-- Actions -->
                            <div class="history-actions-row">
                                <a href="${pageContext.request.contextPath}/watchVideoServlet?videoId=<%= history.getVideo_id() %>" 
                                   class="btn-watch-again">
                                    <i class="fas fa-play"></i>
                                    Watch again
                                </a>
                                
                                <form method="post" action="${pageContext.request.contextPath}/watchHistoryServlet" 
                                      onsubmit="return confirm('Remove this video from watch history?');">
                                    <input type="hidden" name="action" value="delete">
                                    <input type="hidden" name="historyId" value="<%= history.getHistory_id() %>">
                                    <button type="submit" class="btn-remove">
                                        <i class="fas fa-times"></i>
                                        Remove
                                    </button>
                                </form>
                            </div>
                        </div>
                    </div>
                <% } %>
            </div>
        <% } else { %>
            <!-- Empty State -->
            <div class="empty-state">
                <i class="fas fa-history"></i>
                <h3>Your watch history is empty</h3>
                <p>Videos you watch will appear here</p>
                <a href="${pageContext.request.contextPath}/userMainServlet" class="btn btn-primary">
                    <i class="fas fa-play-circle me-2"></i>
                    Start watching videos
                </a>
            </div>
        <% } %>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/js/bootstrap.bundle.min.js"></script>
    <script>
        // Add confirmation for clear all
        document.addEventListener('DOMContentLoaded', function() {
            const clearAllBtn = document.querySelector('form[action*="clearAll"]');
            if (clearAllBtn) {
                clearAllBtn.addEventListener('submit', function(e) {
                    if (!confirm('Are you sure you want to clear all watch history? This action cannot be undone.')) {
                        e.preventDefault();
                    }
                });
            }
            
            // Add confirmation for individual removals
            const removeForms = document.querySelectorAll('form[action*="delete"]');
            removeForms.forEach(form => {
                form.addEventListener('submit', function(e) {
                    if (!confirm('Remove this video from watch history?')) {
                        e.preventDefault();
                    }
                });
            });
        });
    </script>
</body>
</html>