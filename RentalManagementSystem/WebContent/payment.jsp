<%@ page import="java.sql.*" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page session="true" %>

<%
HttpSession s = request.getSession(false);
if (s == null || s.getAttribute("tenant_id") == null) {
    response.sendRedirect("tenantlogin.jsp");
    return;
}

int tenantId = (Integer) s.getAttribute("tenant_id");
int agreementId = Integer.parseInt(request.getParameter("agreement_id"));

Connection con = null;
PreparedStatement ps = null;
ResultSet rs = null;

try {
    con = DriverManager.getConnection(
        "jdbc:mysql://localhost:3306/rental_management", "root", "root");

    // Fetch agreement details
    ps = con.prepareStatement(
        "SELECT a.agreement_type, a.rent_amount, a.lease_amount, a.advance_amount, " +
        "       a.next_due_date, p.title AS property_title, o.name AS owner_name " +
        "FROM agreement a " +
        "JOIN property_request pr ON a.request_id = pr.request_id " +
        "JOIN properties p ON pr.property_id = p.property_id " +
        "JOIN owner o ON pr.owner_id = o.owner_id " +
        "WHERE a.agreement_id=? AND a.tenant_id=?"
    );
    ps.setInt(1, agreementId);
    ps.setInt(2, tenantId);
    rs = ps.executeQuery();

    if (!rs.next()) {
        response.sendRedirect("myRequests.jsp");
        return;
    }

    String type = rs.getString("agreement_type");
    double rent = rs.getDouble("rent_amount");
    double lease = rs.getDouble("lease_amount");
    double advance = rs.getDouble("advance_amount");
    Date nextDue = rs.getDate("next_due_date");
    String propertyTitle = rs.getString("property_title");
    String ownerName = rs.getString("owner_name");
    
    rs.close();
    ps.close();

    // Check first payment
    ps = con.prepareStatement(
        "SELECT COUNT(*) FROM payments WHERE agreement_id=?"
    );
    ps.setInt(1, agreementId);
    rs = ps.executeQuery();
    rs.next();
    boolean firstPayment = rs.getInt(1) == 0;
    
    rs.close();
    ps.close();

    // Check current month rent
    ps = con.prepareStatement(
        "SELECT COUNT(*) FROM payments " +
        "WHERE agreement_id=? AND payment_for='RENT' " +
        "AND MONTH(paid_at)=MONTH(CURDATE()) " +
        "AND YEAR(paid_at)=YEAR(CURDATE())"
    );
    ps.setInt(1, agreementId);
    rs = ps.executeQuery();
    rs.next();
    boolean rentPaid = rs.getInt(1) > 0;
    
    rs.close();
    ps.close();

    // Format dates
    SimpleDateFormat sdf = new SimpleDateFormat("MMM dd, yyyy");
    String nextDueFormatted = nextDue != null ? sdf.format(nextDue) : "N/A";

%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Make Payment | RentalSpace</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&display=swap" rel="stylesheet">
    <style>
        :root {
            --primary: #2563eb;
            --primary-light: #eff6ff;
            --secondary: #475569;
            --success: #10b981;
            --warning: #f59e0b;
            --danger: #ef4444;
            --dark: #1e293b;
            --gray: #64748b;
            --gray-light: #f1f5f9;
            --white: #ffffff;
            --border: #e2e8f0;
            --radius: 12px;
        }

        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        body {
            font-family: 'Inter', -apple-system, BlinkMacSystemFont, sans-serif;
            background: linear-gradient(135deg, #f0f7ff 0%, #f8fafc 100%);
            color: var(--dark);
            line-height: 1.5;
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 2rem;
        }

        /* Container */
        .container {
            max-width: 500px;
            width: 100%;
        }

        /* Header */
        .header {
            text-align: center;
            margin-bottom: 2rem;
        }

        .header-icon {
            width: 60px;
            height: 60px;
            background: linear-gradient(135deg, var(--primary), #1d4ed8);
            border-radius: 16px;
            display: flex;
            align-items: center;
            justify-content: center;
            margin: 0 auto 1rem;
            color: white;
            font-size: 1.5rem;
        }

        .header h1 {
            font-size: 1.75rem;
            font-weight: 600;
            color: var(--dark);
            margin-bottom: 0.5rem;
        }

        .header p {
            color: var(--gray);
            font-size: 0.875rem;
        }

        /* Payment Card */
        .payment-card {
            background: var(--white);
            border-radius: var(--radius);
            box-shadow: 0 10px 25px rgba(0, 0, 0, 0.08);
            border: 1px solid var(--border);
            overflow: hidden;
        }

        /* Property Info */
        .property-info {
            padding: 1.5rem;
            background: linear-gradient(135deg, var(--primary-light), #f0f7ff);
            border-bottom: 1px solid var(--border);
        }

        .property-title {
            font-size: 1.125rem;
            font-weight: 600;
            color: var(--dark);
            margin-bottom: 0.5rem;
        }

        .owner-info {
            display: flex;
            align-items: center;
            gap: 0.5rem;
            font-size: 0.875rem;
            color: var(--gray);
        }

        .owner-info i {
            color: var(--primary);
        }

        /* Payment Details */
        .payment-details {
            padding: 2rem;
        }

        .details-grid {
            display: grid;
            gap: 1rem;
            margin-bottom: 2rem;
        }

        .detail-item {
            display: flex;
            justify-content: space-between;
            align-items: center;
            padding: 0.875rem;
            background: var(--gray-light);
            border-radius: 8px;
        }

        .detail-label {
            font-size: 0.875rem;
            color: var(--gray);
            display: flex;
            align-items: center;
            gap: 0.5rem;
        }

        .detail-label i {
            width: 20px;
            text-align: center;
        }

        .detail-value {
            font-size: 1rem;
            font-weight: 600;
            color: var(--dark);
        }

        .detail-value.amount {
            color: var(--primary);
            font-size: 1.125rem;
        }

        /* Status Message */
        .status-message {
            padding: 1rem;
            border-radius: 8px;
            display: flex;
            align-items: center;
            gap: 0.75rem;
            margin: 1.5rem 0;
        }

        .status-success {
            background: rgba(16, 185, 129, 0.1);
            color: #065f46;
            border: 1px solid rgba(16, 185, 129, 0.2);
        }

        .status-info {
            background: rgba(37, 99, 235, 0.1);
            color: var(--primary);
            border: 1px solid rgba(37, 99, 235, 0.2);
        }

        .status-message i {
            font-size: 1.25rem;
        }

        /* Amount Summary */
        .amount-summary {
            background: var(--primary-light);
            border-radius: 8px;
            padding: 1.25rem;
            margin: 1.5rem 0;
            border: 1px solid rgba(37, 99, 235, 0.2);
        }

        .summary-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 0.75rem;
        }

        .summary-title {
            font-size: 0.875rem;
            font-weight: 600;
            color: var(--primary);
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }

        .total-amount {
            font-size: 1.5rem;
            font-weight: 700;
            color: var(--primary);
        }

        .breakdown {
            font-size: 0.875rem;
            color: var(--gray);
            line-height: 1.4;
        }

        /* Payment Form */
        .payment-form {
            margin-top: 2rem;
        }

        .btn {
            width: 100%;
            padding: 1rem;
            border: none;
            border-radius: 8px;
            font-size: 1rem;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.2s;
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 0.5rem;
        }

        .btn-primary {
            background: linear-gradient(135deg, var(--primary), #1d4ed8);
            color: white;
        }

        .btn-primary:hover {
            transform: translateY(-2px);
            box-shadow: 0 8px 20px rgba(37, 99, 235, 0.3);
        }

        .btn-success {
            background: linear-gradient(135deg, var(--success), #059669);
            color: white;
        }

        .btn-success:hover {
            transform: translateY(-2px);
            box-shadow: 0 8px 20px rgba(16, 185, 129, 0.3);
        }

        .btn-disabled {
            background: var(--gray-light);
            color: var(--gray);
            cursor: not-allowed;
            border: 1px solid var(--border);
        }

        .btn-disabled:hover {
            transform: none;
            box-shadow: none;
        }

        /* Payment Options */
        .payment-options {
            margin-top: 1.5rem;
            padding-top: 1.5rem;
            border-top: 1px solid var(--border);
        }

        .options-title {
            font-size: 0.875rem;
            font-weight: 600;
            color: var(--gray);
            margin-bottom: 1rem;
            text-align: center;
        }

        .options-grid {
            display: grid;
            grid-template-columns: repeat(3, 1fr);
            gap: 0.75rem;
        }

        .option-btn {
            padding: 0.75rem;
            border: 1px solid var(--border);
            border-radius: 8px;
            background: white;
            cursor: pointer;
            transition: all 0.2s;
            display: flex;
            flex-direction: column;
            align-items: center;
            gap: 0.5rem;
        }

        .option-btn:hover {
            border-color: var(--primary);
            background: var(--primary-light);
        }

        .option-icon {
            font-size: 1.25rem;
            color: var(--primary);
        }

        .option-label {
            font-size: 0.75rem;
            font-weight: 500;
            color: var(--dark);
        }

        /* Due Date */
        .due-date {
            text-align: center;
            margin-top: 1.5rem;
            padding: 1rem;
            background: var(--gray-light);
            border-radius: 8px;
            font-size: 0.875rem;
            color: var(--gray);
        }

        .due-date strong {
            color: var(--primary);
            font-weight: 600;
        }

        /* Back Button */
        .back-btn {
            display: inline-flex;
            align-items: center;
            gap: 0.5rem;
            color: var(--primary);
            text-decoration: none;
            font-weight: 500;
            font-size: 0.875rem;
            margin-top: 2rem;
            padding: 0.75rem 1.5rem;
            border-radius: 8px;
            background: white;
            border: 1px solid var(--border);
            transition: all 0.2s;
        }

        .back-btn:hover {
            background: var(--primary-light);
            transform: translateX(-4px);
        }

        /* Responsive */
        @media (max-width: 600px) {
            body {
                padding: 1rem;
            }
            
            .container {
                max-width: 100%;
            }
            
            .payment-details {
                padding: 1.5rem;
            }
            
            .options-grid {
                grid-template-columns: repeat(2, 1fr);
            }
            
            .header h1 {
                font-size: 1.5rem;
            }
        }

        @media (max-width: 400px) {
            .options-grid {
                grid-template-columns: 1fr;
            }
            
            .detail-item {
                flex-direction: column;
                align-items: flex-start;
                gap: 0.25rem;
            }
            
            .detail-value {
                align-self: flex-end;
            }
        }
    </style>
</head>
<body>
    <div class="container">
        <!-- Header -->
        <div class="header">
            <div class="header-icon">
                <i class="fas fa-credit-card"></i>
            </div>
            <h1>Make Payment</h1>
            <p>Complete your payment for <%= propertyTitle %></p>
        </div>

        <!-- Payment Card -->
        <div class="payment-card">
            <!-- Property Info -->
            <div class="property-info">
                <h3 class="property-title"><%= propertyTitle %></h3>
                <div class="owner-info">
                    <i class="fas fa-user"></i>
                    <span>Owner: <%= ownerName %></span>
                </div>
            </div>

            <!-- Payment Details -->
            <div class="payment-details">
                <div class="details-grid">
                    <div class="detail-item">
                        <div class="detail-label">
                            <i class="fas fa-file-contract"></i>
                            <span>Agreement Type</span>
                        </div>
                        <div class="detail-value"><%= "RENT".equals(type) ? "Monthly Rent" : "Lease Agreement" %></div>
                    </div>
                    
                    <div class="detail-item">
                        <div class="detail-label">
                            <i class="fas fa-hashtag"></i>
                            <span>Agreement ID</span>
                        </div>
                        <div class="detail-value">#<%= agreementId %></div>
                    </div>
                    
                    <div class="detail-item">
                        <div class="detail-label">
                            <i class="fas fa-user"></i>
                            <span>Tenant ID</span>
                        </div>
                        <div class="detail-value"><%= tenantId %></div>
                    </div>
                </div>

                <% if ("RENT".equals(type)) { %>
                    
                    <% if (firstPayment) { %>
                        <!-- First Payment (Advance + Rent) -->
                        <div class="amount-summary">
                            <div class="summary-header">
                                <div class="summary-title">First Payment Total</div>
                                <div class="total-amount">₹<%= String.format("%,.0f", advance + rent) %></div>
                            </div>
                            <div class="breakdown">
                                Advance: ₹<%= String.format("%,.0f", advance) %> + First Month Rent: ₹<%= String.format("%,.0f", rent) %>
                            </div>
                        </div>
                        
                        <form action="PaymentServlet" method="post" class="payment-form">
                            <input type="hidden" name="agreement_id" value="<%= agreementId %>">
                            <input type="hidden" name="payment_for" value="ADVANCE_RENT">
                            <button type="submit" class="btn btn-primary">
                                <i class="fas fa-lock"></i>
                                Pay ₹<%= String.format("%,.0f", advance + rent) %>
                            </button>
                        </form>
                        
                    <% } else if (!rentPaid) { %>
                        <!-- Monthly Rent Payment -->
                        <div class="amount-summary">
                            <div class="summary-header">
                                <div class="summary-title">Monthly Rent</div>
                                <div class="total-amount">₹<%= String.format("%,.0f", rent) %></div>
                            </div>
                            <div class="breakdown">
                                Due for <%= new SimpleDateFormat("MMMM yyyy").format(new java.util.Date()) %>
                            </div>
                        </div>
                        
                        <form action="PaymentServlet" method="post" class="payment-form">
                            <input type="hidden" name="agreement_id" value="<%= agreementId %>">
                            <input type="hidden" name="payment_for" value="RENT">
                            <button type="submit" class="btn btn-primary">
                                <i class="fas fa-lock"></i>
                                Pay Rent ₹<%= String.format("%,.0f", rent) %>
                            </button>
                        </form>
                        
                    <% } else { %>
                        <!-- Rent Already Paid -->
                        <div class="status-message status-success">
                            <i class="fas fa-check-circle"></i>
                            <div>
                                <strong>Rent paid for this month</strong>
                                <div style="font-size: 0.875rem; margin-top: 0.25rem;">
                                    Thank you for your payment
                                </div>
                            </div>
                        </div>
                        
                        <div class="due-date">
                            <i class="fas fa-calendar-alt"></i>
                            Next Payment Due: <strong><%= nextDueFormatted %></strong>
                        </div>
                        
                        <button class="btn btn-disabled">
                            <i class="fas fa-check"></i>
                            Payment Complete
                        </button>
                    <% } %>
                    
                <% } else { %>
                    
                    <% if (firstPayment) { %>
                        <!-- Lease Agreement Payment -->
                        <div class="amount-summary">
                            <div class="summary-header">
                                <div class="summary-title">Lease Amount</div>
                                <div class="total-amount">₹<%= String.format("%,.0f", lease) %></div>
                            </div>
                            <div class="breakdown">
                                One-time payment for lease agreement
                            </div>
                        </div>
                        
                        <form action="PaymentServlet" method="post" class="payment-form">
                            <input type="hidden" name="agreement_id" value="<%= agreementId %>">
                            <input type="hidden" name="payment_for" value="LEASE">
                            <button type="submit" class="btn btn-primary">
                                <i class="fas fa-lock"></i>
                                Pay Lease ₹<%= String.format("%,.0f", lease) %>
                            </button>
                        </form>
                        
                    <% } else { %>
                        <!-- Lease Already Paid -->
                        <div class="status-message status-success">
                            <i class="fas fa-check-circle"></i>
                            <div>
                                <strong>Lease payment completed</strong>
                                <div style="font-size: 0.875rem; margin-top: 0.25rem;">
                                    Your lease agreement is now active
                                </div>
                            </div>
                        </div>
                        
                        <button class="btn btn-disabled">
                            <i class="fas fa-check"></i>
                            Payment Complete
                        </button>
                    <% } %>
                    
                <% } %>

                <!-- Payment Options -->
                <div class="payment-options">
                    <div class="options-title">Payment Methods</div>
                    <div class="options-grid">
                        <div class="option-btn">
                            <div class="option-icon">
                                <i class="fab fa-cc-paypal"></i>
                            </div>
                            <div class="option-label">PayPal</div>
                        </div>
                        <div class="option-btn">
                            <div class="option-icon">
                                <i class="fas fa-credit-card"></i>
                            </div>
                            <div class="option-label">Credit Card</div>
                        </div>
                        <div class="option-btn">
                            <div class="option-icon">
                                <i class="fas fa-university"></i>
                            </div>
                            <div class="option-label">Net Banking</div>
                        </div>
                        <div class="option-btn">
                            <div class="option-icon">
                                <i class="fas fa-mobile-alt"></i>
                            </div>
                            <div class="option-label">UPI</div>
                        </div>
                        <div class="option-btn">
                            <div class="option-icon">
                                <i class="fas fa-wallet"></i>
                            </div>
                            <div class="option-label">Wallet</div>
                        </div>
                        <div class="option-btn">
                            <div class="option-icon">
                                <i class="fas fa-qrcode"></i>
                            </div>
                            <div class="option-label">QR Code</div>
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <!-- Back Button -->
        <a href="tenantAgreement.jsp" class="back-btn">
            <i class="fas fa-arrow-left"></i>
            Back to Agreements
        </a>
    </div>

    <script>
        // Add hover effects to payment options
        document.querySelectorAll('.option-btn').forEach(btn => {
            btn.addEventListener('mouseenter', function() {
                this.style.transform = 'translateY(-2px)';
                this.style.boxShadow = '0 4px 12px rgba(0,0,0,0.1)';
            });
            
            btn.addEventListener('mouseleave', function() {
                this.style.transform = 'translateY(0)';
                this.style.boxShadow = 'none';
            });
        });

        // Form submission animation
        document.querySelectorAll('form').forEach(form => {
            form.addEventListener('submit', function(e) {
                const button = this.querySelector('button[type="submit"]');
                const originalText = button.innerHTML;
                
                button.innerHTML = '<i class="fas fa-spinner fa-spin"></i> Processing...';
                button.disabled = true;
                
                // Simulate processing delay (remove in production)
                setTimeout(() => {
                    button.innerHTML = originalText;
                    button.disabled = false;
                }, 2000);
            });
        });

        // Add click handler to payment options
        document.querySelectorAll('.option-btn').forEach((btn, index) => {
            btn.addEventListener('click', function() {
                const options = ['PayPal', 'Credit Card', 'Net Banking', 'UPI', 'Wallet', 'QR Code'];
                alert(`Payment method selected: ${options[index]}\n\nThis payment method will be used for your transaction.`);
            });
        });
    </script>
</body>
</html>

<%
} catch (Exception e) {
    e.printStackTrace();
%>
<div style="padding: 3rem; text-align: center; max-width: 500px; margin: 0 auto;">
    <div style="color: #ef4444; margin-bottom: 1rem;">
        <i class="fas fa-exclamation-triangle fa-3x"></i>
    </div>
    <h2 style="color: #1e293b; margin-bottom: 0.5rem;">Unable to Process Payment</h2>
    <p style="color: #64748b; margin-bottom: 1.5rem;">There was an error loading the payment details. Please try again.</p>
    <a href="tenantAgreement.jsp" style="display: inline-flex; align-items: center; gap: 0.5rem; padding: 0.75rem 1.5rem; background: #2563eb; color: white; text-decoration: none; border-radius: 8px; font-weight: 500;">
        <i class="fas fa-arrow-left"></i>
        Back to Agreements
    </a>
</div>
<%
} finally {
    if (rs != null) try { rs.close(); } catch (Exception e) {}
    if (ps != null) try { ps.close(); } catch (Exception e) {}
    if (con != null) try { con.close(); } catch (Exception e) {}
}
%>