<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.VideoBean" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Base64" %>
<%@ page import="model.UserBean" %>
<%@ page import="repository.VideoRepository" %>

<%
    UserBean user = (UserBean) session.getAttribute("user");
    List<VideoBean> likedVideos = (List<VideoBean>) request.getAttribute("likedVideos");
    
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
    <title>Liked Videos - YouTube</title>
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
        
        .liked-container {
            max-width: 1200px;
            margin: 20px auto;
            padding: 0 15px;
        }
        
        .liked-header {
            margin-bottom: 30px;
            padding-bottom: 15px;
            border-bottom: 1px solid #e5e5e5;
        }
        
        .liked-title {
            font-size: 24px;
            font-weight: bold;
            color: #0f0f0f;
        }
        
        .video-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(300px, 1fr));
            gap: 20px;
        }
        
        .video-card {
            background-color: white;
            border-radius: 12px;
            overflow: hidden;
            box-shadow: 0 2px 8px rgba(0,0,0,0.1);
        }
        
        .video-thumbnail {
            width: 100%;
            height: 180px;
            object-fit: cover;
        }
        
        .video-info {
            padding: 15px;
        }
        
        .video-title {
            font-size: 16px;
            font-weight: 500;
            margin-bottom: 8px;
            color: #0f0f0f;
        }
        
        .channel-name {
            color: #606060;
            font-size: 14px;
            margin-bottom: 8px;
        }
        
        .video-stats {
            color: #606060;
            font-size: 14px;
            margin-bottom: 15px;
        }
        
        .video-actions {
            display: flex;
            justify-content: space-between;
        }
        
        .btn-watch {
            background-color: #FF0000;
            color: white;
            border: none;
            padding: 6px 12px;
            border-radius: 6px;
            text-decoration: none;
            font-size: 14px;
        }
        
        .btn-unlike {
            background-color: #f2f2f2;
            color: #0f0f0f;
            border: none;
            padding: 6px 12px;
            border-radius: 6px;
            font-size: 14px;
            cursor: pointer;
        }
        
        .empty-state {
            text-align: center;
            padding: 60px 20px;
            color: #606060;
        }
    </style>
