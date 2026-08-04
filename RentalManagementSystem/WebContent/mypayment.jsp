<%@ page import="java.sql.*" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page session="true" %>

<%
HttpSession s = request.getSession(false);
if (s == null || s.getAttribute("tenant_id") == null) {
    response.sendRedirect("login.jsp");
    return;
}

int tenantId = (Integer) s.getAttribute("tenant_id");
String tenantName = (String) s.getAttribute("name");

Connection con = null;
PreparedStatement ps = null;
ResultSet rs = null;

try {
    con = DriverManager.getConnection(
        "jdbc:mysql://localhost:3306/rental_management", "root", "root");

    ps = con.prepareStatement(
        "SELECT pr.request_id, a.agreement_id, p.title, p.location, p.image, " +
        "a.agreement_type, a.status, " +
        "a.rent_amount, a.lease_amount, a.advance_amount, " +
        "pr.settlement_amount, " +
        "IFNULL(SUM(pa.amount),0) AS total_paid, " +
        "MAX(pa.paid_at) AS last_paid_date, " +
        "o.name AS owner_name, " +
        "a.next_due_date " +
        "FROM property_request pr " +
        "JOIN agreement a ON pr.request_id = a.request_id " +
        "JOIN properties p ON pr.property_id = p.property_id " +
        "JOIN owner o ON pr.owner_id = o.owner_id " +
        "LEFT JOIN payments pa ON pa.agreement_id = a.agreement_id " +
        "WHERE pr.tenant_id = ? AND pr.status IN ('COMPLETED','ACCEPTED','RENEWED','SETTLEMENT_PAID') " +
        "GROUP BY pr.request_id, a.agreement_id, p.title, p.location, p.image, " +
        "a.agreement_type, a.status, a.rent_amount, " +
        "a.lease_amount, a.advance_amount, pr.settlement_amount, o.name, a.next_due_date " +
        "ORDER BY a.next_due_date ASC"
    );

    ps.setInt(1, tenantId);
    rs = ps.executeQuery();
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>My Payments | RentalSpace</title>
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
            --radius: 8px;
        }

        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        body {
            font-family: 'Inter', -apple-system, BlinkMacSystemFont, sans-serif;
            background: #f8fafc;
            color: var(--dark);
            line-height: 1.5;
        }

        /* Layout */
        .container {
            display: flex;
            min-height: 100vh;
        }

        /* Sidebar */
        .sidebar {
            width: 240px;
            background: var(--white);
            border-right: 1px solid var(--border);
            position: fixed;
            height: 100vh;
            overflow-y: auto;
        }

        .sidebar-content {
            padding: 1.5rem;
        }

        .logo {
            display: flex;
            align-items: center;
            gap: 10px;
            margin-bottom: 2rem;
            padding-bottom: 1.5rem;
            border-bottom: 1px solid var(--border);
        }

        .logo-icon {
            width: 32px;
            height: 32px;
            background: var(--primary);
            border-radius: 6px;
            display: flex;
            align-items: center;
            justify-content: center;
            color: white;
        }

        .logo-text {
            font-size: 1.25rem;
            font-weight: 600;
            color: var(--dark);
        }

        .user-info {
            display: flex;
            align-items: center;
            gap: 12px;
            margin-bottom: 2rem;
            padding: 1rem;
            background: var(--gray-light);
            border-radius: var(--radius);
        }

        .user-avatar {
            width: 40px;
            height: 40px;
            background: var(--primary);
            border-radius: 6px;
            display: flex;
            align-items: center;
            justify-content: center;
            color: white;
            font-weight: 600;
        }

        .user-details h3 {
            font-size: 0.875rem;
            font-weight: 600;
            color: var(--dark);
            margin-bottom: 2px;
        }

        .user-details p {
            font-size: 0.75rem;
            color: var(--gray);
        }

        .nav-menu {
            display: flex;
            flex-direction: column;
            gap: 4px;
        }

        .nav-item {
            display: flex;
            align-items: center;
            gap: 10px;
            padding: 0.75rem 1rem;
            color: var(--gray);
            text-decoration: none;
            border-radius: var(--radius);
            font-size: 0.875rem;
            font-weight: 500;
            transition: all 0.2s;
        }

        .nav-item:hover {
            background: var(--gray-light);
            color: var(--dark);
        }

        .nav-item.active {
            background: var(--primary-light);
            color: var(--primary);
            font-weight: 600;
        }

        .nav-item i {
            width: 20px;
            text-align: center;
        }

        /* Main Content */
        .main-content {
            flex: 1;
            margin-left: 240px;
            padding: 2rem;
        }
		.next-due {
		    border-left: 5px solid #ef4444;
		    background: #fff7ed;
		}

        /* Header */
        .header {
            margin-bottom: 2rem;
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

        /* Stats Grid */
        .stats-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 1rem;
            margin-bottom: 2rem;
        }

        .stat-card {
            background: var(--white);
            border: 1px solid var(--border);
            border-radius: var(--radius);
            padding: 1.25rem;
            transition: all 0.2s;
        }

        .stat-card:hover {
            border-color: var(--primary);
            box-shadow: 0 4px 12px rgba(37, 99, 235, 0.1);
        }

        .stat-title {
            font-size: 0.75rem;
            color: var(--gray);
            text-transform: uppercase;
            letter-spacing: 0.5px;
            margin-bottom: 0.5rem;
        }

        .stat-value {
            font-size: 1.75rem;
            font-weight: 600;
            color: var(--dark);
            margin-bottom: 0.25rem;
        }

        .stat-icon {
            width: 40px;
            height: 40px;
            border-radius: var(--radius);
            display: flex;
            align-items: center;
            justify-content: center;
            color: white;
            margin-bottom: 0.75rem;
        }

        .icon-total { background: var(--primary); }
        .icon-paid { background: var(--success); }
        .icon-pending { background: var(--warning); }
        .icon-overdue { background: var(--danger); }

        /* Filter Section */
        .filter-section {
            background: var(--white);
            border: 1px solid var(--border);
            border-radius: var(--radius);
            padding: 1.25rem;
            margin-bottom: 2rem;
        }

        .filter-title {
            font-size: 0.875rem;
            font-weight: 600;
            color: var(--dark);
            margin-bottom: 1rem;
            display: flex;
            align-items: center;
            gap: 8px;
        }

        .filter-title i {
            color: var(--primary);
        }

        .filter-buttons {
            display: flex;
            flex-wrap: wrap;
            gap: 0.5rem;
        }

        .filter-btn {
            padding: 0.5rem 1rem;
            border: 1px solid var(--border);
            border-radius: 20px;
            background: var(--white);
            color: var(--gray);
            font-size: 0.875rem;
            font-weight: 500;
            cursor: pointer;
            transition: all 0.2s;
        }

        .filter-btn:hover {
            border-color: var(--primary);
            color: var(--primary);
        }

        .filter-btn.active {
            background: var(--primary);
            border-color: var(--primary);
            color: white;
        }

        /* Payments Container */
        .payments-container {
            background: var(--white);
            border: 1px solid var(--border);
            border-radius: var(--radius);
            overflow: hidden;
        }

        .table-header {
            padding: 1.25rem;
            border-bottom: 1px solid var(--border);
            display: flex;
            justify-content: space-between;
            align-items: center;
        }

        .table-title {
            font-size: 1rem;
            font-weight: 600;
            color: var(--dark);
        }

        /* Table */
        .table {
            width: 100%;
            border-collapse: collapse;
        }

        .table th {
            padding: 1rem;
            text-align: left;
            font-size: 0.75rem;
            font-weight: 600;
            color: var(--gray);
            text-transform: uppercase;
            letter-spacing: 0.5px;
            border-bottom: 1px solid var(--border);
            background: var(--gray-light);
        }

        .table td {
            padding: 1rem;
            border-bottom: 1px solid var(--border);
            font-size: 0.875rem;
        }

        .table tr:last-child td {
            border-bottom: none;
        }

        .table tr:hover {
            background: var(--gray-light);
        }

        /* Property Info */
        .property-info {
            display: flex;
            align-items: center;
            gap: 12px;
        }

        .property-image {
            width: 60px;
            height: 60px;
            border-radius: var(--radius);
            object-fit: cover;
            background: var(--gray-light);
        }

        .property-details h4 {
            font-size: 0.875rem;
            font-weight: 600;
            color: var(--dark);
            margin-bottom: 4px;
        }

        .property-details p {
            font-size: 0.75rem;
            color: var(--gray);
            display: flex;
            align-items: center;
            gap: 4px;
        }

        /* Agreement Badge */
        .agreement-badge {
            display: inline-block;
            padding: 4px 10px;
            border-radius: 4px;
            font-size: 0.75rem;
            font-weight: 500;
        }

        .badge-rent {
            background: #e0f2fe;
            color: #0369a1;
        }

        .badge-lease {
            background: #f3e8ff;
            color: #7c3aed;
        }

        /* Amount Display */
        .amount {
            font-size: 0.875rem;
            font-weight: 600;
            color: var(--dark);
        }

        .amount-label {
            display: block;
            font-size: 0.75rem;
            color: var(--gray);
            margin-top: 2px;
        }

        /* Status Badge */
        .status-badge {
            display: inline-flex;
            align-items: center;
            gap: 4px;
            padding: 6px 10px;
            border-radius: 4px;
            font-size: 0.75rem;
            font-weight: 500;
        }

        .status-paid {
            background: #d1fae5;
            color: #065f46;
        }

        .status-pending {
            background: #fef3c7;
            color: #92400e;
        }

        .status-overdue {
            background: #fee2e2;
            color: #991b1b;
        }

        /* Alert Badge */
        .alert-badge {
            display: inline-flex;
            align-items: center;
            gap: 4px;
            padding: 4px 8px;
            border-radius: 4px;
            font-size: 0.75rem;
            font-weight: 500;
            background: #fef3c7;
            color: #92400e;
        }

        /* Action Buttons */
        .action-buttons {
            display: flex;
            gap: 8px;
        }

        .btn {
            padding: 0.5rem 1rem;
            border: none;
            border-radius: 4px;
            font-size: 0.75rem;
            font-weight: 500;
            cursor: pointer;
            transition: all 0.2s;
            display: inline-flex;
            align-items: center;
            gap: 4px;
            text-decoration: none;
        }

        .btn-primary {
            background: var(--primary);
            color: white;
        }

        .btn-primary:hover {
            background: #1d4ed8;
        }

        .btn-success {
            background: var(--success);
            color: white;
        }

        .btn-success:hover {
            background: #059669;
        }

        .btn-disabled {
            background: var(--gray-light);
            color: var(--gray);
            cursor: not-allowed;
            border: 1px solid var(--border);
        }

        /* Owner Info */
        .owner-info {
            font-size: 0.875rem;
            color: var(--dark);
        }

        .owner-info small {
            display: block;
            color: var(--gray);
            font-size: 0.75rem;
            margin-top: 2px;
        }

        /* Next Due Date */
        .due-date {
            font-size: 0.875rem;
            color: var(--dark);
        }

        .due-date small {
            display: block;
            color: var(--gray);
            font-size: 0.75rem;
            margin-top: 2px;
        }

        /* Empty State */
        .empty-state {
            text-align: center;
            padding: 3rem 2rem;
        }

        .empty-state i {
            font-size: 3rem;
            color: var(--gray-light);
            margin-bottom: 1rem;
        }

        .empty-state h3 {
            font-size: 1.125rem;
            color: var(--dark);
            margin-bottom: 0.5rem;
        }

        .empty-state p {
            color: var(--gray);
            margin-bottom: 1.5rem;
            max-width: 400px;
            margin-left: auto;
            margin-right: auto;
        }

        /* Responsive */
        @media (max-width: 1024px) {
            .main-content {
                padding: 1.5rem;
            }
            
            .table {
                display: block;
                overflow-x: auto;
            }
        }

        @media (max-width: 768px) {
            .sidebar {
                display: none;
            }
            
            .main-content {
                margin-left: 0;
                padding: 1rem;
            }
            
            .stats-grid {
                grid-template-columns: 1fr;
            }
            
            .filter-buttons {
                justify-content: center;
            }
            
            .table-header {
                flex-direction: column;
                gap: 1rem;
                align-items: stretch;
            }
            
            .property-info {
                flex-direction: column;
                align-items: flex-start;
                gap: 8px;
            }
            
            .property-image {
                width: 100%;
                height: 120px;
            }
        }

        @media (max-width: 480px) {
            .action-buttons {
                flex-direction: column;
            }
            
            .btn {
                width: 100%;
                justify-content: center;
            }
        }
    </style>
