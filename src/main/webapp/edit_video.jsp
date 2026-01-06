<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.VideoBean" %>
<%@ page import="java.util.Base64" %>

<%
    VideoBean video = (VideoBean) request.getAttribute("video");
    
    if (video == null) {
        response.sendRedirect(request.getContextPath() + "/channelProfileServlet");
        return;
    }
    
    String thumbnailBase64 = null;
    if (video.getThumbnail() != null) {
        thumbnailBase64 = Base64.getEncoder().encodeToString(video.getThumbnail());
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Edit Video - YouTube</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <style>
        :root {
            --yt-red: #FF0000;
            --yt-dark: #0F0F0F;
        }
        
        body {
            background-color: #f9f9f9;
            font-family: 'Roboto', Arial, sans-serif;
            padding-top: 10px;
        }
        
        .edit-container {
            background-color: white;
            padding: 1.5rem;
            border-radius: 8px;
            box-shadow: 0 2px 8px rgba(0,0,0,0.08);
            width: 100%;
            max-width: 800px;
            margin: 0 auto;
        }
        
        .logo {
            color: var(--yt-red);
            font-size: 1.75rem;
            font-weight: bold;
            text-align: center;
            margin-bottom: 1rem;
        }
        
        .form-control:focus, .form-select:focus {
            border-color: var(--yt-red);
            box-shadow: 0 0 0 0.2rem rgba(255, 0, 0, 0.25);
        }
        
        .btn-primary {
            background-color: var(--yt-red);
            border-color: var(--yt-red);
        }
        
        .btn-primary:hover {
            background-color: #cc0000;
            border-color: #cc0000;
        }
        
        .form-label {
            font-weight: 500;
            margin-bottom: 0.4rem;
        }
        
        .current-thumbnail-container {
            text-align: center;
            margin-top: 1rem;
            margin-bottom: 1rem;
        }
        
        .current-thumbnail {
            width: 280px;
            height: 157px;
            border-radius: 6px;
            object-fit: cover;
            border: 2px solid #f0f0f0;
        }
        
        .no-thumbnail {
            width: 280px;
            height: 157px;
            border-radius: 6px;
            background-color: #f0f0f0;
            display: flex;
            align-items: center;
            justify-content: center;
            margin: 0 auto;
            border: 2px solid #e0e0e0;
        }
        
        .file-input-container {
            border: 2px dashed #ddd;
            border-radius: 6px;
            padding: 1rem;
            text-align: center;
            cursor: pointer;
            transition: border-color 0.3s;
            margin-bottom: 0.75rem;
        }
        
        .file-input-container:hover {
            border-color: var(--yt-red);
        }
        
        .file-input-container.dragover {
            border-color: var(--yt-red);
            background-color: rgba(255, 0, 0, 0.05);
        }
        
        .preview-image {
            max-width: 280px;
            max-height: 157px;
            border-radius: 6px;
            object-fit: cover;
            margin-top: 0.75rem;
            display: none;
        }
        
        .video-stats-row {
            background-color: #f8f9fa;
            border-radius: 8px;
            padding: 0.75rem;
            margin-bottom: 1rem;
        }
        
        .stat-item {
            text-align: center;
            padding: 0.5rem;
        }
        
        .stat-value {
            font-weight: 600;
            color: var(--yt-dark);
            font-size: 1.1rem;
            display: block;
        }
        
        .stat-label {
            color: #6c757d;
            font-size: 0.85rem;
            display: block;
            margin-top: 0.25rem;
        }
        
        .form-check-input:checked {
            background-color: var(--yt-red);
            border-color: var(--yt-red);
        }
        
        .compact-form .mb-3 {
            margin-bottom: 1rem !important;
        }
        
        .compact-form .mb-4 {
            margin-bottom: 1rem !important;
        }
        
        .compact-form .form-text {
            font-size: 0.8rem;
            margin-top: 0.25rem;
        }
        
        .section-title {
            font-size: 1.1rem;
            margin-bottom: 0.75rem;
            color: #333;
            font-weight: 600;
        }
    </style>
</head>
<body>
    <div class="container">
        <div class="edit-container">
            <!-- Logo -->
            <div class="logo">
                <i class="fab fa-youtube"></i> YouTube
            </div>
            
            <h2 class="text-center mb-3" style="font-size: 1.5rem;">Edit Video</h2>
            
            <!-- Error/Success Messages -->
            <% String errorMessage = (String) request.getAttribute("errorMessage"); %>
            <% String successMessage = (String) request.getAttribute("successMessage"); %>
            
            <% if (errorMessage != null) { %>
                <div class="alert alert-danger" role="alert" style="padding: 0.75rem; margin-bottom: 1rem;">
                    <i class="fas fa-exclamation-circle me-2"></i><%= errorMessage %>
                </div>
            <% } %>
            
            <% if (successMessage != null) { %>
                <div class="alert alert-success" role="alert" style="padding: 0.75rem; margin-bottom: 1rem;">
                    <i class="fas fa-check-circle me-2"></i><%= successMessage %>
                </div>
            <% } %>
            
            <!-- Video Stats - IN ROW LAYOUT -->
            <div class="video-stats-row">
                <h6 class="section-title mb-2">Video Stats</h6>
                <div class="row">
                    <div class="col-3">
                        <div class="stat-item">
                            <span class="stat-value"><%= String.format("%,d", video.getViews_count()) %></span>
                            <span class="stat-label">Views</span>
                        </div>
                    </div>
                    <div class="col-3">
                        <div class="stat-item">
                            <span class="stat-value"><%= String.format("%,d", video.getLikes_count()) %></span>
                            <span class="stat-label">Likes</span>
                        </div>
                    </div>
                    <div class="col-3">
                        <div class="stat-item">
                            <span class="stat-value"><%= String.format("%,d", video.getComment_count()) %></span>
                            <span class="stat-label">Comments</span>
                        </div>
                    </div>
                    <div class="col-3">
                        <div class="stat-item">
                            <span class="stat-value">
                                <% if (video.getCreated_at() != null) { 
                                    java.sql.Timestamp created = video.getCreated_at();
                                    java.text.SimpleDateFormat sdf = new java.text.SimpleDateFormat("MMM yyyy");
                                %>
                                    <%= sdf.format(created) %>
                                <% } else { %>
                                    N/A
                                <% } %>
                            </span>
                            <span class="stat-label">Uploaded</span>
                        </div>
                    </div>
                </div>
            </div>
            
            <!-- Current Thumbnail (MOVED UNDER STATS) -->
            <div class="current-thumbnail-container">
                <h6 class="section-title">Current Thumbnail</h6>
                <% if (thumbnailBase64 != null) { %>
                    <img src="data:image/jpeg;base64,<%= thumbnailBase64 %>" 
                         class="current-thumbnail" 
                         alt="Current Thumbnail">
                <% } else { %>
                    <div class="no-thumbnail">
                        <i class="fas fa-image fa-2x text-muted"></i>
                    </div>
                <% } %>
            </div>
            
            <!-- Update Video Form -->
            <form action="updateVideoServlet" method="post" enctype="multipart/form-data" class="compact-form">
                <input type="hidden" name="videoId" value="<%= video.getVideo_id() %>">
                
                <!-- Title Field -->
                <div class="mb-3">
                    <label for="title" class="form-label">Video Title</label>
                    <input type="text" 
                           class="form-control" 
                           id="title" 
                           name="title" 
                           value="<%= video.getTitle() != null ? video.getTitle() : "" %>"
                           placeholder="Enter video title" 
                           required>
                    <div class="form-text">The title of your video.</div>
                </div>
                
                <!-- Description Field -->
                <div class="mb-3">
                    <label for="description" class="form-label">Video Description</label>
                    <textarea class="form-control" 
                              id="description" 
                              name="description" 
                              rows="3"
                              placeholder="Describe your video"><%= video.getDescription() != null ? video.getDescription() : "" %></textarea>
                    <div class="form-text">Describe what your video is about.</div>
                </div>
                
                <!-- Thumbnail Update -->
                <div class="mb-3">
                    <label class="form-label">Update Thumbnail</label>
                    <div class="file-input-container" id="fileDropArea">
                        <i class="fas fa-cloud-upload-alt fa-1x text-muted mb-1"></i>
                        <p class="mb-1 small">Drag & drop a new thumbnail here</p>
                        <p class="text-muted small mb-1">or</p>
                        <input type="file" 
                               class="form-control d-none" 
                               id="thumbnail" 
                               name="thumbnail" 
                               accept="image/*"
                               onchange="previewImage(this)">
                        <label for="thumbnail" class="btn btn-outline-primary btn-sm">
                            <i class="fas fa-folder-open me-1"></i>Choose File
                        </label>
                        <div class="form-text mt-1">Recommended: 1280x720px, JPG/PNG (max 2MB)</div>
                        <img id="imagePreview" class="preview-image" alt="Preview">
                    </div>
                    
                    <!-- Remove Thumbnail Option -->
                    <% if (thumbnailBase64 != null) { %>
                        <div class="form-check mt-1">
                            <input class="form-check-input" 
                                   type="checkbox" 
                                   id="remove_thumbnail" 
                                   name="remove_thumbnail">
                            <label class="form-check-label" for="remove_thumbnail" style="font-size: 0.9rem;">
                                Remove current thumbnail
                            </label>
                        </div>
                    <% } %>
                </div>
                
                <!-- Form Actions -->
                <div class="d-grid gap-2 d-md-flex justify-content-md-between mt-3">
                    <a href="${pageContext.request.contextPath}/channelProfileServlet" class="btn btn-outline-secondary">
                        <i class="fas fa-times me-1"></i>Cancel
                    </a>
                    <button type="submit" class="btn btn-primary">
                        <i class="fas fa-save me-1"></i>Save Changes
                    </button>
                </div>
            </form>
        </div>
    </div>
    
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/js/bootstrap.bundle.min.js"></script>
    <script>
        // Image preview functionality
        function previewImage(input) {
            const preview = document.getElementById('imagePreview');
            if (input.files && input.files[0]) {
                const reader = new FileReader();
                reader.onload = function(e) {
                    preview.src = e.target.result;
                    preview.style.display = 'block';
                }
                reader.readAsDataURL(input.files[0]);
            }
        }
        
        // Drag and drop functionality
        const fileDropArea = document.getElementById('fileDropArea');
        const fileInput = document.getElementById('thumbnail');
        
        ['dragenter', 'dragover', 'dragleave', 'drop'].forEach(eventName => {
            fileDropArea.addEventListener(eventName, preventDefaults, false);
        });
        
        function preventDefaults(e) {
            e.preventDefault();
            e.stopPropagation();
        }
        
        ['dragenter', 'dragover'].forEach(eventName => {
            fileDropArea.addEventListener(eventName, highlight, false);
        });
        
        ['dragleave', 'drop'].forEach(eventName => {
            fileDropArea.addEventListener(eventName, unhighlight, false);
        });
        
        function highlight() {
            fileDropArea.classList.add('dragover');
        }
        
        function unhighlight() {
            fileDropArea.classList.remove('dragover');
        }
        
        fileDropArea.addEventListener('drop', handleDrop, false);
        
        function handleDrop(e) {
            const dt = e.dataTransfer;
            const files = dt.files;
            fileInput.files = files;
            previewImage(fileInput);
        }
    </script>
</body>
</html>