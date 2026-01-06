<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.ChannelBean" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Base64" %>

<%
    ChannelBean channel = (ChannelBean) request.getAttribute("channel");
    List<String[]> categories = (List<String[]>) request.getAttribute("categories");
    
    if (channel == null) {
        response.sendRedirect(request.getContextPath() + "/channelProfileServlet");
        return;
    }
    
    String profileImageBase64 = null;
    if (channel.getProfile_picture() != null) {
        profileImageBase64 = Base64.getEncoder().encodeToString(channel.getProfile_picture());
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Customize Channel - YouTube</title>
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
        
        .customization-container {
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
        
        .btn-danger {
            background-color: #dc3545;
            border-color: #dc3545;
        }
        
        .btn-danger:hover {
            background-color: #bb2d3b;
            border-color: #b02a37;
        }
        
        .form-label {
            font-weight: 500;
            margin-bottom: 0.4rem;
        }
        
        .current-image-container {
            text-align: center;
            margin-bottom: 1rem;
        }
        
        .current-image {
            width: 100px;
            height: 100px;
            border-radius: 50%;
            object-fit: cover;
            border: 3px solid #f0f0f0;
        }
        
        .no-image {
            width: 100px;
            height: 100px;
            border-radius: 50%;
            background-color: #f0f0f0;
            display: flex;
            align-items: center;
            justify-content: center;
            margin: 0 auto;
            border: 3px solid #e0e0e0;
        }
        
        .file-input-container {
            border: 2px dashed #ddd;
            border-radius: 8px;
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
            max-width: 100px;
            max-height: 100px;
            border-radius: 50%;
            object-fit: cover;
            margin-top: 0.75rem;
            display: none;
        }
        
        .stats-row {
            background-color: #f8f9fa;
            border-radius: 8px;
            padding: 0.75rem;
            margin-bottom: 1.25rem;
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
        
        .delete-section {
            border-top: 2px solid #f0f0f0;
            padding-top: 1.5rem;
            margin-top: 1.5rem;
        }
        
        .alert {
            border-radius: 6px;
            padding: 0.75rem;
            margin-bottom: 1rem;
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
        <div class="customization-container">
            <!-- Logo -->
            <div class="logo">
                <i class="fab fa-youtube"></i> YouTube
            </div>
            
            <h2 class="text-center mb-3" style="font-size: 1.5rem;">Customize Your Channel</h2>
            
            <!-- Error/Success Messages -->
            <% String errorMessage = (String) request.getAttribute("errorMessage"); %>
            <% String successMessage = (String) request.getAttribute("successMessage"); %>
            
            <% if (errorMessage != null) { %>
                <div class="alert alert-danger" role="alert">
                    <i class="fas fa-exclamation-circle me-2"></i><%= errorMessage %>
                </div>
            <% } %>
            
            <% if (successMessage != null) { %>
                <div class="alert alert-success" role="alert">
                    <i class="fas fa-check-circle me-2"></i><%= successMessage %>
                </div>
            <% } %>
            
            <!-- Current Profile Picture -->
            <div class="current-image-container">
                <h6 class="section-title">Current Profile Picture</h6>
                <% if (profileImageBase64 != null) { %>
                    <img src="data:image/jpeg;base64,<%= profileImageBase64 %>" 
                         class="current-image" 
                         alt="Current Profile Picture">
                <% } else { %>
                    <div class="no-image">
                        <i class="fas fa-user fa-2x text-muted"></i>
                    </div>
                <% } %>
            </div>
            
            <!-- Channel Stats - IN ROW LAYOUT -->
            <div class="stats-row">
                <h6 class="section-title mb-2">Channel Stats</h6>
                <div class="row">
                    <div class="col-3">
                        <div class="stat-item">
                            <span class="stat-value"><%= channel.getSubscriber_count() %></span>
                            <span class="stat-label">Subscribers</span>
                        </div>
                    </div>
                    <div class="col-3">
                        <div class="stat-item">
                            <span class="stat-value"><%= channel.getVideo_count() %></span>
                            <span class="stat-label">Videos</span>
                        </div>
                    </div>
                    <div class="col-3">
                        <div class="stat-item">
                            <span class="stat-value"><%= String.format("%,d", channel.getTotal_views()) %></span>
                            <span class="stat-label">Total Views</span>
                        </div>
                    </div>
                    <div class="col-3">
                        <div class="stat-item">
                            <span class="stat-value">
                                <% if (channel.getCreated_at() != null) { 
                                    java.sql.Timestamp created = channel.getCreated_at();
                                    java.text.SimpleDateFormat sdf = new java.text.SimpleDateFormat("MMM yyyy");
                                %>
                                    <%= sdf.format(created) %>
                                <% } else { %>
                                    N/A
                                <% } %>
                            </span>
                            <span class="stat-label">Created</span>
                        </div>
                    </div>
                </div>
            </div>
            
            <!-- Update Channel Form -->
            <form action="updateChannelServlet" method="post" enctype="multipart/form-data" class="compact-form">
                <!-- Channel Name Field -->
                <div class="mb-3">
                    <label for="channel_name" class="form-label">Channel Name</label>
                    <input type="text" 
                           class="form-control" 
                           id="channel_name" 
                           name="channel_name" 
                           value="<%= channel.getChannel_name() != null ? channel.getChannel_name() : "" %>"
                           placeholder="Enter your channel name" 
                           required>
                    <div class="form-text">Choose a unique name for your channel.</div>
                </div>
                
                <!-- Category Field -->
                <div class="mb-3">
                    <label for="category" class="form-label">Channel Category</label>
                    <select class="form-select" id="category" name="category" required>
                        <option value="" disabled>Select a category</option>
                        <% 
                            if (categories != null && !categories.isEmpty()) {
                                for (String[] categoryItem : categories) {
                                    String categoryId = categoryItem[0];
                                    String categoryName = categoryItem[1];
                                    boolean selected = categoryName.equals(channel.getCategory());
                        %>
                                <option value="<%= categoryName %>" <%= selected ? "selected" : "" %>>
                                    <%= categoryName %>
                                </option>
                        <%
                                }
                            } else {
                                // Fallback categories
                                String[] defaultCategories = {"Music", "Gaming", "Education", "Entertainment", "Sports", "Technology", "Travel", "Food", "Fashion", "Science", "Comedy", "Vlogs", "Tutorials", "News", "Other"};
                                for (String cat : defaultCategories) {
                                    boolean selected = cat.equals(channel.getCategory());
                        %>
                                <option value="<%= cat %>" <%= selected ? "selected" : "" %>>
                                    <%= cat %>
                                </option>
                        <%
                                }
                            }
                        %>
                    </select>
                </div>
                
                <!-- Channel Description Field -->
                <div class="mb-3">
                    <label for="channel_description" class="form-label">Channel Description</label>
                    <textarea class="form-control" 
                              id="channel_description" 
                              name="channel_description" 
                              rows="3"
                              placeholder="Tell viewers about your channel"><%= channel.getChannel_description() != null ? channel.getChannel_description() : "" %></textarea>
                    <div class="form-text">Optional. Describe what your channel is about.</div>
                </div>
                
                <!-- Profile Picture Update -->
                <div class="mb-3">
                    <label class="form-label">Update Profile Picture</label>
                    <div class="file-input-container" id="fileDropArea">
                        <i class="fas fa-cloud-upload-alt fa-1x text-muted mb-1"></i>
                        <p class="mb-1 small">Drag & drop a new profile picture here</p>
                        <p class="text-muted small mb-1">or</p>
                        <input type="file" 
                               class="form-control d-none" 
                               id="profile_picture" 
                               name="profile_picture" 
                               accept="image/*"
                               onchange="previewImage(this)">
                        <label for="profile_picture" class="btn btn-outline-primary btn-sm">
                            <i class="fas fa-folder-open me-1"></i>Choose File
                        </label>
                        <div class="form-text mt-1">Recommended: 800x800px, JPG/PNG (max 3MB)</div>
                        <img id="imagePreview" class="preview-image" alt="Preview">
                    </div>
                    
                    <!-- Remove Profile Picture Option -->
                    <% if (profileImageBase64 != null) { %>
                        <div class="form-check mt-1">
                            <input class="form-check-input" 
                                   type="checkbox" 
                                   id="remove_profile_picture" 
                                   name="remove_profile_picture">
                            <label class="form-check-label" for="remove_profile_picture" style="font-size: 0.9rem;">
                                Remove current profile picture
                            </label>
                        </div>
                    <% } %>
                </div>
                
                <!-- Form Actions -->
                <div class="d-grid gap-2 d-md-flex justify-content-md-between mt-3">
                    <a href="channelProfileServlet" class="btn btn-outline-secondary">
                        <i class="fas fa-times me-1"></i>Cancel
                    </a>
                    <button type="submit" class="btn btn-primary">
                        <i class="fas fa-save me-1"></i>Save Changes
                    </button>
                </div>
            </form>
            
            <!-- Delete Channel Section -->
            <div class="delete-section">
                <h6 class="text-danger mb-2">
                    <i class="fas fa-exclamation-triangle me-1"></i>Danger Zone
                </h6>
                <div class="alert alert-warning" style="padding: 0.75rem;">
                    <h6 class="alert-heading" style="font-size: 0.9rem;">
                        <i class="fas fa-exclamation-circle me-1"></i>Warning
                    </h6>
                    <p class="mb-1 small">Deleting your channel is permanent and cannot be undone. This will remove:</p>
                    <ul class="mb-1 small" style="padding-left: 1.2rem;">
                        <li>All your uploaded videos</li>
                        <li>All playlists and comments</li>
                        <li>All subscription data</li>
                        <li>Channel statistics and history</li>
                    </ul>
                    <p class="mb-0 small"><strong>This action cannot be reversed.</strong></p>
                </div>
                
                <!-- Delete Channel Form -->
                <form action="deleteChannelServlet" method="post" id="deleteForm">
                    <div class="form-check mb-2">
                        <input class="form-check-input" type="checkbox" id="confirmDelete" required style="margin-top: 0.2rem;">
                        <label class="form-check-label" for="confirmDelete" style="font-size: 0.9rem;">
                            I understand that deleting my channel is permanent and cannot be undone.
                        </label>
                    </div>
                    
                    <button type="button" class="btn btn-danger btn-sm" data-bs-toggle="modal" data-bs-target="#deleteModal">
                        <i class="fas fa-trash-alt me-1"></i>Delete Channel
                    </button>
                </form>
            </div>
        </div>
    </div>
    
    <!-- Delete Confirmation Modal -->
    <div class="modal fade" id="deleteModal" tabindex="-1" aria-labelledby="deleteModalLabel" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered">
            <div class="modal-content">
                <div class="modal-header bg-danger text-white py-2">
                    <h6 class="modal-title" id="deleteModalLabel">
                        <i class="fas fa-exclamation-triangle me-1"></i>Confirm Channel Deletion
                    </h6>
                    <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>
                <div class="modal-body py-2">
                    <p class="mb-1"><strong>Are you absolutely sure you want to delete your channel?</strong></p>
                    <p class="small mb-1">This action <strong class="text-danger">cannot be undone</strong>. All your videos, playlists, comments, and channel data will be permanently deleted.</p>
                    <p class="small mb-0">Your user account will remain, but you will need to create a new channel if you want to upload videos again.</p>
                </div>
                <div class="modal-footer py-2">
                    <button type="button" class="btn btn-secondary btn-sm" data-bs-dismiss="modal">
                        <i class="fas fa-times me-1"></i>Cancel
                    </button>
                    <button type="submit" form="deleteForm" class="btn btn-danger btn-sm">
                        <i class="fas fa-trash-alt me-1"></i>Yes, Delete My Channel
                    </button>
                </div>
            </div>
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
        const fileInput = document.getElementById('profile_picture');
        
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
        
        // Form validation for delete
        document.getElementById('deleteForm').addEventListener('submit', function(e) {
            const confirmCheckbox = document.getElementById('confirmDelete');
            if (!confirmCheckbox.checked) {
                e.preventDefault();
                alert('Please confirm that you understand the deletion is permanent.');
            }
        });
    </script>
</body>
</html>