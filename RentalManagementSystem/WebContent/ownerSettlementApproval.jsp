<%@ page import="java.sql.*" %>
<%@ page import="db.DBConnection" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>

<%
/* 🔐 OWNER SESSION CHECK */
if (session == null || session.getAttribute("owner_id") == null) {
    response.sendRedirect("login.jsp");
    return;
}

int ownerId = (Integer) session.getAttribute("owner_id");
int agreementId = 0;
try {
    agreementId = Integer.parseInt(request.getParameter("agreement_id"));
} catch (NumberFormatException e) {
    response.sendRedirect("owner_dashboard.jsp");
    return;
}

Connection con = null;
PreparedStatement ps = null;
ResultSet rs = null;
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Settlement Approval | Property Management</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <style>
        :root {
            --primary: #4361ee;
            --primary-dark: #3a56d4;
            --secondary: #7209b7;
            --success: #2ecc71;
            --danger: #e74c3c;
            --warning: #f39c12;
            --light: #f8f9fa;
            --dark: #2c3e50;
            --gray: #6c757d;
            --gray-light: #e9ecef;
            --border-radius: 10px;
            --box-shadow: 0 4px 20px rgba(0, 0, 0, 0.08);
            --box-shadow-hover: 0 8px 30px rgba(0, 0, 0, 0.12);
            --transition: all 0.3s ease;
        }
        
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
            font-family: 'Inter', -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, Oxygen, Ubuntu, sans-serif;
        }
        
        body {
            background-color: #f5f7fb;
            color: var(--dark);
            line-height: 1.6;
            min-height: 100vh;
            padding: 20px;
        }
        
        .container {
            max-width: 1400px;
            margin: 0 auto;
            background: white;
            border-radius: var(--border-radius);
            box-shadow: var(--box-shadow);
            overflow: hidden;
            border: 1px solid var(--gray-light);
        }
        
        /* Header Styles */
        .header {
            background: linear-gradient(135deg, var(--primary) 0%, var(--primary-dark) 100%);
            color: white;
            padding: 28px 40px;
            position: relative;
            overflow: hidden;
        }
        
        .header::before {
            content: '';
            position: absolute;
            top: 0;
            right: 0;
            width: 200px;
            height: 100%;
            background: rgba(255, 255, 255, 0.1);
            transform: skewX(-15deg);
        }
        
        .header-content {
            position: relative;
            z-index: 2;
        }
        
        .header h1 {
            font-size: 28px;
            font-weight: 700;
            margin-bottom: 8px;
            display: flex;
            align-items: center;
            gap: 15px;
        }
        
        .header-icon {
            background: rgba(255, 255, 255, 0.2);
            width: 50px;
            height: 50px;
            border-radius: 12px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 22px;
            backdrop-filter: blur(10px);
        }
        
        .subtitle {
            font-size: 15px;
            opacity: 0.9;
            margin-left: 65px;
            font-weight: 400;
        }
        
        /* Content Area */
        .content {
            padding: 35px;
        }
        
        /* Info Card */
        .info-card {
            background: linear-gradient(135deg, #f8f9ff 0%, #f0f2ff 100%);
            border-radius: var(--border-radius);
            padding: 25px;
            margin-bottom: 35px;
            border-left: 5px solid var(--primary);
            display: flex;
            align-items: flex-start;
            gap: 15px;
            box-shadow: 0 3px 15px rgba(67, 97, 238, 0.08);
        }
        
        .info-icon {
            color: var(--primary);
            font-size: 22px;
            margin-top: 3px;
        }
        
        .info-content h3 {
            font-size: 18px;
            font-weight: 600;
            margin-bottom: 10px;
            color: var(--dark);
        }
        
        .info-content p {
            color: var(--gray);
            font-size: 15px;
            margin-bottom: 8px;
        }
        
        /* Table Styles */
        .table-container {
            overflow-x: auto;
            border-radius: var(--border-radius);
            border: 1px solid var(--gray-light);
            box-shadow: 0 2px 10px rgba(0, 0, 0, 0.04);
            margin-bottom: 30px;
        }
        
        .settlement-table {
            width: 100%;
            border-collapse: separate;
            border-spacing: 0;
            min-width: 1000px;
        }
        
        .settlement-table thead {
            background: linear-gradient(135deg, var(--primary) 0%, var(--primary-dark) 100%);
        }
        
        .settlement-table th {
            padding: 20px 25px;
            text-align: left;
            font-weight: 600;
            color: white;
            font-size: 15px;
            text-transform: uppercase;
            letter-spacing: 0.5px;
            border: none;
        }
        
        .settlement-table th:first-child {
            border-top-left-radius: var(--border-radius);
        }
        
        .settlement-table th:last-child {
            border-top-right-radius: var(--border-radius);
        }
        
        .settlement-table td {
            padding: 25px;
            border-bottom: 1px solid var(--gray-light);
            vertical-align: top;
            background: white;
        }
        
        .settlement-table tbody tr {
            transition: var(--transition);
        }
        
        .settlement-table tbody tr:hover {
            background-color: #fafbff;
            transform: translateY(-2px);
            box-shadow: 0 5px 15px rgba(0, 0, 0, 0.05);
        }
        
        .settlement-table tbody tr:last-child td {
            border-bottom: none;
        }
        
        /* Property & Tenant Info */
        .property-info {
            display: flex;
            align-items: center;
            gap: 15px;
        }
        
        .property-icon {
            width: 50px;
            height: 50px;
            background: linear-gradient(135deg, #e3e7ff 0%, #d6dcff 100%);
            border-radius: 10px;
            display: flex;
            align-items: center;
            justify-content: center;
            color: var(--primary);
            font-size: 20px;
        }
        
        .property-details h4 {
            font-size: 16px;
            font-weight: 600;
            color: var(--dark);
            margin-bottom: 5px;
        }
        
        .property-meta {
            display: flex;
            gap: 15px;
            font-size: 13px;
            color: var(--gray);
        }
        
        .meta-item {
            display: flex;
            align-items: center;
            gap: 5px;
        }
        
        .tenant-info {
            display: flex;
            align-items: center;
            gap: 15px;
        }
        
        .tenant-avatar {
            width: 50px;
            height: 50px;
            background: linear-gradient(135deg, #f0e7ff 0%, #e6d9ff 100%);
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            color: var(--secondary);
            font-size: 20px;
            font-weight: 600;
        }
        
        .tenant-details h4 {
            font-size: 16px;
            font-weight: 600;
            color: var(--secondary);
            margin-bottom: 5px;
        }
        
        .tenant-id {
            font-size: 13px;
            color: var(--gray);
        }
        
        /* Amount Display */
        .amount-display {
            font-size: 26px;
            font-weight: 700;
            color: var(--success);
            display: flex;
            align-items: center;
            gap: 8px;
        }
        
        .amount-display::before {
            content: "₹";
            font-size: 20px;
            opacity: 0.9;
        }
        
        .agreement-type {
            display: inline-block;
            padding: 6px 15px;
            background: var(--gray-light);
            border-radius: 20px;
            font-size: 13px;
            font-weight: 600;
            color: var(--gray);
            margin-top: 10px;
        }
        
        /* Form Styles */
        .refund-form {
            display: flex;
            flex-direction: column;
            gap: 20px;
        }
        
        .form-group {
            display: flex;
            flex-direction: column;
            gap: 10px;
        }
        
        .form-group label {
            font-weight: 600;
            color: var(--dark);
            font-size: 14px;
            display: flex;
            align-items: center;
            gap: 8px;
        }
        
        .form-group label i {
            color: var(--primary);
        }
        
        .input-with-icon {
            position: relative;
            display: flex;
            align-items: center;
        }
        
        .currency-icon {
            position: absolute;
            left: 15px;
            color: var(--gray);
            font-weight: 600;
            font-size: 16px;
            pointer-events: none;
        }
        
        .amount-input {
            padding: 14px 15px 14px 40px;
            border: 2px solid var(--gray-light);
            border-radius: 8px;
            font-size: 17px;
            font-weight: 600;
            color: var(--dark);
            width: 100%;
            transition: var(--transition);
            background: white;
        }
        
        .amount-input:focus {
            outline: none;
            border-color: var(--primary);
            box-shadow: 0 0 0 3px rgba(67, 97, 238, 0.15);
        }
        
        .submit-btn {
            background: linear-gradient(135deg, var(--success) 0%, #27ae60 100%);
            color: white;
            border: none;
            padding: 16px 30px;
            border-radius: 8px;
            font-size: 16px;
            font-weight: 600;
            cursor: pointer;
            transition: var(--transition);
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 12px;
            width: 100%;
            letter-spacing: 0.5px;
        }
        
        .submit-btn:hover {
            background: linear-gradient(135deg, #27ae60 0%, #219653 100%);
            transform: translateY(-3px);
            box-shadow: 0 7px 20px rgba(46, 204, 113, 0.25);
        }
        
        .submit-btn:active {
            transform: translateY(-1px);
        }
        
        /* No Data & Error States */
        .no-data {
            text-align: center;
            padding: 60px 20px;
            color: var(--gray);
        }
        
        .no-data-icon {
            font-size: 70px;
            margin-bottom: 20px;
            opacity: 0.3;
            color: var(--primary);
        }
        
        .no-data h3 {
            font-size: 20px;
            margin-bottom: 10px;
            color: var(--dark);
        }
        
        .no-data p {
            font-size: 15px;
            max-width: 500px;
            margin: 0 auto;
            line-height: 1.7;
        }
        
        .error-message {
            background: linear-gradient(135deg, #ffeaea 0%, #ffdbdb 100%);
            border-radius: var(--border-radius);
            padding: 25px;
            border-left: 5px solid var(--danger);
            display: flex;
            align-items: flex-start;
            gap: 15px;
            margin-bottom: 30px;
        }
        
        .error-icon {
            color: var(--danger);
            font-size: 22px;
            margin-top: 3px;
        }
        
        .error-content h3 {
            font-size: 18px;
            font-weight: 600;
            margin-bottom: 8px;
            color: #c0392b;
        }
        
        .error-content p {
            color: #a93226;
            font-size: 15px;
            line-height: 1.6;
        }
        
        /* Back Link */
        .back-link {
            display: inline-flex;
            align-items: center;
            gap: 10px;
            color: var(--primary);
            text-decoration: none;
            font-weight: 600;
            font-size: 15px;
            padding: 12px 25px;
            background: white;
            border: 2px solid var(--gray-light);
            border-radius: 8px;
            transition: var(--transition);
        }
        
        .back-link:hover {
            background: var(--primary);
            color: white;
            border-color: var(--primary);
            transform: translateY(-2px);
            box-shadow: 0 5px 15px rgba(67, 97, 238, 0.2);
        }
        
        /* Responsive */
        @media (max-width: 1200px) {
            .content {
                padding: 25px;
            }
            
            .settlement-table th,
            .settlement-table td {
                padding: 20px;
            }
        }
        
        @media (max-width: 768px) {
            body {
                padding: 10px;
            }
            
            .header {
                padding: 25px;
            }
            
            .content {
                padding: 20px;
            }
            
            .info-card,
            .error-message {
                flex-direction: column;
                gap: 15px;
            }
            
            .property-info,
            .tenant-info {
                flex-direction: column;
                align-items: flex-start;
                gap: 10px;
            }
            
            .property-meta {
                flex-direction: column;
                gap: 8px;
            }
            
            .back-link {
                width: 100%;
                justify-content: center;
            }
        }
        
        /* Animation */
        @keyframes fadeIn {
            from { opacity: 0; transform: translateY(20px); }
            to { opacity: 1; transform: translateY(0); }
        }
        
        .container {
            animation: fadeIn 0.5s ease-out;
        }
        
        /* Status Badge */
        .status-badge {
            display: inline-block;
            padding: 6px 15px;
            border-radius: 20px;
            font-size: 12px;
            font-weight: 700;
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }
        
        .status-terminated {
            background: rgba(231, 76, 60, 0.1);
            color: var(--danger);
        }
    </style>
</head>
<body>
    <div class="container">
        <div class="header">
            <div class="header-content">
                <h1>
                    <div class="header-icon">
                        <i class="fas fa-handshake"></i>
                    </div>
                    Settlement Approval
                </h1>
                <div class="subtitle">
                    Review and approve refund amounts for terminated agreements
                </div>
            </div>
        </div>
        
        <div class="content">
            <div class="info-card">
                <div class="info-icon">
                    <i class="fas fa-info-circle"></i>
                </div>
                <div class="info-content">
                    <h3>Settlement Process Information</h3>
                    <p>This page displays terminated agreements requiring settlement approval.</p>
                    <p>Please review the calculated refund amount and adjust if necessary before approving. Once approved, the refund will be processed immediately.</p>
                </div>
            </div>

            <div class="table-container">
                <table class="settlement-table">
                    <thead>
                        <tr>
                            <th>Property Details</th>
                            <th>Tenant Information</th>
                            <th>Settlement Amount</th>
                            <th>Approval Action</th>
                        </tr>
                    </thead>
                    <tbody>
                        <%
                        boolean hasData = false;
                        try {
                            con = DBConnection.getConnection();

                            String sql =
                                "SELECT pr.settlement_amount,pr.request_id, p.title, a.agreement_id, a.lease_amount ,a.agreement_type, a.advance_amount, t.name AS tenant_name ,t.tenant_id " +
                                "FROM property_request pr " +
                                "JOIN properties p ON pr.property_id = p.property_id " +
                                "JOIN agreement a ON pr.request_id = a.request_id " +
                                "JOIN tenant t ON pr.tenant_id = t.tenant_id " +
                                "WHERE pr.owner_id=? AND pr.status='TERMINATED' AND a.agreement_id=?";

                            ps = con.prepareStatement(sql);
                            ps.setInt(1, ownerId);
                            ps.setInt(2, agreementId);
                            rs = ps.executeQuery();

                            while (rs.next()) {
                                hasData = true;
                                int requestId = rs.getInt("request_id");
                                int refundableAmount = "RENT".equals(rs.getString("agreement_type"))?rs.getInt("advance_amount"):rs.getInt("lease_amount");
                                int tenantId = rs.getInt("tenant_id");
                                String tenantName = rs.getString("tenant_name");
                                String initials = tenantName.substring(0, Math.min(2, tenantName.length())).toUpperCase();
                        %>
                        
                        <tr>
                            <td>
                                <div class="property-info">
                                    <div class="property-icon">
                                        <i class="fas fa-building"></i>
                                    </div>
                                    <div class="property-details">
                                        <h4><%= rs.getString("title") %></h4>
                                        <div class="property-meta">
                                            <div class="meta-item">
                                                <i class="fas fa-file-contract"></i>
                                                <span>Agreement #<%= rs.getInt("agreement_id") %></span>
                                            </div>
                                            <div class="meta-item">
                                                <i class="fas fa-tag"></i>
                                                <span><%= rs.getString("agreement_type") %></span>
                                            </div>
                                        </div>
                                        <div class="status-badge status-terminated">
                                            <i class="fas fa-times-circle"></i> Terminated
                                        </div>
                                    </div>
                                </div>
                            </td>
                            <td>
                                <div class="tenant-info">
                                    <div class="tenant-avatar">
                                        <%= initials %>
                                    </div>
                                    <div class="tenant-details">
                                        <h4><%= tenantName %></h4>
                                        <div class="tenant-id">
                                            <i class="fas fa-id-card"></i> Tenant ID: <%= tenantId %>
                                        </div>
                                    </div>
                                </div>
                            </td>
                            <td>
                                <div class="amount-display"><%= String.format("%,d", refundableAmount) %></div>
                                <div class="agreement-type">
                                    <%= rs.getString("agreement_type") %> Agreement
                                </div>
                            </td>
                            <td>
                                <form class="refund-form" action="OwnerSettlementApprovalServlet" method="post">
                                    <input type="hidden" name="request_id" value="<%= requestId %>">
                                    <input type="hidden" name="agreement_id" value="<%= agreementId %>">
                                    <input type="hidden" name="tenant_id" value="<%= tenantId %>">
                                    
                                    <div class="form-group">
                                        <label for="refund_amount_<%= requestId %>">
                                            <i class="fas fa-money-bill-wave"></i> Refund Amount
                                        </label>
                                        <div class="input-with-icon">
                                            <span class="currency-icon">₹</span>
                                            <input type="number"
                                                   id="refund_amount_<%= requestId %>"
                                                   name="refund_amount"
                                                   class="amount-input"
                                                   value="<%= refundableAmount %>"
                                                   min="0"
                                                   step="100"
                                                   required>
                                        </div>
                                    </div>
                                    
                                    <button type="submit" class="submit-btn">
                                        <i class="fas fa-check-circle"></i>
                                        Approve & Process Refund
                                    </button>
                                </form>
                            </td>
                        </tr>
                        
                        <%
                            }
                            
                            if (!hasData) {
                        %>
                        <tr>
                            <td colspan="4">
                                <div class="no-data">
                                    <div class="no-data-icon">
                                        <i class="fas fa-file-contract"></i>
                                    </div>
                                    <h3>No Settlement Requests Found</h3>
                                    <p>There are no terminated agreements requiring settlement approval at this time. The agreement may already be settled or is not in terminated status.</p>
                                </div>
                            </td>
                        </tr>
                        <%
                            }
                            
                        } catch (Exception e) {
                            e.printStackTrace();
                        %>
                        <tr>
                            <td colspan="4">
                                <div class="error-message">
                                    <div class="error-icon">
                                        <i class="fas fa-exclamation-triangle"></i>
                                    </div>
                                    <div class="error-content">
                                        <h3>Error Loading Settlement Details</h3>
                                        <p>Unable to load settlement information due to a system error. Please try again later or contact our support team for assistance.</p>
                                    </div>
                                </div>
                            </td>
                        </tr>
                        <%
                        } finally {
                            if (rs != null) rs.close();
                            if (ps != null) ps.close();
                            if (con != null) con.close();
                        }
                        %>
                    </tbody>
                </table>
            </div>
            
            <a href="ownerDashboard.jsp" class="back-link">
                <i class="fas fa-arrow-left"></i> Back to Dashboard
            </a>
        </div>
    </div>
    
    <script>
        // Input validation and formatting
        document.querySelectorAll('.amount-input').forEach(input => {
            input.addEventListener('change', function() {
                if (this.value < 0) {
                    this.value = 0;
                }
                
                const rawValue = this.value.replace(/,/g, '');
                if (rawValue) {
                    const formattedValue = parseInt(rawValue).toLocaleString('en-IN');
                    this.value = formattedValue;
                }
            });
            
            input.addEventListener('blur', function() {
                const rawValue = this.value.replace(/,/g, '');
                if (rawValue) {
                    const formattedValue = parseInt(rawValue).toLocaleString('en-IN');
                    this.value = formattedValue;
                }
            });
            
            input.addEventListener('focus', function() {
                this.value = this.value.replace(/,/g, '');
            });
            
            input.addEventListener('input', function() {
                const rawValue = this.value.replace(/,/g, '');
                if (rawValue && !isNaN(rawValue)) {
                    this.value = parseInt(rawValue).toLocaleString('en-IN');
                }
            });
        });
        
        // Form submission confirmation with enhanced dialog
        document.querySelectorAll('.refund-form').forEach(form => {
            form.addEventListener('submit', function(e) {
                e.preventDefault();
                
                const amountInput = this.querySelector('input[name="refund_amount"]');
                const rawAmount = amountInput.value.replace(/,/g, '');
                const tenantName = this.closest('tr').querySelector('.tenant-details h4').textContent;
                const propertyName = this.closest('tr').querySelector('.property-details h4').textContent;
                
                const confirmationMessage = `
                    <div style="padding: 20px;">
                        <div style="font-size: 48px; color: #2ecc71; text-align: center; margin-bottom: 15px;">
                            <i class="fas fa-check-circle"></i>
                        </div>
                        <h3 style="margin-bottom: 15px; color: #2c3e50;">Confirm Settlement Approval</h3>
                        <p style="margin-bottom: 10px; color: #555;">You are about to approve a refund for:</p>
                        <div style="background: #f8f9fa; padding: 15px; border-radius: 8px; margin-bottom: 20px;">
                            <p><strong>Property:</strong> ${propertyName}</p>
                            <p><strong>Tenant:</strong> ${tenantName}</p>
                            <p><strong>Refund Amount:</strong> ₹${parseInt(rawAmount).toLocaleString('en-IN')}</p>
                        </div>
                        <p style="color: #e74c3c; font-weight: 600;">
                            <i class="fas fa-exclamation-triangle"></i> This action cannot be undone.
                        </p>
                    </div>
                `;
                
                // Create custom modal
                const modal = document.createElement('div');
                modal.style.cssText = `
                    position: fixed;
                    top: 0;
                    left: 0;
                    width: 100%;
                    height: 100%;
                    background: rgba(0,0,0,0.5);
                    display: flex;
                    align-items: center;
                    justify-content: center;
                    z-index: 1000;
                    animation: fadeIn 0.3s ease;
                `;
                
                modal.innerHTML = `
                    <div style="background: white; border-radius: 15px; max-width: 500px; width: 90%; overflow: hidden; box-shadow: 0 10px 40px rgba(0,0,0,0.2);">
                        ${confirmationMessage}
                        <div style="display: flex; border-top: 1px solid #eee; padding: 20px;">
                            <button id="confirmBtn" style="flex: 1; background: linear-gradient(135deg, #2ecc71 0%, #27ae60 100%); color: white; border: none; padding: 14px; border-radius: 8px; font-weight: 600; cursor: pointer; margin-right: 10px;">
                                <i class="fas fa-check"></i> Confirm Approval
                            </button>
                            <button id="cancelBtn" style="flex: 1; background: #e9ecef; color: #495057; border: none; padding: 14px; border-radius: 8px; font-weight: 600; cursor: pointer;">
                                <i class="fas fa-times"></i> Cancel
                            </button>
                        </div>
                    </div>
                `;
                
                document.body.appendChild(modal);
                
                modal.querySelector('#confirmBtn').addEventListener('click', () => {
                    this.submit();
                });
                
                modal.querySelector('#cancelBtn').addEventListener('click', () => {
                    document.body.removeChild(modal);
                });
                
                modal.addEventListener('click', (event) => {
                    if (event.target === modal) {
                        document.body.removeChild(modal);
                    }
                });
            });
        });
        
        // Add fade-in animation to rows
        document.addEventListener('DOMContentLoaded', function() {
            const rows = document.querySelectorAll('.settlement-table tbody tr');
            rows.forEach((row, index) => {
                row.style.animationDelay = `${index * 0.1}s`;
                row.style.animation = 'fadeIn 0.5s ease-out forwards';
            });
        });
    </script>
</body>
</html>