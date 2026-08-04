<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%@ page import="java.util.*" %>
<%@ page import="db.DBConnection" %>
    

<%
	HttpSession session2 = request.getSession(false);
	if (session2 == null || session2.getAttribute("owner_id") == null) {
	    response.sendRedirect("ownerlogin.jsp");
	    return;
	}

    Object ownerIdObj = session2.getAttribute("owner_id");
    String ownerId = ownerIdObj != null ? ownerIdObj.toString() : "Owner";

    List<Map<String, String>> myProperties = new ArrayList<>();
    int activeAgreements = 0;
    int pendingRequests = 0;
    int totalRevenue = 0;

    try (Connection con = DBConnection.getConnection()) {
        // Fetch properties
        PreparedStatement ps = con.prepareStatement(
            "SELECT property_id, title, type, price, area, location, image " +
            "FROM properties WHERE owner_id = ? ORDER BY property_id DESC"
        );
        ps.setInt(1, Integer.parseInt(ownerId)); 
        ResultSet rs = ps.executeQuery();

        while (rs.next()) {
            Map<String, String> p = new HashMap<>();
            p.put("id", rs.getString("property_id"));
            p.put("title", rs.getString("title"));
            p.put("type", rs.getString("type"));
            p.put("price", "₹" + rs.getString("price"));
            p.put("area", rs.getString("area") + " sq ft");
            p.put("location", rs.getString("location"));
            p.put("image", rs.getString("image"));
    
            myProperties.add(p);
        }
        
        // Count active agreements
        ps = con.prepareStatement(
            "SELECT COUNT(*) as count FROM agreement WHERE owner_id = ? AND status = 'ACTIVE'"
        );
        ps.setInt(1, Integer.parseInt(ownerId));
        rs = ps.executeQuery();
        if (rs.next()) {
            activeAgreements = rs.getInt("count");
        }
        
        // Count pending requests
        ps = con.prepareStatement(
            "SELECT COUNT(*) as count FROM property_request r " +
            "JOIN properties p ON r.property_id = p.property_id " +
            "WHERE p.owner_id = ? AND r.status = 'PENDING'"
        );
        ps.setInt(1, Integer.parseInt(ownerId));
        rs = ps.executeQuery();
        if (rs.next()) {
            pendingRequests = rs.getInt("count");
        }
        
        // Calculate total monthly revenue
        ps = con.prepareStatement(
            "SELECT SUM(amount) as total FROM payments p " +
            "JOIN agreement a ON p.agreement_id = a.agreement_id " +
            "WHERE a.owner_id = ? AND p.paid_at >= DATE_SUB(NOW(), INTERVAL 30 DAY)"
        );
        ps.setInt(1, Integer.parseInt(ownerId));
        rs = ps.executeQuery();
        if (rs.next()) {
        	totalRevenue = rs.getInt("total");
        	if (rs.wasNull()) {
        	    totalRevenue = 0;
        	}

        }
        
    } catch(Exception e){
        e.printStackTrace();
    }

    Object ownername = session2.getAttribute("name");
    String name = ownername != null ? ownername.toString() : "Owner";
    
    
    List<Map<String, String>> duePayments = new ArrayList<>();

    try (Connection con = DBConnection.getConnection()) {

        PreparedStatement ps = con.prepareStatement(
            "SELECT t.name AS tenant_name, p.title AS property_title, " +
            "a.next_due_date " +
            "FROM agreement a " +
            "JOIN tenant t ON a.tenant_id = t.tenant_id " +
            "JOIN properties p ON a.property_id = p.property_id " +
            "WHERE a.owner_id = ? " +
            "AND a.status = 'ACTIVE' " +
            "AND a.next_due_date <= DATE_ADD(CURDATE(), INTERVAL 5 DAY)"
        );

        ps.setInt(1, Integer.parseInt(ownerId));
        ResultSet rs = ps.executeQuery();

        while (rs.next()) {
            Map<String, String> m = new HashMap<>();
            m.put("tenant", rs.getString("tenant_name"));
            m.put("property", rs.getString("property_title"));
            m.put("due", rs.getDate("next_due_date").toString());
            duePayments.add(m);
        }

        rs.close();
        ps.close();

    } catch (Exception e) {
        e.printStackTrace();
    }

    


