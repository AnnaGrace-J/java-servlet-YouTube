<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.PlaylistBean" %>
<%@ page import="model.VideoBean" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Base64" %>

<%
    VideoBean video = (VideoBean) request.getAttribute("video");
    List<PlaylistBean> playlists = (List<PlaylistBean>) request.getAttribute("playlists");
    String videoId = (String) request.getAttribute("videoId");
    String playlistId = (String) request.getAttribute("playlistId");
    
    if (playlists == null) {
        response.sendRedirect(request.getContextPath() + "/channelProfileServlet");
        return;
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Add to Playlist - YouTube</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <style>
        body {
            background-color: #f9f9f9;
            font-family: 'Roboto', Arial, sans-serif;
            padding-top: 20px;
        }
        
        .playlist-container {
            background-color: white;
            padding: 2rem;
            border-radius: 8px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
            width: 100%;
            max-width: 600px;
            margin: 0 auto;
        }
        
        .logo {
            color: #FF0000;
            font-size: 2rem;
            font-weight: bold;
            text-align: center;
            margin-bottom: 1.5rem;
        }
        
        .video-info {
            display: flex;
            align-items: center;
            padding: 15px;
            background-color: #f8f9fa;
            border-radius: 8px;
            margin-bottom: 20px;
        }
        
        .video-thumbnail-small {
            width: 120px;
            height: 68px;
            border-radius: 4px;
            object-fit: cover;
            margin-right: 15px;
        }
        
        .video-title-small {
            font-weight: 500;
            font-size: 14px;
            line-height: 1.4;
        }
        
        .playlist-item {
            display: flex;
            align-items: center;
            padding: 12px;
            border: 1px solid #dee2e6;
            border-radius: 8px;
            margin-bottom: 10px;
            cursor: pointer;
            transition: background-color 0.2s;
        }
        
        .playlist-item:hover {
            background-color: #f8f9fa;
        }
        
        .playlist-item.selected {
            background-color: #e7f3ff;
            border-color: #0d6efd;
        }
        
        .playlist-icon {
            color: #FF0000;
            font-size: 24px;
            margin-right: 15px;
        }
        
        .playlist-details {
            flex: 1;
        }
        
        .playlist-name {
            font-weight: 500;
            margin-bottom: 2px;
        }
        
        .playlist-stats {
            color: #606060;
            font-size: 13px;
        }
        
        .btn-save {
            width: 100%;
            margin-top: 20px;
        }
        
        .create-new-btn {
            width: 100%;
            margin-top: 10px;
        }
        
        .playlist-check {
            color: #0d6efd;
            font-size: 18px;
            display: none;
        }
    </style>
</head>
<body>
    <div class="container">
        <div class="playlist-container">
            <!-- Logo -->
            <div class="logo">
                <i class="fab fa-youtube"></i> YouTube
            </div>
            
            <h3 class="text-center mb-4">Add to Playlist</h3>
            
            <% if (video != null) { %>
                <!-- Video Info -->
                <div class="video-info">
                    <% 
                        String thumbnailBase64 = null;
                        if (video.getThumbnail() != null) {
                            thumbnailBase64 = Base64.getEncoder().encodeToString(video.getThumbnail());
                        }
                    %>
                    
                    <% if (thumbnailBase64 != null) { %>
                        <img src="data:image/jpeg;base64,<%= thumbnailBase64 %>" 
                             class="video-thumbnail-small" 
                             alt="<%= video.getTitle() %>">
                    <% } else { %>
                        <div class="video-thumbnail-small bg-secondary d-flex align-items-center justify-content-center">
                            <i class="fas fa-play-circle text-white"></i>
                        </div>
                    <% } %>
                    
                    <div class="video-title-small">
                        <%= video.getTitle() %>
                    </div>
                </div>
            <% } %>
            
            <!-- Playlist Selection -->
            <div id="playlistSelection">
                <h5 class="mb-3">Select a playlist</h5>
                
                <% if (playlists != null && !playlists.isEmpty()) { %>
                    <% for (PlaylistBean playlist : playlists) { %>
                        <div class="playlist-item" 
                             data-playlist-id="<%= playlist.getPlaylist_id() %>"
                             onclick="selectPlaylist(this, <%= playlist.getPlaylist_id() %>, '<%= playlist.getTitle() %>')">
                            <div class="playlist-icon">
                                <i class="fas fa-list"></i>
                            </div>
                            <div class="playlist-details">
                                <div class="playlist-name"><%= playlist.getTitle() %></div>
                                <div class="playlist-stats">
                                    <%= playlist.getVideo_count() %> videos • 
                                    <%= playlist.is_public() ? "Public" : "Private" %>
                                </div>
                            </div>
                            <div class="playlist-check">
                                <i class="fas fa-check"></i>
                            </div>
                        </div>
                    <% } %>
                <% } else { %>
                    <div class="text-center py-4">
                        <i class="fas fa-list fa-3x text-muted mb-3"></i>
                        <p class="text-muted">You don't have any playlists yet</p>
                    </div>
                <% } %>
            </div>
            
            <!-- Action Buttons -->
            <div class="mt-4">
                <input type="hidden" id="selectedPlaylistId" value="">
                <input type="hidden" id="selectedPlaylistTitle" value="">
                <input type="hidden" id="videoId" value="<%= videoId != null ? videoId : "" %>">
                
                <button id="saveBtn" class="btn btn-primary btn-save" onclick="saveToPlaylist()" disabled>
                    <i class="fas fa-plus-circle me-2"></i>Add to Playlist
                </button>
                
                <a href="${pageContext.request.contextPath}/createPlaylistServlet" class="btn btn-outline-primary create-new-btn">
                    <i class="fas fa-plus me-2"></i>Create New Playlist
                </a>
                
                <a href="javascript:history.back()" class="btn btn-outline-secondary create-new-btn mt-2">
                    <i class="fas fa-times me-2"></i>Cancel
                </a>
            </div>
        </div>
    </div>
    
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/js/bootstrap.bundle.min.js"></script>
    <script>
    let selectedPlaylistId = null;
    let selectedPlaylistTitle = null;
    
    function selectPlaylist(element, playlistId, playlistTitle) {
        // Remove selection from all items
        document.querySelectorAll('.playlist-item').forEach(item => {
            item.classList.remove('selected');
            item.querySelector('.playlist-check').style.display = 'none';
        });
        
        // Add selection to clicked item
        element.classList.add('selected');
        element.querySelector('.playlist-check').style.display = 'block';
        
        // Store selected playlist ID and title
        selectedPlaylistId = playlistId;
        selectedPlaylistTitle = playlistTitle;
        document.getElementById('selectedPlaylistId').value = selectedPlaylistId;
        document.getElementById('selectedPlaylistTitle').value = selectedPlaylistTitle;
        
        // Enable save button
        document.getElementById('saveBtn').disabled = false;
    }
    
    function saveToPlaylist() {
        if (!selectedPlaylistId) {
            alert('Please select a playlist first');
            return;
        }
        
        const videoId = document.getElementById('videoId').value;
        if (!videoId) {
            alert('No video selected');
            return;
        }
        
        // Show loading
        const saveBtn = document.getElementById('saveBtn');
        const originalText = saveBtn.innerHTML;
        saveBtn.innerHTML = '<i class="fas fa-spinner fa-spin me-2"></i>Adding...';
        saveBtn.disabled = true;
        
        // Send request to add video to playlist
        fetch('${pageContext.request.contextPath}/addToPlaylistServlet', {
            method: 'POST',
            headers: {
                'Content-Type': 'application/x-www-form-urlencoded',
            },
            body: 'videoId=' + videoId + '&playlistId=' + selectedPlaylistId + '&action=add'
        })
        .then(response => response.text())
        .then(data => {
            console.log('Response:', data);
            
            if (data === 'not_logged_in') {
                alert('Please sign in to add videos to playlists');
                window.location.href = '${pageContext.request.contextPath}/signInServlet';
                return;
            }
            
            if (data === 'no_channel') {
                alert('You need to create a channel first');
                window.location.href = '${pageContext.request.contextPath}/channelServlet';
                return;
            }
            
            if (data === 'playlist_not_found') {
                alert('Playlist not found');
                location.reload();
                return;
            }
            
            if (data === 'not_owner') {
                alert('You do not own this playlist');
                return;
            }
            
            if (data.startsWith('success:')) {
                const message = data.substring(8);
                alert(message);
                
                // Redirect back to previous page or channel profile
                setTimeout(() => {
                    <% if (playlistId != null && !playlistId.isEmpty()) { %>
                        window.location.href = '${pageContext.request.contextPath}/viewPlaylistServlet?playlistId=<%= playlistId %>';
                    <% } else if (videoId != null && !videoId.isEmpty()) { %>
                        window.location.href = '${pageContext.request.contextPath}/watchVideoServlet?videoId=<%= videoId %>';
                    <% } else { %>
                        window.location.href = '${pageContext.request.contextPath}/channelProfileServlet';
                    <% } %>
                }, 1000);
                
            } else if (data.startsWith('error:')) {
                const errorMsg = data.substring(6);
                alert('Error: ' + errorMsg);
                saveBtn.innerHTML = originalText;
                saveBtn.disabled = false;
            } else {
                // Handle other errors
                alert('Error: ' + data);
                saveBtn.innerHTML = originalText;
                saveBtn.disabled = false;
            }
        })
        .catch(error => {
            console.error("Save to playlist error:", error);
            alert('Network error. Please try again.');
            saveBtn.innerHTML = originalText;
            saveBtn.disabled = false;
        });
    }
    
    // Auto-select playlist if playlistId is provided
    <% if (playlistId != null && !playlistId.isEmpty()) { %>
        document.addEventListener('DOMContentLoaded', function() {
            // Find and select the playlist item
            const playlistItems = document.querySelectorAll('.playlist-item');
            for (let item of playlistItems) {
                if (item.getAttribute('data-playlist-id') === '<%= playlistId %>') {
                    const playlistId = item.getAttribute('data-playlist-id');
                    const playlistTitle = item.querySelector('.playlist-name').textContent;
                    selectPlaylist(item, playlistId, playlistTitle);
                    break;
                }
            }
        });
    <% } %>
    
    // Also enable the button if a playlist is pre-selected via URL parameter
    document.addEventListener('DOMContentLoaded', function() {
        const urlParams = new URLSearchParams(window.location.search);
        const urlPlaylistId = urlParams.get('playlistId');
        
        if (urlPlaylistId) {
            // Try to find and select the playlist
            setTimeout(() => {
                const playlistItem = document.querySelector(`.playlist-item[data-playlist-id="${urlPlaylistId}"]`);
                if (playlistItem) {
                    const playlistTitle = playlistItem.querySelector('.playlist-name').textContent;
                    selectPlaylist(playlistItem, urlPlaylistId, playlistTitle);
                }
            }, 100);
        }
    });
    </script>
</body>
</html>