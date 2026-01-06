<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.VideoBean" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Base64" %>
<%@ page import="repository.VideoRepository" %>
<%@ page import="model.UserBean" %>
<%
    List<VideoBean> shorts = (List<VideoBean>) request.getAttribute("shorts");
    Boolean isShortsPage = (Boolean) request.getAttribute("isShortsPage");
    
    // Get user from session
    UserBean user = (UserBean) session.getAttribute("user");
    
    if (shorts == null) {
        response.sendRedirect(request.getContextPath() + "/videoDisplayServlet");
        return;
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>YouTube Shorts</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <style>
        :root {
            --yt-red: #FF0000;
            --yt-dark: #0F0F0F;
        }
        
        body {
            background-color: #0f0f0f;
            font-family: 'Roboto', Arial, sans-serif;
            color: white;
            margin: 0;
            padding: 0;
            overflow-x: hidden;
        }
        
        .shorts-header {
            background-color: var(--yt-dark);
            padding: 16px 24px;
            border-bottom: 1px solid #3f3f3f;
            position: sticky;
            top: 0;
            z-index: 100;
        }
        
        .shorts-logo {
            display: flex;
            align-items: center;
            color: white;
            font-size: 24px;
            font-weight: bold;
            text-decoration: none;
        }
        
        .shorts-logo i {
            color: var(--yt-red);
            margin-right: 10px;
        }
        
        .shorts-container {
            max-width: 480px;
            margin: 0 auto;
            padding: 0 16px;
        }
        
        .shorts-video-container {
            position: relative;
            width: 100%;
            height: calc(100vh - 80px);
            max-height: 800px;
            border-radius: 12px;
            overflow: hidden;
            margin: 16px 0;
            background-color: #000;
        }
        
        .shorts-video-player {
            width: 100%;
            height: 100%;
            object-fit: cover;
            background-color: #000;
        }
        
        .shorts-video-info {
            position: absolute;
            bottom: 0;
            left: 0;
            right: 0;
            padding: 20px;
            background: linear-gradient(transparent, rgba(0,0,0,0.8));
            color: white;
        }
        
        .shorts-video-title {
            font-size: 18px;
            font-weight: 500;
            margin-bottom: 8px;
            line-height: 1.4;
        }
        
        .shorts-channel-info {
            display: flex;
            align-items: center;
            margin-bottom: 12px;
        }
        
        .shorts-channel-avatar {
            width: 36px;
            height: 36px;
            border-radius: 50%;
            background-color: #3f3f3f;
            display: flex;
            align-items: center;
            justify-content: center;
            margin-right: 12px;
            font-weight: bold;
        }
        
        .shorts-channel-name {
            font-weight: 500;
            font-size: 14px;
        }
        
        .shorts-video-stats {
            font-size: 13px;
            color: #aaa;
            margin-bottom: 16px;
        }
        
        /* RIGHT-SIDE ACTION BUTTONS */
        .shorts-actions-right {
            position: absolute;
            right: 15px;
            bottom: 150px;
            display: flex;
            flex-direction: column;
            align-items: center;
            gap: 20px;
            z-index: 10;
        }
        
        .shorts-action-btn-right {
            background: none;
            border: none;
            color: white;
            display: flex;
            flex-direction: column;
            align-items: center;
            gap: 4px;
            cursor: pointer;
            padding: 8px;
            border-radius: 8px;
            transition: background-color 0.2s;
        }
        
        .shorts-action-btn-right:hover {
            background-color: rgba(255, 255, 255, 0.1);
        }
        
        .shorts-action-btn-right i {
            font-size: 24px;
        }
        
        .shorts-action-btn-right.like.active i {
            color: #3ea6ff;
        }
        
        .shorts-action-btn-right.dislike.active i {
            color: #ff3e3e;
        }
        
        .shorts-action-btn-right.comment i {
            color: #ffd600;
        }
        
        .shorts-action-btn-right.share i {
            color: #00c853;
        }
        
        .shorts-action-label-right {
            font-size: 12px;
            color: #aaa;
        }
        
        .shorts-description {
            font-size: 14px;
            line-height: 1.5;
            color: #ddd;
            margin-top: 12px;
            max-height: 60px;
            overflow: hidden;
            display: -webkit-box;
            -webkit-line-clamp: 3;
            -webkit-box-orient: vertical;
        }
        
        .shorts-empty-state {
            text-align: center;
            padding: 60px 20px;
            color: #aaa;
        }
        
        .shorts-empty-state i {
            font-size: 64px;
            margin-bottom: 20px;
            color: #3f3f3f;
        }
        
        .nav-buttons {
            display: flex;
            gap: 12px;
            align-items: center;
        }
        
        .nav-btn {
            padding: 8px 16px;
            border-radius: 20px;
            text-decoration: none;
            font-weight: 500;
            font-size: 14px;
            transition: background-color 0.2s;
        }
        
        .nav-btn-primary {
            background-color: var(--yt-red);
            color: white;
        }
        
        .nav-btn-primary:hover {
            background-color: #cc0000;
            color: white;
        }
        
        .nav-btn-secondary {
            background-color: #3f3f3f;
            color: white;
        }
        
        .nav-btn-secondary:hover {
            background-color: #505050;
            color: white;
        }
        
        .shorts-duration-badge {
            position: absolute;
            bottom: 20px;
            right: 20px;
            background: rgba(0, 0, 0, 0.8);
            color: white;
            padding: 4px 8px;
            border-radius: 4px;
            font-size: 12px;
            font-weight: 500;
        }
        
        @media (max-width: 768px) {
            .shorts-container {
                padding: 0 8px;
            }
            
            .shorts-video-container {
                height: calc(100vh - 120px);
            }
        }
    </style>
</head>
<body>
    <!-- Shorts Header -->
    <div class="shorts-header">
        <div class="container-fluid d-flex justify-content-between align-items-center">
            <a href="${pageContext.request.contextPath}/videoDisplayServlet" class="shorts-logo">
                <i class="fab fa-youtube"></i>
                <span>YouTube Shorts</span>
            </a>
            
            <div class="nav-buttons">
                <a href="${pageContext.request.contextPath}/videoDisplayServlet" class="nav-btn nav-btn-secondary">
                    <i class="fas fa-home me-1"></i>Home
                </a>
            </div>
        </div>
    </div>
    
    <!-- Shorts Container -->
    <div class="shorts-container">
        <% if (shorts != null && !shorts.isEmpty()) { %>
            <div id="shortsCarousel" class="shorts-carousel">
                <% for (VideoBean shortVideo : shorts) { 
                    // Get user reaction for this video if logged in
                    boolean userLiked = false;
                    boolean userDisliked = false;
                    
                    if (user != null) {
                        try {
                            Boolean userReaction = repository.VideoLikeRepository.getUserReaction(shortVideo.getVideo_id(), user.getUser_id());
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
                %>
                    <div class="shorts-video-container" data-video-id="<%= shortVideo.getVideo_id() %>">
                        <% 
                            String thumbnailBase64 = null;
                            if (shortVideo.getThumbnail() != null) {
                                thumbnailBase64 = Base64.getEncoder().encodeToString(shortVideo.getThumbnail());
                            }
                            
                            // Get channel name
                            String channelName = VideoRepository.getChannelName(shortVideo.getChannel_id());
                        %>
                        
                        <!-- Video Player -->
                        <video class="shorts-video-player" 
                               controls
                               preload="metadata"
                               poster="<%= thumbnailBase64 != null ? "data:image/jpeg;base64," + thumbnailBase64 : "" %>">
                            <source src="${pageContext.request.contextPath}/videoStreamServlet?videoId=<%= shortVideo.getVideo_id() %>" type="video/mp4">
                            Your browser does not support the video tag.
                        </video>
                        
                        <!-- RIGHT-SIDE ACTION BUTTONS -->
                        <div class="shorts-actions-right">
                            <!-- Like Button -->
                            <button class="shorts-action-btn-right like <%= userLiked ? "active" : "" %>" 
                                    onclick="handleShortLike(<%= shortVideo.getVideo_id() %>)">
                                <i class="fas fa-thumbs-up"></i>
                                <span class="shorts-action-label-right like-count-<%= shortVideo.getVideo_id() %>">
                                    <%= String.format("%,d", shortVideo.getLikes_count()) %>
                                </span>
                            </button>
                            
                            <!-- Dislike Button -->
                            <button class="shorts-action-btn-right dislike <%= userDisliked ? "active" : "" %>" 
                                    onclick="handleShortDislike(<%= shortVideo.getVideo_id() %>)">
                                <i class="fas fa-thumbs-down"></i>
                                <span class="shorts-action-label-right dislike-count-<%= shortVideo.getVideo_id() %>">
                                    <%= String.format("%,d", shortVideo.getDislikes_count()) %>
                                </span>
                            </button>
                            
                            <!-- Comment Button -->
                            <button class="shorts-action-btn-right comment" onclick="handleShortComment(<%= shortVideo.getVideo_id() %>)">
                                <i class="fas fa-comment"></i>
                                <span class="shorts-action-label-right"><%= String.format("%,d", shortVideo.getComment_count()) %></span>
                            </button>
                            
                            <!-- Share Button -->
                            <button class="shorts-action-btn-right share" onclick="handleShortShare(<%= shortVideo.getVideo_id() %>)">
                                <i class="fas fa-share"></i>
                                <span class="shorts-action-label-right">Share</span>
                            </button>
                        </div>
                        
                        <!-- Video Info Overlay -->
                        <div class="shorts-video-info">
                            <div class="shorts-channel-info">
                                <div class="shorts-channel-avatar">
                                    <% if (channelName != null && !channelName.isEmpty()) { %>
                                        <%= channelName.substring(0, 1).toUpperCase() %>
                                    <% } else { %>
                                        <i class="fas fa-user"></i>
                                    <% } %>
                                </div>
                                <div class="shorts-channel-name">
    <a href="${pageContext.request.contextPath}/viewChannelServlet?channelName=<%= java.net.URLEncoder.encode(channelName != null ? channelName : "Unknown Channel", "UTF-8") %>" 
       class="text-decoration-none text-white">
        <%= channelName != null ? channelName : "Unknown Channel" %>
    </a>
</div>
                            </div>
                            
                            <div class="shorts-video-title">
                                <%= shortVideo.getTitle() %>
                            </div>
                            
                            <div class="shorts-video-stats">
                                <%= String.format("%,d", shortVideo.getViews_count()) %> views • 
                                <%= formatDuration(shortVideo.getDuration()) %>
                            </div>
                            
                            <% if (shortVideo.getDescription() != null && !shortVideo.getDescription().isEmpty()) { %>
                                <div class="shorts-description">
                                    <%= shortVideo.getDescription() %>
                                </div>
                            <% } %>
                        </div>
                        
                        <!-- Duration Badge -->
                        <div class="shorts-duration-badge">
                            <%= formatDuration(shortVideo.getDuration()) %>
                        </div>
                    </div>
                <% } %>
            </div>
        <% } else { %>
            <div class="shorts-empty-state">
                <i class="fas fa-video-slash"></i>
                <h3>No Shorts Available</h3>
                <p>Upload short videos (60 seconds or less) to see them here</p>
                <a href="${pageContext.request.contextPath}/uploadVideo.jsp" class="nav-btn nav-btn-primary mt-3">
                    <i class="fas fa-upload me-2"></i>Upload Your First Short
                </a>
            </div>
        <% } %>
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
    // Handle vertical scrolling for Shorts
    let currentShortIndex = 0;
    const shortContainers = document.querySelectorAll('.shorts-video-container');
    
    // Handle wheel/touch events for navigation
    const shortsCarousel = document.getElementById('shortsCarousel');
    
    if (shortsCarousel) {
        let isScrolling = false;
        
        shortsCarousel.addEventListener('wheel', (e) => {
            e.preventDefault();
            
            if (isScrolling) return;
            isScrolling = true;
            
            if (e.deltaY > 0 && currentShortIndex < shortContainers.length - 1) {
                // Scroll down - next short
                currentShortIndex++;
            } else if (e.deltaY < 0 && currentShortIndex > 0) {
                // Scroll up - previous short
                currentShortIndex--;
            }
            
            // Scroll to the short
            shortContainers[currentShortIndex].scrollIntoView({
                behavior: 'smooth',
                block: 'start'
            });
            
            // Reset scrolling flag
            setTimeout(() => {
                isScrolling = false;
            }, 500);
        });
    }
    
    // ========== LIKE/DISLIKE FUNCTIONS ==========
    function handleShortLike(videoId) {
        console.log('Like clicked for video:', videoId);
        
        <% if (user == null) { %>
            alert('Please sign in to like Shorts');
            return;
        <% } %>
        
        // Send like request
        sendReaction(videoId, 'like');
    }

    function handleShortDislike(videoId) {
        console.log('Dislike clicked for video:', videoId);
        
        <% if (user == null) { %>
            alert('Please sign in to dislike Shorts');
            return;
        <% } %>
        
        // Send dislike request
        sendReaction(videoId, 'dislike');
    }
    
    function sendReaction(videoId, action) {
        console.log('Sending', action, 'for video:', videoId);
        
        // Show loading state
        const likeBtn = document.querySelector(`[data-video-id="${videoId}"] .like`);
        const dislikeBtn = document.querySelector(`[data-video-id="${videoId}"] .dislike`);
        
        if (likeBtn && dislikeBtn) {
            likeBtn.disabled = true;
            dislikeBtn.disabled = true;
        }
        
        // Send AJAX request
        fetch('${pageContext.request.contextPath}/videoLikeServlet', {
            method: 'POST',
            headers: {
                'Content-Type': 'application/x-www-form-urlencoded',
            },
            body: 'videoId=' + videoId + '&action=' + action
        })
        .then(response => {
            console.log('Response status:', response.status);
            return response.text();
        })
        .then(data => {
            console.log('Raw response:', data);
            
            // Enable buttons
            if (likeBtn && dislikeBtn) {
                likeBtn.disabled = false;
                dislikeBtn.disabled = false;
            }
            
            // Check for not logged in
            if (data.includes('not_logged_in')) {
                alert('Please sign in to react to Shorts');
                return;
            }
            
            // Parse JSON response
            try {
                const result = JSON.parse(data);
                console.log('Parsed result:', result);
                
                if (result.success === true || result.success === "true") {
                    // Update UI
                    updateShortReactionUI(videoId, result, action);
                } else {
                    alert('Error: ' + (result.error || 'Unknown error'));
                }
            } catch (e) {
                console.error('Error parsing response:', e);
                console.log('Raw response was:', data);
                alert('Server error occurred');
            }
        })
        .catch(error => {
            console.error('Fetch error:', error);
            
            // Enable buttons
            if (likeBtn && dislikeBtn) {
                likeBtn.disabled = false;
                dislikeBtn.disabled = false;
            }
            
            alert('Network error. Please try again.');
        });
    }
    
    function updateShortReactionUI(videoId, result, action) {
        // Find the short container
        const shortContainer = document.querySelector(`[data-video-id="${videoId}"]`);
        if (!shortContainer) {
            console.error('Could not find short container for video:', videoId);
            return;
        }
        
        // Get buttons
        const likeBtn = shortContainer.querySelector('.like');
        const dislikeBtn = shortContainer.querySelector('.dislike');
        const likeCountEl = shortContainer.querySelector(`.like-count-${videoId}`);
        const dislikeCountEl = shortContainer.querySelector(`.dislike-count-${videoId}`);
        
        if (!likeBtn || !dislikeBtn || !likeCountEl || !dislikeCountEl) {
            console.error('Could not find all UI elements for video:', videoId);
            return;
        }
        
        // Update counts
        if (result.likes !== undefined) {
            likeCountEl.textContent = Number(result.likes).toLocaleString();
        }
        if (result.dislikes !== undefined) {
            dislikeCountEl.textContent = Number(result.dislikes).toLocaleString();
        }
        
        // Update button active states
        // Handle both boolean and string values
        const userLiked = result.userLiked === true || result.userLiked === "true";
        const userDisliked = result.userDisliked === true || result.userDisliked === "true";
        
        console.log('Updating UI - userLiked:', userLiked, 'userDisliked:', userDisliked);
        
        if (userLiked) {
            likeBtn.classList.add('active');
            dislikeBtn.classList.remove('active');
        } else if (userDisliked) {
            dislikeBtn.classList.add('active');
            likeBtn.classList.remove('active');
        } else {
            // User removed reaction
            likeBtn.classList.remove('active');
            dislikeBtn.classList.remove('active');
        }
    }
    
    // ========== COMMENT FUNCTION ==========
    function handleShortComment(videoId) {
        console.log('Comment on short:', videoId);
        // Redirect to watch video page
        window.location.href = '${pageContext.request.contextPath}/watchVideoServlet?videoId=' + videoId;
    }
    
    // ========== SHARE FUNCTION ==========
    function handleShortShare(videoId) {
        console.log('Share short:', videoId);
        
        // Get current URL components
        const protocol = window.location.protocol;
        const host = window.location.host;
        const contextPath = '${pageContext.request.contextPath}';
        
        // Build the share URL
        const shareUrl = `${protocol}//${host}${contextPath}/shortsServlet?shortId=${videoId}`;
        
        console.log('Share URL:', shareUrl);
        
        // Copy to clipboard
        copyToClipboard(shareUrl);
    }
    
    // ========== CLIPBOARD FUNCTION ==========
    function copyToClipboard(text) {
        // Try modern clipboard API first
        if (navigator.clipboard && window.isSecureContext) {
            navigator.clipboard.writeText(text)
                .then(() => {
                    showCopySuccess(text);
                })
                .catch(err => {
                    console.log('Modern clipboard failed:', err);
                    useFallbackCopy(text);
                });
        } else {
            // Use fallback method
            useFallbackCopy(text);
        }
    }
    
    function useFallbackCopy(text) {
        // Create temporary textarea
        const textarea = document.createElement('textarea');
        textarea.value = text;
        textarea.style.position = 'fixed';
        textarea.style.left = '-999999px';
        textarea.style.top = '-999999px';
        document.body.appendChild(textarea);
        
        // Select and copy
        textarea.focus();
        textarea.select();
        
        try {
            const successful = document.execCommand('copy');
            if (successful) {
                showCopySuccess(text);
            } else {
                showCopyManual(text);
            }
        } catch (err) {
            console.error('Fallback copy failed:', err);
            showCopyManual(text);
        }
        
        // Clean up
        document.body.removeChild(textarea);
    }
    
    function showCopySuccess(text) {
        // Create notification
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
            font-size: 14px;
        `;
        
        notification.innerHTML = `
            <div style="font-weight: bold; margin-bottom: 5px; display: flex; align-items: center;">
                <i class="fas fa-check-circle" style="margin-right: 8px; font-size: 16px;"></i>
                Link Copied to Clipboard!
            </div>
            <div style="font-size: 12px; opacity: 0.9; background: rgba(255,255,255,0.1); padding: 8px; border-radius: 4px; margin-top: 5px;">
                ${text}
            </div>
        `;
        
        document.body.appendChild(notification);
        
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
        
        // Remove after 3 seconds
        setTimeout(() => {
            notification.style.animation = 'slideOut 0.3s ease-out';
            setTimeout(() => {
                if (notification.parentNode) {
                    document.body.removeChild(notification);
                }
            }, 300);
        }, 3000);
    }
    
    function showCopyManual(text) {
        // Create modal for manual copy
        const modal = document.createElement('div');
        modal.style.cssText = `
            position: fixed;
            top: 0;
            left: 0;
            right: 0;
            bottom: 0;
            background: rgba(0,0,0,0.9);
            display: flex;
            align-items: center;
            justify-content: center;
            z-index: 10000;
            padding: 20px;
        `;
        
        modal.innerHTML = `
            <div style="background: white; color: #333; padding: 25px; border-radius: 12px; max-width: 500px; width: 100%;">
                <h4 style="margin-top: 0; margin-bottom: 15px; color: #333;">
                    <i class="fas fa-link" style="margin-right: 10px; color: #FF0000;"></i>
                    Copy Link
                </h4>
                <p style="color: #666; margin-bottom: 15px; font-size: 14px;">
                    Please copy the link below:
                </p>
                <div style="background: #f8f9fa; padding: 15px; border-radius: 8px; border: 1px solid #dee2e6; margin-bottom: 20px;">
                    <code style="font-family: 'Courier New', monospace; font-size: 13px; color: #333; word-break: break-all; display: block;">
                        ${text}
                    </code>
                </div>
                <div style="display: flex; justify-content: flex-end;">
                    <button onclick="this.closest('div[style*=\"position: fixed\"]').remove()" 
                            style="padding: 10px 20px; background: #FF0000; color: white; border: none; border-radius: 6px; cursor: pointer; font-weight: 500;">
                        Close
                    </button>
                </div>
            </div>
        `;
        
        document.body.appendChild(modal);
        
        // Auto-select the text for easy copying
        setTimeout(() => {
            const codeElement = modal.querySelector('code');
            if (codeElement) {
                const range = document.createRange();
                range.selectNodeContents(codeElement);
                const selection = window.getSelection();
                selection.removeAllRanges();
                selection.addRange(range);
            }
        }, 100);
    }
    
    // ========== AUTO-PLAY ==========
    const observer = new IntersectionObserver((entries) => {
        entries.forEach(entry => {
            if (entry.isIntersecting) {
                const video = entry.target.querySelector('video');
                if (video) {
                    video.play().catch(e => {
                        console.log('Auto-play failed (normal for some browsers):', e);
                    });
                }
            }
        });
    }, { threshold: 0.5 });
    
    // Observe all short containers
    shortContainers.forEach(container => {
        observer.observe(container);
    });
    
    // ========== PAGE INITIALIZATION ==========
    document.addEventListener('DOMContentLoaded', function() {
        console.log('Shorts page loaded successfully');
        console.log('Number of shorts:', shortContainers.length);
        
        // Log user status
        <% if (user != null) { %>
            console.log('User is logged in:', '<%= user.getUsername() %>');
        <% } else { %>
            console.log('User is not logged in');
        <% } %>
    });
    
 // Time tracking for Shorts
    let shortsTimeTracking = {};
    let shortsViewCounted = {};

    // Start tracking time for a specific short
    function startShortsTimeTracking(videoId, videoElement) {
        if (!videoElement) return;
        
        console.log("Starting time tracking for short:", videoId);
        
        // Initialize tracking for this video
        shortsTimeTracking[videoId] = 0;
        shortsViewCounted[videoId] = false;
        
        // Track time every 500ms for shorts
        const intervalId = setInterval(() => {
            if (!videoElement.paused && !videoElement.ended) {
                const currentTime = videoElement.currentTime;
                
                // Update max watched time
                if (currentTime > shortsTimeTracking[videoId]) {
                    shortsTimeTracking[videoId] = currentTime;
                    
                    // Check if we should count view (1/3 of video)
                    if (!shortsViewCounted[videoId] && videoElement.duration > 0) {
                        const oneThirdDuration = videoElement.duration / 3;
                        
                        if (shortsTimeTracking[videoId] >= oneThirdDuration) {
                            console.log("User watched 1/3 of short", videoId, ". Counting view.");
                            updateShortsViewCount(videoId, shortsTimeTracking[videoId], videoElement.duration);
                            shortsViewCounted[videoId] = true;
                            
                            // Stop tracking
                            clearInterval(intervalId);
                        }
                    }
                }
            }
        }, 500);
        
        // Track on video end
        videoElement.addEventListener('ended', function() {
            console.log("Short ended. Total watched:", shortsTimeTracking[videoId], "seconds");
            
            if (!shortsViewCounted[videoId] && shortsTimeTracking[videoId] > 0) {
                const oneThirdDuration = videoElement.duration / 3;
                
                if (shortsTimeTracking[videoId] >= oneThirdDuration) {
                    console.log("Short ended - counting view");
                    updateShortsViewCount(videoId, shortsTimeTracking[videoId], videoElement.duration);
                    shortsViewCounted[videoId] = true;
                }
            }
            
            // Clean up interval
            clearInterval(intervalId);
        });
        
        // Store interval ID for cleanup
        videoElement.dataset.timeTrackingInterval = intervalId;
    }

 // Simple view count for shorts
    function updateShortsViewCount(videoId) {
        console.log("Checking view count for short:", videoId);
        
        fetch('${pageContext.request.contextPath}/updateViewCountServlet?videoId=' + videoId)
            .then(response => response.text())
            .then(data => {
                console.log('Short view count response:', data);
                // No UI update needed for shorts view count
            })
            .catch(error => {
                console.error('Error updating short view count:', error);
            });
    }

    // Update the observer to check view count for shorts
    const observer = new IntersectionObserver((entries) => {
        entries.forEach(entry => {
            if (entry.isIntersecting) {
                const video = entry.target.querySelector('video');
                if (video) {
                    // Get video ID
                    const videoId = entry.target.dataset.videoId;
                    
                    // Start checking view count every 3 seconds for shorts
                    const intervalId = setInterval(() => {
                        updateShortsViewCount(videoId);
                    }, 3000);
                    
                    // Store interval ID on video element
                    video.dataset.viewCheckInterval = intervalId;
                    
                    // Check immediately
                    updateShortsViewCount(videoId);
                    
                    // Try to play
                    video.play().catch(e => {
                        console.log('Auto-play failed:', e);
                    });
                }
            } else {
                // Stop checking when short is not visible
                const video = entry.target.querySelector('video');
                if (video && video.dataset.viewCheckInterval) {
                    clearInterval(video.dataset.viewCheckInterval);
                    delete video.dataset.viewCheckInterval;
                }
            }
        });
    }, { threshold: 0.5 });
    </script>
</body>
</html>