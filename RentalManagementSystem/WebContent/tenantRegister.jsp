<%@ page language="java" contentType="text/html; charset=UTF-8" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Tenant Registration</title>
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
            color: #333;
            line-height: 1.6;
            min-height: 100vh;
            display: flex;
            flex-direction: column;
            align-items: center;
            justify-content: center;
            padding: 20px;
        }

        .container {
            width: 100%;
            max-width: 800px;
            margin: 0 auto;
        }

        .header {
            text-align: center;
            margin-bottom: 30px;
        }

        .header h1 {
            color: #2c3e50;
            font-size: 2.5rem;
            margin-bottom: 8px;
        }

        .header p {
            color: #7f8c8d;
            font-size: 1.1rem;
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

        .form-container {
            background-color: white;
            border-radius: 16px;
            box-shadow: 0 10px 30px rgba(0, 0, 0, 0.08);
            padding: 40px;
            margin-bottom: 30px;
            transition: transform 0.3s ease;
        }

        .form-container:hover {
            transform: translateY(-5px);
        }

        .form-row {
            display: flex;
            flex-wrap: wrap;
            gap: 20px;
            margin-bottom: 20px;
        }

        .form-group {
            flex: 1 1 300px;
            margin-bottom: 24px;
        }

        .form-group label {
            display: block;
            margin-bottom: 8px;
            font-weight: 600;
            color: #2c3e50;
            font-size: 0.95rem;
        }

        .form-group .input-with-icon {
            position: relative;
        }

        .form-group .input-with-icon i {
            position: absolute;
            left: 15px;
            top: 50%;
            transform: translateY(-50%);
            color: #95a5a6;
            font-size: 18px;
        }

        .form-group input,
        .form-group textarea {
            width: 100%;
            padding: 15px 15px 15px 45px;
            border: 2px solid #e8ecef;
            border-radius: 10px;
            font-size: 1rem;
            transition: all 0.3s;
            background-color: #f9fafb;
        }

        .form-group input:focus,
        .form-group textarea:focus {
            outline: none;
            border-color: #3498db;
            background-color: white;
            box-shadow: 0 0 0 3px rgba(52, 152, 219, 0.1);
        }

        .form-group textarea {
            min-height: 120px;
            resize: vertical;
            font-family: inherit;
        }

        .form-group .input-with-icon.password-toggle {
            position: relative;
        }

        .password-toggle-btn {
            position: absolute;
            right: 15px;
            top: 50%;
            transform: translateY(-50%);
            background: none;
            border: none;
            color: #95a5a6;
            cursor: pointer;
            font-size: 18px;
        }

        .submit-btn {
            background: linear-gradient(135deg, #3498db, #2c3e50);
            color: white;
            border: none;
            border-radius: 10px;
            padding: 18px 30px;
            font-size: 1.1rem;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.3s;
            width: 100%;
            margin-top: 10px;
            letter-spacing: 0.5px;
            box-shadow: 0 4px 15px rgba(52, 152, 219, 0.2);
        }

        .submit-btn:hover {
            background: linear-gradient(135deg, #2980b9, #1a252f);
            transform: translateY(-2px);
            box-shadow: 0 6px 20px rgba(52, 152, 219, 0.3);
        }

        .submit-btn:active {
            transform: translateY(0);
        }

        .footer {
            text-align: center;
            color: #7f8c8d;
            margin-top: 20px;
            font-size: 0.9rem;
        }

        .required-indicator {
            color: #e74c3c;
            font-weight: bold;
        }

        .form-header {
            display: flex;
            align-items: center;
            margin-bottom: 30px;
            padding-bottom: 20px;
            border-bottom: 1px solid #e8ecef;
        }

        .form-header i {
            font-size: 2.2rem;
            color: #3498db;
            margin-right: 15px;
        }

        .form-header h2 {
            color: #2c3e50;
            font-size: 1.8rem;
        }

        .validation-message {
            color: #e74c3c;
            font-size: 0.85rem;
            margin-top: 5px;
            display: none;
        }

        .input-error {
            border-color: #e74c3c !important;
        }

        @media (max-width: 768px) {
            .form-container {
                padding: 25px;
            }
            
            .header h1 {
                font-size: 2rem;
            }
            
            .form-header h2 {
                font-size: 1.5rem;
            }
            
            .form-group {
                flex: 1 1 100%;
            }
        }

        @media (max-width: 480px) {
            .form-container {
                padding: 20px;
            }
            
            body {
                padding: 15px;
            }
        }
    </style>
</head>
<body>
    <div class="container">
        <div class="header">
            <h1>Tenant Registration</h1>
            <p>Create your account to access our rental management system</p>
        </div>
        
        <div class="form-container">
            <div class="form-header">
                <i class="fas fa-user-circle"></i>
                <h2>Personal Information</h2>
            </div>
            
            <form action="TenantRegisterServlet" method="post" id="tenantForm">
                <div class="form-row">
                    <div class="form-group">
                        <label for="name">Full Name <span class="required-indicator">*</span></label>
                        <div class="input-with-icon">
                            <i class="fas fa-user"></i>
                            <input type="text" id="name" name="name" placeholder="Enter your full name" required>
                        </div>
                        <div class="validation-message" id="name-error">Please enter a valid name (min. 3 characters)</div>
                    </div>
                    
                    <div class="form-group">
                        <label for="email">Email Address <span class="required-indicator">*</span></label>
                        <div class="input-with-icon">
                            <i class="fas fa-envelope"></i>
                            <input type="email" id="email" name="email" placeholder="example@domain.com" required>
                        </div>
                        <div class="validation-message" id="email-error">Please enter a valid email address</div>
                    </div>
                </div>
                
                <div class="form-row">
                    <div class="form-group">
                        <label for="password">Password <span class="required-indicator">*</span></label>
                        <div class="input-with-icon password-toggle">
                            <i class="fas fa-lock"></i>
                            <input type="password" id="password" name="password" placeholder="Create a strong password" required>
                            <button type="button" class="password-toggle-btn" id="togglePassword">
                                <i class="fas fa-eye"></i>
                            </button>
                        </div>
                        <div class="validation-message" id="password-error">Password must be at least 8 characters long</div>
                    </div>
                    
                    <div class="form-group">
                        <label for="phone">Phone Number <span class="required-indicator">*</span></label>
                        <div class="input-with-icon">
                            <i class="fas fa-phone"></i>
                            <input type="text" id="phone" name="phone" placeholder="Enter 10-digit phone number" required>
                        </div>
                        <div class="validation-message" id="phone-error">Please enter a valid 10-digit phone number</div>
                    </div>
                </div>
                
                <div class="form-row">
                    <div class="form-group">
                        <label for="aadhar">Aadhar Number <span class="required-indicator">*</span></label>
                        <div class="input-with-icon">
                            <i class="fas fa-id-card"></i>
                            <input type="text" id="aadhar" name="aadhar" placeholder="Enter 12-digit Aadhar number" required>
                        </div>
                        <div class="validation-message" id="aadhar-error">Aadhar number must be 12 digits</div>
                    </div>
                </div>
                
                <div class="form-group">
                    <label for="address">Address <span class="required-indicator">*</span></label>
                    <div class="input-with-icon">
                        <i class="fas fa-home"></i>
                        <textarea id="address" name="address" placeholder="Enter your complete address with city, state, and PIN code" required></textarea>
                    </div>
                    <div class="validation-message" id="address-error">Address must be at least 10 characters long</div>
                </div>
                
                <button type="submit" class="submit-btn">
                    <i class="fas fa-user-plus"></i> Register Account
                </button>
            </form>
            <div class="register-link">
                <p>Already have an account?  <a href="tenantlogin.jsp">Login here</a></p>
            </div>
        </div>
        
        
        <div class="footer">
            <p>© 2023 Tenant Management System. All rights reserved.</p>
            <p>Already have an account? <a href="#" style="color: #3498db; text-decoration: none;">Login here</a></p>
        </div>
    </div>

    <script>
        // Toggle password visibility
        const togglePassword = document.getElementById('togglePassword');
        const passwordInput = document.getElementById('password');
        
        togglePassword.addEventListener('click', function() {
            const type = passwordInput.getAttribute('type') === 'password' ? 'text' : 'password';
            passwordInput.setAttribute('type', type);
            
            // Toggle eye icon
            const eyeIcon = this.querySelector('i');
            if (type === 'text') {
                eyeIcon.classList.remove('fa-eye');
                eyeIcon.classList.add('fa-eye-slash');
            } else {
                eyeIcon.classList.remove('fa-eye-slash');
                eyeIcon.classList.add('fa-eye');
            }
        });
        
        // Form validation
        const form = document.getElementById('tenantForm');
        const nameInput = document.getElementById('name');
        const emailInput = document.getElementById('email');
        const passwordInput = document.getElementById('password');
        const phoneInput = document.getElementById('phone');
        const aadharInput = document.getElementById('aadhar');
        const addressInput = document.getElementById('address');
        
        // Validation functions
        function validateName() {
            const nameValue = nameInput.value.trim();
            const nameError = document.getElementById('name-error');
            
            if (nameValue.length < 3) {
                nameInput.classList.add('input-error');
                nameError.style.display = 'block';
                return false;
            } else {
                nameInput.classList.remove('input-error');
                nameError.style.display = 'none';
                return true;
            }
        }
        
        function validateEmail() {
            const emailValue = emailInput.value.trim();
            const emailError = document.getElementById('email-error');
            const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
            
            if (!emailRegex.test(emailValue)) {
                emailInput.classList.add('input-error');
                emailError.style.display = 'block';
                return false;
            } else {
                emailInput.classList.remove('input-error');
                emailError.style.display = 'none';
                return true;
            }
        }
        
        function validatePassword() {
            const passwordValue = passwordInput.value.trim();
            const passwordError = document.getElementById('password-error');
            
            if (passwordValue.length < 8) {
                passwordInput.classList.add('input-error');
                passwordError.style.display = 'block';
                return false;
            } else {
                passwordInput.classList.remove('input-error');
                passwordError.style.display = 'none';
                return true;
            }
        }
        
        function validatePhone() {
            const phoneValue = phoneInput.value.trim();
            const phoneError = document.getElementById('phone-error');
            const phoneRegex = /^\d{10}$/;
            
            if (!phoneRegex.test(phoneValue)) {
                phoneInput.classList.add('input-error');
                phoneError.style.display = 'block';
                return false;
            } else {
                phoneInput.classList.remove('input-error');
                phoneError.style.display = 'none';
                return true;
            }
        }
        
        function validateAadhar() {
            const aadharValue = aadharInput.value.trim();
            const aadharError = document.getElementById('aadhar-error');
            const aadharRegex = /^\d{12}$/;
            
            if (!aadharRegex.test(aadharValue)) {
                aadharInput.classList.add('input-error');
                aadharError.style.display = 'block';
                return false;
            } else {
                aadharInput.classList.remove('input-error');
                aadharError.style.display = 'none';
                return true;
            }
        }
        
        function validateAddress() {
            const addressValue = addressInput.value.trim();
            const addressError = document.getElementById('address-error');
            
            if (addressValue.length < 10) {
                addressInput.classList.add('input-error');
                addressError.style.display = 'block';
                return false;
            } else {
                addressInput.classList.remove('input-error');
                addressError.style.display = 'none';
                return true;
            }
        }
        
        // Add event listeners for real-time validation
        nameInput.addEventListener('blur', validateName);
        emailInput.addEventListener('blur', validateEmail);
        passwordInput.addEventListener('blur', validatePassword);
        phoneInput.addEventListener('blur', validatePhone);
        aadharInput.addEventListener('blur', validateAadhar);
        addressInput.addEventListener('blur', validateAddress);
        
        // Form submission validation
        form.addEventListener('submit', function(event) {
            const isNameValid = validateName();
            const isEmailValid = validateEmail();
            const isPasswordValid = validatePassword();
            const isPhoneValid = validatePhone();
            const isAadharValid = validateAadhar();
            const isAddressValid = validateAddress();
            
            if (!isNameValid || !isEmailValid || !isPasswordValid || 
                !isPhoneValid || !isAadharValid || !isAddressValid) {
                event.preventDefault(); // Prevent form submission if validation fails
                alert('Please fix the errors in the form before submitting.');
            } else {
                // Form is valid, you could show a loading indicator here
                console.log('Form submitted successfully!');
            }
        });
        
        // Format phone number as user types (optional)
        phoneInput.addEventListener('input', function() {
            let value = phoneInput.value.replace(/\D/g, '');
            if (value.length > 10) value = value.substring(0, 10);
            phoneInput.value = value;
        });
        
        // Format Aadhar number as user types (optional)
        aadharInput.addEventListener('input', function() {
            let value = aadharInput.value.replace(/\D/g, '');
            if (value.length > 12) value = value.substring(0, 12);
            aadharInput.value = value;
        });
    </script>
</body>
</html>