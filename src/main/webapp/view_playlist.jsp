<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.PlaylistBean" %>
<%@ page import="model.PlaylistItemBean" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Base64" %>
<%@ page import="repository.VideoRepository" %>

<%
    PlaylistBean playlist = (PlaylistBean) request.getAttribute("playlist");
    List<PlaylistItemBean> playlistVideos = (List<PlaylistItemBean>) request.getAttribute("playlistVideos");
    Boolean isOwner = (Boolean) request.getAttribute("isOwner");
    
    if (playlist == null) {
        response.sendRedirect(request.getContextPath() + "/channelProfileServlet");
        return;
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><%= playlist.getTitle() %> - YouTube Playlist</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <style>
        body {
            background-color: #f9f9f9;
            font-family: 'Roboto', Arial, sans-serif;
            padding-top: 70px;
        }
        
        .playlist-header {
            background-color: white;
            padding: 20px;
            border-radius: 8px;
            box-shadow: 0 1px 3px rgba(0,0,0,0.1);
            margin-bottom: 20px;
        }
        
        .playlist-title {
            font-size: 24px;
            font-weight: bold;
            margin-bottom: 10px;
        }
        
        .playlist-info {
            color: #606060;
            font-size: 14px;
        }
        
        .video-item {
            display: flex;
            align-items: center;
            background-color: white;
            padding: 15px;
            border-radius: 8px;
            margin-bottom: 10px;
            box-shadow: 0 1px 3px rgba(0,0,0,0.1);
        }
        
        .video-number {
            font-size: 18px;
            font-weight: bold;
            color: #606060;
            margin-right: 20px;
            min-width: 30px;
        }
        
        .video-thumbnail {
            width: 168px;
            height: 94px;
            border-radius: 8px;
            object-fit: cover;
            margin-right: 15px;
        }
        
        .video-info {
            flex: 1;
        }
        
        .video-title {
            font-weight: 500;
            margin-bottom: 5px;
            font-size: 16px;
        }
        
        .video-channel {
            color: #606060;
            font-size: 14px;
            margin-bottom: 3px;
        }
        
        .video-stats {
            color: #606060;
            font-size: 13px;
        }
        
        .empty-playlist {
            text-align: center;
            padding: 40px;
            background-color: white;
            border-radius: 8px;
        }
        
        .btn-playlist-action {
            margin-left: 10px;
        }
    </style>
</head>
<body>
    <!-- Navigation Bar -->
    <nav class="navbar navbar-expand-lg fixed-top bg-white shadow-sm">
        <div class="container-fluid">
            <a class="navbar-brand" href="${pageContext.request.contextPath}/mainServlet">
                <i class="fab fa-youtube text-danger me-2"></i>
                <span style="color: #FF0000; font-weight: bold;">YouTube</span>
            </a>
            <div class="d-flex align-items-center">
                <a href="${pageContext.request.contextPath}/channelProfileServlet" class="btn btn-outline-secondary me-2">
                    <i class="fas fa-arrow-left me-1"></i>Back to Channel
                </a>
                <% if (isOwner != null && isOwner) { %>
                    <!-- FIXED: Add Videos Button in header -->
                    <a href="${pageContext.request.contextPath}/channelProfileServlet?playlistId=<%= playlist.getPlaylist_id() %>" 
                       class="btn btn-primary me-2">
                        <i class="fas fa-plus me-1"></i>Add Videos
                    </a>
                    <a href="${pageContext.request.contextPath}/editPlaylistServlet?playlistId=<%= playlist.getPlaylist_id() %>" 
                       class="btn btn-outline-primary">
                        <i class="fas fa-edit me-1"></i>Edit Playlist
                    </a>
                <% } %>
            </div>
        </div>
    </nav>

    <div class="container">
        <!-- Playlist Header -->
        <div class="playlist-header">
            <h1 class="playlist-title">
                <i class="fas fa-list me-2 text-primary"></i>
                <%= playlist.getTitle() %>
            </h1>
            
            <div class="playlist-info mb-3">
                <span class="me-3">
                    <i class="fas fa-user-circle me-1"></i>
                    <%= playlist.getChannel_name() %>
                </span>
                <span class="me-3">
                    <i class="fas fa-video me-1"></i>
                    <%= playlist.getVideo_count() %> videos
                </span>
                <span>
                    <i class="fas fa-eye me-1"></i>
                    <%= playlist.is_public() ? "Public" : "Private" %>
                </span>
            </div>
            
            <% if (playlist.getDescription() != null && !playlist.getDescription().isEmpty()) { %>
                <div class="playlist-description">
                    <p><%= playlist.getDescription() %></p>
                </div>
            <% } %>
        </div>
        
        <!-- Playlist Videos -->
        <div class="playlist-videos">
            <h3 class="mb-4">Videos in this playlist</h3>
            
            <% if (playlistVideos != null && !playlistVideos.isEmpty()) { %>
                <% int videoNumber = 1; %>
                <% for (PlaylistItemBean item : playlistVideos) { %>
                    <div class="video-item">
                        <div class="video-number"><%= videoNumber %></div>
                        
                        <!-- Video Thumbnail -->
                        <% 
                            byte[] thumbnailBytes = VideoRepository.getThumbnail(item.getVideo_id());
                            String thumbnailBase64 = null;
                            if (thumbnailBytes != null) {
                                thumbnailBase64 = Base64.getEncoder().encodeToString(thumbnailBytes);
                            }
                        %>
                        
                        <a href="${pageContext.request.contextPath}/watchVideoServlet?videoId=<%= item.getVideo_id() %>">
                            <% if (thumbnailBase64 != null) { %>
                                <img src="data:image/jpeg;base64,<%= thumbnailBase64 %>" 
                                     class="video-thumbnail" 
                                     alt="<%= item.getVideo_title() %>">
                            <% } else { %>
                                <div class="video-thumbnail bg-secondary d-flex align-items-center justify-content-center">
                                    <i class="fas fa-play-circle fa-2x text-white"></i>
                                </div>
                            <% } %>
                        </a>
                        
                        <!-- Video Info -->
                        <div class="video-info">
                            <a href="${pageContext.request.contextPath}/watchVideoServlet?videoId=<%= item.getVideo_id() %>" 
                               class="text-decoration-none text-dark">
                                <div class="video-title"><%= item.getVideo_title() %></div>
                            </a>
                            <div class="video-channel">
    <i class="fas fa-user-circle me-1"></i>
    <a href="${pageContext.request.contextPath}/viewChannelServlet?channelName=<%= java.net.URLEncoder.encode(item.getChannel_name(), "UTF-8") %>" 
       class="text-decoration-none text-dark">
        <%= item.getChannel_name() %>
    </a>
</div>
                            <div class="video-stats">
                                <%= String.format("%,d", item.getViews_count()) %> views • 
                                <%= formatDuration(item.getDuration()) %>
                            </div>
                        </div>
                        
                        <!-- Action Buttons for Owner -->
                        <% if (isOwner != null && isOwner) { %>
                            <div class="btn-group">
                                <button class="btn btn-sm btn-outline-danger" 
                                        onclick="removeFromPlaylist(<%= playlist.getPlaylist_id() %>, <%= item.getVideo_id() %>, '<%= item.getVideo_title() %>')">
                                    <i class="fas fa-trash"></i>
                                </button>
                            </div>
                        <% } %>
                    </div>
                    <% videoNumber++; %>
                <% } %>
            <% } else { %>
                <div class="empty-playlist">
                    <i class="fas fa-video-slash fa-3x text-muted mb-3"></i>
                    <h4>No videos in this playlist</h4>
                    <p class="text-muted">Add videos to get started</p>
                    <% if (isOwner != null && isOwner) { %>
                        <!-- FIXED: Simple link instead of button with onclick -->
                        <a href="${pageContext.request.contextPath}/channelProfileServlet?playlistId=<%= playlist.getPlaylist_id() %>" 
                           class="btn btn-primary mt-2">
                            <i class="fas fa-plus me-2"></i>Add Videos to Playlist
                        </a>
                    <% } %>
                </div>
            <% } %>
        </div>
    </div>
    
    <%!
        // Helper method to format duration (seconds to MM:SS)
        public String formatDuration(int seconds) {
            int minutes = seconds / 60;
            int remainingSeconds = seconds % 60;
            return String.format("%d:%02d", minutes, remainingSeconds);
        }
    %>
    
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/js/bootstrap.bundle.min.js"></script>
    <script>
    function removeFromPlaylist(playlistId, videoId, videoTitle) {
        if (confirm('Remove "' + videoTitle + '" from this playlist?')) {
            fetch('${pageContext.request.contextPath}/removeFromPlaylistServlet?playlistId=' + playlistId + '&videoId=' + videoId, {
                method: 'POST'
            })
            .then(response => response.text())
            .then(data => {
                if (data === 'success') {
                    alert('Video removed from playlist!');
                    location.reload();
                } else {
                    alert('Error: ' + data);
                }
            })
            .catch(error => {
                console.error('Error:', error);
                alert('Network error');
            });
        }
    }
    </script>
</body>
</html>