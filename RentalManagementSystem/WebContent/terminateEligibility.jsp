<%@ page import="java.sql.*" %>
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
PreparedStatement a = null;
ResultSet ar = null;
PreparedStatement r = null;
ResultSet rr = null;

try {
    con = DriverManager.getConnection(
        "jdbc:mysql://localhost:3306/rental_management","root","root"
    );
    
    /* 🔍 FETCH AGREEMENT */
    a = con.prepareStatement(
        "SELECT agreement_type, advance_amount, lease_amount, status " +
        "FROM agreement WHERE agreement_id=? AND tenant_id=?"
    );
    a.setInt(1, agreementId);
    a.setInt(2, tenantId);
    ar = a.executeQuery();

    if (!ar.next()) {
        out.println("<div class='alert alert-danger'>Invalid agreement or access denied.</div>");
        return;
    }

    String type = ar.getString("agreement_type");
    double advance = ar.getDouble("advance_amount");
    double lease = ar.getDouble("lease_amount");
    String status = ar.getString("status");

    /* 💰 RENT PAID CHECK (ONLY FOR RENT) */
    boolean rentPaid = true;

    if ("RENT".equals(type)) {
        r = con.prepareStatement(
            "SELECT COUNT(*) FROM payments WHERE agreement_id=? " +
            "AND payment_for='RENT' " +
            "AND MONTH(paid_at)=MONTH(CURDATE()) " +
            "AND YEAR(paid_at)=YEAR(CURDATE())"
        );
        r.setInt(1, agreementId);
        rr = r.executeQuery();
        rr.next();
        rentPaid = rr.getInt(1) > 0;
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Terminate Agreement | Rental Management</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
            font-family: 'Segoe UI', system-ui, -apple-system, sans-serif;
        }
        
        body {
            background: linear-gradient(135deg, #f5f7fa 0%, #c3cfe2 100%);
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 20px;
        }
        
        .container {
            width: 100%;
            max-width: 480px;
        }
        
        .card {
            background: white;
            border-radius: 20px;
            box-shadow: 0 15px 35px rgba(50, 50, 93, 0.1), 0 5px 15px rgba(0, 0, 0, 0.07);
            overflow: hidden;
            transition: transform 0.3s ease;
        }
        
        .card:hover {
            transform: translateY(-5px);
        }
        
        .card-header {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            padding: 25px 30px;
            text-align: center;
        }
        
        .card-header h1 {
            font-size: 24px;
            font-weight: 600;
            margin-bottom: 5px;
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 12px;
        }
        
        .card-header h1 i {
            font-size: 26px;
        }
        
        .card-header p {
            opacity: 0.9;
            font-size: 14px;
        }
        
        .card-body {
            padding: 30px;
        }
        
        .agreement-info {
            background: #f8f9ff;
            border-radius: 12px;
            padding: 20px;
            margin-bottom: 25px;
            border-left: 4px solid #667eea;
        }
        
        .info-row {
            display: flex;
            justify-content: space-between;
            margin-bottom: 12px;
            padding-bottom: 12px;
            border-bottom: 1px solid #eef1f7;
        }
        
        .info-row:last-child {
            margin-bottom: 0;
            padding-bottom: 0;
            border-bottom: none;
        }
        
        .info-label {
            color: #5a6c7d;
            font-weight: 500;
            font-size: 14px;
        }
        
        .info-value {
            color: #2d3748;
            font-weight: 600;
            font-size: 14px;
        }
        
        .status-badge {
            display: inline-block;
            padding: 4px 12px;
            border-radius: 20px;
            font-size: 12px;
            font-weight: 600;
            text-transform: uppercase;
        }
        
        .status-active {
            background: #d1fae5;
            color: #065f46;
        }
        
        .alert-box {
            padding: 18px;
            border-radius: 12px;
            margin-bottom: 25px;
            display: flex;
            align-items: flex-start;
            gap: 15px;
        }
        
        .alert-error {
            background: #fee;
            border-left: 4px solid #e74c3c;
            color: #c0392b;
        }
        
        .alert-success {
            background: #f0fff4;
            border-left: 4px solid #27ae60;
            color: #1e824c;
        }
        
        .alert-icon {
            font-size: 20px;
            flex-shrink: 0;
        }
        
        .alert-content h4 {
            margin-bottom: 5px;
            font-weight: 600;
        }
        
        .alert-content p {
            font-size: 14px;
            opacity: 0.9;
        }
        
        .refund-section {
            background: #fff9db;
            border-radius: 12px;
            padding: 20px;
            margin-bottom: 25px;
            border: 1px dashed #f59f00;
        }
        
        .refund-title {
            display: flex;
            align-items: center;
            gap: 10px;
            color: #e67700;
            margin-bottom: 10px;
            font-weight: 600;
        }
        
        .refund-amount {
            font-size: 28px;
            font-weight: 700;
            color: #d9480f;
            text-align: center;
            margin: 10px 0;
        }
        
        .refund-note {
            font-size: 12px;
            color: #8a6d3b;
            text-align: center;
            margin-top: 5px;
        }
        
        .btn {
            display: block;
            width: 100%;
            padding: 16px;
            border: none;
            border-radius: 12px;
            font-size: 16px;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.3s ease;
            text-align: center;
            text-decoration: none;
        }
        
        .btn-terminate {
            background: linear-gradient(to right, #e74c3c, #c0392b);
            color: white;
            box-shadow: 0 4px 15px rgba(231, 76, 60, 0.3);
        }
        
        .btn-terminate:hover {
            background: linear-gradient(to right, #c0392b, #a93226);
            box-shadow: 0 6px 20px rgba(231, 76, 60, 0.4);
            transform: translateY(-2px);
        }
        
        .btn-terminate:active {
            transform: translateY(0);
        }
        
        .btn-disabled {
            background: #e2e8f0;
            color: #a0aec0;
            cursor: not-allowed;
            box-shadow: none;
        }
        
        .btn-disabled:hover {
            transform: none;
            background: #e2e8f0;
        }
        
        .footer-note {
            text-align: center;
            font-size: 12px;
            color: #718096;
            margin-top: 20px;
            line-height: 1.5;
        }
        
        .warning-text {
            color: #e74c3c;
            font-weight: 500;
        }
        
        @media (max-width: 480px) {
            .card-header, .card-body {
                padding: 20px;
            }
            
            .refund-amount {
                font-size: 24px;
            }
        }
    </style>
</head>
<body>
    <div class="container">
        <div class="card">
            <div class="card-header">
                <h1><i class="fas fa-file-contract"></i> Terminate Agreement</h1>
                <p>Review and confirm agreement termination</p>
            </div>
            
            <div class="card-body">
                <!-- Agreement Information -->
                <div class="agreement-info">
                    <div class="info-row">
                        <span class="info-label">Agreement ID</span>
                        <span class="info-value">#<%= agreementId %></span>
                    </div>
                    <div class="info-row">
                        <span class="info-label">Type</span>
                        <span class="info-value"><%= type %></span>
                    </div>
                    <div class="info-row">
                        <span class="info-label">Current Status</span>
                        <span class="info-value">
                            <span class="status-badge status-active"><%= status %></span>
                        </span>
                    </div>
                </div>
                
                <% if ("RENT".equals(type) && !rentPaid) { %>
                    <!-- Rent Not Paid Warning -->
                    <div class="alert-box alert-error">
                        <div class="alert-icon">
                            <i class="fas fa-exclamation-triangle"></i>
                        </div>
                        <div class="alert-content">
                            <h4>Rent Payment Required</h4>
                            <p>You need to clear the current month's rent before you can terminate this agreement. Please make the payment and try again.</p>
                        </div>
                    </div>
                    
                    <!-- Disabled Button -->
                    <button class="btn btn-disabled" disabled>
                        <i class="fas fa-lock"></i> Cannot Terminate - Rent Pending
                    </button>
                    
                <% } else { %>
                    <!-- Eligibility Confirmation -->
                    <div class="alert-box alert-success">
                        <div class="alert-icon">
                            <i class="fas fa-check-circle"></i>
                        </div>
                        <div class="alert-content">
                            <h4>Eligible for Termination</h4>
                            <p>All requirements have been met. You may proceed with agreement termination.</p>
                        </div>
                    </div>
                    
                    <!-- Refund Information -->
                    <div class="refund-section">
                        <div class="refund-title">
                            <i class="fas fa-money-bill-wave"></i>
                            <span>Estimated Refund</span>
                        </div>
                        <div class="refund-amount">
                            ₹<%= "RENT".equals(type) ? String.format("%.2f", advance) : String.format("%.2f", lease) %>
                        </div>
                        <div class="refund-note">
                            <% if ("RENT".equals(type)) { %>
                                Advance amount will be refunded within 7-10 working days
                            <% } else { %>
                                Lease amount will be refunded within 7-10 working days
                            <% } %>
                        </div>
                    </div>
                    
                    <!-- Warning Note -->
                    <p class="warning-text">
                        <i class="fas fa-exclamation-circle"></i>
                        Note: This action cannot be undone. Once terminated, the agreement will be permanently closed.
                    </p>
                    
                    <!-- Termination Form -->
                    <form action="TenantAgreementTerminateServlet" method="post" id="terminateForm">
                        <input type="hidden" name="agreement_id" value="<%= agreementId %>">
                        <input type="hidden" name="agreement_type" value="<%= type %>">
                        
                        <button type="submit" class="btn btn-terminate" id="confirmBtn">
                            <i class="fas fa-sign-out-alt"></i> Confirm Termination
                        </button>
                    </form>
                <% } %>
                
                <!-- Footer Note -->
                <p class="footer-note">
                    By proceeding, you acknowledge that all terms and conditions have been reviewed.<br>
                    For assistance, contact support@rentalmanagement.com
                </p>
            </div>
        </div>
    </div>
    
    <script>
        // Confirmation dialog before submission
        document.getElementById('terminateForm')?.addEventListener('submit', function(e) {
            e.preventDefault();
            
            if (confirm('Are you sure you want to terminate this agreement? This action is irreversible.')) {
                // Show loading state
                const btn = document.getElementById('confirmBtn');
                const originalText = btn.innerHTML;
                btn.innerHTML = '<i class="fas fa-spinner fa-spin"></i> Processing...';
                btn.disabled = true;
                
                // Submit form after a brief delay to show loading state
                setTimeout(() => {
                    this.submit();
                }, 500);
            }
        });
    </script>
</body>
</html>

<%
} catch (SQLException e) {
    out.println("<div class='alert alert-danger'>Database error: " + e.getMessage() + "</div>");
} finally {
    // Close resources
    if (rr != null) try { rr.close(); } catch (SQLException e) {}
    if (r != null) try { r.close(); } catch (SQLException e) {}
    if (ar != null) try { ar.close(); } catch (SQLException e) {}
    if (a != null) try { a.close(); } catch (SQLException e) {}
    if (con != null) try { con.close(); } catch (SQLException e) {}
}
%>