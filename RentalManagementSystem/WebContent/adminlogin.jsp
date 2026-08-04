<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Admin Login | Rental Agreement System</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
        }
        
        body {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            min-height: 100vh;
            display: flex;
            justify-content: center;
            align-items: center;
            padding: 20px;
        }
        
        .login-container {
            width: 100%;
            max-width: 420px;
            background: white;
            border-radius: 20px;
            box-shadow: 0 20px 60px rgba(0, 0, 0, 0.3);
            overflow: hidden;
            animation: fadeIn 0.5s ease-out;
        }
        
        .admin-header {
            background: linear-gradient(135deg, #2c3e50 0%, #34495e 100%);
            color: white;
            padding: 40px 30px;
            text-align: center;
            position: relative;
            overflow: hidden;
        }
        
        .admin-header::before {
            content: '';
            position: absolute;
            top: -50%;
            left: -50%;
            width: 200%;
            height: 200%;
            background: radial-gradient(circle, rgba(255,255,255,0.1) 1px, transparent 1px);
            background-size: 20px 20px;
            animation: float 20s linear infinite;
        }
        
        .admin-icon {
            width: 80px;
            height: 80px;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            margin: 0 auto 20px;
            font-size: 32px;
            box-shadow: 0 10px 30px rgba(102, 126, 234, 0.4);
            position: relative;
            z-index: 1;
        }
        
        .admin-header h1 {
            font-size: 28px;
            margin-bottom: 10px;
            font-weight: 700;
            position: relative;
            z-index: 1;
        }
        
        .admin-header p {
            opacity: 0.9;
            font-size: 14px;
            position: relative;
            z-index: 1;
        }
        
        .login-form {
            padding: 40px 35px;
        }
        
        .form-group {
            margin-bottom: 25px;
        }
        
        .input-with-icon {
            position: relative;
        }
        
        .input-with-icon i {
            position: absolute;
            left: 15px;
            top: 50%;
            transform: translateY(-50%);
            color: #667eea;
            font-size: 18px;
        }
        
        .input-with-icon input {
            width: 100%;
            padding: 16px 20px 16px 50px;
            border: 2px solid #e2e8f0;
            border-radius: 12px;
            font-size: 15px;
            transition: all 0.3s;
            background: #f8fafc;
        }
        
        .input-with-icon input:focus {
            outline: none;
            border-color: #667eea;
            background: white;
            box-shadow: 0 0 0 3px rgba(102, 126, 234, 0.1);
        }
        
        .input-label {
            display: block;
            margin-bottom: 8px;
            color: #2d3748;
            font-weight: 600;
            font-size: 14px;
            display: flex;
            align-items: center;
            gap: 8px;
        }
        
        .input-label i {
            color: #667eea;
            font-size: 14px;
        }
        
        .login-btn {
            background: linear-gradient(to right, #2c3e50, #34495e);
            color: white;
            border: none;
            padding: 18px;
            width: 100%;
            border-radius: 12px;
            font-size: 16px;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.3s;
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 10px;
            margin-top: 10px;
            box-shadow: 0 4px 15px rgba(44, 62, 80, 0.2);
        }
        
        .login-btn:hover {
            background: linear-gradient(to right, #34495e, #2c3e50);
            transform: translateY(-2px);
            box-shadow: 0 6px 20px rgba(44, 62, 80, 0.3);
        }
        
        .login-btn:active {
            transform: translateY(0);
        }
        
        .security-note {
            background: #f0f7ff;
            border-left: 4px solid #667eea;
            padding: 15px;
            border-radius: 8px;
            margin-top: 25px;
            display: flex;
            align-items: center;
            gap: 12px;
            font-size: 14px;
            color: #4a5568;
        }
        
        .security-note i {
            color: #667eea;
            font-size: 18px;
        }
        
        .system-info {
            display: flex;
            justify-content: space-between;
            align-items: center;
            padding: 20px 35px;
            background: #f8fafc;
            border-top: 1px solid #e2e8f0;
            font-size: 13px;
            color: #718096;
        }
        
        .system-status {
            display: flex;
            align-items: center;
            gap: 8px;
        }
        
        .status-indicator {
            width: 8px;
            height: 8px;
            background: #48bb78;
            border-radius: 50%;
            animation: pulse 2s infinite;
        }
        
        .forgot-link {
            text-align: center;
            margin-top: 20px;
        }
        
        .forgot-link a {
            color: #667eea;
            text-decoration: none;
            font-size: 14px;
            font-weight: 500;
            transition: color 0.3s;
        }
        
        .forgot-link a:hover {
            color: #764ba2;
            text-decoration: underline;
        }
        
        @keyframes fadeIn {
            from {
                opacity: 0;
                transform: translateY(20px);
            }
            to {
                opacity: 1;
                transform: translateY(0);
            }
        }
        
        @keyframes float {
            0% {
                transform: rotate(0deg);
            }
            100% {
                transform: rotate(360deg);
            }
        }
        
        @keyframes pulse {
            0% {
                opacity: 1;
            }
            50% {
                opacity: 0.5;
            }
            100% {
                opacity: 1;
            }
        }
        
        @media (max-width: 480px) {
            .login-container {
                max-width: 100%;
            }
            
            .admin-header {
                padding: 30px 20px;
            }
            
            .login-form {
                padding: 30px 25px;
            }
            
            .system-info {
                padding: 15px 25px;
                flex-direction: column;
                gap: 10px;
                text-align: center;
            }
        }
        
        .language-selector {
            position: absolute;
            top: 20px;
            right: 20px;
            z-index: 2;
        }
        
        .language-selector select {
            background: rgba(255, 255, 255, 0.1);
            border: 1px solid rgba(255, 255, 255, 0.2);
            color: white;
            padding: 8px 12px;
            border-radius: 6px;
            font-size: 13px;
            cursor: pointer;
            backdrop-filter: blur(10px);
        }
        
        .language-selector select option {
            background: #2c3e50;
            color: white;
        }
        
        .time-display {
            position: absolute;
            top: 20px;
            left: 20px;
            font-size: 12px;
            opacity: 0.9;
            z-index: 2;
        }
        
        /* Error message styling */
        .error-message {
            background: #fed7d7;
            color: #9b2c2c;
            padding: 12px;
            border-radius: 8px;
            margin-bottom: 20px;
            border-left: 4px solid #e53e3e;
            display: none;
            align-items: center;
            gap: 10px;
            font-size: 14px;
        }
    </style>
</head>
<body>
    <div class="login-container">
        <!-- Admin Header -->
        <div class="admin-header">
            <div class="time-display" id="currentTime"></div>
            
         
            
            <div class="admin-icon">
                <i class="fas fa-user-shield"></i>
            </div>
            <h1>Admin Portal</h1>
            <p>Secure access to system administration</p>
        </div>
        
        <!-- Login Form -->
        <div class="login-form">
            <!-- Error Message (hidden by default) -->
            <div class="error-message" id="errorMessage">
                <i class="fas fa-exclamation-triangle"></i>
                <span id="errorText">Invalid credentials</span>
            </div>
            
            <form action="AdminLoginServlet" method="post" id="adminLoginForm">
                <div class="form-group">
                    <label class="input-label">
                        <i class="fas fa-envelope"></i> Admin Email
                    </label>
                    <div class="input-with-icon">
                        <i class="fas fa-envelope"></i>
                        <input type="text" id="email" name="email" required placeholder="admin@example.com">
                    </div>
                </div>
                
                <div class="form-group">
                    <label class="input-label">
                        <i class="fas fa-key"></i> Password
                    </label>
                    <div class="input-with-icon">
                        <i class="fas fa-lock"></i>
                        <input type="password" id="password" name="password" required placeholder="Enter your password">
                    </div>
                </div>
                
                
                
                <button type="submit" class="login-btn">
                    <i class="fas fa-sign-in-alt"></i> Login to Admin Panel
                </button>
            </form>
            
            <div class="security-note">
                <i class="fas fa-shield-alt"></i>
                <div>
                    <strong>Security Notice:</strong> This portal is restricted to authorized personnel only. 
                    All activities are monitored and logged.
                </div>
            </div>
        </div>
        
        <!-- System Info Footer -->
        <div class="system-info">
            <div class="system-status">
                <div class="status-indicator"></div>
                <span>System: <strong>Online</strong></span>
            </div>
            <div>v2.5.1  © 2023 Rental System</div>
        </div>
    </div>

    <script>
        document.addEventListener('DOMContentLoaded', function() {
            const loginForm = document.getElementById('adminLoginForm');
            const emailInput = document.getElementById('email');
            const passwordInput = document.getElementById('password');
            const errorMessage = document.getElementById('errorMessage');
            const errorText = document.getElementById('errorText');
            const forgotPasswordLink = document.getElementById('forgotPassword');
            const currentTimeElement = document.getElementById('currentTime');
            
            // Update current time
            function updateTime() {
                const now = new Date();
                const timeString = now.toLocaleTimeString('en-US', {
                    hour12: true,
                    hour: '2-digit',
                    minute: '2-digit'
                });
                const dateString = now.toLocaleDateString('en-US', {
                    weekday: 'short',
                    month: 'short',
                    day: 'numeric'
                });
                currentTimeElement.textContent = `${dateString} • ${timeString}`;
            }
            
            // Update time immediately and every minute
            updateTime();
            setInterval(updateTime, 60000);
            
            // Check for error parameters in URL (for redirects from servlet)
            const urlParams = new URLSearchParams(window.location.search);
            if (urlParams.has('error')) {
                errorMessage.style.display = 'flex';
                if (urlParams.get('error') === 'invalid') {
                    errorText.textContent = 'Invalid email or password. Please try again.';
                } else if (urlParams.get('error') === 'session_expired') {
                    errorText.textContent = 'Your session has expired. Please login again.';
                }
            }
            
            // Add focus effects
            const inputs = document.querySelectorAll('input');
            inputs.forEach(input => {
                input.addEventListener('focus', function() {
                    this.parentElement.style.transform = 'scale(1.02)';
                });
                
                input.addEventListener('blur', function() {
                    this.parentElement.style.transform = 'scale(1)';
                });
            });
            
            // Form validation before submission
            loginForm.addEventListener('submit', function(e) {
                // Basic validation
                const email = emailInput.value.trim();
                const password = passwordInput.value;
                
                // Hide previous error
                errorMessage.style.display = 'none';
                
                if (!email || !password) {
                    e.preventDefault();
                    errorText.textContent = 'Please fill in both email and password fields.';
                    errorMessage.style.display = 'flex';
                    return;
                }
                
                // Email format validation
                const emailPattern = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
                if (!emailPattern.test(email)) {
                    e.preventDefault();
                    errorText.textContent = 'Please enter a valid email address.';
                    errorMessage.style.display = 'flex';
                    emailInput.focus();
                    return;
                }
                
                // Show loading state
                const submitBtn = document.querySelector('.login-btn');
                const originalText = submitBtn.innerHTML;
                submitBtn.innerHTML = '<i class="fas fa-spinner fa-spin"></i> Authenticating...';
                submitBtn.disabled = true;
                
                // The form will submit to AdminLoginServlet
                // In a real scenario, we might add a slight delay to show loading
                setTimeout(() => {
                    // This is just to show the loading state
                    // The actual form submission happens normally
                }, 1000);
            });
            
            // Forgot password functionality
            forgotPasswordLink.addEventListener('click', function(e) {
                e.preventDefault();
                const email = prompt('Please enter your admin email to reset password:');
                if (email) {
                    // Simple validation
                    const emailPattern = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
                    if (emailPattern.test(email)) {
                        alert('Password reset instructions have been sent to ' + email + '.\n\nPlease check your email and follow the instructions to reset your password.');
                    } else {
                        alert('Please enter a valid email address.');
                    }
                }
            });
            
            // Language selector functionality
            const languageSelect = document.getElementById('languageSelect');
            languageSelect.addEventListener('change', function() {
                // In a real application, this would change the language
                const selectedLang = this.value;
                const languages = {
                    'en': 'Language changed to English',
                    'es': 'Idioma cambiado a Español',
                    'fr': 'Langue changée en Français',
                    'de': 'Sprache zu Deutsch geändert'
                };
                
                // Show a brief notification
                const notification = document.createElement('div');
                notification.style.cssText = `
                    position: fixed;
                    top: 20px;
                    right: 20px;
                    background: #48bb78;
                    color: white;
                    padding: 12px 20px;
                    border-radius: 8px;
                    box-shadow: 0 4px 12px rgba(0,0,0,0.15);
                    z-index: 1000;
                    animation: slideIn 0.3s ease;
                `;
                notification.innerHTML = `<i class="fas fa-check-circle"></i> ${languages[selectedLang]}`;
                
                document.body.appendChild(notification);
                
                setTimeout(() => {
                    notification.style.animation = 'slideOut 0.3s ease';
                    setTimeout(() => {
                        document.body.removeChild(notification);
                    }, 300);
                }, 3000);
            });
            
            // Add CSS for animations
            const style = document.createElement('style');
            style.textContent = `
                @keyframes slideIn {
                    from {
                        transform: translateX(100%);
                        opacity: 0;
                    }
                    to {
                        transform: translateX(0);
                        opacity: 1;
                    }
                }
                @keyframes slideOut {
                    from {
                        transform: translateX(0);
                        opacity: 1;
                    }
                    to {
                        transform: translateX(100%);
                        opacity: 0;
                    }
                }
            `;
            document.head.appendChild(style);
            
            // Demo: Simulate a session expiration warning
            setTimeout(() => {
                // Check if user has been inactive on the page for 5 minutes
                let inactivityTimer;
                
                function resetTimer() {
                    clearTimeout(inactivityTimer);
                    inactivityTimer = setTimeout(() => {
                        if (!document.hidden) {
                            // Show session warning
                            const warning = document.createElement('div');
                            warning.style.cssText = `
                                position: fixed;
                                bottom: 20px;
                                left: 50%;
                                transform: translateX(-50%);
                                background: #f6ad55;
                                color: #744210;
                                padding: 15px 25px;
                                border-radius: 10px;
                                box-shadow: 0 4px 20px rgba(0,0,0,0.2);
                                z-index: 1000;
                                display: flex;
                                align-items: center;
                                gap: 10px;
                                animation: fadeInUp 0.5s ease;
                            `;
                            warning.innerHTML = `
                                <i class="fas fa-clock"></i>
                                <span>Your session will expire due to inactivity. Please login again to continue.</span>
                            `;
                            document.body.appendChild(warning);
                            
                            setTimeout(() => {
                                warning.style.animation = 'fadeOutDown 0.5s ease';
                                setTimeout(() => {
                                    document.body.removeChild(warning);
                                }, 500);
                            }, 5000);
                        }
                    }, 300000); // 5 minutes
                }
                
                // Reset timer on user activity
                ['mousedown', 'mousemove', 'keydown', 'scroll', 'touchstart'].forEach(event => {
                    document.addEventListener(event, resetTimer);
                });
                
                resetTimer();
            }, 1000);
        });
    </script>
</body>
</html>