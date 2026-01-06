<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
    <%@ page import="java.util.List" %>
<%@ page import="java.util.ArrayList" %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Create Channel - YouTube</title>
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
        height: 100vh;
        display: flex;
        align-items: center;
        justify-content: center;
    }
    
    .channel-container {
        background-color: white;
        padding: 2rem;
        border-radius: 8px;
        box-shadow: 0 2px 10px rgba(0,0,0,0.1);
        width: 100%;
        max-width: 500px;
    }
    
    .logo {
        color: var(--yt-red);
        font-size: 2rem;
        font-weight: bold;
        text-align: center;
        margin-bottom: 1.5rem;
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
    
    .form-label {
        font-weight: 500;
    }
    
    .file-input-container {
        border: 2px dashed #ddd;
        border-radius: 8px;
        padding: 2rem;
        text-align: center;
        cursor: pointer;
        transition: border-color 0.3s;
    }
    
    .file-input-container:hover {
        border-color: var(--yt-red);
    }
    
    .file-input-container.dragover {
        border-color: var(--yt-red);
        background-color: rgba(255, 0, 0, 0.05);
    }
    
    .preview-image {
        max-width: 150px;
        max-height: 150px;
        border-radius: 50%;
        object-fit: cover;
        margin-top: 1rem;
        display: none;
    }
</style>
</head>
<body>
    <div class="channel-container">
        <!-- Logo -->
        <div class="logo">
            <i class="fab fa-youtube"></i> YouTube
        </div>
        
        <h2 class="text-center mb-4">Create Your Channel</h2>
        
        <!-- Error Message -->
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
        
        <!-- Channel Creation Form -->
        <form action="channelServlet" method="post" enctype="multipart/form-data">
            <!-- Channel Name Field -->
            <div class="mb-4">
                <label for="channel_name" class="form-label">Channel Name</label>
                <input type="text" 
                       class="form-control" 
                       id="channel_name" 
                       name="channel_name" 
                       placeholder="Enter your channel name" 
                       required>
                <div class="form-text">Choose a unique name for your channel.</div>
            </div>
            
            <!-- Category Field -->
            <!-- Category Field -->
<div class="mb-4">
    <label for="category" class="form-label">Channel Category</label>
    <select class="form-select" id="category" name="category" required>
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
                        <option value="<%= categoryName %>"><%= categoryName %></option>
        <%
                    }
                } else {
                    // Default categories if database is empty
                    String[] defaultCategories = {"Music", "Gaming", "Education", "Entertainment", "Sports", "Technology", "Travel", "Food", "Fashion", "Science", "Comedy", "Vlogs", "Tutorials", "News", "Other"};
                    for (String cat : defaultCategories) {
        %>
                        <option value="<%= cat %>"><%= cat %></option>
        <%
                    }
                }
            } catch (Exception e) {
                System.out.println("Error loading categories: " + e.getMessage());
                // Fallback to default categories
                String[] defaultCategories = {"Music", "Gaming", "Education", "Entertainment", "Sports", "Technology", "Travel", "Food", "Fashion", "Science", "Comedy", "Vlogs", "Tutorials", "News", "Other"};
                for (String cat : defaultCategories) {
        %>
                    <option value="<%= cat %>"><%= cat %></option>
        <%
                }
            }
        %>
    </select>
</div>
            <!-- Profile Picture Field -->
            <div class="mb-4">
                <label class="form-label">Profile Picture</label>
                <div class="file-input-container" id="fileDropArea">
                    <i class="fas fa-cloud-upload-alt fa-3x text-muted mb-3"></i>
                    <p class="mb-2">Drag & drop your profile picture here</p>
                    <p class="text-muted small mb-3">or</p>
                    <input type="file" 
                           class="form-control d-none" 
                           id="profile_picture" 
                           name="profile_picture" 
                           accept="image/*"
                           onchange="previewImage(this)">
                    <label for="profile_picture" class="btn btn-outline-primary">
                        <i class="fas fa-folder-open me-2"></i>Choose File
                    </label>
                    <div class="form-text">Recommended: 800 x 800 pixels, JPG or PNG</div>
                    <img id="imagePreview" class="preview-image" alt="Preview">
                </div>
            </div>
            
            <!-- Submit Button -->
            <div class="d-grid gap-2">
                <button type="submit" class="btn btn-primary">
                    <i class="fas fa-play-circle me-2"></i>Create Channel
                </button>
              <a href="${pageContext.request.contextPath}/userMainServlet" class="btn btn-outline-secondary">
                    Cancel
                </a>
            </div>
        </form>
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
        const fileInput = document.getElementById('profilePicture');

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