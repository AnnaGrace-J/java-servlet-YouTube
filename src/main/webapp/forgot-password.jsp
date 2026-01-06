<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Forgot Password - YouTube</title>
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
    
    .forgot-container {
        background-color: white;
        padding: 2rem;
        border-radius: 8px;
        box-shadow: 0 2px 10px rgba(0,0,0,0.1);
        width: 100%;
        max-width: 400px;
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
</style>
</head>
<body>
    <div class="forgot-container">
        <!-- Logo -->
        <div class="logo">
            <i class="fab fa-youtube"></i> YouTube
        </div>
        
        <h2 class="text-center mb-4">Forgot Password</h2>
        
        <!-- Instructions -->
        <p class="text-muted text-center mb-4">
            Enter your email address and we'll send you an OTP to reset your password.
        </p>
        
        <!-- Error Message -->
        <% String errorMessage = (String) request.getAttribute("errorMessage"); %>
        <% if (errorMessage != null) { %>
            <div class="alert alert-danger" role="alert">
                <%= errorMessage %>
            </div>
        <% } %>
        
        <!-- Success Message -->
        <% String successMessage = (String) request.getAttribute("successMessage"); %>
        <% if (successMessage != null) { %>
            <div class="alert alert-success" role="alert">
                <%= successMessage %>
            </div>
        <% } %>
        
        <!-- Forgot Password Form -->
        <form action="${pageContext.request.contextPath}/forgetPasswordServlet" method="post">
            <!-- Email Field -->
            <div class="mb-4">
                <label for="email" class="form-label">Email Address</label>
                <input type="email" 
                       class="form-control" 
                       id="email" 
                       name="email" 
                       placeholder="Enter your registered email" 
                       required>
            </div>
            
            <!-- Submit Button -->
            <button type="submit" class="btn btn-primary w-100 mb-3">
                <i class="fas fa-paper-plane me-2"></i>Send OTP
            </button>
            
            <!-- Back to Sign In -->
            <div class="text-center">
                <a href="${pageContext.request.contextPath}/signInServlet" class="text-decoration-none">
                    <i class="fas fa-arrow-left me-1"></i>Back to Sign In
                </a>
            </div>
        </form>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/js/bootstrap.bundle.min.js"></script>
    <!-- Add this script to validate email in real-time -->
<script>
document.getElementById('email').addEventListener('blur', function() {
    const email = this.value.trim();
    const emailRegex = /^[A-Za-z0-9+_.-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$/;
    
    if (email && !emailRegex.test(email)) {
        this.classList.add('is-invalid');
        const feedback = document.getElementById('emailFeedback') || 
                         createFeedbackElement(this);
        feedback.textContent = 'Please enter a valid email address';
        feedback.className = 'invalid-feedback';
    } else {
        this.classList.remove('is-invalid');
        this.classList.add('is-valid');
    }
});

function createFeedbackElement(input) {
    const feedback = document.createElement('div');
    feedback.id = 'emailFeedback';
    input.parentNode.appendChild(feedback);
    return feedback;
}
</script>
</body>
</html>