</head>
<body>
    <div class="container">
        <!-- Sidebar -->
        <aside class="sidebar">
            <div class="sidebar-content">
                <div class="logo">
                    <div class="logo-icon">
                        <i class="fas fa-home"></i>
                    </div>
                    <div class="logo-text">RentalSpace</div>
                </div>

                <div class="user-info">
                    <div class="user-avatar">
                        <%= tenantName != null ? tenantName.substring(0, 1).toUpperCase() : "T" %>
                    </div>
                    <div class="user-details">
                        <h3><%= tenantName != null ? tenantName : "Tenant" %></h3>
                        <p>Tenant ID: <%= tenantId %></p>
                    </div>
                </div>

                <nav class="nav-menu">
                    <a href="tenantDashboard.jsp" class="nav-item">
                        <i class="fas fa-th-large"></i>
                        Dashboard
                    </a>
                    <a href="myRequests.jsp" class="nav-item">
                        <i class="fas fa-list"></i>
                        My Requests
                    </a>
                    <a href="tenantAgreement.jsp" class="nav-item">
                        <i class="fas fa-file-contract"></i>
                        Agreements
                    </a>
                    <a href="mypayment.jsp" class="nav-item active">
                        <i class="fas fa-credit-card"></i>
                        Payments
                    </a>
                    <a href="LogoutServlet" class="nav-item">
                        <i class="fas fa-sign-out-alt"></i>
                        Logout
                    </a>
                </nav>
            </div>
        </aside>

        <!-- Main Content -->
        <main class="main-content">
            <!-- Header -->
            <div class="header">
                <h1>Payment History</h1>
                <p>View and manage all your rental payments in one place</p>
            </div>

            <!-- Stats -->
            <div class="stats-grid">
                <%
                double totalPaid = 0;
                double totalDue = 0;
                int overdueCount = 0;
                java.util.List<java.util.Map<String, Object>> payments = new java.util.ArrayList<>();
                
                if (rs.isBeforeFirst()) {
                    while (rs.next()) {
                        String type = rs.getString("agreement_type");
                        String status = rs.getString("status");
                        double paid = rs.getDouble("total_paid");
                        totalPaid += paid;
                        
                        boolean canPay = false;
                        double payableAmount = 0;
                        
                        if ("ADVANCE".equals(status)) {
                            payableAmount = rs.getDouble("advance_amount")
                                            + rs.getDouble("rent_amount")
                                            - paid;
                            canPay = payableAmount > 0;
                        }
                        else if ("ACTIVE".equals(status) && "RENT".equals(type)) {
                            payableAmount = rs.getDouble("rent_amount");
                            canPay = true;
                        }
                        else if ("PAYMENT_DUE".equals(status) && "LEASE".equals(type)) {
                            payableAmount = rs.getDouble("lease_amount") - paid;
                            canPay = payableAmount > 0;
                        }
                        else if ("TERMINATED".equals(status)) {
                            payableAmount = rs.getDouble("settlement_amount") - paid;
                            canPay = payableAmount > 0;
                        }
                        
                        if (canPay) {
                            totalDue += payableAmount;
                        }
                        
                        // Check if overdue
                        Date nextDueDate = rs.getDate("next_due_date");
                        if (nextDueDate != null && canPay) {
                            java.util.Date today = new java.util.Date();
                            if (nextDueDate.before(today)) {
                                overdueCount++;
                            }
                        }
                        
                        java.util.Map<String, Object> payment = new java.util.HashMap<>();
                        payment.put("request_id", rs.getInt("request_id"));
                        payment.put("agreement_id", rs.getInt("agreement_id"));
                        payment.put("title", rs.getString("title"));
                        payment.put("location", rs.getString("location"));
                        payment.put("image", rs.getString("image"));
                        payment.put("type", type);
                        payment.put("status", status);
                        payment.put("rent_amount", rs.getDouble("rent_amount"));
                        payment.put("lease_amount", rs.getDouble("lease_amount"));
                        payment.put("advance_amount", rs.getDouble("advance_amount"));
                        payment.put("settlement_amount", rs.getDouble("settlement_amount"));
                        payment.put("total_paid", paid);
                        payment.put("last_paid_date", rs.getTimestamp("last_paid_date"));
                        payment.put("owner_name", rs.getString("owner_name"));
                        payment.put("next_due_date", nextDueDate);
                        payment.put("payable_amount", payableAmount);
                        payment.put("can_pay", canPay);
                        payments.add(payment);
                    }
                }
                %>
                
                <div class="stat-card">
                    <div class="stat-icon icon-total">
                        <i class="fas fa-file-invoice-dollar"></i>
                    </div>
                    <div class="stat-title">Total Paid</div>
                    <div class="stat-value"><%= String.format("%,.0f", totalPaid) %></div>
                </div>
                
                <div class="stat-card">
                    <div class="stat-icon icon-paid">
                        <i class="fas fa-check-circle"></i>
                    </div>
                    <div class="stat-title">Completed</div>
                    <div class="stat-value"><%= payments.size() - overdueCount %></div>
                </div>
                
                <div class="stat-card">
                    <div class="stat-icon icon-pending">
                        <i class="fas fa-clock"></i>
                    </div>
                    <div class="stat-title">Pending</div>
                    <div class="stat-value"><%= String.format("%,.0f", totalDue) %></div>
                </div>
                
                <div class="stat-card">
                    <div class="stat-icon icon-overdue">
                        <i class="fas fa-exclamation-triangle"></i>
                    </div>
                    <div class="stat-title">Overdue</div>
                    <div class="stat-value"><%= overdueCount %></div>
                </div>
            </div>

            <!-- Filter Section -->
            <div class="filter-section">
                <div class="filter-title">
                    <i class="fas fa-filter"></i>
                    Filter Payments
                </div>
                <div class="filter-buttons">
                    <button class="filter-btn active" onclick="filterPayments('all')">All</button>
                    <button class="filter-btn" onclick="filterPayments('pending')">Pending</button>
                    <button class="filter-btn" onclick="filterPayments('paid')">Paid</button>
                    <button class="filter-btn" onclick="filterPayments('overdue')">Overdue</button>
                </div>
            </div>

            <!-- Payments Table -->
            <div class="payments-container">
                <div class="table-header">
                    <div class="table-title">Payment History</div>
                </div>
                
                <table class="table">
                    <thead>
                        <tr>
                            <th>Property</th>
                            <th>Owner</th>
                            <th>Type</th>
                            <th>Total Paid</th>
                            <th>Amount Due</th>
                            <th>Next Due</th>
                            <th>Status</th>
                            <th>Action</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% if (payments.isEmpty()) { %>
                            <tr>
                                <td colspan="8">
                                    <div class="empty-state">
                                        <i class="fas fa-file-invoice-dollar"></i>
                                        <h3>No Payment Records</h3>
                                        <p>You don't have any payment records yet.</p>
                                        <a href="tenantAgreement.jsp" class="btn btn-primary">
                                            <i class="fas fa-file-contract"></i> View Agreements
                                        </a>
                                    </div>
                                </td>
                            </tr>
                        <% } else { %>
                        
                            <% for (java.util.Map<String, Object> payment : payments) { 
                                int agreementId = (Integer) payment.get("agreement_id");
                                String type = (String) payment.get("type");
                                String status = (String) payment.get("status");
                                double paid = (Double) payment.get("total_paid");
                                double payableAmount = (Double) payment.get("payable_amount");
                                boolean canPay = (Boolean) payment.get("can_pay");
                                Date nextDueDate = (Date) payment.get("next_due_date");
                                
                                String badgeClass = type.equals("RENT") ? "badge-rent" : "badge-lease";
                                String statusClass = "";
                                String statusText = "";
                                
                                if (canPay) {
                                    if (nextDueDate != null && nextDueDate.before(new java.util.Date())) {
                                        statusClass = "status-overdue";
                                        statusText = "Overdue";
                                    } else {
                                        statusClass = "status-pending";
                                        statusText = "Pending";
                                    }
                                } else {
                                    statusClass = "status-paid";
                                    statusText = "Paid";
                                }
                                
                                SimpleDateFormat sdf = new SimpleDateFormat("MMM dd, yyyy");
                                String nextDueFormatted = nextDueDate != null ? sdf.format(nextDueDate) : "N/A";
                            %>
                            <%
								java.sql.Date nearestDueDate = null;
								
								for (java.util.Map<String, Object> p : payments) {
								    Date d = (Date) p.get("next_due_date");
								    Boolean canPayTmp = (Boolean) p.get("can_pay");
								
								    if (d != null && canPayTmp) {
								        if (nearestDueDate == null || d.before(nearestDueDate)) {
								            nearestDueDate = d;
								        }
								    }
								}
								%>
                            
                            <%
								boolean isNextDue = (nearestDueDate != null && nextDueDate != null && nextDueDate.equals(nearestDueDate));
								%>
								
								<tr class="payment-row <%= isNextDue ? "next-due" : "" %>"
								    data-status="<%= canPay ? "pending" : "paid" %>">
								                                <td>
                                    <div class="property-info">
                                        <img src="<%= request.getContextPath() %>/property_images/<%= payment.get("image") %>" 
                                             alt="<%= payment.get("title") %>"
                                             class="property-image"
                                             onerror="this.src='data:image/svg+xml,<svg xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 100 100\"><rect width=\"100\" height=\"100\" fill=\"%23f1f5f9\"/><text x=\"50\" y=\"50\" font-family=\"Arial\" font-size=\"12\" text-anchor=\"middle\" fill=\"%2364748b\" dy=\"4\">No Image</text></svg>'">
                                        <div class="property-details">
                                            <h4><%= payment.get("title") %></h4>
                                            <p>
                                                <i class="fas fa-map-marker-alt"></i>
                                                <%= payment.get("location") %>
                                            </p>
                                        </div>
                                    </div>
                                </td>
                                <td>
                                    <div class="owner-info">
                                        <%= payment.get("owner_name") %>
                                    </div>
                                </td>
                                <td>
                                    <span class="agreement-badge <%= badgeClass %>"><%= type %></span>
                                </td>
                                <td>
                                    <span class="amount"><%= String.format("%,.0f", paid) %></span>
                                </td>
                                <td>
                                    <span class="amount"><%= String.format("%,.0f", payableAmount) %></span>
                                </td>
										<td>
										    <div class="due-date">
										        <%= nextDueFormatted %>
										
										        <% if (isNextDue) { %>
										            <small style="color:#ef4444; font-weight:600;">
										                NEXT DUE
										            </small>
										        <% } %>
										    </div>
										</td>

                                <td>
                                    <span class="status-badge <%= statusClass %>">
                                        <i class="fas <%= statusClass.equals("status-paid") ? "fa-check-circle" : statusClass.equals("status-overdue") ? "fa-exclamation-triangle" : "fa-clock" %>"></i>
                                        <%= statusText %>
                                    </span>
                                </td>
                                <td>
                                    <div class="action-buttons">
                                        <% if (canPay && payableAmount > 0) { %>
                                            <a href="payment.jsp?agreement_id=<%= agreementId %>&amount=<%= payableAmount %>" 
                                               class="btn btn-primary">
                                                <i class="fas fa-credit-card"></i> Pay
                                            </a>
                                        <% } else { %>
                                            <button class="btn btn-disabled" disabled>
                                                <i class="fas fa-check"></i> Paid
                                            </button>
                                        <% } %>
                                    </div>
                                </td>
                            </tr>
                            <% } %>
                        <% } %>
                    </tbody>
                </table>
            </div>
        </main>
    </div>

    <script>
        // Filter functionality
        function filterPayments(status) {
            const rows = document.querySelectorAll('.payment-row');
            const filterBtns = document.querySelectorAll('.filter-btn');
            
            // Update active filter button
            filterBtns.forEach(btn => btn.classList.remove('active'));
            event.target.classList.add('active');
            
            // Filter rows
            rows.forEach(row => {
                if (status === 'all' || row.getAttribute('data-status') === status) {
                    row.style.display = '';
                } else {
                    row.style.display = 'none';
                }
            });
        }
        
        // Initialize
        document.addEventListener('DOMContentLoaded', function() {
            // Add hover effects
            const rows = document.querySelectorAll('.payment-row');
            rows.forEach(row => {
                row.addEventListener('mouseenter', function() {
                    this.style.backgroundColor = 'var(--gray-light)';
                });
                
                row.addEventListener('mouseleave', function() {
                    this.style.backgroundColor = '';
                });
            });
            
            // Add click handlers for property images
            document.querySelectorAll('.property-image').forEach(img => {
                img.addEventListener('click', function(e) {
                    e.stopPropagation();
                    const src = this.src;
                    if (!src.includes('svg')) {
                        window.open(src, '_blank');
                    }
                });
                img.style.cursor = 'pointer';
            });
        });
    </script>
</body>
</html>

<%
} catch (Exception e) {
    e.printStackTrace();
%>
<div style="padding: 3rem; text-align: center;">
    <div style="color: var(--danger); margin-bottom: 1rem;">
        <i class="fas fa-exclamation-triangle fa-3x"></i>
    </div>
    <h3 style="color: var(--dark); margin-bottom: 0.5rem;">Unable to Load Payments</h3>
    <p style="color: var(--gray); margin-bottom: 1.5rem;">Please try again later.</p>
    <a href="tenantDashboard.jsp" style="display: inline-flex; align-items: center; gap: 0.5rem; padding: 0.5rem 1rem; background: var(--primary); color: white; text-decoration: none; border-radius: 4px;">
        <i class="fas fa-arrow-left"></i>
        Back to Dashboard
    </a>
</div>
<%
} finally {
    if (rs != null) try { rs.close(); } catch (Exception e) {}
    if (ps != null) try { ps.close(); } catch (Exception e) {}
    if (con != null) try { con.close(); } catch (Exception e) {}
}
%>