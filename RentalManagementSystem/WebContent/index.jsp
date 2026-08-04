<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>RentEase | Professional Property Management</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <style>
        :root {
            --primary: #2c3e50;
            --primary-dark: #1a252f;
            --primary-light: #3498db;
            --accent-admin: #8e44ad;
            --accent-tenant: #27ae60;
            --accent-owner: #e74c3c;
            --light-bg: #f8f9fa;
            --white: #ffffff;
            --gray-light: #ecf0f1;
            --gray: #95a5a6;
            --gray-dark: #7f8c8d;
            --border: #dfe6e9;
            --shadow: 0 2px 12px rgba(0, 0, 0, 0.08);
            --shadow-hover: 0 5px 20px rgba(0, 0, 0, 0.12);
        }

        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        body {
            font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, Oxygen, Ubuntu, sans-serif;
            background-color: var(--light-bg);
            color: var(--primary);
            line-height: 1.6;
            font-weight: 400;
        }

        .container {
            max-width: 1200px;
            margin: 0 auto;
            padding: 0 20px;
        }

        /* Header */
        header {
            background: var(--white);
            border-bottom: 1px solid var(--border);
            padding: 20px 0;
            position: sticky;
            top: 0;
            z-index: 100;
        }

        .header-container {
            display: flex;
            justify-content: space-between;
            align-items: center;
        }

        .logo {
            display: flex;
            align-items: center;
            gap: 15px;
        }

        .logo-icon {
            width: 40px;
            height: 40px;
            background: var(--primary);
            border-radius: 8px;
            display: flex;
            align-items: center;
            justify-content: center;
            color: white;
            font-size: 1.2rem;
        }

        .logo-text h1 {
            font-size: 1.8rem;
            font-weight: 600;
            color: var(--primary);
        }

        .logo-text p {
            font-size: 0.85rem;
            color: var(--gray);
            margin-top: 2px;
        }

        /* Main Content */
        .main-content {
            padding: 60px 0;
        }

        .welcome-section {
            text-align: center;
            margin-bottom: 60px;
            max-width: 800px;
            margin-left: auto;
            margin-right: auto;
        }

        .welcome-section h2 {
            font-size: 2.5rem;
            font-weight: 600;
            margin-bottom: 20px;
            color: var(--primary-dark);
        }

        .welcome-section p {
            font-size: 1.1rem;
            color: var(--gray-dark);
            margin-bottom: 30px;
        }

        /* Role Selection */
        .role-section {
            margin-bottom: 80px;
        }

        .section-title {
            text-align: center;
            font-size: 1.5rem;
            font-weight: 600;
            margin-bottom: 40px;
            color: var(--primary-dark);
            position: relative;
        }

        .section-title::after {
            content: '';
            position: absolute;
            bottom: -10px;
            left: 50%;
            transform: translateX(-50%);
            width: 60px;
            height: 3px;
            background: var(--primary-light);
        }

        .role-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(300px, 1fr));
            gap: 30px;
            max-width: 1000px;
            margin: 0 auto;
        }

        .role-card {
            background: var(--white);
            border-radius: 12px;
            padding: 40px 30px;
            text-align: center;
            box-shadow: var(--shadow);
            transition: all 0.3s ease;
            border: 1px solid var(--border);
            display: flex;
            flex-direction: column;
            align-items: center;
        }

        .role-card:hover {
            transform: translateY(-5px);
            box-shadow: var(--shadow-hover);
        }

        .card-icon {
            width: 70px;
            height: 70px;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            margin-bottom: 25px;
            font-size: 1.8rem;
            color: white;
        }

        .admin .card-icon {
            background: var(--accent-admin);
        }

        .tenant .card-icon {
            background: var(--accent-tenant);
        }

        .owner .card-icon {
            background: var(--accent-owner);
        }

        .role-card h3 {
            font-size: 1.4rem;
            font-weight: 600;
            margin-bottom: 15px;
            color: var(--primary-dark);
        }

        .role-card p {
            color: var(--gray-dark);
            margin-bottom: 25px;
            flex-grow: 1;
        }

        .btn {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            gap: 10px;
            padding: 14px 30px;
            border-radius: 8px;
            text-decoration: none;
            font-weight: 500;
            font-size: 1rem;
            transition: all 0.3s ease;
            border: none;
            cursor: pointer;
            min-width: 200px;
        }

        .btn-admin {
            background: var(--accent-admin);
            color: white;
        }

        .btn-tenant {
            background: var(--accent-tenant);
            color: white;
        }

        .btn-owner {
            background: var(--accent-owner);
            color: white;
        }

        .btn:hover {
            transform: translateY(-2px);
            box-shadow: 0 4px 15px rgba(0, 0, 0, 0.15);
        }

        /* Features */
        .features-section {
            background: var(--white);
            border-radius: 12px;
            padding: 50px;
            margin-bottom: 60px;
            box-shadow: var(--shadow);
        }

        .features-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
            gap: 30px;
            margin-top: 40px;
        }

        .feature-item {
            text-align: center;
            padding: 25px;
            border-radius: 8px;
            background: var(--light-bg);
        }

        .feature-icon {
            width: 50px;
            height: 50px;
            background: var(--primary-light);
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            margin: 0 auto 20px;
            color: white;
            font-size: 1.2rem;
        }

        .feature-item h4 {
            font-size: 1.1rem;
            font-weight: 600;
            margin-bottom: 10px;
            color: var(--primary-dark);
        }

        .feature-item p {
            color: var(--gray-dark);
            font-size: 0.95rem;
        }

        /* Footer */
        footer {
            background: var(--primary-dark);
            color: white;
            padding: 40px 0 20px;
        }

        .footer-container {
            display: flex;
            flex-direction: column;
            align-items: center;
            gap: 30px;
        }

        .footer-links {
            display: flex;
            gap: 30px;
            flex-wrap: wrap;
            justify-content: center;
        }

        .footer-links a {
            color: rgba(255, 255, 255, 0.8);
            text-decoration: none;
            font-size: 0.9rem;
            transition: color 0.3s ease;
        }

        .footer-links a:hover {
            color: white;
        }

        .copyright {
            color: rgba(255, 255, 255, 0.6);
            font-size: 0.85rem;
            text-align: center;
            padding-top: 20px;
            border-top: 1px solid rgba(255, 255, 255, 0.1);
            width: 100%;
        }

        /* Responsive */
        @media (max-width: 768px) {
            .welcome-section h2 {
                font-size: 2rem;
            }
            
            .role-grid {
                grid-template-columns: 1fr;
                max-width: 400px;
            }
            
            .features-section {
                padding: 30px 20px;
            }
            
            .header-container {
                flex-direction: column;
                gap: 20px;
                text-align: center;
            }
        }

        @media (max-width: 480px) {
            .welcome-section h2 {
                font-size: 1.8rem;
            }
            
            .role-card {
                padding: 30px 20px;
            }
            
            .features-grid {
                grid-template-columns: 1fr;
            }
            
            .footer-links {
                flex-direction: column;
                align-items: center;
                gap: 15px;
            }
        }
    </style>
