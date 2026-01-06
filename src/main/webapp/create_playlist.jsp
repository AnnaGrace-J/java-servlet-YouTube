<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Create Playlist - YouTube</title>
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
            color: var(--yt-red);
            font-size: 2rem;
            font-weight: bold;
            text-align: center;
            margin-bottom: 1.5rem;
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
            
            <h2 class="text-center mb-4">Create New Playlist</h2>
            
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
            
            <!-- Create Playlist Form -->
            <form action="createPlaylistServlet" method="post">
                <!-- Title Field -->
                <div class="mb-4">
                    <label for="title" class="form-label">Playlist Title</label>
                    <input type="text" 
                           class="form-control" 
                           id="title" 
                           name="title" 
                           placeholder="Enter playlist title" 
                           required>
                    <div class="form-text">Give your playlist a descriptive title.</div>
                </div>
                
                <!-- Description Field -->
                <div class="mb-4">
                    <label for="description" class="form-label">Description (Optional)</label>
                    <textarea class="form-control" 
                              id="description" 
                              name="description" 
                              rows="3"
                              placeholder="Describe your playlist"></textarea>
                    <div class="form-text">What is this playlist about?</div>
                </div>
                
                <!-- Privacy Settings -->
                <div class="mb-4">
                    <label class="form-label">Privacy</label>
                    <div class="form-check mb-2">
                        <input class="form-check-input" 
                               type="radio" 
                               name="is_public" 
                               id="public" 
                               value="1" 
                               checked>
                        <label class="form-check-label" for="public">
                            <i class="fas fa-globe me-1"></i> Public - Anyone can view this playlist
                        </label>
                    </div>
                    <div class="form-check">
                        <input class="form-check-input" 
                               type="radio" 
                               name="is_public" 
                               id="private" 
                               value="0">
                        <label class="form-check-label" for="private">
                            <i class="fas fa-lock me-1"></i> Private - Only you can view this playlist
                        </label>
                    </div>
                </div>
                
                <!-- Form Actions -->
                <div class="d-grid gap-2 d-md-flex justify-content-md-between">
                    <a href="${pageContext.request.contextPath}/channelProfileServlet" class="btn btn-outline-secondary">
                        <i class="fas fa-times me-2"></i>Cancel
                    </a>
                    <button type="submit" class="btn btn-primary">
                        <i class="fas fa-plus-circle me-2"></i>Create Playlist
                    </button>
                </div>
            </form>
        </div>
    </div>
    
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>