<%@ page language="java" contentType="text/html; charset=UTF-8" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Owner Registration | Rental Agreement System</title>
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
            background: linear-gradient(135deg, #f5f7fa 0%, #c3cfe2 100%);
        }
        
        .registration-container {
            display: flex;
            width: 950px;
            min-height: 700px;
            box-shadow: 0 15px 35px rgba(50, 50, 93, 0.1), 0 5px 15px rgba(0, 0, 0, 0.07);
            border-radius: 15px;
            overflow: hidden;
        }
        
        .left-section {
            flex: 1;
            background: linear-gradient(135deg, #00d2ff 0%, #3a7bd5 100%);
            color: white;
            padding: 50px 40px;
            display: flex;
            flex-direction: column;
            justify-content: center;
        }
        
        .left-section h1 {
            font-size: 32px;
            margin-bottom: 20px;
            font-weight: 700;
        }
        
        .left-section p {
            font-size: 16px;
            line-height: 1.6;
            margin-bottom: 30px;
            opacity: 0.9;
        }
        
        .benefits {
            margin-top: 20px;
        }
        
        .benefit {
            display: flex;
            align-items: center;
            margin-bottom: 20px;
        }
        
        .benefit i {
            font-size: 20px;
            margin-right: 15px;
            background: rgba(255, 255, 255, 0.2);
            width: 40px;
            height: 40px;
            display: flex;
            align-items: center;
            justify-content: center;
            border-radius: 50%;
        }
        
        .benefit h3 {
            font-size: 18px;
            margin-bottom: 5px;
        }
        
        .right-section {
            flex: 1.2;
            background-color: white;
            padding: 50px 40px;
            display: flex;
            flex-direction: column;
            justify-content: center;
            overflow-y: auto;
            max-height: 700px;
        }
        
        .right-section h2 {
            color: #333;
            font-size: 28px;
            margin-bottom: 10px;
            font-weight: 700;
        }
        
        .right-section p.subtitle {
            color: #666;
            margin-bottom: 30px;
            font-size: 15px;
        }
        
        .form-group {
            margin-bottom: 20px;
            position: relative;
        }
        
        .form-group label {
            display: block;
            margin-bottom: 8px;
            color: #555;
            font-weight: 500;
            font-size: 14px;
        }
        
        .form-group label.required:after {
            content: " *";
            color: #e74c3c;
        }
        
        .input-with-icon {
            position: relative;
        }
        
        .input-with-icon i {
            position: absolute;
            left: 15px;
            top: 50%;
            transform: translateY(-50%);
            color: #777;
        }
        
        .input-with-icon input, 
        .input-with-icon textarea {
            width: 100%;
            padding: 15px 15px 15px 45px;
            border: 1px solid #ddd;
            border-radius: 8px;
            font-size: 15px;
            transition: all 0.3s;
            font-family: inherit;
        }
        
        .input-with-icon textarea {
            min-height: 100px;
            resize: vertical;
        }
        
        .input-with-icon input:focus,
        .input-with-icon textarea:focus {
            outline: none;
            border-color: #3a7bd5;
            box-shadow: 0 0 0 2px rgba(58, 123, 213, 0.2);
        }
        
        .register-btn {
            background: linear-gradient(to right, #00d2ff, #3a7bd5);
            color: white;
            border: none;
            padding: 15px;
            width: 100%;
            border-radius: 8px;
            font-size: 16px;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.3s;
            margin-top: 10px;
            box-shadow: 0 4px 15px rgba(58, 123, 213, 0.3);
        }
        
        .register-btn:hover {
            transform: translateY(-2px);
            box-shadow: 0 6px 20px rgba(58, 123, 213, 0.4);
        }
        
        .login-link {
            text-align: center;
            margin-top: 25px;
            color: #666;
            font-size: 15px;
        }
        
        .login-link a {
            color: #3a7bd5;
            text-decoration: none;
            font-weight: 600;
            transition: color 0.3s;
        }
        
        .login-link a:hover {
            color: #00d2ff;
            text-decoration: underline;
        }
        
        .logo {
            display: flex;
            align-items: center;
            margin-bottom: 30px;
        }
        
        .logo-icon {
            background: linear-gradient(to right, #3a7bd5, #00d2ff);
            width: 40px;
            height: 40px;
            border-radius: 10px;
            display: flex;
            align-items: center;
            justify-content: center;
            margin-right: 15px;
            color: white;
            font-size: 20px;
        }
        
        .logo-text {
            font-size: 24px;
            font-weight: 700;
        }
        
        .form-row {
            display: flex;
            gap: 20px;
        }
        
        .form-row .form-group {
            flex: 1;
        }
        
        .password-requirements {
            font-size: 12px;
            color: #666;
            margin-top: 5px;
        }
        
        @media (max-width: 900px) {
            .registration-container {
                flex-direction: column;
                width: 100%;
                max-width: 600px;
            }
            
            .left-section {
                padding: 30px;
            }
            
            .right-section {
                padding: 30px;
                max-height: none;
            }
            
            .form-row {
                flex-direction: column;
                gap: 0;
            }
        }
        
        @media (max-width: 480px) {
            .registration-container {
                min-height: auto;
            }
            
            .left-section, .right-section {
                padding: 25px;
            }
        }
        
        .copyright {
            text-align: center;
            margin-top: 30px;
            color: #888;
            font-size: 13px;
        }
        
        /* Success message styling */
        .success-message {
            background-color: #d4edda;
            color: #155724;
            padding: 12px;
            border-radius: 8px;
            margin-bottom: 20px;
            border: 1px solid #c3e6cb;
            display: none;
        }
    </style>
</head>
<body>
    <div class="registration-container">
        <!-- Left Section with Info -->
        <div class="left-section">
            <div class="logo">
                <div class="logo-icon">
                    <i class="fas fa-home"></i>
                </div>
                <div class="logo-text">RentalPro</div>
            </div>
            
            <h1>Join as an Owner</h1>
            <p>Create your account to start managing your rental properties efficiently. Get access to powerful tools for agreement management, tenant communication, and financial tracking.</p>
            
            <div class="benefits">
                <div class="benefit">
                    <i class="fas fa-shield-alt"></i>
                    <div>
                        <h3>Secure & Protected</h3>
                        <p>Your data is encrypted and securely stored</p>
                    </div>
                </div>
                <div class="benefit">
                    <i class="fas fa-bolt"></i>
                    <div>
                        <h3>Quick Setup</h3>
                        <p>Get started in just a few minutes</p>
                    </div>
                </div>
                <div class="benefit">
                    <i class="fas fa-headset"></i>
                    <div>
                        <h3>Dedicated Support</h3>
                        <p>24/7 customer support for owners</p>
                    </div>
                </div>
            </div>
        </div>
        
        <!-- Right Section with Registration Form -->
        <div class="right-section">
            <h2>Create Owner Account</h2>
            <p class="subtitle">Fill in your details to register as a property owner</p>
            
            <!-- Success message (can be shown after successful registration) -->
            <div class="success-message" id="successMessage">
                <i class="fas fa-check-circle"></i> Registration successful! Redirecting to login...
            </div>
            
            <form action="OwnerRegisterServlet" method="post" id="registrationForm">
                <div class="form-row">
                    <div class="form-group">
                        <label for="name" class="required">Full Name</label>
                        <div class="input-with-icon">
                            <i class="fas fa-user"></i>
                            <input type="text" id="name" name="name" required placeholder="Enter your full name">
                        </div>
                    </div>
                    
                    <div class="form-group">
                        <label for="email" class="required">Email Address</label>
                        <div class="input-with-icon">
                            <i class="fas fa-envelope"></i>
                            <input type="email" id="email" name="email" required placeholder="Enter your email address">
                        </div>
                    </div>
                </div>
                
                <div class="form-row">
                    <div class="form-group">
                        <label for="password" class="required">Password</label>
                        <div class="input-with-icon">
                            <i class="fas fa-lock"></i>
                            <input type="password" id="password" name="password" required placeholder="Create a strong password">
                        </div>
                        <div class="password-requirements">
                            <i class="fas fa-info-circle"></i> Use at least 8 characters with letters and numbers
                        </div>
                    </div>
                    
                    <div class="form-group">
                        <label for="phone" class="required">Phone Number</label>
                        <div class="input-with-icon">
                            <i class="fas fa-phone"></i>
                            <input type="text" id="phone" name="phone" required placeholder="Enter your phone number">
                        </div>
                    </div>
                </div>
                
                <div class="form-row">
                    <div class="form-group">
                        <label for="aadhar" class="required">Aadhar Number</label>
                        <div class="input-with-icon">
                            <i class="fas fa-id-card"></i>
                            <input type="text" id="aadhar" name="aadhar" required placeholder="Enter your Aadhar number">
                        </div>
                    </div>
                </div>
                
                <div class="form-group">
                    <label for="propertyAddress" class="required">Address</label>
                    <div class="input-with-icon">
                        <i class="fas fa-home"></i>
                        <textarea id="propertyAddress" name="Address" required placeholder="Enter the full address "></textarea>
                    </div>
                </div>
                
                <button type="submit" class="register-btn">
                    <i class="fas fa-user-plus"></i> Create Owner Account
                </button>
                
                <div class="login-link">
                    Already have an account? <a href="ownerlogin.jsp">Login here</a>
                </div>
            </form>
            
            <div class="copyright">
                &copy; 2023 Rental Agreement System. All rights reserved.
            </div>
        </div>
    </div>

    <script>
        // Form validation and interaction
      /*   document.addEventListener('DOMContentLoaded', function() {
            const registrationForm = document.getElementById('registrationForm');
            const successMessage = document.getElementById('successMessage');
            
            // Add focus effects to inputs
            const inputs = document.querySelectorAll('input, textarea');
            inputs.forEach(input => {
                input.addEventListener('focus', function() {
                    this.parentElement.style.transform = 'scale(1.02)';
                });
                
                input.addEventListener('blur', function() {
                    this.parentElement.style.transform = 'scale(1)';
                });
            });
             */
            // Phone number formatting
            const phoneInput = document.getElementById('phone');
            phoneInput.addEventListener('input', function(e) {
                let value = e.target.value.replace(/\D/g, '');
                if (value.length > 10) value = value.substring(0, 10);
                e.target.value = value;
            });
            
            // Aadhar number formatting
            const aadharInput = document.getElementById('aadhar');
            aadharInput.addEventListener('input', function(e) {
                let value = e.target.value.replace(/\D/g, '');
                if (value.length > 12) value = value.substring(0, 12);
                e.target.value = value;
            });
            
            // Form validation before submission
            registrationForm.addEventListener('submit', function(e) {
                // Basic validation
                const name = document.getElementById('name').value.trim();
                const email = document.getElementById('email').value.trim();
                const password = document.getElementById('password').value;
                const phone = document.getElementById('phone').value.trim();
                const aadhar = document.getElementById('aadhar').value.trim();
                const propertyAddress = document.getElementById('propertyAddress').value.trim();
                
                // Check if all fields are filled
                if (!name || !email || !password || !phone || !aadhar || !propertyAddress) {
                    e.preventDefault();
                    alert('Please fill in all required fields.');
                    return;
                }
                
                // Email validation
                const emailPattern = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
                if (!emailPattern.test(email)) {
                    e.preventDefault();
                    alert('Please enter a valid email address.');
                    document.getElementById('email').focus();
                    return;
                }
                
             /*    // Password validation
                if (password.length < 8) {
                    e.preventDefault();
                    alert('Password must be at least 8 characters long.');
                    document.getElementById('password').focus();
                    return;
                } */
                
                // Phone validation (Indian phone number format)
                const phonePattern = /^[6-9]\d{9}$/;
                if (!phonePattern.test(phone)) {
                    e.preventDefault();
                    alert('Please enter a valid 10-digit Indian phone number.');
                    document.getElementById('phone').focus();
                    return;
                }
                
                // Aadhar validation (12 digits)
                const aadharPattern = /^\d{12}$/;
                if (!aadharPattern.test(aadhar)) {
                    e.preventDefault();
                    alert('Please enter a valid 12-digit Aadhar number.');
                    document.getElementById('aadhar').focus();
                    return;
                }
                
                // Simulate loading state
                const submitBtn = document.querySelector('.register-btn');
                const originalText = submitBtn.innerHTML;
                submitBtn.innerHTML = '<i class="fas fa-spinner fa-spin"></i> Creating Account...';
                submitBtn.disabled = true;
                
     /*            // In a real application, the form would submit to OwnerRegisterServlet
                // For this demo, we'll show a success message
                // Remove this simulation in production
                e.preventDefault();
                setTimeout(() => {
                    // Show success message
                    successMessage.style.display = 'block';
                    registrationForm.style.display = 'none';
                    
                    // In production, the form would actually submit to the servlet
                    // For demo purposes, we'll simulate a redirect after 3 seconds
                    setTimeout(() => {
                        // Uncomment the line below in production
                        // registrationForm.submit();
                        
                        // For demo, we'll just reset the form
                        successMessage.style.display = 'none';
                        registrationForm.style.display = 'block';
                        submitBtn.innerHTML = originalText;
                        submitBtn.disabled = false;
                        registrationForm.reset();
                        alert('Form submitted successfully! In production, this would redirect to login.');
                    }, 3000);
                }, 2000);
            });
            
            // Check if there's a success parameter in the URL (for redirects from servlet)
            const urlParams = new URLSearchParams(window.location.search);
            if (urlParams.has('success')) {
                successMessage.style.display = 'block';
                setTimeout(() => {
                    successMessage.style.display = 'none';
                }, 5000);
            }
        }); */
    </script>
</body>
</html>