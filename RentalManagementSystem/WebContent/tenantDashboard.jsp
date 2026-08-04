<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%@ page import="db.DBConnection" %>

<%
    HttpSession session1 = request.getSession();
    if (session1 == null || session1.getAttribute("tenant_id") == null) {
        response.sendRedirect("tenantlogin.jsp");
        return;
    }

    int tenantId = (Integer) session1.getAttribute("tenant_id");
    String tenantName = (String) session1.getAttribute("name");
 
%>


<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Tenant Dashboard | RentalSpace</title>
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
    .app-container {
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
        border-radius: 8px;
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
        border-radius: 8px;
    }

    .user-avatar {
        width: 40px;
        height: 40px;
        background: var(--primary);
        border-radius: 8px;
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
        border-radius: 6px;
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
        padding: 1.5rem;
    }

    /* Header */
    .header {
        margin-bottom: 2rem;
    }

    .header h1 {
        font-size: 1.5rem;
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
        border-radius: 8px;
        padding: 1.25rem;
        transition: transform 0.2s;
    }

    .stat-card:hover {
        transform: translateY(-2px);
        box-shadow: 0 4px 12px rgba(0, 0, 0, 0.05);
    }

    .stat-title {
        font-size: 0.75rem;
        color: var(--gray);
        text-transform: uppercase;
        letter-spacing: 0.5px;
        margin-bottom: 0.5rem;
    }

    .stat-value {
        font-size: 1.5rem;
        font-weight: 600;
        color: var(--dark);
        margin-bottom: 0.25rem;
    }

    .stat-icon {
        width: 40px;
        height: 40px;
        background: var(--primary-light);
        border-radius: 8px;
        display: flex;
        align-items: center;
        justify-content: center;
        color: var(--primary);
        margin-bottom: 0.75rem;
    }
    .rent-popup {
		    position: fixed;
		    inset: 0;
		    background: rgba(0,0,0,0.45);
		    display: none;
		    align-items: center;
		    justify-content: center;
		    z-index: 9999;
		}
		
		.popup-box {
		    background: #fff;
		    padding: 2rem;
		    border-radius: 12px;
		    width: 360px;
		    text-align: center;
		    animation: popIn 0.3s ease;
		}
		
		.popup-box h3 {
		    margin-bottom: 1rem;
		}
		
		.days-left {
		    margin: 1rem 0;
		    font-weight: 600;
		    color: #ef4444;
		}
		
		@keyframes popIn {
		    from { transform: scale(0.9); opacity: 0; }
		    to { transform: scale(1); opacity: 1; }
		}
		    

    /* Properties Section */
    .section-header {
        display: flex;
        justify-content: space-between;
        align-items: center;
        margin-bottom: 1.5rem;
    }

    .section-title {
        font-size: 1.125rem;
        font-weight: 600;
        color: var(--dark);
    }

    .properties-grid {
        display: grid;
        grid-template-columns: repeat(auto-fill, minmax(300px, 1fr));
        gap: 1.25rem;
        margin-bottom: 2rem;
    }

    .property-card {
        background: var(--white);
        border: 1px solid var(--border);
        border-radius: 8px;
        overflow: hidden;
        transition: transform 0.2s;
    }

    .property-card:hover {
        transform: translateY(-4px);
        box-shadow: 0 8px 20px rgba(0, 0, 0, 0.08);
    }

    .property-image {
        height: 160px;
        background: var(--gray-light);
        overflow: hidden;
    }

    .property-image img {
        width: 100%;
        height: 100%;
        object-fit: cover;
    }

    .property-content {
        padding: 1.25rem;
    }

    .property-header {
        display: flex;
        justify-content: space-between;
        align-items: flex-start;
        margin-bottom: 0.75rem;
    }

    .property-title {
        font-size: 1rem;
        font-weight: 600;
        color: var(--dark);
        line-height: 1.4;
    }

    .property-price {
        font-size: 1.125rem;
        font-weight: 600;
        color: var(--primary);
        white-space: nowrap;
    }

    .property-details {
        display: flex;
        gap: 1rem;
        margin-bottom: 1rem;
        font-size: 0.875rem;
        color: var(--gray);
    }

    .property-details span {
        display: flex;
        align-items: center;
        gap: 4px;
    }

    .property-details i {
        color: var(--primary);
    }

    .owner-info {
        display: flex;
        align-items: center;
        gap: 10px;
        padding-top: 1rem;
        border-top: 1px solid var(--border);
        margin-top: 1rem;
    }

    .owner-avatar {
        width: 32px;
        height: 32px;
        background: var(--primary);
        border-radius: 6px;
        display: flex;
        align-items: center;
        justify-content: center;
        color: white;
        font-size: 0.75rem;
        font-weight: 600;
    }

    .owner-name {
        font-size: 0.875rem;
        font-weight: 500;
        color: var(--dark);
    }

    /* Status Badge */
    .status-badge {
        display: inline-block;
        padding: 4px 8px;
        border-radius: 4px;
        font-size: 0.75rem;
        font-weight: 500;
        margin-bottom: 0.75rem;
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

    /* Buttons */
    .btn {
        padding: 0.625rem 1rem;
        border: none;
        border-radius: 6px;
        font-size: 0.875rem;
        font-weight: 500;
        cursor: pointer;
        transition: all 0.2s;
        display: inline-flex;
        align-items: center;
        gap: 6px;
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

    .action-buttons {
        display: flex;
        gap: 8px;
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
    }

    /* Responsive */
    @media (max-width: 1024px) {
        .properties-grid {
            grid-template-columns: repeat(auto-fill, minmax(280px, 1fr));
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
        
        .properties-grid {
            grid-template-columns: 1fr;
        }
        
        .section-header {
            flex-direction: column;
            align-items: flex-start;
            gap: 1rem;
        }
    }
</style>
</head>

<body>


    <div class="app-container">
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
                    <a href="tenantDashboard.jsp" class="nav-item active">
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
                <h1>Welcome back, <%= tenantName != null ? tenantName : "Tenant" %></h1>
                <p>Manage your rental properties and agreements</p>
            </div>

            <!-- Stats -->
            <div class="stats-grid">
                <%
                Connection con = null;
                PreparedStatement ps = null;
                ResultSet rs = null;
                int propertyCount = 0;
                int pendingCount = 0;
                int activeCount = 0;

                try {
                    Class.forName("com.mysql.cj.jdbc.Driver");
                    con = DriverManager.getConnection(
                        "jdbc:mysql://localhost:3306/rental_management",
                        "root", "root");

                    // Get total available properties
                    String countSql = "SELECT COUNT(*) as count FROM properties p JOIN owner o ON p.owner_id=o.owner_id WHERE o.status='APPROVED'";
                    ps = con.prepareStatement(countSql);
                    rs = ps.executeQuery();
                    if (rs.next()) {
                        propertyCount = rs.getInt("count");
                    }
                    rs.close();
                    ps.close();

                    // Get pending requests count
                    String pendingSql = "SELECT COUNT(*) as count FROM property_request WHERE tenant_id=? AND status='PENDING'";
                    ps = con.prepareStatement(pendingSql);
                    ps.setInt(1, tenantId);
                    rs = ps.executeQuery();
                    if (rs.next()) {
                        pendingCount = rs.getInt("count");
                    }
                    rs.close();
                    ps.close();

                    // Get active agreements count
                    String activeSql = "SELECT COUNT(*) as count FROM property_request WHERE tenant_id=? AND status='ACCEPTED'";
                    ps = con.prepareStatement(activeSql);
                    ps.setInt(1, tenantId);
                    rs = ps.executeQuery();
                    if (rs.next()) {
                        activeCount = rs.getInt("count");
                    }
                } catch (Exception e) {
                    // Handle error silently
                }
                %>
                <%
					String nextDueDate = null;
					long daysLeft = -1;
					
					try {
						 con = DBConnection.getConnection();
					
					    PreparedStatement duePs = con.prepareStatement(
					        "SELECT next_due_date " +
					        "FROM agreement " +
					        "WHERE tenant_id=? AND status='ACTIVE' " +
					        "ORDER BY next_due_date ASC LIMIT 1"
					    );
					    duePs.setInt(1, tenantId);
					    ResultSet dueRs = duePs.executeQuery();
					
					    if (dueRs.next()) {
					        Date due = dueRs.getDate("next_due_date");
					        nextDueDate = due.toString();
					
					        long diff = due.getTime() - System.currentTimeMillis();
					        daysLeft = diff / (1000 * 60 * 60 * 24);
					    }
					
					    dueRs.close();
					    duePs.close();
					} catch (Exception e) {}
					%>
                
                <div class="stat-card">
                    <div class="stat-icon">
                        <i class="fas fa-building"></i>
                    </div>
                    <div class="stat-title">Available Properties</div>
                    <div class="stat-value"><%= propertyCount %></div>
                </div>
                
                <div class="stat-card">
                    <div class="stat-icon">
                        <i class="fas fa-clock"></i>
                    </div>
                    <div class="stat-title">Pending Requests</div>
                    <div class="stat-value"><%= pendingCount %></div>
                </div>
                
                <div class="stat-card">
                    <div class="stat-icon">
                        <i class="fas fa-check-circle"></i>
                    </div>
                    <div class="stat-title">Active Agreements</div>
                    <div class="stat-value"><%= activeCount %></div>
                </div>
                
                <div class="stat-card">
                    <div class="stat-icon">
                        <i class="fas fa-chart-line"></i>
                    </div>
                    <div class="stat-title">Properties Viewed</div>
                    <div class="stat-value">24</div>
                </div>
            </div>

            <!-- Properties Section -->
            <div class="section-header">
                <h2 class="section-title">Available Properties</h2>
            </div>

            <div class="properties-grid">
                <%
                try {
                    if (con == null || con.isClosed()) {
                        Class.forName("com.mysql.cj.jdbc.Driver");
                        con = DriverManager.getConnection(
                            "jdbc:mysql://localhost:3306/rental_management",
                            "root", "root");
                    }

                    String sql =
                        "SELECT p.*, o.name AS owner_name, o.owner_id " +
                        "FROM properties p " +
                        "JOIN owner o ON p.owner_id=o.owner_id " +
                        "WHERE o.status='APPROVED' " +
                        "ORDER BY p.created_at DESC";

                    ps = con.prepareStatement(sql);
                    rs = ps.executeQuery();

                    int displayedCount = 0;

                    while (rs.next()) {
                        displayedCount++;
                        int propertyId = rs.getInt("property_id");
                        int ownerId = rs.getInt("owner_id");

                        PreparedStatement ps2 = con.prepareStatement(
                            "SELECT pr.status, pr.agreement_file, pr.blockchain_tx, " +
                            "a.agreement_id " +
                            "FROM property_request pr " +
                            "LEFT JOIN agreement a ON pr.request_id = a.request_id " +
                            "WHERE pr.property_id=? AND pr.tenant_id=?"
                        );
                        ps2.setInt(1, propertyId);
                        ps2.setInt(2, tenantId);

                        ResultSet rs2 = ps2.executeQuery();

                        boolean requested = false;
                        String status = "";
                        String agreementFile = "";
                        String blockchainTx = "";
                        int agreementId = 0;

                        if (rs2.next()) {
                            requested = true;
                            status = rs2.getString("status");
                            agreementFile = rs2.getString("agreement_file");
                            blockchainTx = rs2.getString("blockchain_tx");
                            agreementId = rs2.getInt("agreement_id");
                        }

                        rs2.close();
                        ps2.close();

                        // Get owner rating
                        double ownerRating = 0;
                        int ownerReviewCount = 0;

                        PreparedStatement fps2 = con.prepareStatement(
                            "SELECT IFNULL(AVG(rating),0) AS avg_rating, COUNT(*) AS total_reviews " +
                            "FROM feedback WHERE to_role='OWNER' AND to_id=?"
                        );
                        fps2.setInt(1, ownerId);
                        ResultSet frs2 = fps2.executeQuery();

                        if (frs2.next()) {
                            ownerRating = frs2.getDouble("avg_rating");
                            ownerReviewCount = frs2.getInt("total_reviews");
                        }

                        frs2.close();
                        fps2.close();

                        // Check if feedback given
                        boolean feedbackGiven = false;
                        if (requested && "ACCEPTED".equals(status) && agreementId > 0) {
                            PreparedStatement fps = con.prepareStatement(
                                "SELECT 1 FROM feedback WHERE from_role='TENANT' AND from_id=? AND agreement_id=?"
                            );
                            fps.setInt(1, tenantId);
                            fps.setInt(2, agreementId);

                            ResultSet frs = fps.executeQuery();
                            if (frs.next()) feedbackGiven = true;

                            frs.close();
                            fps.close();
                        }
                %>
                
                <div class="property-card">
                    <div class="property-image">
                        <img src="<%= request.getContextPath() %>/property_images/<%= rs.getString("image") %>" 
                             alt="<%= rs.getString("title") %>">
                    </div>
                    
                    <div class="property-content">
                        <div class="property-header">
                            <h3 class="property-title"><%= rs.getString("title") %></h3>
                            <div class="property-price">₹<%= String.format("%,.0f", rs.getDouble("price")) %>/mo</div>
                        </div>
                        
                        <div class="property-details">
                            <span>
                                <i class="fas fa-home"></i>
                                <%= rs.getString("type") %>
                            </span>
                            <span>
                                <i class="fas fa-expand-arrows-alt"></i>
                                <%= rs.getInt("area") %> sq.ft
                            </span>
                            <span>
                                <i class="fas fa-map-marker-alt"></i>
                                <%= rs.getString("location") %>
                            </span>
                        </div>
                        
                        <% if (requested) { 
                            String statusClass = "";
                            if ("PENDING".equals(status)) {
                                statusClass = "status-pending";
                            } else if ("ACCEPTED".equals(status)) {
                                statusClass = "status-accepted";
                            } else if ("REJECTED".equals(status)) {
                                statusClass = "status-rejected";
                            }
                        %>
                            <div class="status-badge <%= statusClass %>">
                                <%= status %>
                            </div>
                            
                            <% if ("ACCEPTED".equals(status)) { %>
                                <div class="action-buttons">
                                    <% if (agreementFile != null && !agreementFile.isEmpty()) { %>
                                        <a href="agreements/<%=agreementFile%>" target="_blank" class="btn btn-outline">
                                            <i class="fas fa-download"></i> Agreement
                                        </a>
                                    <% } %>
                                    
                                    <% if (!feedbackGiven && agreementId > 0) { %>
                                        <a href="tenantFeedback.jsp?agreement_id=<%=agreementId%>&owner_id=<%=ownerId%>"
                                           class="btn btn-success">
                                            <i class="fas fa-star"></i> Feedback
                                        </a>
                                    <% } else if (feedbackGiven) { %>
                                        <button class="btn btn-outline" disabled>
                                            <i class="fas fa-check"></i> Feedback Given
                                        </button>
                                    <% } %>
                                </div>
                            <% } %>
                            
                        <% } else { %>
                            <form action="RequestPropertyServlet" method="post">
                                <input type="hidden" name="property_id" value="<%=propertyId%>">
                                <button type="submit" class="btn btn-primary" style="width: 100%; margin-top: 1rem;">
                                    <i class="fas fa-paper-plane"></i> Request Property
                                </button>
                            </form>
                        <% } %>
                        
                        <div class="owner-info">
                            <div class="owner-avatar">
                                <%= rs.getString("owner_name").substring(0, 1).toUpperCase() %>
                            </div>
                            <div class="owner-name">
                                <%= rs.getString("owner_name") %>
                                <% if (ownerReviewCount > 0) { %>
                                    <span style="color: var(--gray); font-size: 0.75rem; margin-left: 8px;">
                                        <%
                                        int stars = (int)Math.round(ownerRating);
                                        for(int i=1;i<=5;i++){
                                            out.print(i<=stars ? "★" : "☆");
                                        }
                                        %>
                                        (<%= ownerReviewCount %>)
                                    </span>
                                <% } %>
                            </div>
                        </div>
                    </div>
                </div>

                <%
                    }
                    
                    if (displayedCount == 0) {
                %>
                    <div class="empty-state">
                        <i class="fas fa-building"></i>
                        <h3>No Properties Available</h3>
                        <p>There are currently no properties available. Please check back later.</p>
                        <a href="tenantDashboard.jsp" class="btn btn-primary">
                            <i class="fas fa-sync-alt"></i> Refresh
                        </a>
                    </div>
                <%
                    }
                    
                } catch (Exception e) {
                %>
                    <div class="empty-state">
                        <i class="fas fa-exclamation-triangle"></i>
                        <h3>Unable to Load Properties</h3>
                        <p>Please try again later or contact support.</p>
                        <a href="tenantDashboard.jsp" class="btn btn-primary">
                            <i class="fas fa-redo"></i> Try Again
                        </a>
                    </div>
                <%
                } finally {
                    try { if (rs != null) rs.close(); } catch (Exception e) {}
                    try { if (ps != null) ps.close(); } catch (Exception e) {}
                    try { if (con != null) con.close(); } catch (Exception e) {}
                }
                %>
            </div>
        </main>
    </div>
    <div id="rentPopup" class="rent-popup">
    <div class="popup-box">
        <h3>⏰ Rent Payment Reminder</h3>
        <p>
            Your next rent payment is due on<br>
            <strong><%= nextDueDate %></strong>
        </p>
        <p class="days-left">
            <% if (daysLeft >= 0) { %>
                <%= daysLeft %> days remaining
            <% } else { %>
                Payment overdue!
            <% } %>
        </p>
        <a href="mypayment.jsp" class="btn btn-primary">Pay Now</a>
        <button onclick="closePopup()" class="btn btn-outline">Later</button>
    </div>
</div>
    

    <script>
        // Simple property card hover effect
        document.querySelectorAll('.property-card').forEach(card => {
            card.addEventListener('mouseenter', function() {
                this.style.boxShadow = '0 8px 20px rgba(0, 0, 0, 0.08)';
            });
            
            card.addEventListener('mouseleave', function() {
                this.style.boxShadow = '';
            });
        });

        // Refresh page after 2 minutes of inactivity
        let timeout;
        function resetTimer() {
            clearTimeout(timeout);
            timeout = setTimeout(() => {
                location.reload();
            }, 120000); // 2 minutes
        }

        document.addEventListener('mousemove', resetTimer);
        document.addEventListener('keypress', resetTimer);
        resetTimer();
        function closePopup() {
            document.getElementById('rentPopup').style.display = 'none';
        }

        window.onload = function () {
            <% if (nextDueDate != null && daysLeft <= 5) { %>
                document.getElementById('rentPopup').style.display = 'flex';
            <% } %>
        };

    </script>
</body>
</html>