%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Owner Dashboard | ProProperty</title>
    
    <!-- Font Awesome -->
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <!-- Google Fonts -->
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800&family=Plus+Jakarta+Sans:wght@500;600;700;800&display=swap" rel="stylesheet">
    
    <style>
        :root {
            --primary: #4361ee;
            --primary-light: #f0f4ff;
            --primary-dark: #3a56d4;
            --secondary: #7c3aed;
            --accent: #06b6d4;
            --success: #10b981;
            --warning: #f59e0b;
            --danger: #ef4444;
            --dark: #1f2937;
            --light: #f8fafc;
            --gray-50: #f9fafb;
            --gray-100: #f3f4f6;
            --gray-200: #e5e7eb;
            --gray-300: #d1d5db;
            --gray-400: #9ca3af;
            --gray-500: #6b7280;
            --gray-600: #4b5563;
            --gray-700: #374151;
            --gray-800: #1f2937;
            --gray-900: #111827;
            
            --shadow-sm: 0 1px 2px 0 rgb(0 0 0 / 0.05);
            --shadow: 0 4px 6px -1px rgb(0 0 0 / 0.1);
            --shadow-md: 0 6px 15px -1px rgb(0 0 0 / 0.1);
            --shadow-lg: 0 10px 25px -3px rgb(0 0 0 / 0.1);
            --shadow-xl: 0 20px 40px -5px rgb(0 0 0 / 0.1);
            --shadow-2xl: 0 25px 50px -12px rgb(0 0 0 / 0.25);
            
            --radius-sm: 0.375rem;
            --radius: 0.5rem;
            --radius-md: 0.75rem;
            --radius-lg: 1rem;
            --radius-xl: 1.5rem;
            
            --transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
            --transition-slow: all 0.5s cubic-bezier(0.4, 0, 0.2, 1);
        }
        
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }
        
        body {
            font-family: 'Inter', -apple-system, BlinkMacSystemFont, 'Segoe UI', sans-serif;
            background: linear-gradient(135deg, #f6f8ff 0%, #f1f5f9 100%);
            color: var(--gray-800);
            line-height: 1.5;
            min-height: 100vh;
            overflow-x: hidden;
        }
        
        .dashboard-wrapper {
            display: flex;
            min-height: 100vh;
        }
        .rent-popup {
    position: fixed;
    inset: 0;
    background: rgba(0,0,0,0.45);
    display: flex;
    align-items: center;
    justify-content: center;
    z-index: 9999;
}

.popup-box {
    background: white;
    padding: 1.75rem;
    width: 420px;
    border-radius: 12px;
    box-shadow: var(--shadow-xl);
}

.popup-item {
    background: #f8fafc;
    padding: 0.75rem;
    border-left: 4px solid var(--danger);
    margin-bottom: 0.75rem;
    border-radius: 6px;
}

.popup-box h3 {
    margin-bottom: 1rem;
}

.due-date {
    color: var(--danger);
    font-weight: 600;
}
        
        
        /* ===== SIDEBAR ===== */
        .sidebar {
            width: 260px;
            background: linear-gradient(180deg, #1a1a2e 0%, #16213e 100%);
            color: white;
            position: fixed;
            height: 100vh;
            z-index: 1000;
            transition: var(--transition);
            border-right: 1px solid rgba(255, 255, 255, 0.05);
            display: flex;
            flex-direction: column;
            box-shadow: var(--shadow-xl);
        }
        
        .sidebar-header {
            padding: 1.75rem 1.5rem;
            border-bottom: 1px solid rgba(255, 255, 255, 0.08);
        }
        
        .logo {
            display: flex;
            align-items: center;
            gap: 0.75rem;
            text-decoration: none;
        }
        
        .logo-icon {
            width: 40px;
            height: 40px;
            background: linear-gradient(135deg, var(--primary), var(--secondary));
            border-radius: var(--radius-md);
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 1.25rem;
            color: white;
        }
        
        .logo-text {
            font-family: 'Plus Jakarta Sans', sans-serif;
            font-size: 1.5rem;
            font-weight: 800;
            background: linear-gradient(135deg, #fff, #e0e7ff);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
        }
        
        .sidebar-profile {
            padding: 1.5rem;
            border-bottom: 1px solid rgba(255, 255, 255, 0.08);
        }
        
        .profile-card {
            background: rgba(255, 255, 255, 0.05);
            border: 1px solid rgba(255, 255, 255, 0.08);
            border-radius: var(--radius-lg);
            padding: 1.25rem;
            backdrop-filter: blur(10px);
        }
        
        .profile-info {
            display: flex;
            align-items: center;
            gap: 1rem;
        }
        
        .avatar {
            width: 48px;
            height: 48px;
            border-radius: var(--radius-md);
            background: linear-gradient(135deg, var(--primary), var(--secondary));
            display: flex;
            align-items: center;
            justify-content: center;
            font-weight: 600;
            font-size: 1.125rem;
            color: white;
            flex-shrink: 0;
        }
        
        .profile-details h3 {
            font-size: 0.95rem;
            font-weight: 600;
            margin-bottom: 0.25rem;
            color: white;
        }
        
        .profile-details p {
            font-size: 0.75rem;
            color: var(--gray-400);
        }
        
        .sidebar-nav {
            flex: 1;
            padding: 1.5rem 1rem;
            overflow-y: auto;
        }
        
        .nav-group {
            margin-bottom: 1.5rem;
        }
        
        .nav-label {
            font-size: 0.75rem;
            font-weight: 600;
            color: var(--gray-400);
            text-transform: uppercase;
            letter-spacing: 0.05em;
            margin-bottom: 0.75rem;
            padding: 0 0.75rem;
        }
        
        .nav-menu {
            list-style: none;
        }
        
        .nav-item {
            margin-bottom: 0.25rem;
        }
        
        .nav-link {
            display: flex;
            align-items: center;
            gap: 0.75rem;
            padding: 0.75rem 1rem;
            color: var(--gray-300);
            text-decoration: none;
            border-radius: var(--radius);
            transition: var(--transition);
            font-size: 0.875rem;
            font-weight: 500;
            position: relative;
        }
        
        .nav-link:hover {
            background: rgba(255, 255, 255, 0.05);
            color: white;
            transform: translateX(4px);
        }
        
        .nav-link.active {
            background: linear-gradient(90deg, var(--primary), var(--secondary));
            color: white;
            box-shadow: 0 4px 12px rgba(67, 97, 238, 0.3);
        }
        
        .nav-link.active::before {
            content: '';
            position: absolute;
            left: 0;
            top: 50%;
            transform: translateY(-50%);
            width: 3px;
            height: 60%;
            background: white;
            border-radius: 0 3px 3px 0;
        }
        
        .nav-icon {
            width: 20px;
            text-align: center;
            font-size: 1.125rem;
        }
        
        .nav-badge {
            margin-left: auto;
            background: rgba(255, 255, 255, 0.1);
            color: white;
            padding: 0.125rem 0.5rem;
            border-radius: 10rem;
            font-size: 0.75rem;
            font-weight: 600;
            min-width: 1.5rem;
            text-align: center;
        }
        
        .sidebar-footer {
            padding: 1.5rem;
            border-top: 1px solid rgba(255, 255, 255, 0.08);
        }
        
        .logout-btn {
            width: 100%;
            display: flex;
            align-items: center;
            gap: 0.75rem;
            padding: 0.75rem 1rem;
            background: rgba(239, 68, 68, 0.1);
            color: var(--danger);
            border: 1px solid rgba(239, 68, 68, 0.2);
            border-radius: var(--radius);
            font-size: 0.875rem;
            font-weight: 600;
            cursor: pointer;
            transition: var(--transition);
        }
        
        .logout-btn:hover {
            background: rgba(239, 68, 68, 0.2);
            transform: translateY(-2px);
        }
        
        /* ===== MAIN CONTENT ===== */
        .main-content {
            flex: 1;
            margin-left: 260px;
            padding: 2rem;
            transition: var(--transition);
        }
        
        /* Header */
        .page-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 2.5rem;
        }
        
        .header-left h1 {
            font-family: 'Plus Jakarta Sans', sans-serif;
            font-size: 2rem;
            font-weight: 800;
            color: var(--gray-900);
            margin-bottom: 0.5rem;
        }
        
        .header-left p {
            color: var(--gray-500);
            font-size: 0.95rem;
        }
        
        .header-actions {
            display: flex;
            gap: 1rem;
            align-items: center;
        }
        
        .notification-btn {
            position: relative;
            width: 44px;
            height: 44px;
            border-radius: var(--radius);
            background: white;
            border: 1px solid var(--gray-200);
            color: var(--gray-700);
            cursor: pointer;
            transition: var(--transition);
            display: flex;
            align-items: center;
            justify-content: center;
        }
        
        .notification-btn:hover {
            background: var(--gray-50);
            border-color: var(--gray-300);
            color: var(--primary);
            transform: translateY(-2px);
            box-shadow: var(--shadow);
        }
        
        .notification-badge {
            position: absolute;
            top: -4px;
            right: -4px;
            width: 20px;
            height: 20px;
            background: linear-gradient(135deg, var(--danger), #dc2626);
            color: white;
            font-size: 0.7rem;
            font-weight: 700;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            border: 2px solid white;
        }
        
        /* Stats Grid */
        .stats-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(240px, 1fr));
            gap: 1.5rem;
            margin-bottom: 2.5rem;
        }
        
        .stat-card {
            background: white;
            border-radius: var(--radius-lg);
            padding: 1.5rem;
            box-shadow: var(--shadow);
            border: 1px solid var(--gray-100);
            transition: var(--transition);
            position: relative;
            overflow: hidden;
        }
        
        .stat-card::before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            height: 4px;
            background: linear-gradient(90deg, var(--primary), var(--secondary));
        }
        
        .stat-card:hover {
            transform: translateY(-5px);
            box-shadow: var(--shadow-lg);
        }
        
        .stat-header {
            display: flex;
            align-items: center;
            justify-content: space-between;
            margin-bottom: 1rem;
        }
        
        .stat-icon {
            width: 48px;
            height: 48px;
            border-radius: var(--radius);
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 1.25rem;
            color: white;
        }
        
        .stat-card:nth-child(1) .stat-icon {
            background: linear-gradient(135deg, var(--primary), var(--primary-dark));
        }
        
        .stat-card:nth-child(2) .stat-icon {
            background: linear-gradient(135deg, var(--warning), #d97706);
        }
        
        .stat-card:nth-child(3) .stat-icon {
            background: linear-gradient(135deg, var(--secondary), #6d28d9);
        }
        
        .stat-card:nth-child(4) .stat-icon {
            background: linear-gradient(135deg, var(--success), #059669);
        }
        
        .stat-trend {
            font-size: 0.875rem;
            font-weight: 600;
            display: flex;
            align-items: center;
            gap: 0.25rem;
        }
        
        .stat-trend.up {
            color: var(--success);
        }
        
        .stat-trend.down {
            color: var(--danger);
        }
        
        .stat-content h3 {
            font-family: 'Plus Jakarta Sans', sans-serif;
            font-size: 2rem;
            font-weight: 800;
            color: var(--gray-900);
            margin-bottom: 0.25rem;
            line-height: 1;
        }
        
        .stat-content p {
            color: var(--gray-500);
            font-size: 0.875rem;
        }
        
        /* Quick Actions */
        .quick-actions {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(300px, 1fr));
            gap: 1.5rem;
            margin-bottom: 2.5rem;
        }
        
        .action-card {
            background: white;
            border-radius: var(--radius-lg);
            padding: 1.75rem;
            box-shadow: var(--shadow);
            border: 1px solid var(--gray-100);
            transition: var(--transition);
        }
        
        .action-card:hover {
            transform: translateY(-3px);
            box-shadow: var(--shadow-lg);
        }
        
        .action-header {
            display: flex;
            align-items: center;
            gap: 1rem;
            margin-bottom: 1.25rem;
        }
        
        .action-icon {
            width: 56px;
            height: 56px;
            border-radius: var(--radius);
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 1.5rem;
            color: white;
        }
        
        .action-card:nth-child(1) .action-icon {
            background: linear-gradient(135deg, var(--success), #059669);
        }
        
        .action-card:nth-child(2) .action-icon {
            background: linear-gradient(135deg, var(--warning), #d97706);
        }
        
        .action-card:nth-child(3) .action-icon {
            background: linear-gradient(135deg, var(--primary), var(--primary-dark));
        }
        
        .action-header h3 {
            font-family: 'Plus Jakarta Sans', sans-serif;
            font-size: 1.25rem;
            font-weight: 700;
            color: var(--gray-900);
        }
        
        .action-header p {
            color: var(--gray-500);
            font-size: 0.875rem;
        }
        
        .action-buttons {
            display: flex;
            gap: 0.75rem;
            margin-top: 1.5rem;
        }
        
        .btn {
            padding: 0.75rem 1.25rem;
            border-radius: var(--radius);
            font-size: 0.875rem;
            font-weight: 600;
            cursor: pointer;
            transition: var(--transition);
            border: none;
            display: inline-flex;
            align-items: center;
            gap: 0.5rem;
        }
        
        .btn-primary {
            background: linear-gradient(135deg, var(--primary), var(--primary-dark));
            color: white;
        }
        
        .btn-primary:hover {
            transform: translateY(-2px);
            box-shadow: 0 6px 20px rgba(67, 97, 238, 0.3);
        }
        
        .btn-secondary {
            background: var(--gray-100);
            color: var(--gray-700);
        }
        
        .btn-secondary:hover {
            background: var(--gray-200);
            transform: translateY(-2px);
        }
        
        /* Add Property Form */
        .add-property-card {
            background: white;
            border-radius: var(--radius-lg);
            padding: 2rem;
            box-shadow: var(--shadow);
            border: 1px solid var(--gray-100);
            margin-bottom: 2.5rem;
        }
        
        .section-title {
            font-family: 'Plus Jakarta Sans', sans-serif;
            font-size: 1.5rem;
            font-weight: 700;
            color: var(--gray-900);
            margin-bottom: 1.5rem;
            display: flex;
            align-items: center;
            gap: 0.75rem;
        }
        
        .section-title i {
            color: var(--primary);
            background: var(--primary-light);
            width: 44px;
            height: 44px;
            border-radius: var(--radius);
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 1.25rem;
        }
        
        .form-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
            gap: 1.25rem;
            margin-bottom: 1.5rem;
        }
        
        .form-group {
            margin-bottom: 1.25rem;
        }
        
        .form-label {
            display: block;
            font-size: 0.875rem;
            font-weight: 600;
            color: var(--gray-700);
            margin-bottom: 0.5rem;
        }
        
        .form-control {
            width: 100%;
            padding: 0.75rem 1rem;
            border: 1px solid var(--gray-300);
            border-radius: var(--radius);
            font-size: 0.875rem;
            font-family: inherit;
            transition: var(--transition);
            background: white;
        }
        
        .form-control:focus {
            outline: none;
            border-color: var(--primary);
            box-shadow: 0 0 0 3px rgba(67, 97, 238, 0.1);
        }
        
        .form-textarea {
            min-height: 100px;
            resize: vertical;
        }
        
        .file-upload {
            position: relative;
        }
        
        .file-upload input[type="file"] {
            position: absolute;
            width: 100%;
            height: 100%;
            opacity: 0;
            cursor: pointer;
        }
        
        .file-upload-label {
            display: flex;
            flex-direction: column;
            align-items: center;
            justify-content: center;
            padding: 2rem;
            border: 2px dashed var(--gray-300);
            border-radius: var(--radius);
            background: var(--gray-50);
            text-align: center;
            cursor: pointer;
            transition: var(--transition);
        }
        
        .file-upload-label:hover {
            border-color: var(--primary);
            background: var(--primary-light);
        }
        
        .file-upload-label i {
            font-size: 2rem;
            color: var(--primary);
            margin-bottom: 0.75rem;
        }
        
        .submit-btn {
            background: linear-gradient(135deg, var(--success), #059669);
            color: white;
            padding: 1rem 2rem;
            border-radius: var(--radius);
            font-size: 1rem;
            font-weight: 600;
            border: none;
            cursor: pointer;
            transition: var(--transition);
            display: flex;
            align-items: center;
            gap: 0.75rem;
            width: 100%;
            justify-content: center;
        }
        
        .submit-btn:hover {
            transform: translateY(-2px);
            box-shadow: 0 6px 20px rgba(16, 185, 129, 0.3);
        }
        
        /* Properties Section */
        .properties-section {
            background: white;
            border-radius: var(--radius-lg);
            box-shadow: var(--shadow);
            border: 1px solid var(--gray-100);
            padding: 2rem;
        }
        
        .section-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 2rem;
        }
        
        .properties-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(320px, 1fr));
            gap: 1.5rem;
        }
        
        .property-card {
            border: 1px solid var(--gray-200);
            border-radius: var(--radius-lg);
            overflow: hidden;
            transition: var(--transition);
            background: white;
        }
        
        .property-card:hover {
            transform: translateY(-5px);
            box-shadow: var(--shadow-lg);
            border-color: var(--primary-light);
        }
        
        .property-image {
            height: 200px;
            position: relative;
            overflow: hidden;
        }
        
        .property-image img {
            width: 100%;
            height: 100%;
            object-fit: cover;
            transition: transform 0.5s ease;
        }
        
        .property-card:hover .property-image img {
            transform: scale(1.05);
        }
        
        .property-badge {
            position: absolute;
            top: 1rem;
            right: 1rem;
            padding: 0.375rem 0.875rem;
            background: linear-gradient(135deg, var(--success), #059669);
            color: white;
            font-size: 0.75rem;
            font-weight: 600;
            border-radius: 10rem;
        }
        
        .property-content {
            padding: 1.5rem;
        }
        
        .property-title {
            font-family: 'Plus Jakarta Sans', sans-serif;
            font-size: 1.25rem;
            font-weight: 700;
            color: var(--gray-900);
            margin-bottom: 0.5rem;
            display: flex;
            justify-content: space-between;
            align-items: flex-start;
        }
        
        .property-type {
            font-size: 0.75rem;
            padding: 0.25rem 0.75rem;
            background: var(--primary-light);
            color: var(--primary);
            border-radius: 10rem;
            font-weight: 600;
        }
        
        .property-details {
            display: grid;
            grid-template-columns: repeat(2, 1fr);
            gap: 0.75rem;
            margin: 1rem 0;
        }
        
        .property-detail {
            display: flex;
            align-items: center;
            gap: 0.5rem;
            font-size: 0.875rem;
            color: var(--gray-600);
        }
        
        .property-detail i {
            color: var(--primary);
            width: 16px;
        }
        
        .property-price {
            font-family: 'Plus Jakarta Sans', sans-serif;
            font-size: 1.5rem;
            font-weight: 800;
            color: var(--gray-900);
            margin-top: 1rem;
        }
        
        .property-price span {
            font-size: 0.875rem;
            font-weight: 500;
            color: var(--gray-500);
        }
        
        /* Empty State */
        .empty-state {
            text-align: center;
            padding: 4rem 2rem;
        }
        
        .empty-state i {
            font-size: 4rem;
            color: var(--gray-300);
            margin-bottom: 1.5rem;
        }
        
        .empty-state h3 {
            font-family: 'Plus Jakarta Sans', sans-serif;
            font-size: 1.5rem;
            color: var(--gray-700);
            margin-bottom: 0.75rem;
        }
        
        .empty-state p {
            color: var(--gray-500);
            max-width: 400px;
            margin: 0 auto 2rem;
        }
        
        /* Footer */
        .footer {
            margin-top: 3rem;
            padding-top: 2rem;
            border-top: 1px solid var(--gray-200);
            color: var(--gray-500);
            font-size: 0.875rem;
        }
        
        .footer-content {
            display: flex;
            justify-content: space-between;
            align-items: center;
        }
        
        /* Responsive */
        @media (max-width: 1200px) {
            .main-content {
                padding: 1.5rem;
            }
            
            .properties-grid {
                grid-template-columns: repeat(auto-fill, minmax(300px, 1fr));
            }
        }
        
        @media (max-width: 992px) {
            .sidebar {
                transform: translateX(-100%);
            }
            
            .main-content {
                margin-left: 0;
            }
            
            .mobile-menu-toggle {
                display: block;
                position: fixed;
                top: 1.5rem;
                left: 1.5rem;
                z-index: 1001;
                background: linear-gradient(135deg, var(--primary), var(--secondary));
                color: white;
                border: none;
                width: 48px;
                height: 48px;
                border-radius: var(--radius);
                font-size: 1.25rem;
                cursor: pointer;
                display: flex;
                align-items: center;
                justify-content: center;
            }
        }
        
        @media (max-width: 768px) {
            .stats-grid {
                grid-template-columns: repeat(2, 1fr);
            }
            
            .quick-actions {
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
        
        @media (max-width: 576px) {
            .stats-grid {
                grid-template-columns: 1fr;
            }
            
            .main-content {
                padding: 1rem;
            }
            
            .page-header {
                flex-direction: column;
                align-items: flex-start;
                gap: 1rem;
            }
            
            .header-actions {
                width: 100%;
                justify-content: space-between;
            }
        }
    </style>
</head>
<body>
    <div class="dashboard-wrapper">
        <!-- Sidebar -->
        <aside class="sidebar">
            <div class="sidebar-header">
                <a href="#" class="logo">
                    <div class="logo-icon">
                        <i class="fas fa-building"></i>
                    </div>
                    <div class="logo-text">ProProperty</div>
                </a>
            </div>
            
            <div class="sidebar-profile">
                <div class="profile-card">
                    <div class="profile-info">
                        <div class="avatar">
                            <%= name != null ? name.charAt(0) : "O" %>
                        </div>
                        <div class="profile-details">
                            <h3><%= name %></h3>
                            <p>Owner ID: <%= ownerId %></p>
                        </div>
                    </div>
                </div>
            </div>
            
            <nav class="sidebar-nav">
                <div class="nav-group">
                    <div class="nav-label">MAIN</div>
                    <ul class="nav-menu">
                        <li class="nav-item">
                            <a href="#" class="nav-link active">
                                <i class="fas fa-tachometer-alt nav-icon"></i>
                                <span>Dashboard</span>
                            </a>
                        </li>
                    </ul>
                </div>
                
                <div class="nav-group">
                    <div class="nav-label">PROPERTIES</div>
                    <ul class="nav-menu">
                        
                        <li class="nav-item">
                            <a href="ownerRequests.jsp" class="nav-link">
                                <i class="fas fa-handshake nav-icon"></i>
                                <span>Tenant Requests</span>
                                <% if (pendingRequests > 0) { %>
                                    <span class="nav-badge"><%= pendingRequests %></span>
                                <% } %>
                            </a>
                        </li>
                    </ul>
                </div>
                
                <div class="nav-group">
                    <div class="nav-label">MANAGEMENT</div>
                    <ul class="nav-menu">
                        <li class="nav-item">
                            <a href="ownerAgreementList.jsp" class="nav-link">
                                <i class="fas fa-file-contract nav-icon"></i>
                                <span>Agreements</span>
                                <% if (activeAgreements > 0) { %>
                                    <span class="nav-badge"><%= activeAgreements %></span>
                                <% } %>
                            </a>
                        </li>
                        <li class="nav-item">
                            <a href="ownerPaymentList.jsp" class="nav-link">
                                <i class="fas fa-rupee-sign nav-icon"></i>
                                <span>Payments</span>
                            </a>
                        </li>
                    </ul>
                </div>
            </nav>
            
            <div class="sidebar-footer">
              
                    <a href="LogoutServlet" class="logout-btn">
                        <i class="fas fa-sign-out-alt"></i>
                        <span>Logout</span>
                    </a>
               
            </div>
        </aside>
        
        <!-- Main Content -->
        <main class="main-content">
            <!-- Header -->
            <header class="page-header">
                <div class="header-left">
                    <h1>Welcome back, <%= name %></h1>
                    <p>Here's what's happening with your properties today</p>
                </div>
                <div class="header-actions">
                    <button class="notification-btn">
                        <i class="fas fa-bell"></i>
                        
                      <% if (!duePayments.isEmpty()) { %>
<span class="notification-badge"><%= duePayments.size() %></span>
<% } %>

                    </button>
                </div>
            </header>
            
            <!-- Stats Cards -->
            <div class="stats-grid">
                <div class="stat-card">
                    <div class="stat-header">
                        <div class="stat-icon">
                            <i class="fas fa-building"></i>
                        </div>
                        <span class="stat-trend up">
                            <i class="fas fa-arrow-up"></i>
                            12%
                        </span>
                    </div>
                    <div class="stat-content">
                        <h3><%= myProperties.size() %></h3>
                        <p>Total Properties</p>
                    </div>
                </div>
                
                <div class="stat-card">
                    <div class="stat-header">
                        <div class="stat-icon">
                            <i class="fas fa-bell"></i>
                        </div>
                        <span class="stat-trend down">
                            <i class="fas fa-arrow-down"></i>
                            5%
                        </span>
                    </div>
                    <div class="stat-content">
                        <h3><%= pendingRequests %></h3>
                        <p>Pending Requests</p>
                    </div>
                </div>
                
                <div class="stat-card">
                    <div class="stat-header">
                        <div class="stat-icon">
                            <i class="fas fa-file-contract"></i>
                        </div>
                        <span class="stat-trend up">
                            <i class="fas fa-arrow-up"></i>
                            18%
                        </span>
                    </div>
                    <div class="stat-content">
                        <h3><%= activeAgreements %></h3>
                        <p>Active Agreements</p>
                    </div>
                </div>
                
                <div class="stat-card">
                    <div class="stat-header">
                        <div class="stat-icon">
                            <i class="fas fa-rupee-sign"></i>
                        </div>
                        <span class="stat-trend up">
                            <i class="fas fa-arrow-up"></i>
                            24%
                        </span>
                    </div>
                    <div class="stat-content">
                        <h3>₹<%= totalRevenue %></h3>
                        <p>Monthly Revenue</p>
                    </div>
                </div>
            </div>
            
            <!-- Quick Actions -->
            <div class="quick-actions">
                <div class="action-card">
                    <div class="action-header">
                        <div class="action-icon">
                            <i class="fas fa-plus-circle"></i>
                        </div>
                        <div>
                            <h3>Add New Property</h3>
                            <p>List your property for rent or lease</p>
                        </div>
                    </div>
                    <p style="color: var(--gray-600); font-size: 0.95rem; margin-bottom: 1rem;">
                        Fill out the form below to add a new property to your portfolio. Make sure to provide accurate details and high-quality images.
                    </p>
                    <div class="action-buttons">
                        <button onclick="document.getElementById('addPropertyForm').scrollIntoView({behavior: 'smooth'})" class="btn btn-primary">
                            <i class="fas fa-plus"></i> Add Property
                        </button>
                    </div>
                </div>
                
                <div class="action-card">
                    <div class="action-header">
                        <div class="action-icon">
                            <i class="fas fa-handshake"></i>
                        </div>
                        <div>
                            <h3>Manage Requests</h3>
                            <p>Review tenant applications</p>
                        </div>
                    </div>
                    <p style="color: var(--gray-600); font-size: 0.95rem; margin-bottom: 1rem;">
                        You have <%= pendingRequests %> pending requests. Review and respond to tenant applications for your properties.
                    </p>
                    <div class="action-buttons">
                        <a href="ownerRequests.jsp" class="btn btn-primary">
                            <i class="fas fa-eye"></i> View Requests
                        </a>
                        <a href="ownerRequests.jsp?filter=pending" class="btn btn-secondary">
                            <i class="fas fa-filter"></i> Filter Pending
                        </a>
                    </div>
                </div>
                
                <div class="action-card">
                    <div class="action-header">
                        <div class="action-icon">
                            <i class="fas fa-file-contract"></i>
                        </div>
                        <div>
                            <h3>Agreements</h3>
                            <p>Manage rental contracts</p>
                        </div>
                    </div>
                    <p style="color: var(--gray-600); font-size: 0.95rem; margin-bottom: 1rem;">
                        You have <%= activeAgreements %> active agreements. Create new agreements or manage existing ones.
                    </p>
                    <div class="action-buttons">
                        <a href="ownerAgreementList.jsp" class="btn btn-primary">
                            <i class="fas fa-list"></i> View All
                        </a>
                      
                    </div>
                </div>
            </div>
            
            <!-- Add Property Form -->
            <div class="add-property-card">
                <h2 class="section-title">
                    <i class="fas fa-plus-circle"></i>
                    Add New Property
                </h2>
                
                <form id="addPropertyForm" action="AddPropertyServlet" method="post" enctype="multipart/form-data">
                    <div class="form-grid">
                        <div class="form-group">
                            <label for="title" class="form-label">
                                <i class="fas fa-heading"></i> Property Title
                            </label>
                            <input type="text" id="title" name="title" class="form-control" 
                                   placeholder="Enter property title" required>
                        </div>
                        
                        <div class="form-group">
                            <label for="type" class="form-label">
                                <i class="fas fa-home"></i> Property Type
                            </label>
                            <select id="type" name="type" class="form-control" required>
                                <option value="">Select property type</option>
                                <option value="RENT">For Rent</option>
                                <option value="LEASE">For Lease</option>
                           
                            </select>
                        </div>
                        
                        <div class="form-group">
                            <label for="price" class="form-label">
                                <i class="fas fa-tag"></i> Price (₹)
                            </label>
                            <input type="number" id="price" name="price" class="form-control" 
                                   placeholder="Enter monthly price" required min="0">
                        </div>
                        
                        <div class="form-group">
                            <label for="area" class="form-label">
                                <i class="fas fa-arrows-alt"></i> Area (sq ft)
                            </label>
                            <input type="number" id="area" name="area" class="form-control" 
                                   placeholder="Enter property area" required min="0">
                        </div>
                        
                        <div class="form-group">
                            <label for="location" class="form-label">
                                <i class="fas fa-map-marker-alt"></i> Location
                            </label>
                            <input type="text" id="location" name="location" class="form-control" 
                                   placeholder="Enter full address" required>
                        </div>
                        
                        <div class="form-group" style="grid-column: span 2;">
                            <label for="description" class="form-label">
                                <i class="fas fa-align-left"></i> Description
                            </label>
                            <textarea id="description" name="description" class="form-control form-textarea" 
                                      placeholder="Describe the property features, amenities, and any important details"></textarea>
                        </div>
                        
                        <div class="form-group" style="grid-column: span 2;">
                            <label for="image" class="form-label">
                                <i class="fas fa-image"></i> Property Images
                            </label>
                            <div class="file-upload">
                                <input type="file" id="image" name="image" accept="image/*" required>
                                <div class="file-upload-label">
                                    <i class="fas fa-cloud-upload-alt"></i>
                                    <span style="font-weight: 600; color: var(--gray-700);">Click to upload images</span>
                                    <span style="font-size: 0.875rem; color: var(--gray-500); margin-top: 0.5rem;">
                                        PNG, JPG, GIF up to 5MB
                                    </span>
                                </div>
                            </div>
                        </div>
                    </div>
                    
                    <button type="submit" class="submit-btn">
                        <i class="fas fa-plus-circle"></i> Add Property to Portfolio
                    </button>
                </form>
            </div>
            
            <!-- Properties Section -->
            <section class="properties-section">
                <div class="section-header">
                    <h2 class="section-title">
                        <i class="fas fa-building"></i>
                        My Properties
                    </h2>
                    <div style="color: var(--gray-500); font-size: 0.875rem;">
                        Showing <%= myProperties.size() %> properties
                    </div>
                </div>
                
                <% if (myProperties.isEmpty()) { %>
                    <div class="empty-state">
                        <i class="fas fa-home"></i>
                        <h3>No Properties Added Yet</h3>
                        <p>Start by adding your first property using the form above. Once added, your properties will appear here.</p>
                        <button onclick="document.getElementById('addPropertyForm').scrollIntoView({behavior: 'smooth'})" 
                                class="btn btn-primary" style="margin-top: 1rem;">
                            <i class="fas fa-plus-circle"></i> Add Your First Property
                        </button>
                    </div>
                <% } else { %>
                    <div class="properties-grid">
                        <% for (Map<String, String> property : myProperties) { %>
                            <div class="property-card">
                                <div class="property-image">
                                    <img src="property_images/<%= property.get("image") %>" 
                                         alt="<%= property.get("title") %>" 
                                         onerror="this.src='https://images.unsplash.com/photo-1560518883-ce09059eeffa?ixlib=rb-4.0.3&auto=format&fit=crop&w=500&q=80'">
                                    <div class="property-badge">Available</div>
                                </div>
                                
                                <div class="property-content">
                                    <div class="property-title">
                                        <span><%= property.get("title") %></span>
                                        <span class="property-type"><%= property.get("type") %></span>
                                    </div>
                                    
                                    <div class="property-details">
                                        <div class="property-detail">
                                            <i class="fas fa-map-marker-alt"></i>
                                            <span><%= property.get("location") %></span>
                                        </div>
                                        <div class="property-detail">
                                            <i class="fas fa-arrows-alt"></i>
                                            <span><%= property.get("area") %></span>
                                        </div>
                                        <div class="property-detail">
                                            <i class="fas fa-hashtag"></i>
                                            <span>ID: <%= property.get("id") %></span>
                                        </div>
                                        <div class="property-detail">
                                            <i class="fas fa-tag"></i>
                                            <span><%= property.get("type") %></span>
                                        </div>
                                    </div>
                                    
                                    <div class="property-price">
                                        <%= property.get("price") %> <span>/month</span>
                                    </div>
                                </div>
                            </div>
                        <% } %>
                    </div>
                <% } %>
            </section>
            
            <!-- Footer -->
            <footer class="footer">
                <div class="footer-content">
                    <div>
                        <p style="color: var(--gray-600); font-size: 0.875rem; margin-bottom: 0.5rem;">
                            All rights reserved.
                        </p>
                        <p style="color: var(--gray-500); font-size: 0.75rem;">
                            <i class="fas fa-heart" style="color: #ef4444;"></i> 
                            Built with passion for property management
                        </p>
                    </div>
                    <div style="display: flex; gap: 1rem;">
                        <a href="#" style="color: var(--gray-500); text-decoration: none; font-size: 0.875rem;">Privacy</a>
                        <a href="#" style="color: var(--gray-500); text-decoration: none; font-size: 0.875rem;">Terms</a>
                        <a href="#" style="color: var(--gray-500); text-decoration: none; font-size: 0.875rem;">Support</a>
                    </div>
                </div>
            </footer>
        </main>
    </div>
    
    <!-- Mobile Menu Toggle -->
    <button class="mobile-menu-toggle" id="mobileMenuToggle" style="display: none;">
        <i class="fas fa-bars"></i>
    </button>
    <% if (!duePayments.isEmpty()) { %>
<div id="rentPopup" class="rent-popup">
    <div class="popup-box">
        <h3>🔔 Rent Due Reminder</h3>

        <% for (Map<String, String> d : duePayments) { %>
            <div class="popup-item">
                <strong><%= d.get("tenant") %></strong><br>
                <small>
                    Property: <%= d.get("property") %><br>
                    Rent Due On: <span class="due-date"><%= d.get("due") %></span>
                </small>
            </div>
        <% } %>

        <div style="margin-top:1rem; text-align:right;">
            <a href="ownerPaymentList.jsp" class="btn btn-primary">
                View Payments
            </a>
            <button onclick="closePopup()" class="btn btn-secondary">
                Later
            </button>
        </div>
    </div>
</div>
<% } %>

    
    
    <script>
        // Mobile menu toggle
        const mobileMenuToggle = document.getElementById('mobileMenuToggle');
        const sidebar = document.querySelector('.sidebar');
        
        mobileMenuToggle.addEventListener('click', () => {
            sidebar.style.transform = sidebar.style.transform === 'translateX(0px)' ? 'translateX(-100%)' : 'translateX(0)';
            mobileMenuToggle.innerHTML = sidebar.style.transform === 'translateX(0px)' ? 
                '<i class="fas fa-times"></i>' : '<i class="fas fa-bars"></i>';
        });
        
        // Form validation
        document.getElementById('addPropertyForm')?.addEventListener('submit', function(e) {
            const price = document.getElementById('price').value;
            const area = document.getElementById('area').value;
            const fileInput = document.getElementById('image');
            
            if (price <= 0) {
                alert('Please enter a valid price greater than 0');
                e.preventDefault();
                return false;
            }
            
            if (area <= 0) {
                alert('Please enter a valid area greater than 0');
                e.preventDefault();
                return false;
            }
            
            if (fileInput.files.length > 0) {
                const fileSize = fileInput.files[0].size / 1024 / 1024;
                if (fileSize > 5) {
                    alert('File size exceeds 5MB limit. Please choose a smaller file.');
                    e.preventDefault();
                    return false;
                }
            }
            
            // Show loading state
            const submitBtn = this.querySelector('button[type="submit"]');
            const originalText = submitBtn.innerHTML;
            submitBtn.innerHTML = '<i class="fas fa-spinner fa-spin"></i> Adding Property...';
            submitBtn.disabled = true;
            
            setTimeout(() => {
                submitBtn.innerHTML = originalText;
                submitBtn.disabled = false;
            }, 3000);
        });
        
        // Stats counter animation
        document.addEventListener('DOMContentLoaded', function() {
            const counters = document.querySelectorAll('.stat-content h3');
            counters.forEach(counter => {
                const target = parseInt(counter.textContent);
                if (!isNaN(target)) {
                    animateCounter(counter, target);
                }
            });
            
            // Card hover effects
            const cards = document.querySelectorAll('.card, .stat-card, .property-card');
            cards.forEach(card => {
                card.addEventListener('mouseenter', () => {
                    card.style.zIndex = '10';
                });
                card.addEventListener('mouseleave', () => {
                    card.style.zIndex = '1';
                });
            });
        });
        
        function animateCounter(element, target) {
            let current = 0;
            const increment = target / 50;
            const timer = setInterval(() => {
                current += increment;
                if (current >= target) {
                    element.textContent = target;
                    clearInterval(timer);
                } else {
                    element.textContent = Math.floor(current);
                }
            }, 30);
        }
        
        // Responsive sidebar
        function checkScreenSize() {
            if (window.innerWidth <= 992) {
                mobileMenuToggle.style.display = 'block';
                sidebar.style.transform = 'translateX(-100%)';
            } else {
                mobileMenuToggle.style.display = 'none';
                sidebar.style.transform = 'translateX(0)';
            }
        }
        
        window.addEventListener('resize', checkScreenSize);
        checkScreenSize();
        function closePopup() {
            document.getElementById('rentPopup').style.display = 'none';
        }
    </script>
</body>
</html>