</head>
<body>
    <!-- Header -->
    <header>
        <div class="container header-container">
            <div class="logo">
                <div class="logo-icon">
                    <i class="fas fa-home"></i>
                </div>
                <div class="logo-text">
                    <h1>RentEase</h1>
                    <p>Property Management Portal</p>
                </div>
            </div>
        </div>
    </header>

    <!-- Main Content -->
    <main class="main-content">
        <div class="container">
            <!-- Welcome Section -->
            <section class="welcome-section">
                <h2>Welcome to RentEase</h2>
                <p>A streamlined platform for efficient property management. Select your role below to access your dedicated portal.</p>
            </section>

            <!-- Role Selection -->
            <section class="role-section">
                <h2 class="section-title">Access Your Portal</h2>
                
                <div class="role-grid">
                    <!-- Administrator -->
                    <div class="role-card admin">
                        <div class="card-icon">
                            <i class="fas fa-user-cog"></i>
                        </div>
                        <h3>Administrator</h3>
                        <p>Full system access to manage properties, tenants, and financial reporting.</p>
                        <a href="adminlogin.jsp" class="btn btn-admin">
                            <span>Administrator Login</span>
                            <i class="fas fa-arrow-right"></i>
                        </a>
                    </div>

                    <!-- Tenant -->
                    <div class="role-card tenant">
                        <div class="card-icon">
                            <i class="fas fa-user-tie"></i>
                        </div>
                        <h3>Tenant</h3>
                        <p>Pay rent, submit maintenance requests, and access your lease documents.</p>
                        <a href="tenantlogin.jsp" class="btn btn-tenant">
                            <span>Tenant Login</span>
                            <i class="fas fa-arrow-right"></i>
                        </a>
                    </div>

                    <!-- Property Owner -->
                    <div class="role-card owner">
                        <div class="card-icon">
                            <i class="fas fa-user-shield"></i>
                        </div>
                        <h3>Property Owner</h3>
                        <p>Monitor your properties, track income, and manage tenant relationships.</p>
                        <a href="ownerlogin.jsp" class="btn btn-owner">
                            <span>Owner Login</span>
                            <i class="fas fa-arrow-right"></i>
                        </a>
                    </div>
                </div>
            </section>

            <!-- Features -->
            <section class="features-section">
                <h2 class="section-title">Platform Features</h2>
                
                <div class="features-grid">
                    <div class="feature-item">
                        <div class="feature-icon">
                            <i class="fas fa-lock"></i>
                        </div>
                        <h4>Secure Access</h4>
                        <p>Bank-level security with encrypted data protection</p>
                    </div>

                    <div class="feature-item">
                        <div class="feature-icon">
                            <i class="fas fa-file-contract"></i>
                        </div>
                        <h4>Digital Leases</h4>
                        <p>Create and sign lease agreements online</p>
                    </div>

                    <div class="feature-item">
                        <div class="feature-icon">
                            <i class="fas fa-credit-card"></i>
                        </div>
                        <h4>Online Payments</h4>
                        <p>Secure and convenient payment processing</p>
                    </div>

                    <div class="feature-item">
                        <div class="feature-icon">
                            <i class="fas fa-headset"></i>
                        </div>
                        <h4>24/7 Support</h4>
                        <p>Round-the-clock assistance for all users</p>
                    </div>
                </div>
            </section>
        </div>
    </main>

    <!-- Footer -->
    <footer>
        <div class="container footer-container">
            <div class="footer-links">
                <a href="#">Privacy Policy</a>
                <a href="#">Terms of Service</a>
                <a href="#">Help Center</a>
                <a href="#">Contact Us</a>
            </div>
            <div class="copyright">
                &copy;  RentalEase Property Management System. All rights reserved.
            </div>
        </div>
    </footer>

    <script>
        document.addEventListener('DOMContentLoaded', function() {
            // Smooth card hover animations
            const cards = document.querySelectorAll('.role-card');
            
            cards.forEach(card => {
                card.addEventListener('mouseenter', function() {
                    this.style.transform = 'translateY(-5px)';
                });
                
                card.addEventListener('mouseleave', function() {
                    this.style.transform = 'translateY(0)';
                });
            });
            
            // Simple button ripple effect
            const buttons = document.querySelectorAll('.btn');
            
            buttons.forEach(button => {
                button.addEventListener('click', function(e) {
                    // Create ripple
                    const ripple = document.createElement('span');
                    const rect = this.getBoundingClientRect();
                    const size = Math.max(rect.width, rect.height);
                    const x = e.clientX - rect.left - size/2;
                    const y = e.clientY - rect.top - size/2;
                    
                    ripple.style.cssText = `
                        position: absolute;
                        border-radius: 50%;
                        background: rgba(255, 255, 255, 0.3);
                        transform: scale(0);
                        animation: ripple 0.6s linear;
                        width: ${size}px;
                        height: ${size}px;
                        top: ${y}px;
                        left: ${x}px;
                        pointer-events: none;
                    `;
                    
                    this.appendChild(ripple);
                    
                    setTimeout(() => {
                        ripple.remove();
                    }, 600);
                });
            });
            
            // Add CSS for ripple
            const style = document.createElement('style');
            style.textContent = `
                @keyframes ripple {
                    to {
                        transform: scale(4);
                        opacity: 0;
                    }
                }
                
                .btn {
                    position: relative;
                    overflow: hidden;
                }
            `;
            document.head.appendChild(style);
        });
    </script>
</body>
</html>