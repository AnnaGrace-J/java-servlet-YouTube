<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
    <%@ page import="java.util.List" %>
<%@ page import="java.util.ArrayList" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Upload Video - YouTube</title>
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
        
        .upload-container {
            max-width: 900px;
            margin: 40px auto;
            background-color: white;
            border-radius: 8px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
            overflow: hidden;
        }
        
        .upload-header {
            background-color: var(--yt-red);
            color: white;
            padding: 20px;
            text-align: center;
        }
        
        .upload-body {
            padding: 30px;
        }
        
        .form-control:focus {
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
        
        .upload-area {
            border: 3px dashed #ddd;
            border-radius: 8px;
            padding: 40px 20px;
            text-align: center;
            cursor: pointer;
            transition: all 0.3s;
            margin-bottom: 20px;
        }
        
        .upload-area:hover, .upload-area.dragover {
            border-color: var(--yt-red);
            background-color: rgba(255, 0, 0, 0.05);
        }
        
        .upload-icon {
            font-size: 48px;
            color: #666;
            margin-bottom: 15px;
        }
        
        .file-info {
            background-color: #f8f9fa;
            border-radius: 6px;
            padding: 15px;
            margin-top: 15px;
            display: none;
        }
        
        .progress {
            height: 8px;
            margin-top: 10px;
            display: none;
        }
        
        .thumbnail-preview {
            max-width: 200px;
            max-height: 150px;
            border-radius: 4px;
            object-fit: cover;
            margin-top: 10px;
            display: none;
        }
        
        .video-preview {
            width: 100%;
            max-height: 300px;
            border-radius: 8px;
            object-fit: contain;
            background-color: #000;
            margin-top: 10px;
            display: none;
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

            <!-- Right Icons -->
            <div class="d-flex align-items-center">
             <!--   <a href="${pageContext.request.contextPath}/uploadVideo.jsp" class="btn btn-primary btn-link me-3">
                    <i class="fas fa-upload me-1"></i>
                    Upload Video
                </a>-->
                <a href="${pageContext.request.contextPath}/videoDisplayServlet" class="nav-btn nav-btn-secondary">
                    <i class="fas fa-home me-1"></i>Home
                </a>
            </div>
        </div>
    </nav>

    <!-- Upload Container -->
    <div class="upload-container">
        <div class="upload-header">
            <h2><i class="fas fa-cloud-upload-alt me-2"></i>Upload Video</h2>
            <p class="mb-0">Upload a video to your channel</p>
        </div>
        
        <div class="upload-body">
            <!-- Messages -->
            <% String errorMessage = (String) request.getAttribute("errorMessage"); %>
            <% String successMessage = (String) request.getAttribute("successMessage"); %>
            
            <% if (errorMessage != null) { %>
                <div class="alert alert-danger" role="alert">
                    <%= errorMessage %>
                </div>
            <% } %>
            
            <% if (successMessage != null) { %>
                <div class="alert alert-success" role="alert">
                    <%= successMessage %>
                </div>
            <% } %>
            
            <!-- Upload Form -->
            <form action="${pageContext.request.contextPath}/uploadVideoServlet" method="post" enctype="multipart/form-data" id="uploadForm">
                
                <!-- Video File Upload -->
                <div class="mb-4">
                    <label class="form-label fw-bold">Video File *</label>
                    <div class="upload-area" id="videoDropArea">
                        <div class="upload-icon">
                            <i class="fas fa-file-video"></i>
                        </div>
                        <h5>Select video to upload</h5>
                        <p class="text-muted">Or drag and drop video files</p>
                        <p class="text-muted small">MP4, WebM, AVI, or MOV • Up to 2GB</p>
                        <input type="file" 
                               class="form-control d-none" 
                               id="video_file" 
                               name="video_file" 
                               accept="video/*"
                               required>
                        <label for="video_file" class="btn btn-primary mt-2">
                            <i class="fas fa-folder-open me-2"></i>Select File
                        </label>
                    </div>
                    <div class="file-info" id="videoInfo">
                        <div class="d-flex justify-content-between align-items-center">
                            <div>
                                <strong id="videoName">No file selected</strong>
                                <div class="text-muted small" id="videoSize">-</div>
                            </div>
                            <button type="button" class="btn btn-sm btn-outline-danger" onclick="clearVideoFile()">
                                <i class="fas fa-times"></i>
                            </button>
                        </div>
                        <div class="progress">
                            <div class="progress-bar" role="progressbar" style="width: 0%"></div>
                        </div>
                    </div>
                    <video id="videoPreview" class="video-preview" controls></video>
                </div>
                
                <!-- Thumbnail Upload -->
                <div class="mb-4">
                    <label class="form-label fw-bold">Thumbnail</label>
                    <div class="upload-area" id="thumbnailDropArea" style="padding: 20px;">
                        <div class="upload-icon">
                            <i class="fas fa-image"></i>
                        </div>
                        <p class="mb-2">Select a thumbnail (optional)</p>
                        <p class="text-muted small">JPG, PNG, or GIF • 1280x720 recommended</p>
                        <input type="file" 
                               class="form-control d-none" 
                               id="thumbnail" 
                               name="thumbnail" 
                               accept="image/*">
                        <label for="thumbnail" class="btn btn-outline-primary mt-2">
                            <i class="fas fa-folder-open me-2"></i>Select File
                        </label>
                    </div>
                    <div class="file-info" id="thumbnailInfo">
                        <div class="d-flex justify-content-between align-items-center">
                            <div>
                                <strong id="thumbnailName">No file selected</strong>
                                <div class="text-muted small" id="thumbnailSize">-</div>
                            </div>
                            <button type="button" class="btn btn-sm btn-outline-danger" onclick="clearThumbnail()">
                                <i class="fas fa-times"></i>
                            </button>
                        </div>
                    </div>
                    <img id="thumbnailPreview" class="thumbnail-preview" alt="Thumbnail preview">
                </div>
                
                
                
                <!-- Video Details -->
                <div class="mb-4">
                    <label for="title" class="form-label fw-bold">Title *</label>
                    <input type="text" 
                           class="form-control" 
                           id="title" 
                           name="title" 
                           placeholder="Add a title that describes your video" 
                           maxlength="200"
                           required>
                </div>
                
                
               <!-- Description Field -->
<div class="mb-4">
    <label for="description" class="form-label">Description</label>
    <textarea class="form-control" 
              id="description" 
              name="description" 
              rows="3"
              placeholder="Describe your video"></textarea>
</div>

<!-- ====== ADD DURATION FIELD HERE ====== -->
<div class="mb-4">
    <label for="duration" class="form-label">Video Duration (seconds)</label>
    <input type="number" 
           class="form-control" 
           id="duration" 
           name="duration" 
           min="1" 
           max="36000" 
           placeholder="Enter video duration in seconds"
           required>
    <div class="form-text">Enter the duration of your video in seconds. Videos ≤60 seconds will be treated as Shorts.</div>
</div>

                
               <div class="mb-4">
    <label for="category_id" class="form-label fw-bold">Category *</label>
    <select class="form-select" id="category_id" name="category_id" required>
        <option value="" selected disabled>Select a category</option>
        <% 
            try {
                // Get categories from database
                List<String[]> categories = repository.CategoryRepository.getAllCategories();
                if (categories != null && !categories.isEmpty()) {
                    for (String[] category : categories) {
                        String categoryId = category[0];
                        String categoryName = category[1];
        %>
                        <option value="<%= categoryId %>"><%= categoryName %></option>
        <%
                    }
                } else {
                    // If no categories in database, show a default option
        %>
                    <option value="1">General</option>
        <%
                }
            } catch (Exception e) {
                System.out.println("Error loading categories: " + e.getMessage());
        %>
                <option value="1">General</option>
        <%
            }
        %>
    </select>
</div>
                <!-- Privacy Settings -->
            <!--     <div class="mb-4">
                    <label class="form-label fw-bold">Visibility</label>
                    <div class="form-check">
                        <input class="form-check-input" type="radio" name="is_public" id="public" value="1" checked>
                        <label class="form-check-label" for="public">
                            <i class="fas fa-globe me-2"></i>Public
                        </label>
                    </div>
                    <div class="form-check">
                        <input class="form-check-input" type="radio" name="is_public" id="private" value="0">
                        <label class="form-check-label" for="private">
                            <i class="fas fa-lock me-2"></i>Private
                        </label>
                    </div>
                </div> -->
                
                <!-- Submit Buttons -->
                <div class="d-flex justify-content-between">
                    <a href="${pageContext.request.contextPath}/main_view_user.jsp" class="btn btn-outline-secondary">
                        <i class="fas fa-times me-2"></i>Cancel
                    </a>
                    <button type="submit" class="btn btn-primary" id="submitBtn">
                        <i class="fas fa-cloud-upload-alt me-2"></i>Upload Video
                    </button>
                </div>
            </form>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/js/bootstrap.bundle.min.js"></script>
    <script>
        // Video file handling
        const videoInput = document.getElementById('video_file');
        const videoDropArea = document.getElementById('videoDropArea');
        const videoInfo = document.getElementById('videoInfo');
        const videoName = document.getElementById('videoName');
        const videoSize = document.getElementById('videoSize');
        const videoPreview = document.getElementById('videoPreview');
        const progressBar = document.querySelector('.progress-bar');
        const progressContainer = document.querySelector('.progress');
        
        // Thumbnail handling
        const thumbnailInput = document.getElementById('thumbnail');
        const thumbnailDropArea = document.getElementById('thumbnailDropArea');
        const thumbnailInfo = document.getElementById('thumbnailInfo');
        const thumbnailName = document.getElementById('thumbnailName');
        const thumbnailSize = document.getElementById('thumbnailSize');
        const thumbnailPreview = document.getElementById('thumbnailPreview');
        
        // Video file upload with drag & drop
        setupDragAndDrop(videoDropArea, videoInput, handleVideoFile);
        setupDragAndDrop(thumbnailDropArea, thumbnailInput, handleThumbnailFile);
        
        // Event listeners for file selection
        videoInput.addEventListener('change', function() {
            if (this.files.length > 0) {
                handleVideoFile(this.files[0]);
            }
        });
        
        thumbnailInput.addEventListener('change', function() {
            if (this.files.length > 0) {
                handleThumbnailFile(this.files[0]);
            }
        });
        
        // Handle video file
        function handleVideoFile(file) {
            if (!file.type.startsWith('video/')) {
                alert('Please select a video file');
                return;
            }
            
            if (file.size > 2 * 1024 * 1024 * 1024) { // 2GB limit
                alert('Video file is too large. Maximum size is 2GB.');
                return;
            }
            
            videoName.textContent = file.name;
            videoSize.textContent = formatFileSize(file.size);
            videoInfo.style.display = 'block';
            
            // Show video preview
            const url = URL.createObjectURL(file);
            videoPreview.src = url;
            videoPreview.style.display = 'block';
            
            // Simulate upload progress (for demo)
            simulateUploadProgress();
        }
        
        // Handle thumbnail file
        function handleThumbnailFile(file) {
            if (!file.type.startsWith('image/')) {
                alert('Please select an image file');
                return;
            }
            
            if (file.size > 10 * 1024 * 1024) { // 10MB limit
                alert('Thumbnail file is too large. Maximum size is 10MB.');
                return;
            }
            
            thumbnailName.textContent = file.name;
            thumbnailSize.textContent = formatFileSize(file.size);
            thumbnailInfo.style.display = 'block';
            
            // Show thumbnail preview
            const reader = new FileReader();
            reader.onload = function(e) {
                thumbnailPreview.src = e.target.result;
                thumbnailPreview.style.display = 'block';
            };
            reader.readAsDataURL(file);
        }
        
        // Clear video file
        function clearVideoFile() {
            videoInput.value = '';
            videoInfo.style.display = 'none';
            videoPreview.style.display = 'none';
            videoPreview.src = '';
            progressContainer.style.display = 'none';
        }
        
        // Clear thumbnail
        function clearThumbnail() {
            thumbnailInput.value = '';
            thumbnailInfo.style.display = 'none';
            thumbnailPreview.style.display = 'none';
            thumbnailPreview.src = '';
        }
        
        // Setup drag and drop
        function setupDragAndDrop(dropArea, fileInput, handleFileFunction) {
            ['dragenter', 'dragover', 'dragleave', 'drop'].forEach(eventName => {
                dropArea.addEventListener(eventName, preventDefaults, false);
            });
            
            function preventDefaults(e) {
                e.preventDefault();
                e.stopPropagation();
            }
            
            ['dragenter', 'dragover'].forEach(eventName => {
                dropArea.addEventListener(eventName, () => {
                    dropArea.classList.add('dragover');
                }, false);
            });
            
            ['dragleave', 'drop'].forEach(eventName => {
                dropArea.addEventListener(eventName, () => {
                    dropArea.classList.remove('dragover');
                }, false);
            });
            
            dropArea.addEventListener('drop', (e) => {
                const dt = e.dataTransfer;
                const files = dt.files;
                if (files.length > 0) {
                    handleFileFunction(files[0]);
                }
            }, false);
        }
        
        // Format file size
        function formatFileSize(bytes) {
            if (bytes === 0) return '0 Bytes';
            const k = 1024;
            const sizes = ['Bytes', 'KB', 'MB', 'GB'];
            const i = Math.floor(Math.log(bytes) / Math.log(k));
            return parseFloat((bytes / Math.pow(k, i)).toFixed(2)) + ' ' + sizes[i];
        }
        
        // Simulate upload progress (for demo)
        function simulateUploadProgress() {
            progressContainer.style.display = 'block';
            let width = 0;
            const interval = setInterval(() => {
                if (width >= 100) {
                    clearInterval(interval);
                } else {
                    width += 10;
                    progressBar.style.width = width + '%';
                    progressBar.setAttribute('aria-valuenow', width);
                }
            }, 200);
        }
        
        // Form validation
        document.getElementById('uploadForm').addEventListener('submit', function(e) {
            if (!videoInput.files.length) {
                e.preventDefault();
                alert('Please select a video file to upload');
                return false;
            }
            
            const submitBtn = document.getElementById('submitBtn');
            submitBtn.disabled = true;
            submitBtn.innerHTML = '<i class="fas fa-spinner fa-spin me-2"></i>Uploading...';
        });
    </script>
</body>
</html>