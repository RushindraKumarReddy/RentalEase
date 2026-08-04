<%@ page import="java.sql.*" %>
<%@ page import="db.DBConnection" %>
<%@ page import="java.text.DecimalFormat" %>
<%@ page session="true" %>

<%
if (session == null || session.getAttribute("owner_id") == null) {
    response.sendRedirect("login.jsp");
    return;
}

int ownerId = (Integer) session.getAttribute("owner_id");
int agreementId = Integer.parseInt(request.getParameter("agreement_id"));

String settlementParam = request.getParameter("settlementAmount");
double settlementAmount = 0;

if (settlementParam != null && !settlementParam.isEmpty()) {
    settlementAmount = Double.parseDouble(settlementParam);
}

double refundAmount = Math.abs(settlementAmount);
DecimalFormat df = new DecimalFormat("#,##0.00");

Connection con = null;
PreparedStatement ps = null;
ResultSet rs = null;
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Refund Settlement | Property Management</title>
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
            max-width: 600px;
        }
        
        .refund-card {
            background: white;
            border-radius: 20px;
            box-shadow: 0 20px 40px rgba(0, 0, 0, 0.1);
            overflow: hidden;
            transition: transform 0.3s ease;
        }
        
        .refund-card:hover {
            transform: translateY(-5px);
        }
        
        .card-header {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            padding: 30px;
            text-align: center;
        }
        
        .card-header h1 {
            font-size: 28px;
            font-weight: 600;
            margin-bottom: 10px;
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 15px;
        }
        
        .card-header h1 i {
            font-size: 32px;
        }
        
        .card-header p {
            opacity: 0.9;
            font-size: 15px;
        }
        
        .card-body {
            padding: 35px;
        }
        
        .alert-banner {
            background: linear-gradient(to right, #ffecd2, #fcb69f);
            border-left: 4px solid #ff7e5f;
            border-radius: 12px;
            padding: 20px;
            margin-bottom: 25px;
            display: flex;
            align-items: flex-start;
            gap: 15px;
        }
        
        .alert-banner i {
            color: #ff7e5f;
            font-size: 22px;
            flex-shrink: 0;
            margin-top: 2px;
        }
        
        .alert-content h3 {
            color: #d9480f;
            margin-bottom: 5px;
            font-weight: 600;
        }
        
        .alert-content p {
            color: #a65a2a;
            font-size: 14px;
            line-height: 1.5;
        }
        
        .info-grid {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 20px;
            margin-bottom: 30px;
        }
        
        .info-item {
            background: #f8f9ff;
            border-radius: 12px;
            padding: 20px;
            border-left: 4px solid #667eea;
        }
        
        .info-label {
            color: #5a6c7d;
            font-size: 13px;
            font-weight: 500;
            text-transform: uppercase;
            letter-spacing: 0.5px;
            margin-bottom: 8px;
            display: flex;
            align-items: center;
            gap: 8px;
        }
        
        .info-label i {
            font-size: 14px;
        }
        
        .info-value {
            color: #2d3748;
            font-size: 18px;
            font-weight: 600;
        }
        
        .refund-amount-section {
            background: linear-gradient(to right, #f0fff4, #dcfce7);
            border-radius: 15px;
            padding: 25px;
            margin-bottom: 30px;
            border: 2px dashed #27ae60;
            text-align: center;
        }
        
        .refund-title {
            color: #1e824c;
            font-size: 16px;
            font-weight: 600;
            margin-bottom: 15px;
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 10px;
        }
        
        .amount-input-container {
            position: relative;
            max-width: 300px;
            margin: 0 auto;
        }
        
        .currency-symbol {
            position: absolute;
            left: 20px;
            top: 50%;
            transform: translateY(-50%);
            font-size: 24px;
            font-weight: 700;
            color: #27ae60;
        }
        
        .amount-input {
            width: 100%;
            padding: 18px 20px 18px 50px;
            border: 2px solid #27ae60;
            border-radius: 12px;
            font-size: 24px;
            font-weight: 700;
            text-align: center;
            color: #1e824c;
            background: white;
            transition: all 0.3s ease;
        }
        
        .amount-input:focus {
            outline: none;
            border-color: #2ecc71;
            box-shadow: 0 0 0 3px rgba(46, 204, 113, 0.2);
        }
        
        .amount-hint {
            font-size: 13px;
            color: #6b7280;
            margin-top: 10px;
        }
        
        .btn-submit {
            background: linear-gradient(to right, #27ae60, #219653);
            color: white;
            border: none;
            padding: 18px;
            border-radius: 12px;
            font-size: 17px;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.3s ease;
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 12px;
            width: 100%;
            box-shadow: 0 4px 15px rgba(39, 174, 96, 0.3);
        }
        
        .btn-submit:hover {
            background: linear-gradient(to right, #219653, #1e874b);
            transform: translateY(-2px);
            box-shadow: 0 6px 20px rgba(39, 174, 96, 0.4);
        }
        
        .btn-submit:active {
            transform: translateY(0);
        }
        
        .btn-submit i {
            font-size: 20px;
        }
        
        .hidden-inputs {
            display: none;
        }
        
        .warning-note {
            background: #fff9db;
            border-radius: 10px;
            padding: 15px;
            margin-top: 25px;
            border-left: 4px solid #f59f00;
        }
        
        .warning-note p {
            color: #8a6d3b;
            font-size: 13px;
            line-height: 1.5;
            display: flex;
            align-items: flex-start;
            gap: 10px;
        }
        
        .warning-note i {
            color: #f59f00;
            font-size: 16px;
            flex-shrink: 0;
            margin-top: 2px;
        }
        
        .error-message {
            background: #fee;
            border-radius: 12px;
            padding: 25px;
            text-align: center;
            border-left: 4px solid #e74c3c;
        }
        
        .error-message i {
            font-size: 48px;
            color: #e74c3c;
            margin-bottom: 15px;
        }
        
        .error-message h3 {
            color: #c0392b;
            margin-bottom: 10px;
        }
        
        .error-message p {
            color: #a93226;
            font-size: 14px;
        }
        
        .agreement-badge {
            display: inline-block;
            padding: 6px 15px;
            border-radius: 20px;
            font-size: 13px;
            font-weight: 600;
            text-transform: uppercase;
            margin-left: 10px;
        }
        
        .badge-rent {
            background: #dbeafe;
            color: #1e40af;
        }
        
        .badge-lease {
            background: #fce7f3;
            color: #9d174d;
        }
        
        @media (max-width: 768px) {
            .info-grid {
                grid-template-columns: 1fr;
                gap: 15px;
            }
            
            .card-header, .card-body {
                padding: 25px;
            }
            
            .amount-input {
                font-size: 20px;
                padding: 15px 15px 15px 45px;
            }
        }
        
        @media (max-width: 480px) {
            .card-header h1 {
                font-size: 24px;
            }
            
            .amount-input {
                font-size: 18px;
            }
        }
    </style>
</head>
<body>
    <div class="container">
        <div class="refund-card">
            <div class="card-header">
                <h1><i class="fas fa-money-check-alt"></i> Refund Settlement</h1>
                <p>Process refund payment to tenant</p>
            </div>
            
            <div class="card-body">
                <%
                try {
                    con = DBConnection.getConnection();

                    String sql =
                        "SELECT pr.request_id, t.tenant_id, t.name AS tenant_name, " +
                        "a.agreement_type, a.advance_amount, a.lease_amount " +
                        "FROM agreement a " +
                        "JOIN property_request pr ON a.request_id = pr.request_id " +
                        "JOIN tenant t ON a.tenant_id = t.tenant_id " +
                        "WHERE a.agreement_id=? AND pr.owner_id=? AND pr.status='TERMINATED'";

                    ps = con.prepareStatement(sql);
                    ps.setInt(1, agreementId);
                    ps.setInt(2, ownerId);
                    rs = ps.executeQuery();

                    if (!rs.next()) {
                %>
                
                <div class="error-message">
                    <i class="fas fa-exclamation-triangle"></i>
                    <h3>Invalid Agreement</h3>
                    <p>This agreement is either already settled or you don't have permission to access it.</p>
                </div>
                
                <%
                    } else {
                        int requestId = rs.getInt("request_id");
                        int tenantId = rs.getInt("tenant_id");
                        String tenantName = rs.getString("tenant_name");
                        String type = rs.getString("agreement_type");
                        double advance = rs.getDouble("advance_amount");
                        double lease = rs.getDouble("lease_amount");
                        
                        double expectedAmount = "RENT".equals(type) ? advance : lease;
                %>
                
                <div class="alert-banner">
                    <i class="fas fa-info-circle"></i>
                    <div class="alert-content">
                        <h3>Refund Authorization</h3>
                        <p>You are about to process a refund to the tenant. Please review all details carefully before proceeding.</p>
                    </div>
                </div>
                
                <div class="info-grid">
                    <div class="info-item">
                        <div class="info-label">
                            <i class="fas fa-user"></i> TENANT
                        </div>
                        <div class="info-value"><%= tenantName %></div>
                    </div>
                    
                    <div class="info-item">
                        <div class="info-label">
                            <i class="fas fa-file-contract"></i> AGREEMENT TYPE
                        </div>
                        <div class="info-value">
                            <%= type %>
                            <span class="agreement-badge badge-<%= type.toLowerCase() %>">
                                <%= type %>
                            </span>
                        </div>
                    </div>
                    
                    <div class="info-item">
                        <div class="info-label">
                            <i class="fas fa-hashtag"></i> AGREEMENT ID
                        </div>
                        <div class="info-value">#<%= agreementId %></div>
                    </div>
                    
                    <div class="info-item">
                        <div class="info-label">
                            <i class="fas fa-hashtag"></i> TENANT ID
                        </div>
                        <div class="info-value">#<%= tenantId %></div>
                    </div>
                </div>
                
                <div class="refund-amount-section">
                    <div class="refund-title">
                        <i class="fas fa-rupee-sign"></i>
                        REFUND AMOUNT
                    </div>
                    
                    <form action="OwnerRefundServlet" method="post" id="refundForm">
                        <div class="hidden-inputs">
                            <input type="hidden" name="agreement_id" value="<%= agreementId %>">
                            <input type="hidden" name="request_id" value="<%= requestId %>">
                            <input type="hidden" name="tenant_id" value="<%= tenantId %>">
                        </div>
                        
                        <div class="amount-input-container">
                            <span class="currency-symbol">₹</span>
                            <input type="number" 
                                   step="0.01" 
                                   name="amount"
                                   value="<%= df.format(refundAmount) %>" 
                                   class="amount-input"
                                   min="0"
                                   required>
                        </div>
                        
                        <p class="amount-hint">
                            Expected refund: ₹<%= df.format(expectedAmount) %> 
                            (<%= "RENT".equals(type) ? "Advance" : "Lease" %> amount)
                        </p>
                        
                        <div class="warning-note">
                            <p>
                                <i class="fas fa-exclamation-circle"></i>
                                This action will initiate an immediate refund payment. Please ensure the amount is correct as this process cannot be reversed.
                            </p>
                        </div>
                        
                        <button type="submit" class="btn-submit" onclick="return confirmRefund()">
                            <i class="fas fa-paper-plane"></i>
                            Process Refund Payment
                        </button>
                    </form>
                </div>
                
                <%
                    }
                } catch (Exception e) {
                    e.printStackTrace();
                %>
                
                <div class="error-message">
                    <i class="fas fa-exclamation-circle"></i>
                    <h3>System Error</h3>
                    <p>An error occurred while loading settlement details. Please try again later.</p>
                </div>
                
                <%
                } finally {
                    if (rs != null) rs.close();
                    if (ps != null) ps.close();
                    if (con != null) con.close();
                }
                %>
            </div>
        </div>
    </div>
    
    <script>
        function confirmRefund() {
            const form = document.getElementById('refundForm');
            const amountInput = form.querySelector('input[name="amount"]');
            const amount = parseFloat(amountInput.value);
            
            if (isNaN(amount) || amount <= 0) {
                alert('Please enter a valid refund amount greater than ₹0.');
                amountInput.focus();
                return false;
            }
            
            const confirmation = confirm(`You are about to refund ₹${amount.toLocaleString('en-IN', {minimumFractionDigits: 2})} to the tenant.\n\nThis action is final and will initiate an immediate payment.\n\nClick OK to proceed.`);
            
            if (confirmation) {
                // Show loading state
                const button = event.target;
                const originalText = button.innerHTML;
                button.innerHTML = '<i class="fas fa-spinner fa-spin"></i> Processing Payment...';
                button.disabled = true;
                
                // Add slight delay to show loading state
                setTimeout(() => {
                    form.submit();
                }, 500);
                
                return false; // Prevent immediate submission
            }
            
            return false;
        }
        
        // Format amount input on blur
        document.addEventListener('DOMContentLoaded', function() {
            const amountInput = document.querySelector('.amount-input');
            if (amountInput) {
                amountInput.addEventListener('blur', function() {
                    const value = parseFloat(this.value);
                    if (!isNaN(value) && value >= 0) {
                        this.value = value.toFixed(2);
                    }
                });
                
                amountInput.addEventListener('input', function() {
                    if (this.value < 0) {
                        this.value = 0;
                    }
                });
            }
        });
    </script>
</body>
</html>