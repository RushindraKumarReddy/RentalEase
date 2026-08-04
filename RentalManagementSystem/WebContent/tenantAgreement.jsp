<%@ page import="java.sql.*" %>
<%@ page import="java.util.Map" %>

<%@ page import="db.DBConnection" %>

<%
HttpSession userSession = request.getSession(false);
if (userSession == null || userSession.getAttribute("tenant_id") == null) {
    response.sendRedirect("login.jsp");
    return;
}

int tenantId = (Integer) userSession.getAttribute("tenant_id");
String tenantName = (String) userSession.getAttribute("name");

Connection con = null;
PreparedStatement ps = null;
ResultSet rs = null;

try {
    con = DBConnection.getConnection();

    String sql =
        "SELECT pr.request_id, pr.owner_id, " +
        "       a.agreement_id, " +
        "       pr.agreement_file, " +
        "       pr.blockchain_tx, " +
        "       pr.agreement_cid,"  +
        "       pr.status, " +
        "       p.title, " +
        "       p.type, " +
        "       p.price, " +
        "       p.image, " +
        "       a.start_date, " +
        "       DATE_ADD(a.start_date, INTERVAL 12 MONTH) AS end_date, " +
        "       TIMESTAMPDIFF(MONTH, a.start_date, CURDATE()) AS months_completed, " +
        "       o.name AS owner_name, " +
        "       o.phone AS owner_phone " +
        "FROM property_request pr " +
        "JOIN properties p ON pr.property_id = p.property_id " +
        "JOIN agreement a ON pr.request_id = a.request_id " +
        "JOIN owner o ON pr.owner_id = o.owner_id " +
        "WHERE pr.tenant_id = ? " +
        "AND pr.status IN ('COMPLETED','TERMINATED','SETTLEMENT_PAID') " +
        "ORDER BY a.start_date DESC";

    ps = con.prepareStatement(sql);
    ps.setInt(1, tenantId);
    rs = ps.executeQuery();
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>My Agreements | RentalSpace</title>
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
        .icon-active { background: var(--success); }
        .icon-terminated { background: var(--danger); }
        .icon-settled { background: var(--warning); }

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

        /* Agreements Grid */
        .agreements-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(350px, 1fr));
            gap: 1.5rem;
        }

        .agreement-card {
            background: var(--white);
            border: 1px solid var(--border);
            border-radius: var(--radius);
            overflow: hidden;
            transition: all 0.2s;
        }

        .agreement-card:hover {
            border-color: var(--primary);
            box-shadow: 0 8px 20px rgba(37, 99, 235, 0.1);
        }

        .card-header {
            padding: 1.25rem;
            border-bottom: 1px solid var(--border);
            position: relative;
        }

        .card-badge {
            position: absolute;
            top: 1.25rem;
            right: 1.25rem;
            padding: 4px 10px;
            border-radius: 4px;
            font-size: 0.75rem;
            font-weight: 500;
        }

        .badge-active {
            background: #d1fae5;
            color: #065f46;
        }

        .badge-terminated {
            background: #fee2e2;
            color: #991b1b;
        }

        .badge-settled {
            background: #fef3c7;
            color: #92400e;
        }

        .property-title {
            font-size: 1rem;
            font-weight: 600;
            color: var(--dark);
            margin-bottom: 0.5rem;
        }

        .property-info {
            display: flex;
            align-items: center;
            gap: 8px;
            font-size: 0.875rem;
            color: var(--gray);
        }

        .property-info i {
            color: var(--primary);
        }
/* File Upload Styles */
.file-upload-label {
    display: flex;
    align-items: center;
    gap: 8px;
    padding: 0.75rem;
    border: 2px dashed var(--border);
    border-radius: var(--radius);
    cursor: pointer;
    justify-content: center;
    color: var(--gray);
    transition: all 0.2s;
}