</head>
<body>
    <!-- Navigation Bar -->
    <nav class="navbar navbar-expand-lg fixed-top">
        <div class="container-fluid">
            <a class="navbar-brand" href="${pageContext.request.contextPath}/userMainServlet">
                <i class="fab fa-youtube text-danger me-2"></i>
                <span class="logo">YouTube</span>
            </a>
            <div class="d-flex align-items-center">
                <a href="${pageContext.request.contextPath}/userMainServlet" class="btn btn-outline-secondary me-2">
                    <i class="fas fa-home"></i>
                </a>
            </div>
        </div>
    </nav>

    <!-- Main Content -->
    <div class="liked-container">
        <div class="liked-header">
            <h1 class="liked-title">
                <i class="fas fa-thumbs-up text-danger me-2"></i>
                Liked Videos
            </h1>
            <% if (likedVideos != null) { %>
                <p class="text-muted"><%= likedVideos.size() %> video<%= likedVideos.size() != 1 ? "s" : "" %></p>
            <% } %>
        </div>
        
        <% if (likedVideos != null && !likedVideos.isEmpty()) { %>
            <div class="video-grid">
                <% for (VideoBean video : likedVideos) { 
                    String channelName = VideoRepository.getChannelName(video.getChannel_id());
                    String thumbnailBase64 = null;
                    if (video.getThumbnail() != null) {
                        thumbnailBase64 = Base64.getEncoder().encodeToString(video.getThumbnail());
                    }
                %>
                    <div class="video-card" data-video-id="<%= video.getVideo_id() %>">
                        <a href="${pageContext.request.contextPath}/watchVideoServlet?videoId=<%= video.getVideo_id() %>">
                            <% if (thumbnailBase64 != null) { %>
                                <img src="data:image/jpeg;base64,<%= thumbnailBase64 %>" 
                                     class="video-thumbnail" 
                                     alt="<%= video.getTitle() %>">
                            <% } else { %>
                                <div class="video-thumbnail" style="background: #f0f0f0; display: flex; align-items: center; justify-content: center;">
                                    <i class="fas fa-play-circle fa-2x text-muted"></i>
                                </div>
                            <% } %>
                        </a>
                        <div class="video-info">
                            <a href="${pageContext.request.contextPath}/watchVideoServlet?videoId=<%= video.getVideo_id() %>" 
                               class="video-title">
                                <%= video.getTitle() %>
                            </a>
                            <div class="channel-name">
                                <%= channelName != null ? channelName : "Unknown Channel" %>
                            </div>
                            <div class="video-stats">
                                <%= String.format("%,d", video.getViews_count()) %> views
                            </div>
                            <div class="video-actions">
                                <a href="${pageContext.request.contextPath}/watchVideoServlet?videoId=<%= video.getVideo_id() %>" 
                                   class="btn-watch">
                                    <i class="fas fa-play me-1"></i> Watch
                                </a>
                                <button class="btn-unlike" onclick="unlikeVideo(<%= video.getVideo_id() %>)">
                                    <i class="fas fa-thumbs-up me-1"></i> Liked
                                </button>
                            </div>
                        </div>
                    </div>
                <% } %>
            </div>
        <% } else { %>
            <div class="empty-state">
                <i class="fas fa-thumbs-up fa-3x mb-3"></i>
                <h3>No liked videos yet</h3>
                <p>Videos you like will appear here</p>
                <a href="${pageContext.request.contextPath}/userMainServlet" class="btn btn-primary">
                    <i class="fas fa-play-circle me-2"></i> Start watching videos
                </a>
            </div>
        <% } %>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/js/bootstrap.bundle.min.js"></script>
    <script>
        function unlikeVideo(videoId) {
            if (!confirm('Remove this video from liked videos?')) {
                return;
            }
            
            const button = event.target;
            button.disabled = true;
            button.innerHTML = '<i class="fas fa-spinner fa-spin me-1"></i> Removing...';
            
            fetch('${pageContext.request.contextPath}/likedVideosServlet', {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/x-www-form-urlencoded',
                },
                body: 'action=unlike&videoId=' + videoId
            })
            .then(response => response.json())
            .then(data => {
                if (data.success) {
                    // Remove the video card
                    const videoCard = button.closest('.video-card');
                    if (videoCard) {
                        videoCard.style.opacity = '0.5';
                        setTimeout(() => {
                            videoCard.remove();
                            
                            // Update count
                            const countElement = document.querySelector('.text-muted');
                            if (countElement) {
                                const currentText = countElement.textContent;
                                const currentCount = parseInt(currentText) || 0;
                                const newCount = Math.max(0, currentCount - 1);
                                countElement.textContent = newCount + ' video' + (newCount !== 1 ? 's' : '');
                            }
                            
                            // Check if empty
                            const videoGrid = document.querySelector('.video-grid');
                            if (videoGrid && videoGrid.children.length === 0) {
                                showEmptyState();
                            }
                        }, 300);
                    }
                } else {
                    button.disabled = false;
                    button.innerHTML = '<i class="fas fa-thumbs-up me-1"></i> Liked';
                    alert('Error: ' + (data.error || 'Failed to unlike video'));
                }
            })
            .catch(error => {
                console.error('Error:', error);
                button.disabled = false;
                button.innerHTML = '<i class="fas fa-thumbs-up me-1"></i> Liked';
                alert('Network error. Please try again.');
            });
        }
        
        function showEmptyState() {
            const container = document.querySelector('.liked-container');
            if (!container) return;
            
            container.innerHTML = `
                <div class="liked-header">
                    <h1 class="liked-title">
                        <i class="fas fa-thumbs-up text-danger me-2"></i>
                        Liked Videos
                    </h1>
                    <p class="text-muted">0 videos</p>
                </div>
                <div class="empty-state">
                    <i class="fas fa-thumbs-up fa-3x mb-3"></i>
                    <h3>No liked videos yet</h3>
                    <p>Videos you like will appear here</p>
                    <a href="${pageContext.request.contextPath}/userMainServlet" class="btn btn-primary">
                        <i class="fas fa-play-circle me-2"></i> Start watching videos
                    </a>
                </div>
            `;
        }
    </script>
</body>
</html>