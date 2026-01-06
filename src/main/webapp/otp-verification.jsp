<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Verify OTP - YouTube</title>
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
    
    .otp-container {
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
    
    .otp-input {
        letter-spacing: 15px;
        font-size: 1.8rem;
        font-weight: bold;
        text-align: center;
        padding: 15px;
    }
    
    .timer-container {
        background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
        color: white;
        padding: 10px;
        border-radius: 5px;
        margin-bottom: 20px;
        text-align: center;
        font-weight: bold;
    }
    
    .dev-note {
        background-color: #f8f9fa;
        border-left: 4px solid #28a745;
        padding: 10px;
        margin-top: 15px;
        font-size: 0.9rem;
    }
</style>
</head>
<body>
    <div class="otp-container">
        <!-- Logo -->
        <div class="logo">
            <i class="fab fa-youtube"></i> YouTube
        </div>
        
        <h2 class="text-center mb-4">Verify OTP</h2>
        
        <!-- Instructions -->
        <p class="text-muted text-center mb-3">
            Enter the 6-digit OTP sent to your email.
        </p>
        
        <!-- Timer -->
        <div id="timerContainer" class="timer-container">
            <i class="fas fa-clock me-2"></i>
            <span id="timerText">Time remaining: 2:00</span>
        </div>
        
        <!-- Development Note -->
        <div class="dev-note">
            <i class="fas fa-code me-2"></i>
            <strong>For Development:</strong> Check console or LATEST_OTP.txt file for OTP
        </div>
        
        <!-- Error Message -->
        <% String errorMessage = (String) request.getAttribute("errorMessage"); %>
        <% if (errorMessage != null) { %>
            <div class="alert alert-danger mt-3" role="alert">
                <i class="fas fa-exclamation-circle me-2"></i><%= errorMessage %>
            </div>
        <% } %>
        
        <!-- OTP Verification Form -->
        <form action="${pageContext.request.contextPath}/otpVerificationServlet" method="post" id="otpForm">
            <!-- OTP Field -->
            <div class="mb-4">
                <input type="text" 
                       class="form-control otp-input" 
                       id="otp" 
                       name="otp" 
                       placeholder="000000" 
                       maxlength="6"
                       pattern="\d{6}"
                       title="Enter 6-digit OTP"
                       required
                       autocomplete="off"
                       autofocus>
                <div class="form-text text-center mt-2">
                    <i class="fas fa-mobile-alt me-1"></i>Enter the 6-digit code
                </div>
            </div>
            
            <!-- Submit Button -->
            <button type="submit" class="btn btn-primary w-100 mb-3" id="submitBtn">
                <i class="fas fa-check-circle me-2"></i>Verify OTP
            </button>
            
            <!-- Back Link -->
            <div class="text-center">
                <a href="${pageContext.request.contextPath}/forgetPasswordServlet" class="text-decoration-none">
                    <i class="fas fa-arrow-left me-1"></i>Back to Email Entry
                </a>
            </div>
            
            <!-- Resend OTP Link -->
            <div class="text-center mt-2">
                <a href="#" onclick="resendOTP()" class="text-decoration-none">
                    <i class="fas fa-redo me-1"></i>Resend OTP
                </a>
            </div>
        </form>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/js/bootstrap.bundle.min.js"></script>
    <script>
        // Timer configuration (2 minutes = 120 seconds)
        let timeLeft = 120;
        let timerInterval;
        
        function startTimer() {
            const timerContainer = document.getElementById('timerContainer');
            const timerText = document.getElementById('timerText');
            const submitBtn = document.getElementById('submitBtn');
            const otpInput = document.getElementById('otp');
            
            timerInterval = setInterval(function() {
                const minutes = Math.floor(timeLeft / 60);
                const seconds = timeLeft % 60;
                
                timerText.textContent = `Time remaining: ${minutes}:${seconds.toString().padStart(2, '0')}`;
                
                // Update color based on time
                if (timeLeft < 30) {
                    timerContainer.style.background = 'linear-gradient(135deg, #f093fb 0%, #f5576c 100%)';
                } else if (timeLeft < 60) {
                    timerContainer.style.background = 'linear-gradient(135deg, #f6d365 0%, #fda085 100%)';
                }
                
                // Check if time is up
                if (timeLeft <= 0) {
                    clearInterval(timerInterval);
                    timerText.textContent = 'OTP Expired!';
                    submitBtn.disabled = true;
                    otpInput.disabled = true;
                    
                    setTimeout(function() {
                        alert('OTP has expired. Please request a new one.');
                        window.location.href = '${pageContext.request.contextPath}/forgetPasswordServlet';
                    }, 1000);
                }
                
                timeLeft--;
            }, 1000);
        }
        
        // Auto-format OTP input
        document.getElementById('otp').addEventListener('input', function(e) {
            this.value = this.value.replace(/[^0-9]/g, '');
            
            // Auto-submit when 6 digits entered
            if (this.value.length === 6) {
                document.getElementById('otpForm').submit();
            }
        });
        
        // Form validation
        document.getElementById('otpForm').addEventListener('submit', function(e) {
            const otp = document.getElementById('otp').value;
            
            if (!/^\d{6}$/.test(otp)) {
                e.preventDefault();
                alert('Please enter a valid 6-digit OTP.');
                return;
            }
            
            // Show loading
            const submitBtn = document.getElementById('submitBtn');
            submitBtn.innerHTML = '<i class="fas fa-spinner fa-spin me-2"></i>Verifying...';
            submitBtn.disabled = true;
        });
        
        function resendOTP() {
            if (confirm('Resend OTP to your email?')) {
                window.location.href = '${pageContext.request.contextPath}/forgetPasswordServlet';
            }
        }
        
        // Start timer when page loads
        window.addEventListener('load', function() {
            startTimer();
            
            // Auto-focus on OTP field
            document.getElementById('otp').focus();
        });
    </script>
</body>
</html>