.file-upload-label:hover {
    border-color: var(--primary);
    background: var(--primary-light);
    color: var(--primary);
}

.file-upload-label i {
    font-size: 1.25rem;
}
        /* Card Body */
        .card-body {
            padding: 1.25rem;
        }

        .agreement-details {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 1rem;
            margin-bottom: 1.25rem;
        }

        .detail-item {
            display: flex;
            flex-direction: column;
            gap: 4px;
        }

        .detail-label {
            font-size: 0.75rem;
            color: var(--gray);
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }

        .detail-value {
            font-size: 0.875rem;
            font-weight: 500;
            color: var(--dark);
        }

        .detail-value.price {
            color: var(--primary);
            font-weight: 600;
        }

        /* Progress Bar */
        .progress-container {
            margin: 1.25rem 0;
        }

        .progress-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 0.5rem;
        }

        .progress-label {
            font-size: 0.875rem;
            color: var(--gray);
        }

        .progress-percentage {
            font-size: 0.875rem;
            font-weight: 600;
            color: var(--primary);
        }

        .progress-bar {
            height: 6px;
            background: var(--gray-light);
            border-radius: 3px;
            overflow: hidden;
        }

        .progress-fill {
            height: 100%;
            background: var(--primary);
            border-radius: 3px;
        }

        /* Owner Info */
        .owner-section {
            display: flex;
            align-items: center;
            gap: 12px;
            padding: 1rem;
            background: var(--gray-light);
            border-radius: var(--radius);
            margin: 1.25rem 0;
        }

        .owner-avatar {
            width: 40px;
            height: 40px;
            background: var(--primary);
            border-radius: 6px;
            display: flex;
            align-items: center;
            justify-content: center;
            color: white;
            font-weight: 600;
            font-size: 0.875rem;
        }

        .owner-details h4 {
            font-size: 0.875rem;
            font-weight: 600;
            color: var(--dark);
            margin-bottom: 2px;
        }

        .owner-details p {
            font-size: 0.75rem;
            color: var(--gray);
        }

        /* Blockchain Info */
        .blockchain-info {
            display: flex;
            align-items: center;
            gap: 8px;
            padding: 0.75rem;
            background: var(--primary-light);
            border-radius: var(--radius);
            margin: 1rem 0;
            font-size: 0.75rem;
            color: var(--primary);
        }

        .blockchain-info i {
            flex-shrink: 0;
        }

        .tx-hash {
            font-family: 'Monaco', 'Courier New', monospace;
            font-size: 0.7rem;
            color: var(--gray);
            word-break: break-all;
        }

        /* Action Buttons */
        .action-buttons {
            display: flex;
            flex-wrap: wrap;
            gap: 0.5rem;
            margin-top: 1.25rem;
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
            flex: 1;
            min-width: 120px;
            justify-content: center;
        }

        .btn-primary {
            background: var(--primary);
            color: white;
        }

        .btn-primary:hover {
            background: #1d4ed8;
        }

        .btn-outline {
            background: transparent;
            color: var(--primary);
            border: 1px solid var(--primary);
        }

        .btn-outline:hover {
            background: var(--primary-light);
        }

        .btn-success {
            background: var(--success);
            color: white;
        }

        .btn-success:hover {
            background: #059669;
        }

        .btn-danger {
            background: var(--danger);
            color: white;
        }

        .btn-danger:hover {
            background: #dc2626;
        }

        .btn-disabled {
            background: var(--gray-light);
            color: var(--gray);
            cursor: not-allowed;
            border: 1px solid var(--border);
        }

        /* Status Message */
        .status-message {
            padding: 0.75rem;
            border-radius: var(--radius);
            font-size: 0.75rem;
            text-align: center;
            background: var(--gray-light);
            color: var(--gray);
            border: 1px solid var(--border);
            margin-top: 1rem;
        }

        /* Empty State */
        .empty-state {
            text-align: center;
            padding: 3rem 2rem;
            grid-column: 1 / -1;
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
        @media (max-width: 1200px) {
            .main-content {
                padding: 1.5rem;
            }
            
            .agreements-grid {
                grid-template-columns: repeat(auto-fill, minmax(320px, 1fr));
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
            
            .agreements-grid {
                grid-template-columns: 1fr;
            }
            
            .agreement-details {
                grid-template-columns: 1fr;
            }
            
            .filter-buttons {
                justify-content: center;
            }
        }

        @media (max-width: 480px) {
            .action-buttons {
                flex-direction: column;
            }
            
            .btn {
                width: 100%;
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
                    <a href="tenantAgreement.jsp" class="nav-item active">
                        <i class="fas fa-file-contract"></i>
                        Agreements
                    </a>
                    <a href="mypayment.jsp" class="nav-item">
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
                <h1>My Agreements</h1>
                <p>Manage your rental agreements and track lease progress</p>
            </div>

            <!-- Stats -->
            <div class="stats-grid">
                <%
                int totalAgreements = 0;
                int activeAgreements = 0;
                int terminatedAgreements = 0;
                int settledAgreements = 0;
                
                java.util.List<java.util.Map<String, Object>> agreements = new java.util.ArrayList<>();
                
                if (rs.isBeforeFirst()) {
                    while (rs.next()) {
                        totalAgreements++;
                        String status = rs.getString("status");
                        if ("COMPLETED".equals(status)) activeAgreements++;
                        else if ("TERMINATED".equals(status)) terminatedAgreements++;
                        else if ("SETTLEMENT_PAID".equals(status)) settledAgreements++;
                        
                        java.util.Map<String, Object> agreement = new java.util.HashMap<>();
                        agreement.put("request_id", rs.getInt("request_id"));
                        agreement.put("owner_id", rs.getInt("owner_id"));
                        agreement.put("owner_name", rs.getString("owner_name"));
                        agreement.put("owner_phone", rs.getString("owner_phone"));
                        agreement.put("agreement_id", rs.getInt("agreement_id"));
                        agreement.put("agreement_file", rs.getString("agreement_file"));
                        agreement.put("blockchain_tx", rs.getString("blockchain_tx"));
                        agreement.put("agreement_cid",rs.getString("agreement_cid"));
                        agreement.put("status", status);
                        agreement.put("title", rs.getString("title"));
                        agreement.put("type", rs.getString("type"));
                        agreement.put("price", rs.getDouble("price"));
                        agreement.put("image", rs.getString("image"));
                        agreement.put("start_date", rs.getDate("start_date"));
                        agreement.put("end_date", rs.getDate("end_date"));
                        agreement.put("months_completed", rs.getInt("months_completed"));
                        agreements.add(agreement);
                    }
                }
                %>
                
                <div class="stat-card">
                    <div class="stat-icon icon-total">
                        <i class="fas fa-file-contract"></i>
                    </div>
                    <div class="stat-title">Total Agreements</div>
                    <div class="stat-value"><%= totalAgreements %></div>
                </div>
                
                <div class="stat-card">
                    <div class="stat-icon icon-active">
                        <i class="fas fa-check-circle"></i>
                    </div>
                    <div class="stat-title">Active</div>
                    <div class="stat-value"><%= activeAgreements %></div>
                </div>
                
                <div class="stat-card">
                    <div class="stat-icon icon-terminated">
                        <i class="fas fa-times-circle"></i>
                    </div>
                    <div class="stat-title">Terminated</div>
                    <div class="stat-value"><%= terminatedAgreements %></div>
                </div>
                
                <div class="stat-card">
                    <div class="stat-icon icon-settled">
                        <i class="fas fa-handshake"></i>
                    </div>
                    <div class="stat-title">Settled</div>
                    <div class="stat-value"><%= settledAgreements %></div>
                </div>
            </div>

            <!-- Filter Section -->
            <div class="filter-section">
                <div class="filter-title">
                    <i class="fas fa-filter"></i>
                    Filter by Status
                </div>
                <div class="filter-buttons">
                    <button class="filter-btn active" onclick="filterAgreements('all')">All</button>
                    <button class="filter-btn" onclick="filterAgreements('COMPLETED')">Active</button>
                    <button class="filter-btn" onclick="filterAgreements('TERMINATED')">Terminated</button>
                    <button class="filter-btn" onclick="filterAgreements('SETTLEMENT_PAID')">Settled</button>
                </div>
            </div>

            <!-- Agreements Grid -->
            <div class="agreements-grid">
                <% if (agreements.isEmpty()) { %>
                    <div class="empty-state">
                        <i class="fas fa-file-contract"></i>
                        <h3>No Agreements Found</h3>
                        <p>You don't have any active or completed agreements yet.</p>
                        <a href="tenantDashboard.jsp" class="btn btn-primary">
                            <i class="fas fa-search"></i> Browse Properties
                        </a>
                    </div>
                <% } else { %>
                    <% for (java.util.Map<String, Object> agreement : agreements) { 
                        int requestId = (Integer) agreement.get("request_id");
                        int ownerId = (Integer) agreement.get("owner_id");
                        String ownerName = (String) agreement.get("owner_name");
                        String ownerPhone = (String) agreement.get("owner_phone");
                        int agreementId = (Integer) agreement.get("agreement_id");
                        String file = (String) agreement.get("agreement_file");
                        String tx = (String) agreement.get("blockchain_tx");
                        String Cid=(String) agreement.get("agreement_cid");
                        String title = (String) agreement.get("title");
                        String type = (String) agreement.get("type");
                        double price = (Double) agreement.get("price");
                        String image = (String) agreement.get("image");
                        Date startDate = (Date) agreement.get("start_date");
                        Date endDate = (Date) agreement.get("end_date");
                        int monthsCompleted = (Integer) agreement.get("months_completed");
                        String status = (String) agreement.get("status");
                        
                        String badgeClass = "";
                        String badgeText = "";
                        if ("COMPLETED".equals(status)) {
                            badgeClass = "badge-active";
                            badgeText = "Active";
                        } else if ("TERMINATED".equals(status)) {
                            badgeClass = "badge-terminated";
                            badgeText = "Terminated";
                        } else if ("SETTLEMENT_PAID".equals(status)) {
                            badgeClass = "badge-settled";
                            badgeText = "Settled";
                        }
                        
                        boolean canRenew = monthsCompleted >= 12;
                        int progressPercentage = Math.min(100, (monthsCompleted * 100) / 12);
                    %>
                    
                    <div class="agreement-card" data-status="<%= status %>">
                        <div class="card-header">
                            <div class="card-badge <%= badgeClass %>"><%= badgeText %></div>
                            <h3 class="property-title"><%= title %></h3>
                            <div class="property-info">
                                <i class="fas fa-home"></i>
                                <%= type %> • ₹<%= String.format("%,.0f", price) %>/month
                            </div>
                        </div>
                        
                        <div class="card-body">
                            <!-- Agreement Details -->
                            <div class="agreement-details">
                                <div class="detail-item">
                                    <span class="detail-label">Agreement ID</span>
                                    <span class="detail-value">#<%= agreementId %></span>
                                </div>
                                <div class="detail-item">
                                    <span class="detail-label">Rent</span>
                                    <span class="detail-value price">₹<%= String.format("%,.0f", price) %>/month</span>
                                </div>
                                <div class="detail-item">
                                    <span class="detail-label">Start Date</span>
                                    <span class="detail-value"><%= startDate %></span>
                                </div>
                                <div class="detail-item">
                                    <span class="detail-label">End Date</span>
                                    <span class="detail-value"><%= endDate %></span>
                                </div>
                            </div>
                            
                            <!-- Progress Bar for Active Agreements -->
                            <% if ("COMPLETED".equals(status)) { %>
                            <div class="progress-container">
                                <div class="progress-header">
                                    <span class="progress-label">Lease Progress</span>
                                    <span class="progress-percentage"><%= monthsCompleted %>/12 months</span>
                                </div>
                                <div class="progress-bar">
                                    <div class="progress-fill" style="width: <%= progressPercentage %>%"></div>
                                </div>
                            </div>
                            <% } %>
                            
                            <!-- Owner Info -->
                            <div class="owner-section">
                                <div class="owner-avatar">
                                    <%= ownerName != null ? ownerName.substring(0, 1).toUpperCase() : "O" %>
                                </div>
                                <div class="owner-details">
                                    <h4><%= ownerName %></h4>
                                    <p><%= ownerPhone %></p>
                                </div>
                            </div>
                            
                            <!-- Blockchain Verification -->
                            <% if (tx != null && !tx.isEmpty()) { %>
                            <div class="blockchain-info">
                                <i class="fas fa-shield-alt"></i>
                                <div>
                                    Secured by Blockchain
                                    <div class="tx-hash">
                                        <%= tx%>
                                    </div>
                                </div>
                            </div>
                            <% } %>
                                                        <!-- Blockchain Verification -->
                            <% if (Cid != null && !Cid.isEmpty()) { %>
                            <div class="blockchain-info">
                                <i class="fas fa-cloud-bolt"></i>
                                <div>
                                    
                                    <div class="tx-hash">
                                        <%= Cid%>
                                    </div>
                                </div>
                            </div>
                            <% } %>
                            
                            
                           <!-- Find this section in your code (around line 725-785) -->
<!-- Action Buttons -->
<div class="action-buttons">
    <!-- Download Agreement -->
    <% if (file != null && !file.isEmpty()) { %>
        <a href="<%= request.getContextPath() %>/agreements/<%= file %>" 
           target="_blank" 
           class="btn btn-outline">
            <i class="fas fa-download"></i> Agreement
        </a>
    <% } else { %>
        <button class="btn btn-disabled" disabled>
            <i class="fas fa-file-exclamation"></i> No Document
        </button>
    <% } %>
    
    <!-- Feedback Button -->
    <a href="tenantFeedback.jsp?agreement_id=<%= agreementId %>&owner_id=<%= ownerId %>"
       class="btn btn-primary">
        <i class="fas fa-star"></i> Feedback
    </a>
</div>

<!-- Status-Specific Actions -->
<% if ("COMPLETED".equals(status)) { %>
    <div class="action-buttons">
        <% if (canRenew) { %>
            <form action="TenantAgreementRenewalServlet" method="post">
                <input type="hidden" name="request_id" value="<%= requestId %>">
                <input type="hidden" name="agreement_id" value="<%= agreementId %>">
                <button class="btn btn-success" type="submit">
                    <i class="fas fa-redo"></i> Renew Lease
                </button>
            </form>
        <% } else { %>
            <div class="status-message">
                <i class="fas fa-clock"></i>
                Renewal available in <%= 12 - monthsCompleted %> months
            </div>
        <% } %>
        
        <form action="terminateEligibility.jsp" method="get">
            <input type="hidden" name="agreement_id" value="<%= agreementId %>">
            <button class="btn btn-danger" type="submit" 
                    onclick="return confirm('Are you sure you want to terminate this agreement?')">
                <i class="fas fa-times"></i> Terminate
            </button>
        </form>
    </div>
<% } else if ("TERMINATED".equals(status)) { %>
    <div class="status-message">
        <i class="fas fa-exclamation-triangle"></i>
        Agreement terminated - Settlement in progress
    </div>
<% } else if ("SETTLEMENT_PAID".equals(status)) { %>
    <div class="status-message">
        <i class="fas fa-check-circle"></i>
        Agreement settled and closed
    </div>
<% } %>

<!-- MOVE THIS SEPARATE FORM OUTSIDE the previous div/closing tags -->
<!-- Agreement Verification Form -->
<form action="CheckAgreementPDFServlet"
      method="post"
      enctype="multipart/form-data"
      style="margin-top: 1rem;">
    
    <input type="hidden" name="filename" value="<%= file %>">
    <input type="hidden" name="agreementId" value="<%= agreementId %>">
    <input type="hidden" name="request_id" value="<%= requestId %>">

    <div class="file-upload" style="margin-bottom: 0.75rem;">
        <input type="file"
               name="file"
               id="file-<%= agreementId %>"
               accept="application/pdf"
               required
               style="display: none;">
        
        <label for="file-<%= agreementId %>" 
               class="file-upload-label"
               style="display: flex; align-items: center; gap: 8px; padding: 0.75rem; 
                      border: 2px dashed var(--border); border-radius: var(--radius);
                      cursor: pointer; justify-content: center; color: var(--gray);">
            <i class="fas fa-cloud-upload-alt"></i>
            <span style="font-weight:600;">Upload PDF to Verify</span>
        </label>
    </div>

    <button type="submit" class="btn btn-success" style="width: 100%;">
        <i class="fas fa-check-circle"></i> Verify Agreement
    </button>
</form>

<!-- Update the verification message display section -->
<%
// Get verification message for this specific agreement
String verificationMessage = null;
if (session != null) {
    Map<Integer, String> verificationResults = (Map<Integer, String>) session.getAttribute("verificationResults");
    if (verificationResults != null) {
        verificationMessage = verificationResults.get(agreementId);
    }
}
%>

<% if (verificationMessage != null) { %>
    <div class="status-message"
         style="margin-top: 0.75rem; background:#ecfeff; border-color:#67e8f9; color:#0369a1;">
        <i class="fas fa-info-circle"></i> <%= verificationMessage %>
    </div>
    

<% } %>
                        </div>
                    </div>
                    <% } %>
                <% } %>
            </div>
        </main>
    </div>

    <script>
        // Filter functionality
        function filterAgreements(status) {
            const cards = document.querySelectorAll('.agreement-card');
            const filterBtns = document.querySelectorAll('.filter-btn');
            
            // Update active filter button
            filterBtns.forEach(btn => btn.classList.remove('active'));
            event.target.classList.add('active');
            
            // Filter cards
            cards.forEach(card => {
                if (status === 'all' || card.getAttribute('data-status') === status) {
                    card.style.display = 'block';
                } else {
                    card.style.display = 'none';
                }
            });
        }
        
        // Initialize
        document.addEventListener('DOMContentLoaded', function() {
            // Add hover effects
            const cards = document.querySelectorAll('.agreement-card');
            cards.forEach(card => {
                card.addEventListener('mouseenter', function() {
                    this.style.transform = 'translateY(-4px)';
                });
                
                card.addEventListener('mouseleave', function() {
                    this.style.transform = 'translateY(0)';
                });
            });
            
            // Add button hover effects
            const buttons = document.querySelectorAll('.btn:not(.btn-disabled)');
            buttons.forEach(btn => {
                btn.addEventListener('mouseenter', function() {
                    this.style.transform = 'translateY(-1px)';
                });
                
                btn.addEventListener('mouseleave', function() {
                    this.style.transform = 'translateY(0)';
                });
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
    <h3 style="color: var(--dark); margin-bottom: 0.5rem;">Unable to Load Agreements</h3>
    <p style="color: var(--gray); margin-bottom: 1.5rem;">Please try again later.</p>
    <button onclick="window.location.reload()" style="padding: 0.5rem 1rem; background: var(--primary); color: white; border: none; border-radius: 4px; cursor: pointer;">
        Retry
    </button>
</div>
<%
} finally {
    if (rs != null) rs.close();
    if (ps != null) ps.close();
    if (con != null) con.close();
}
%>