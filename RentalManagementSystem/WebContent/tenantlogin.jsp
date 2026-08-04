<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Tenant Login | Property Management</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
        }
        
        body {
            background-color: #f5f7fa;
            display: flex;
            justify-content: center;
            align-items: center;
            min-height: 100vh;
            padding: 20px;
        }
        
        .login-container {
            display: flex;
            width: 100%;
            max-width: 1000px;
            background-color: white;
            border-radius: 16px;
            box-shadow: 0 10px 30px rgba(0, 0, 0, 0.1);
            overflow: hidden;
        }
        
        .login-left {
            flex: 1;
            background: linear-gradient(135deg, #4a6fa5, #2c4d7e);
            color: white;
            padding: 50px 40px;
            display: flex;
            flex-direction: column;
            justify-content: center;
        }
        
        .login-left h1 {
            font-size: 28px;
            margin-bottom: 15px;
        }
        
        .login-left p {
            font-size: 16px;
            line-height: 1.6;
            opacity: 0.9;
            margin-bottom: 30px;
        }
        
        .features-list {
            list-style-type: none;
        }
        
        .features-list li {
            margin-bottom: 15px;
            display: flex;
            align-items: center;
        }
        
        .features-list i {
            margin-right: 12px;
            background-color: rgba(255, 255, 255, 0.2);
            width: 30px;
            height: 30px;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
        }
        
        .login-right {
            flex: 1;
            padding: 50px 40px;
            display: flex;
            flex-direction: column;
            justify-content: center;
        }
        
        .login-header {
            text-align: center;
            margin-bottom: 40px;
        }
        
        .login-header h2 {
            color: #2c4d7e;
            font-size: 32px;
            margin-bottom: 10px;
        }
        
        .login-header p {
            color: #666;
            font-size: 16px;
        }
        
        .login-form {
            width: 100%;
        }
        
        .form-group {
            margin-bottom: 25px;
            position: relative;
        }
        
        .form-group label {
            display: block;
            margin-bottom: 8px;
            color: #333;
            font-weight: 600;
            font-size: 14px;
        }
        
        .input-with-icon {
            position: relative;
        }
        
        .input-with-icon i {
            position: absolute;
            left: 15px;
            top: 50%;
            transform: translateY(-50%);
            color: #4a6fa5;
            font-size: 18px;
        }
        
        .input-with-icon input {
            width: 100%;
            padding: 15px 15px 15px 50px;
            border: 1px solid #ddd;
            border-radius: 8px;
            font-size: 16px;
            transition: all 0.3s ease;
        }
        
        .input-with-icon input:focus {
            outline: none;
            border-color: #4a6fa5;
            box-shadow: 0 0 0 3px rgba(74, 111, 165, 0.2);
        }
        
        .login-button {
            background-color: #4a6fa5;
            color: white;
            border: none;
            padding: 16px;
            width: 100%;
            border-radius: 8px;
            font-size: 16px;
            font-weight: 600;
            cursor: pointer;
            transition: background-color 0.3s ease;
            margin-top: 10px;
        }
        
        .login-button:hover {
            background-color: #3a5a8a;
        }
        
        .register-link {
            text-align: center;
            margin-top: 25px;
            color: #666;
            font-size: 15px;
        }
        
        .register-link a {
            color: #4a6fa5;
            text-decoration: none;
            font-weight: 600;
            transition: color 0.3s ease;
        }
        
        .register-link a:hover {
            color: #3a5a8a;
            text-decoration: underline;
        }
        
        .divider {
            display: flex;
            align-items: center;
            margin: 25px 0;
        }
        
        .divider span {
            flex: 1;
            height: 1px;
            background-color: #eee;
        }
        
        .divider p {
            padding: 0 15px;
            color: #999;
            font-size: 14px;
        }
        
        .demo-credentials {
            background-color: #f9f9f9;
            padding: 15px;
            border-radius: 8px;
            margin-top: 20px;
            border-left: 4px solid #4a6fa5;
        }
        
        .demo-credentials h4 {
            color: #333;
            margin-bottom: 8px;
            font-size: 15px;
        }
        
        .demo-credentials p {
            color: #666;
            font-size: 14px;
            line-height: 1.5;
        }
        
        .logo {
            display: flex;
            align-items: center;
            margin-bottom: 30px;
        }
        
        .logo i {
            font-size: 28px;
            margin-right: 10px;
            color: #ffcc00;
        }
        
        .logo span {
            font-size: 24px;
            font-weight: 700;
        }
        
        @media (max-width: 768px) {
            .login-container {
                flex-direction: column;
                max-width: 500px;
            }
            
            .login-left, .login-right {
                padding: 40px 30px;
            }
            
            .login-left {
                text-align: center;
            }
            
            .features-list li {
                justify-content: center;
            }
        }
        
        @media (max-width: 480px) {
            .login-left, .login-right {
                padding: 30px 20px;
            }
            
            .login-header h2 {
                font-size: 26px;
            }
        }
    </style>
</head>
<body>
    <div class="login-container">
        <div class="login-left">
            <div class="logo">
                <i class="fas fa-home"></i>
                <span>RentEase</span>
            </div>
            <h1>Welcome Back, Tenant!</h1>
            <p>Access your rental dashboard to manage your property, submit maintenance requests, view payment history, and communicate with your property manager.</p>
            
            <ul class="features-list">
                <li><i class="fas fa-file-invoice-dollar"></i> View and pay rent online</li>
                <li><i class="fas fa-tools"></i> Submit maintenance requests</li>
                <li><i class="fas fa-envelope"></i> Message your property manager</li>
                <li><i class="fas fa-calendar-alt"></i> Schedule property inspections</li>
            </ul>
        </div>
        
        <div class="login-right">
            <div class="login-header">
                <h2>Tenant Login</h2>
                <p>Enter your credentials to access your account</p>
            </div>
            
            <form class="login-form" action="TenantLoginServlet" method="post">
                <div class="form-group">
                    <label for="email">Email Address</label>
                    <div class="input-with-icon">
                        <i class="fas fa-envelope"></i>
                        <input type="email" id="email" name="email" placeholder="Enter your email address" required>
                    </div>
                </div>
                
                <div class="form-group">
                    <label for="password">Password</label>
                    <div class="input-with-icon">
                        <i class="fas fa-lock"></i>
                        <input type="password" id="password" name="password" placeholder="Enter your password" required>
                    </div>
                </div>
                
                <button type="submit" class="login-button">
                    <i class="fas fa-sign-in-alt"></i> Login to Account
                </button>
            </form>
            
            <div class="divider">
                <span></span>
                <p>New to RentEase?</p>
                <span></span>
            </div>
            
            <div class="register-link">
                <p>Don't have an account? <a href="tenantRegister.jsp">Create your account</a></p>
            </div>
            
          
        </div>
    </div>

    <script>
        // Simple form validation and interaction
        document.addEventListener('DOMContentLoaded', function() {
            const loginForm = document.querySelector('.login-form');
            const emailInput = document.getElementById('email');
            const passwordInput = document.getElementById('password');
            
            // Auto-fill demo credentials for testing
            
            
            const formGroup = passwordInput.closest('.form-group');
            formGroup.parentNode.insertBefore(demoButton, formGroup.nextSibling);
            
            // Form submission feedback
            loginForm.addEventListener('submit', function(e) {
                // You can add additional client-side validation here
                const submitButton = this.querySelector('.login-button');
                const originalText = submitButton.innerHTML;
                
                // Change button to show loading state
                submitButton.innerHTML = '<i class="fas fa-spinner fa-spin"></i> Logging in...';
                submitButton.disabled = true;
                
                // Simulate a short delay to show the loading state
                setTimeout(() => {
                    submitButton.innerHTML = originalText;
                    submitButton.disabled = false;
                }, 2000);
                
                // In a real application, you wouldn't have this timeout
                // The form would actually submit to the servlet
            });
            
            // Input focus effects
            const inputs = document.querySelectorAll('input');
            inputs.forEach(input => {
                input.addEventListener('focus', function() {
                    this.parentElement.style.borderRadius = '8px';
                });
            });
        });
    </script>
</body>
</html>