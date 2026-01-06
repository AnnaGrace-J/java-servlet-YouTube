<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Reset Password - YouTube</title>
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
    
    .reset-container {
        background-color: white;
        padding: 2rem;
        border-radius: 8px;
        box-shadow: 0 2px 10px rgba(0,0,0,0.1);
        width: 100%;
        max-width: 450px;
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
    
    .btn-primary:disabled {
        background-color: #cccccc;
        border-color: #cccccc;
    }
    
    .form-label {
        font-weight: 500;
    }
    
    .password-toggle {
        position: absolute;
        right: 10px;
        top: 50%;
        transform: translateY(-50%);
        background: none;
        border: none;
        color: #6c757d;
        cursor: pointer;
        z-index: 10;
    }
    
    .password-input-group {
        position: relative;
    }
    
    .otp-input {
        letter-spacing: 15px;
        font-size: 1.5rem;
        font-weight: bold;
        text-align: center;
        padding: 10px 5px;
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
    
    .timer-expired {
        background: linear-gradient(135deg, #f093fb 0%, #f5576c 100%);
    }
    
    .progress {
        height: 8px;
        margin-top: 5px;
    }
    
    .password-rules {
        font-size: 0.85rem;
        color: #666;
        margin-top: 5px;
    }
    
    .rule-valid {
        color: #28a745;
    }
    
    .rule-invalid {
        color: #dc3545;
    }
</style>
</head>
<body>
    <div class="reset-container">
        <!-- Logo -->
        <div class="logo">
            <i class="fab fa-youtube"></i> YouTube
        </div>
        
        <h2 class="text-center mb-4">Reset Password</h2>
        
        <!-- Instructions -->
        <p class="text-muted text-center mb-3">
            Enter the 6-digit OTP sent to your email and create a new password.
        </p>
        
        <!-- Timer Display -->
        <div id="timerContainer" class="timer-container">
            <i class="fas fa-clock me-2"></i>
            <span id="timerText">Time remaining: 2:00</span>
        </div>
        
        <!-- Error Message -->
        <% String errorMessage = (String) request.getAttribute("errorMessage"); %>
        <% if (errorMessage != null) { %>
            <div class="alert alert-danger" role="alert">
                <i class="fas fa-exclamation-circle me-2"></i><%= errorMessage %>
            </div>
        <% } %>
        
        <!-- Success Message -->
        <% String successMessage = (String) request.getAttribute("successMessage"); %>
        <% if (successMessage != null) { %>
            <div class="alert alert-success" role="alert">
                <i class="fas fa-check-circle me-2"></i><%= successMessage %>
            </div>
        <% } %>
        
        <!-- Time Remaining from Server -->
        <% String timeRemaining = (String) request.getAttribute("timeRemaining"); %>
        <% if (timeRemaining != null) { %>
            <div class="alert alert-info" role="alert">
                <i class="fas fa-clock me-2"></i><%= timeRemaining %>
            </div>
        <% } %>
        
        <!-- Reset Password Form -->
        <form action="${pageContext.request.contextPath}/resetPasswordServlet" method="post" id="resetForm">
            <!-- OTP Field -->
            <div class="mb-4">
                <label for="otp" class="form-label">6-Digit OTP</label>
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
                <div class="form-text">
                    <i class="fas fa-envelope me-1"></i>Check your email for the OTP
                </div>
            </div>
            
            <!-- New Password Field -->
            <div class="mb-4">
                <label for="newPassword" class="form-label">New Password</label>
                <div class="password-input-group">
                    <input type="password" 
                           class="form-control" 
                           id="newPassword" 
                           name="newPassword" 
                           placeholder="Enter new password" 
                           required
                           minlength="6"
                           maxlength="24">
                    <button type="button" class="password-toggle" onclick="togglePassword('newPassword')">
                        <i class="fas fa-eye"></i>
                    </button>
                </div>
                
                <!-- Password Strength Meter -->
                <div class="progress mt-2" id="passwordStrength" style="display: none;">
                    <div class="progress-bar" role="progressbar" style="width: 0%"></div>
                </div>
                
                <!-- Password Rules -->
                <div class="password-rules mt-2">
                    <div id="ruleLength" class="rule-invalid">
                        <i class="fas fa-circle me-1" style="font-size: 0.5rem;"></i>6-24 characters
                    </div>
                    <div id="ruleUppercase" class="rule-invalid">
                        <i class="fas fa-circle me-1" style="font-size: 0.5rem;"></i>One uppercase letter
                    </div>
                    <div id="ruleLowercase" class="rule-invalid">
                        <i class="fas fa-circle me-1" style="font-size: 0.5rem;"></i>One lowercase letter
                    </div>
                    <div id="ruleDigit" class="rule-invalid">
                        <i class="fas fa-circle me-1" style="font-size: 0.5rem;"></i>One digit
                    </div>
                    <div id="ruleSpecial" class="rule-invalid">
                        <i class="fas fa-circle me-1" style="font-size: 0.5rem;"></i>One special character
                    </div>
                </div>
            </div>
            
            <!-- Confirm Password Field -->
            <div class="mb-4">
                <label for="confirmPassword" class="form-label">Confirm New Password</label>
                <div class="password-input-group">
                    <input type="password" 
                           class="form-control" 
                           id="confirmPassword" 
                           name="confirmPassword" 
                           placeholder="Confirm new password" 
                           required
                           minlength="6"
                           maxlength="24">
                    <button type="button" class="password-toggle" onclick="togglePassword('confirmPassword')">
                        <i class="fas fa-eye"></i>
                    </button>
                </div>
                <div id="passwordMatch" class="form-text mt-1"></div>
            </div>
            
            <!-- Submit Button -->
            <button type="submit" class="btn btn-primary w-100 mb-3" id="submitBtn">
                <i class="fas fa-key me-2"></i>Reset Password
            </button>
            
            <!-- Back to Forgot Password -->
            <div class="text-center">
                <a href="${pageContext.request.contextPath}/forgetPasswordServlet" class="text-decoration-none">
                    <i class="fas fa-arrow-left me-1"></i>Back to Forgot Password
                </a>
            </div>
        </form>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/js/bootstrap.bundle.min.js"></script>
    <script>
        // Timer configuration (2 minutes = 120 seconds)
        let timeLeft = 120; // 2 minutes in seconds
        let timerInterval;
        
        // Start the countdown timer
        function startTimer() {
            const timerContainer = document.getElementById('timerContainer');
            const timerText = document.getElementById('timerText');
            const submitBtn = document.getElementById('submitBtn');
            const otpInput = document.getElementById('otp');
            
            timerInterval = setInterval(function() {
                const minutes = Math.floor(timeLeft / 60);
                const seconds = timeLeft % 60;
                
                // Format time display
                timerText.textContent = `Time remaining: ${minutes}:${seconds.toString().padStart(2, '0')}`;
                
                // Update progress color
                const progressPercent = (timeLeft / 120) * 100;
                
                // Change color based on time left
                if (timeLeft < 30) {
                    timerContainer.classList.add('timer-expired');
                    timerContainer.style.background = 'linear-gradient(135deg, #f093fb 0%, #f5576c 100%)';
                } else if (timeLeft < 60) {
                    timerContainer.style.background = 'linear-gradient(135deg, #f6d365 0%, #fda085 100%)';
                }
                
                // Check if time is up
                if (timeLeft <= 0) {
                    clearInterval(timerInterval);
                    timerText.textContent = 'OTP Expired!';
                    timerContainer.classList.add('timer-expired');
                    submitBtn.disabled = true;
                    otpInput.disabled = true;
                    otpInput.placeholder = 'OTP expired';
                    
                    // Show alert and redirect after 3 seconds
                    setTimeout(function() {
                        alert('OTP has expired. Please request a new one.');
                        window.location.href = '${pageContext.request.contextPath}/forgetPasswordServlet';
                    }, 1000);
                }
                
                timeLeft--;
            }, 1000);
        }
        
        // Password toggle function
        function togglePassword(fieldId) {
            const passwordField = document.getElementById(fieldId);
            const toggleButton = passwordField.nextElementSibling;
            const icon = toggleButton.querySelector('i');
            
            if (passwordField.type === 'password') {
                passwordField.type = 'text';
                icon.classList.remove('fa-eye');
                icon.classList.add('fa-eye-slash');
            } else {
                passwordField.type = 'password';
                icon.classList.remove('fa-eye-slash');
                icon.classList.add('fa-eye');
            }
        }
        
        // Check password strength
        function checkPasswordStrength(password) {
            let strength = 0;
            const rules = {
                length: password.length >= 6 && password.length <= 24,
                uppercase: /[A-Z]/.test(password),
                lowercase: /[a-z]/.test(password),
                digit: /[0-9]/.test(password),
                special: /[^A-Za-z0-9]/.test(password)
            };
            
            // Count valid rules
            Object.values(rules).forEach(rule => {
                if (rule) strength++;
            });
            
            return { strength, rules };
        }
        
        // Update password rules display
        function updatePasswordRules(rules) {
            const ruleElements = {
                length: document.getElementById('ruleLength'),
                uppercase: document.getElementById('ruleUppercase'),
                lowercase: document.getElementById('ruleLowercase'),
                digit: document.getElementById('ruleDigit'),
                special: document.getElementById('ruleSpecial')
            };
            
            for (const [rule, element] of Object.entries(ruleElements)) {
                if (rules[rule]) {
                    element.classList.remove('rule-invalid');
                    element.classList.add('rule-valid');
                } else {
                    element.classList.remove('rule-valid');
                    element.classList.add('rule-invalid');
                }
            }
        }
        
        // Update password strength meter
        function updateStrengthMeter(strength) {
            const meter = document.getElementById('passwordStrength');
            const bar = meter.querySelector('.progress-bar');
            const width = strength * 20; // 5 rules = 20% each
            
            // Show meter when password is being typed
            if (strength > 0) {
                meter.style.display = 'block';
            } else {
                meter.style.display = 'none';
            }
            
            // Set color based on strength
            let colorClass = 'bg-danger';
            if (strength >= 4) colorClass = 'bg-success';
            else if (strength >= 3) colorClass = 'bg-info';
            else if (strength >= 2) colorClass = 'bg-warning';
            
            bar.style.width = width + '%';
            bar.className = 'progress-bar ' + colorClass;
        }
        
        // Check if passwords match
        function checkPasswordMatch() {
            const password = document.getElementById('newPassword').value;
            const confirm = document.getElementById('confirmPassword').value;
            const matchElement = document.getElementById('passwordMatch');
            
            if (confirm.length === 0) {
                matchElement.textContent = '';
                matchElement.className = 'form-text mt-1';
                return false;
            }
            
            if (password === confirm) {
                matchElement.innerHTML = '<i class="fas fa-check text-success me-1"></i>Passwords match';
                matchElement.className = 'form-text mt-1 text-success';
                return true;
            } else {
                matchElement.innerHTML = '<i class="fas fa-times text-danger me-1"></i>Passwords do not match';
                matchElement.className = 'form-text mt-1 text-danger';
                return false;
            }
        }
        
        // Auto-advance OTP input
        document.getElementById('otp').addEventListener('input', function(e) {
            // Only allow numbers
            this.value = this.value.replace(/[^0-9]/g, '');
            
            // Auto-advance to password field when 6 digits entered
            if (this.value.length === 6) {
                document.getElementById('newPassword').focus();
            }
        });
        
        // Password validation on input
        document.getElementById('newPassword').addEventListener('input', function() {
            const password = this.value;
            const { strength, rules } = checkPasswordStrength(password);
            
            updatePasswordRules(rules);
            updateStrengthMeter(strength);
            checkPasswordMatch();
        });
        
        // Confirm password validation
        document.getElementById('confirmPassword').addEventListener('input', checkPasswordMatch);
        
        // Form validation before submission
        document.getElementById('resetForm').addEventListener('submit', function(e) {
            const otp = document.getElementById('otp').value;
            const password = document.getElementById('newPassword').value;
            const confirm = document.getElementById('confirmPassword').value;
            const { strength } = checkPasswordStrength(password);
            
            // Check OTP format
            if (!/^\d{6}$/.test(otp)) {
                e.preventDefault();
                alert('Please enter a valid 6-digit OTP.');
                document.getElementById('otp').focus();
                return;
            }
            
            // Check password strength
            if (strength < 5) {
                e.preventDefault();
                alert('Please ensure your password meets all requirements.');
                return;
            }
            
            // Check password match
            if (password !== confirm) {
                e.preventDefault();
                alert('Passwords do not match. Please confirm your password.');
                return;
            }
            
            // Check if timer expired
            if (timeLeft <= 0) {
                e.preventDefault();
                alert('OTP has expired. Please request a new one.');
                window.location.href = '${pageContext.request.contextPath}/forgetPasswordServlet';
                return;
            }
            
            // If all validations pass, show loading
            const submitBtn = document.getElementById('submitBtn');
            submitBtn.innerHTML = '<i class="fas fa-spinner fa-spin me-2"></i>Processing...';
            submitBtn.disabled = true;
        });
        
        // Start timer when page loads
        window.addEventListener('load', function() {
            startTimer();
            
            // Auto-refresh page when timer reaches 0
            setTimeout(function() {
                if (timeLeft <= 0) {
                    window.location.reload();
                }
            }, 125000); // 2 minutes 5 seconds
            
            // Focus on OTP field
            document.getElementById('otp').focus();
        });
        
        // Prevent form resubmission on page refresh
        if (window.history.replaceState) {
            window.history.replaceState(null, null, window.location.href);
        }
    </script>
</body>
</html>