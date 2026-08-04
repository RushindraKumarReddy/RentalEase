<%@ page language="java" contentType="text/html; charset=UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ page import="db.DBConnection" %>

<%
HttpSession session1 = request.getSession(false);
if (session1 == null || session1.getAttribute("tenant_id") == null) {
    response.sendRedirect("login.jsp");
    return;
}
int tenantId = (Integer) session1.getAttribute("tenant_id");
String tenantName = (String) session1.getAttribute("name");
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <title>My Requests | RentalSpace</title>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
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
            background: var(--primary-light);
            border-radius: var(--radius);
            display: flex;
            align-items: center;
            justify-content: center;
            color: var(--primary);
            margin-bottom: 0.75rem;
        }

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

        /* Requests Table */
        .requests-container {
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

        .table-search {
            padding: 0.5rem 0.75rem;
            border: 1px solid var(--border);
            border-radius: var(--radius);
            font-size: 0.875rem;
            width: 250px;
        }

        .table-search:focus {
            outline: none;
            border-color: var(--primary);
        }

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

        /* Status Badge */
        .status-badge {
            display: inline-block;
            padding: 4px 8px;
            border-radius: 4px;
            font-size: 0.75rem;
            font-weight: 500;
        }

        .status-pending {
            background: #fef3c7;
            color: #92400e;
        }

        .status-accepted {
            background: #d1fae5;
            color: #065f46;
        }

        .status-rejected {
            background: #fee2e2;
            color: #991b1b;
        }

        .status-completed {
            background: #e0f2fe;
            color: #0369a1;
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

        /* Agreement Link */
        .agreement-link {
            color: var(--primary);
            text-decoration: none;
            font-size: 0.875rem;
            display: flex;
            align-items: center;
            gap: 4px;
        }

        .agreement-link:hover {
            text-decoration: underline;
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

        /* Modal */
        .modal {
            display: none;
            position: fixed;
            top: 0;
            left: 0;
            right: 0;
            bottom: 0;
            background: rgba(0, 0, 0, 0.5);
            z-index: 1000;
            align-items: center;
            justify-content: center;
        }

        .modal-content {
            background: white;
            border-radius: var(--radius);
            padding: 2rem;
            max-width: 500px;
            width: 90%;
            max-height: 80vh;
            overflow-y: auto;
        }

        .modal-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 1.5rem;
        }

        .modal-title {
            font-size: 1.25rem;
            font-weight: 600;
            color: var(--dark);
        }

        .modal-close {
            background: none;
            border: none;
            font-size: 1.5rem;
            cursor: pointer;
            color: var(--gray);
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
            
            .table-search {
                width: 100%;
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
                    <a href="myRequests.jsp" class="nav-item active">
                        <i class="fas fa-list"></i>
                        My Requests
                    </a>
                    <a href="tenantAgreement.jsp" class="nav-item">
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
                <h1>My Property Requests</h1>
                <p>Track and manage all your property requests in one place</p>
            </div>

            <!-- Stats -->
            <div class="stats-grid">
                <%
                Connection con = DBConnection.getConnection();
                PreparedStatement psCount = con.prepareStatement(
                    "SELECT COUNT(*) as total FROM property_request WHERE tenant_id=?"
                );
                psCount.setInt(1, tenantId);
                ResultSet rsCount = psCount.executeQuery();
                int totalRequests = 0;
                if (rsCount.next()) {
                    totalRequests = rsCount.getInt("total");
                }
                rsCount.close();
                psCount.close();
                
                psCount = con.prepareStatement(
                    "SELECT COUNT(*) as pending FROM property_request WHERE tenant_id=? AND status='PENDING'"
                );
                psCount.setInt(1, tenantId);
                rsCount = psCount.executeQuery();
                int pendingCount = 0;
                if (rsCount.next()) {
                    pendingCount = rsCount.getInt("pending");
                }
                rsCount.close();
                psCount.close();
                
                psCount = con.prepareStatement(
                    "SELECT COUNT(*) as accepted FROM property_request WHERE tenant_id=? AND status='OWNER_ACCEPTED'"
                );
                psCount.setInt(1, tenantId);
                rsCount = psCount.executeQuery();
                int acceptedCount = 0;
                if (rsCount.next()) {
                    acceptedCount = rsCount.getInt("accepted");
                }
                rsCount.close();
                psCount.close();
                
                psCount = con.prepareStatement(
                    "SELECT COUNT(*) as completed FROM property_request WHERE tenant_id=? AND status='COMPLETED'"
                );
                psCount.setInt(1, tenantId);
                rsCount = psCount.executeQuery();
                int completedCount = 0;
                if (rsCount.next()) {
                    completedCount = rsCount.getInt("completed");
                }
                rsCount.close();
                psCount.close();
                %>
                
                <div class="stat-card">
                    <div class="stat-icon">
                        <i class="fas fa-layer-group"></i>
                    </div>
                    <div class="stat-title">Total Requests</div>
                    <div class="stat-value"><%= totalRequests %></div>
                </div>
                
                <div class="stat-card">
                    <div class="stat-icon">
                        <i class="fas fa-clock"></i>
                    </div>
                    <div class="stat-title">Pending</div>
                    <div class="stat-value"><%= pendingCount %></div>
                </div>
                
                <div class="stat-card">
                    <div class="stat-icon">
                        <i class="fas fa-check-circle"></i>
                    </div>
                    <div class="stat-title">Owner Accepted</div>
                    <div class="stat-value"><%= acceptedCount %></div>
                </div>
                
                <div class="stat-card">
                    <div class="stat-icon">
                        <i class="fas fa-clipboard-check"></i>
                    </div>
                    <div class="stat-title">Completed</div>
                    <div class="stat-value"><%= completedCount %></div>
                </div>
            </div>

            <!-- Filter Section -->
            <div class="filter-section">
                <div class="filter-title">
                    <i class="fas fa-filter"></i>
                    Filter by Status
                </div>
                <div class="filter-buttons">
                    <button class="filter-btn active" onclick="filterRequests('all')">All</button>
                    <button class="filter-btn" onclick="filterRequests('PENDING')">Pending</button>
                    <button class="filter-btn" onclick="filterRequests('OWNER_ACCEPTED')">Owner Accepted</button>
                    <button class="filter-btn" onclick="filterRequests('TENANT_ACCEPTED')">You Accepted</button>
                    <button class="filter-btn" onclick="filterRequests('COMPLETED')">Completed</button>
                    <button class="filter-btn" onclick="filterRequests('REJECTED')">Rejected</button>
                </div>
            </div>

            <!-- Requests Table -->
            <div class="requests-container">
                <div class="table-header">
                    <div class="table-title">All Requests</div>
                    <input type="text" class="table-search" placeholder="Search requests..." onkeyup="searchTable()">
                </div>
                
                <table class="table" id="requestsTable">
                    <thead>
                        <tr>
                            <th>Property</th>
                            <th>Owner</th>
                            <th>Status</th>
                            <th>Date</th>
                            <th>Actions</th>
                        </tr>
                    </thead>
                    <tbody>
                        <%
                        PreparedStatement ps = con.prepareStatement(
                            "SELECT pr.*, p.title, p.type, p.price, p.image, p.location, " +
                            "o.name as owner_name, o.email as owner_email " +
                            "FROM property_request pr " +
                            "JOIN properties p ON pr.property_id = p.property_id " +
                            "JOIN owner o ON pr.owner_id = o.owner_id " +
                            "WHERE pr.tenant_id = ? " +
                            "ORDER BY pr.request_date DESC"
                        );
                        ps.setInt(1, tenantId);
                        ResultSet rs = ps.executeQuery();
                        
                        boolean hasResults = false;
                        
                        while (rs.next()) {
                            hasResults = true;
                            String status = rs.getString("status");
                            String statusClass = "";
                            String statusText = "";
                            
                            if ("PENDING".equals(status)) {
                                statusClass = "status-pending";
                                statusText = "Pending";
                            } else if ("OWNER_ACCEPTED".equals(status)) {
                                statusClass = "status-accepted";
                                statusText = "Owner Accepted";
                            } else if ("TENANT_ACCEPTED".equals(status)) {
                                statusClass = "status-accepted";
                                statusText = "You Accepted";
                            } else if ("COMPLETED".equals(status)) {
                                statusClass = "status-completed";
                                statusText = "Completed";
                            } else {
                                statusClass = "status-rejected";
                                statusText = "Rejected";
                            }
                        %>
                        <tr class="request-row" data-status="<%= status %>">
                            <td>
                                <div class="property-info">
                                    <img src="<%= request.getContextPath() %>/property_images/<%= rs.getString("image") %>" 
                                         alt="<%= rs.getString("title") %>"
                                         class="property-image"
                                         onerror="this.src='data:image/svg+xml,<svg xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 100 100\"><rect width=\"100\" height=\"100\" fill=\"%23f1f5f9\"/><text x=\"50\" y=\"50\" font-family=\"Arial\" font-size=\"12\" text-anchor=\"middle\" fill=\"%2364748b\" dy=\"4\">No Image</text></svg>'">
                                    <div class="property-details">
                                        <h4><%= rs.getString("title") %></h4>
                                        <p>
                                            <i class="fas fa-home"></i>
                                            <%= rs.getString("type") %>
                                        </p>
                                        <p>
                                            <i class="fas fa-map-marker-alt"></i>
                                            <%= rs.getString("location") %>
                                        </p>
                                        <p>
                                            <i class="fas fa-tag"></i>
                                            ₹<%= String.format("%,.0f", rs.getDouble("price")) %>/month
                                        </p>
                                    </div>
                                </div>
                            </td>
                            <td>
                                <div class="owner-info">
                                    <%= rs.getString("owner_name") %>
                                    <small><%= rs.getString("owner_email") %></small>
                                </div>
                            </td>
                            <td>
                                <span class="status-badge <%= statusClass %>"><%= statusText %></span>
                            </td>
                            <td><%= rs.getDate("request_date") %></td>
                            <td>
                                <div class="action-buttons">
                                    
                                    
                                    <% if ("OWNER_ACCEPTED".equals(status)) { %>
                                    <form action="TenantAgreementActionServlet" method="post" style="display: inline;">
                                        <input type="hidden" name="request_id" value="<%= rs.getInt("request_id") %>">
                                        <button class="btn btn-success" name="action" value="ACCEPT">
                                            <i class="fas fa-check"></i> Accept
                                        </button>
                                    </form>
                                    <% } %>
                                    
                                    <% if (rs.getString("agreement_file") != null && !rs.getString("agreement_file").isEmpty()) { %>
                                    <a href="<%= request.getContextPath() %>/agreements/<%= rs.getString("agreement_file") %>" 
                                       target="_blank" class="btn btn-primary">
                                        <i class="fas fa-download"></i> Agreement
                                    </a>
                                    <% } %>
                                </div>
                            </td>
                        </tr>
                        <% } 
                        
                        if (!hasResults) {
                        %>
                        <tr>
                            <td colspan="5">
                                <div class="empty-state">
                                    <i class="far fa-folder-open"></i>
                                    <h3>No Requests Found</h3>
                                    <p>You haven't made any property requests yet.</p>
                                    <a href="tenantDashboard.jsp" class="btn btn-primary">
                                        <i class="fas fa-search"></i> Browse Properties
                                    </a>
                                </div>
                            </td>
                        </tr>
                        <% }
                        
                        rs.close();
                        ps.close();
                        con.close();
                        %>
                    </tbody>
                </table>
            </div>
        </main>
    </div>

    <!-- Request Details Modal -->
    <div class="modal" id="requestModal">
        <div class="modal-content">
            <div class="modal-header">
                <div class="modal-title">Request Details</div>
                <button class="modal-close" onclick="closeModal()">&times;</button>
            </div>
            <div id="modalContent">
                <!-- Content will be loaded via AJAX -->
            </div>
        </div>
    </div>

    <script>
        // Filter functionality
        function filterRequests(status) {
            const rows = document.querySelectorAll('.request-row');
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
        
        // Search functionality
        function searchTable() {
            const input = document.querySelector('.table-search');
            const filter = input.value.toLowerCase();
            const rows = document.querySelectorAll('.request-row');
            
            rows.forEach(row => {
                const text = row.textContent.toLowerCase();
                row.style.display = text.includes(filter) ? '' : 'none';
            });
        }
        
        // View request details
        function viewRequest(requestId) {
            fetch('getRequestDetails.jsp?request_id=' + requestId)
                .then(response => response.text())
                .then(data => {
                    document.getElementById('modalContent').innerHTML = data;
                    document.getElementById('requestModal').style.display = 'flex';
                })
                .catch(error => {
                    console.error('Error:', error);
                    document.getElementById('modalContent').innerHTML = 
                        '<p>Error loading request details. Please try again.</p>';
                    document.getElementById('requestModal').style.display = 'flex';
                });
        }
        
        // Close modal
        function closeModal() {
            document.getElementById('requestModal').style.display = 'none';
        }
        
        // Close modal when clicking outside
        window.onclick = function(event) {
            const modal = document.getElementById('requestModal');
            if (event.target === modal) {
                closeModal();
            }
        }
        
        // Initialize
        document.addEventListener('DOMContentLoaded', function() {
            // Add click handlers to rows
            const rows = document.querySelectorAll('.request-row');
            rows.forEach(row => {
                row.addEventListener('click', function(e) {
                    if (!e.target.closest('.action-buttons')) {
                        const requestId = this.querySelector('[name="request_id"]')?.value;
                        if (requestId) viewRequest(requestId);
                    }
                });
            });
        });
    </script>
</body>
</html>