<%@ page import="java.sql.*" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="java.util.Date" %>
<%
HttpSession session1 = request.getSession(false);
if (session1 == null || session1.getAttribute("owner_id") == null) {
    response.sendRedirect("login.jsp");
    return;
}
int ownerId = (Integer) session1.getAttribute("owner_id");
String ownerName = (String) session1.getAttribute("name");
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Tenant Requests | ProProperty Management</title>
    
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
            --info: #3b82f6;
            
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
        
        /* ===== SIDEBAR ===== */
        .sidebar {
            width: 280px;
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
            margin-left: 280px;
            padding: 2rem;
            transition: var(--transition);
        }
        
        /* Header */
        .page-header {
            margin-bottom: 2.5rem;
        }
        
        .header-top {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 1.5rem;
        }
        
        .header-left h1 {
            font-family: 'Plus Jakarta Sans', sans-serif;
            font-size: 2.25rem;
            font-weight: 800;
            color: var(--gray-900);
            margin-bottom: 0.5rem;
            display: flex;
            align-items: center;
            gap: 1rem;
        }
        
        .header-icon {
            width: 60px;
            height: 60px;
            background: linear-gradient(135deg, var(--primary-light), white);
            border-radius: var(--radius-lg);
            display: flex;
            align-items: center;
            justify-content: center;
            color: var(--primary);
            font-size: 1.75rem;
            border: 1px solid rgba(67, 97, 238, 0.1);
        }
        
        .header-left p {
            color: var(--gray-500);
            font-size: 1.05rem;
            max-width: 600px;
        }
        
        .header-actions {
            display: flex;
            gap: 1rem;
        }
        
        .notification-btn {
            position: relative;
            width: 48px;
            height: 48px;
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
            width: 22px;
            height: 22px;
            background: linear-gradient(135deg, var(--danger), #dc2626);
            color: white;
            font-size: 0.75rem;
            font-weight: 700;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            border: 2px solid white;
        }
        
        /* Search and Filter */
        .search-filter-bar {
            display: flex;
            gap: 1rem;
            margin-bottom: 2rem;
        }
        
        .search-box {
            flex: 1;
            position: relative;
        }
        
        .search-box input {
            width: 100%;
            padding: 1rem 1.25rem 1rem 3.5rem;
            border: 1px solid var(--gray-300);
            border-radius: var(--radius);
            font-size: 0.95rem;
            font-family: inherit;
            transition: var(--transition);
            background: white;
            color: var(--gray-800);
        }
        
        .search-box input:focus {
            outline: none;
            border-color: var(--primary);
            box-shadow: 0 0 0 3px rgba(67, 97, 238, 0.1);
        }
        
        .search-box i {
            position: absolute;
            left: 1.25rem;
            top: 50%;
            transform: translateY(-50%);
            color: var(--gray-400);
            font-size: 1.125rem;
        }
        
        .filter-select {
            padding: 1rem 2.5rem 1rem 1.25rem;
            border: 1px solid var(--gray-300);
            border-radius: var(--radius);
            font-size: 0.95rem;
            font-family: inherit;
            background: white;
            color: var(--gray-800);
            cursor: pointer;
            min-width: 180px;
            transition: var(--transition);
            appearance: none;
            background-image: url("data:image/svg+xml;charset=UTF-8,%3csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='%236b7280' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'%3e%3cpolyline points='6 9 12 15 18 9'%3e%3c/polyline%3e%3c/svg%3e");
            background-repeat: no-repeat;
            background-position: right 1rem center;
            background-size: 16px;
        }
        
        .filter-select:focus {
            outline: none;
            border-color: var(--primary);
            box-shadow: 0 0 0 3px rgba(67, 97, 238, 0.1);
        }
        
        /* Stats Cards */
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
            width: 52px;
            height: 52px;
            border-radius: var(--radius);
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 1.5rem;
            color: white;
        }
        
        .stat-card:nth-child(1) .stat-icon {
            background: linear-gradient(135deg, var(--primary), var(--primary-dark));
        }
        
        .stat-card:nth-child(2) .stat-icon {
            background: linear-gradient(135deg, var(--warning), #d97706);
        }
        
        .stat-card:nth-child(3) .stat-icon {
            background: linear-gradient(135deg, var(--success), #059669);
        }
        
        .stat-card:nth-child(4) .stat-icon {
            background: linear-gradient(135deg, var(--secondary), #6d28d9);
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
        
        /* Requests Table Container */
        .requests-container {
            background: white;
            border-radius: var(--radius-lg);
            overflow: hidden;
            box-shadow: var(--shadow);
            margin-bottom: 2.5rem;
            border: 1px solid var(--gray-100);
        }
        
        .table-header {
            padding: 1.75rem 2rem;
            background: linear-gradient(to right, #fafbfe, #f5f7ff);
            border-bottom: 1px solid var(--gray-200);
            display: flex;
            justify-content: space-between;
            align-items: center;
        }
        
        .table-header h2 {
            font-family: 'Plus Jakarta Sans', sans-serif;
            font-size: 1.5rem;
            color: var(--gray-900);
            display: flex;
            align-items: center;
            gap: 1rem;
        }
        
        .table-header h2 i {
            color: var(--primary);
            background: var(--primary-light);
            width: 48px;
            height: 48px;
            border-radius: var(--radius);
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 1.25rem;
        }
        
        .table-info {
            display: flex;
            align-items: center;
            gap: 1rem;
        }
        
        .showing-count {
            font-size: 0.875rem;
            color: var(--gray-500);
            font-weight: 500;
        }
        
        .refresh-btn {
            background: var(--primary-light);
            color: var(--primary);
            border: none;
            width: 44px;
            height: 44px;
            border-radius: var(--radius);
            font-size: 1.125rem;
            cursor: pointer;
            display: flex;
            align-items: center;
            justify-content: center;
            transition: var(--transition);
        }
        
        .refresh-btn:hover {
            background: var(--primary);
            color: white;
            transform: rotate(180deg);
        }
        
        /* Table Styling */
        .table-wrapper {
            overflow-x: auto;
            padding: 0 0.5rem;
        }
        
        table {
            width: 100%;
            border-collapse: separate;
            border-spacing: 0;
            min-width: 1000px;
        }
        
        thead {
            background: linear-gradient(to right, #f1f5f9, #e8edf5);
        }
        
        th {
            padding: 1rem 1.25rem;
            text-align: left;
            color: var(--gray-700);
            font-weight: 600;
            font-size: 0.875rem;
            text-transform: uppercase;
            letter-spacing: 0.05em;
            border-bottom: 1px solid var(--gray-200);
            white-space: nowrap;
        }
        
        td {
            padding: 1.25rem;
            border-bottom: 1px solid var(--gray-100);
            vertical-align: middle;
            transition: var(--transition);
        }
        
        tbody tr {
            transition: var(--transition);
            position: relative;
        }
        
        tbody tr:hover {
            background: var(--gray-50);
            transform: scale(1.002);
            box-shadow: 0 5px 20px rgba(0, 0, 0, 0.05);
        }
        
        /* Property Cell */
        .property-cell {
            min-width: 200px;
        }
        
        .property-info {
            display: flex;
            align-items: flex-start;
            gap: 1rem;
        }
        
        .property-icon {
            width: 48px;
            height: 48px;
            border-radius: var(--radius);
            background: linear-gradient(135deg, var(--primary), var(--primary-dark));
            display: flex;
            align-items: center;
            justify-content: center;
            color: white;
            font-size: 1.25rem;
            flex-shrink: 0;
        }
        
        .property-details h4 {
            font-size: 1rem;
            color: var(--gray-900);
            margin-bottom: 0.25rem;
            font-weight: 600;
            font-family: 'Plus Jakarta Sans', sans-serif;
        }
        
        .property-details p {
            font-size: 0.875rem;
            color: var(--gray-500);
            display: flex;
            align-items: center;
            gap: 0.5rem;
        }
        
        /* Tenant Cell */
        .tenant-cell {
            min-width: 220px;
        }
        
        .tenant-info {
            display: flex;
            align-items: flex-start;
            gap: 1rem;
        }
        
        .tenant-avatar {
            width: 44px;
            height: 44px;
            border-radius: var(--radius);
            background: linear-gradient(135deg, var(--secondary), #6d28d9);
            display: flex;
            align-items: center;
            justify-content: center;
            color: white;
            font-weight: 600;
            font-size: 1rem;
            flex-shrink: 0;
        }
        
        .tenant-details h4 {
            font-size: 1rem;
            color: var(--gray-900);
            margin-bottom: 0.25rem;
            font-weight: 600;
            font-family: 'Plus Jakarta Sans', sans-serif;
        }
        
        .tenant-email {
            font-size: 0.875rem;
            color: var(--gray-500);
            margin-bottom: 0.75rem;
        }
        
        .rating-container {
            display: flex;
            flex-direction: column;
            gap: 0.375rem;
        }
        
        .rating-stars {
            display: flex;
            align-items: center;
            gap: 0.125rem;
        }
        
        .star {
            color: #f59e0b;
            font-size: 0.875rem;
        }
        
        .star.empty {
            color: var(--gray-300);
        }
        
        .review-count {
            font-size: 0.75rem;
            color: var(--gray-500);
            font-weight: 600;
            margin-left: 0.5rem;
            background: var(--gray-100);
            padding: 0.125rem 0.5rem;
            border-radius: 10rem;
        }
        
        .tenant-comment {
            font-size: 0.75rem;
            color: var(--gray-500);
            font-style: italic;
            max-width: 180px;
            overflow: hidden;
            text-overflow: ellipsis;
            white-space: nowrap;
            background: var(--gray-100);
            padding: 0.375rem 0.75rem;
            border-radius: var(--radius-sm);
            margin-top: 0.25rem;
            border-left: 2px solid var(--primary);
        }
        
        /* Date Cell */
        .date-cell {
            min-width: 120px;
        }
        
        .request-date {
            display: flex;
            flex-direction: column;
            gap: 0.25rem;
        }
        
        .date-main {
            font-size: 0.95rem;
            color: var(--gray-900);
            font-weight: 600;
            font-family: 'Plus Jakarta Sans', sans-serif;
        }
        
        .date-age {
            font-size: 0.75rem;
            color: var(--gray-500);
            font-weight: 500;
        }
        
        /* Status Badge */
        .status-cell {
            min-width: 140px;
        }
        
        .status-badge {
            display: inline-flex;
            align-items: center;
            gap: 0.5rem;
            padding: 0.5rem 1rem;
            border-radius: 10rem;
            font-size: 0.75rem;
            font-weight: 600;
            text-transform: uppercase;
            letter-spacing: 0.05em;
            font-family: 'Plus Jakarta Sans', sans-serif;
        }
        
        .status-badge i {
            font-size: 0.5rem;
        }
        
        .status-pending {
            background: rgba(245, 158, 11, 0.1);
            color: #d97706;
            border: 1px solid rgba(245, 158, 11, 0.2);
        }
        
        .status-owner_accepted {
            background: rgba(59, 130, 246, 0.1);
            color: #1d4ed8;
            border: 1px solid rgba(59, 130, 246, 0.2);
        }
        
        .status-tenant_accepted {
            background: rgba(16, 185, 129, 0.1);
            color: #059669;
            border: 1px solid rgba(16, 185, 129, 0.2);
        }
        
        .status-completed {
            background: rgba(124, 58, 237, 0.1);
            color: #6d28d9;
            border: 1px solid rgba(124, 58, 237, 0.2);
        }
        
        .status-rejected {
            background: rgba(239, 68, 68, 0.1);
            color: #dc2626;
            border: 1px solid rgba(239, 68, 68, 0.2);
        }
        
        /* Action Buttons */
        .action-cell {
            min-width: 280px;
        }
        
        .action-buttons {
            display: flex;
            gap: 0.75rem;
            flex-wrap: wrap;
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
            text-decoration: none;
        }
        
        .btn-primary {
            background: linear-gradient(135deg, var(--primary), var(--primary-dark));
            color: white;
        }
        
        .btn-primary:hover {
            transform: translateY(-2px);
            box-shadow: 0 6px 20px rgba(67, 97, 238, 0.3);
        }
        
        .btn-success {
            background: linear-gradient(135deg, var(--success), #059669);
            color: white;
        }
        
        .btn-success:hover {
            transform: translateY(-2px);
            box-shadow: 0 6px 20px rgba(16, 185, 129, 0.3);
        }
        
        .btn-danger {
            background: linear-gradient(135deg, var(--danger), #dc2626);
            color: white;
        }
        
        .btn-danger:hover {
            transform: translateY(-2px);
            box-shadow: 0 6px 20px rgba(239, 68, 68, 0.3);
        }
        
        .btn-warning {
            background: linear-gradient(135deg, var(--warning), #d97706);
            color: white;
        }
        
        .btn-warning:hover {
            transform: translateY(-2px);
            box-shadow: 0 6px 20px rgba(245, 158, 11, 0.3);
        }
        
        .agreement-link {
            display: inline-flex;
            align-items: center;
            gap: 0.5rem;
            padding: 0.75rem 1.25rem;
            background: var(--primary-light);
            color: var(--primary);
            border-radius: var(--radius);
            text-decoration: none;
            font-weight: 600;
            font-size: 0.875rem;
            transition: var(--transition);
            border: 1px solid rgba(67, 97, 238, 0.2);
        }
        
        .agreement-link:hover {
            background: var(--primary);
            color: white;
            transform: translateY(-2px);
            box-shadow: 0 6px 20px rgba(67, 97, 238, 0.25);
        }
        
        .status-text {
            display: inline-flex;
            align-items: center;
            gap: 0.5rem;
            padding: 0.75rem 1.25rem;
            border-radius: var(--radius);
            font-size: 0.875rem;
            font-weight: 600;
        }
        
        .waiting-text {
            background: rgba(245, 158, 11, 0.1);
            color: #d97706;
            border: 1px solid rgba(245, 158, 11, 0.2);
        }
        
        .completed-text {
            background: rgba(16, 185, 129, 0.1);
            color: #059669;
            border: 1px solid rgba(16, 185, 129, 0.2);
        }
        
        /* Empty State */
        .empty-state {
            text-align: center;
            padding: 4rem 2rem;
            background: linear-gradient(135deg, #fafbfe, #f5f7ff);
        }
        
        .empty-state i {
            font-size: 4rem;
            margin-bottom: 1.5rem;
            color: var(--gray-300);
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
            font-size: 1rem;
        }
        
        /* Error State */
        .error-state {
            text-align: center;
            padding: 4rem 2rem;
            background: linear-gradient(135deg, #fff5f5, #ffe5e5);
            border: 1px solid rgba(239, 68, 68, 0.2);
        }
        
        .error-state i {
            font-size: 4rem;
            margin-bottom: 1.5rem;
            color: var(--danger);
        }
        
        .error-state h3 {
            font-family: 'Plus Jakarta Sans', sans-serif;
            font-size: 1.5rem;
            color: var(--gray-700);
            margin-bottom: 0.75rem;
        }
        
        .error-state p {
            color: var(--gray-500);
            max-width: 400px;
            margin: 0 auto 2rem;
            font-size: 1rem;
        }
        
        /* Footer */
        .footer {
            margin-top: 3rem;
            padding: 1.5rem;
            text-align: center;
            color: var(--gray-500);
            font-size: 0.875rem;
            border-top: 1px solid var(--gray-200);
            background: white;
            border-radius: var(--radius);
        }
        
        .footer-content {
            display: flex;
            justify-content: space-between;
            align-items: center;
            max-width: 1200px;
            margin: 0 auto;
        }
        
        /* Responsive Design */
        @media (max-width: 1200px) {
            .main-content {
                padding: 1.5rem;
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
            
            .search-filter-bar {
                flex-direction: column;
            }
            
            .header-top {
                flex-direction: column;
                align-items: flex-start;
                gap: 1rem;
            }
            
            .header-actions {
                width: 100%;
                justify-content: space-between;
            }
            
            .table-header {
                flex-direction: column;
                align-items: flex-start;
                gap: 1rem;
            }
            
            .table-info {
                width: 100%;
                justify-content: space-between;
            }
        }
        
        @media (max-width: 576px) {
            .stats-grid {
                grid-template-columns: 1fr;
            }
            
            .main-content {
                padding: 1rem;
            }
            
            .action-buttons {
                flex-direction: column;
            }
            
            .btn, .agreement-link, .status-text {
                min-width: 100%;
                justify-content: center;
            }
            
            .footer-content {
                flex-direction: column;
                gap: 1rem;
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
                            <%= ownerName != null ? ownerName.charAt(0) : "O" %>
                        </div>
                        <div class="profile-details">
                            <h3><%= ownerName != null ? ownerName : "Owner" %></h3>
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
                            <a href="ownerDashboard.jsp" class="nav-link">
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
                            <a href="ownerRequests.jsp" class="nav-link active">
                                <i class="fas fa-handshake nav-icon"></i>
                                <span>Tenant Requests</span>
                                <span class="nav-badge" id="sidebarPendingBadge">0</span>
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
            <!-- Page Header -->
            <div class="page-header">
                <div class="header-top">
                    <div class="header-left">
                        <h1>
                            <div class="header-icon">
                                <i class="fas fa-handshake"></i>
                            </div>
                            Tenant Requests
                        </h1>
                        <p>Manage and review tenant applications for your properties. Stay organized with all rental requests in one place.</p>
                    </div>
                    <div class="header-actions">
                        <button class="notification-btn">
                            <i class="fas fa-bell"></i>
                            <span class="notification-badge" id="headerBadge">0</span>
                        </button>
                    </div>
                </div>
                
                <!-- Search and Filter -->
                <div class="search-filter-bar">
                    <div class="search-box">
                        <i class="fas fa-search"></i>
                        <input type="text" id="searchInput" placeholder="Search properties, tenants, or locations...">
                    </div>
                    <select class="filter-select" id="statusFilter">
                        <option value="all">All Status</option>
                        <option value="PENDING">Pending Requests</option>
                        <option value="OWNER_ACCEPTED">Owner Accepted</option>
                        <option value="TENANT_ACCEPTED">Awaiting Signature</option>
                        <option value="COMPLETED">Completed Agreements</option>
                        <option value="REJECTED">Rejected Requests</option>
                    </select>
                </div>
            </div>
            
            <!-- Stats Cards -->
            <div class="stats-grid">
                <div class="stat-card">
                    <div class="stat-header">
                        <div class="stat-icon">
                            <i class="fas fa-list-alt"></i>
                        </div>
                        <span class="stat-trend up">
                            <i class="fas fa-arrow-up"></i>
                            12%
                        </span>
                    </div>
                    <div class="stat-content">
                        <h3 id="totalRequests">0</h3>
                        <p>Total Requests</p>
                    </div>
                </div>
                
                <div class="stat-card">
                    <div class="stat-header">
                        <div class="stat-icon">
                            <i class="fas fa-clock"></i>
                        </div>
                        <span class="stat-trend up">
                            <i class="fas fa-arrow-up"></i>
                            8%
                        </span>
                    </div>
                    <div class="stat-content">
                        <h3 id="pendingRequests">0</h3>
                        <p>Pending Action</p>
                    </div>
                </div>
                
                <div class="stat-card">
                    <div class="stat-header">
                        <div class="stat-icon">
                            <i class="fas fa-check-circle"></i>
                        </div>
                        <span class="stat-trend up">
                            <i class="fas fa-arrow-up"></i>
                            15%
                        </span>
                    </div>
                    <div class="stat-content">
                        <h3 id="completedRequests">0</h3>
                        <p>Completed</p>
                    </div>
                </div>
                
                <div class="stat-card">
                    <div class="stat-header">
                        <div class="stat-icon">
                            <i class="fas fa-file-contract"></i>
                        </div>
                        <span class="stat-trend up">
                            <i class="fas fa-arrow-up"></i>
                            20%
                        </span>
                    </div>
                    <div class="stat-content">
                        <h3 id="activeAgreements">0</h3>
                        <p>Active Agreements</p>
                    </div>
                </div>
            </div>
            
            <!-- Requests Table -->
            <div class="requests-container">
                <div class="table-header">
                    <h2><i class="fas fa-clipboard-list"></i> All Tenant Requests</h2>
                    <div class="table-info">
                        <span class="showing-count">Showing <span id="showingCount">0</span> of <span id="totalCount">0</span> requests</span>
                        <button class="refresh-btn" onclick="window.location.reload()" title="Refresh Data">
                            <i class="fas fa-redo"></i>
                        </button>
                    </div>
                </div>
                
                <div class="table-wrapper">
                    <%
                    int totalCount = 0;
                    int pendingCount = 0;
                    int completedCount = 0;
                    int activeAgreementsCount = 0;
                    
                    try {
                        Connection con = DriverManager.getConnection(
                            "jdbc:mysql://localhost:3306/rental_management","root","root");

                        String sql =
                          "SELECT pr.*, p.title, p.location, t.name AS tenant_name, t.email AS tenant_email " +
                          "FROM property_request pr " +
                          "JOIN properties p ON pr.property_id=p.property_id " +
                          "JOIN tenant t ON pr.tenant_id=t.tenant_id " +
                          "WHERE pr.owner_id=? " +
                          "ORDER BY pr.request_date DESC";

                        PreparedStatement ps = con.prepareStatement(sql);
                        ps.setInt(1, ownerId);
                        ResultSet rs = ps.executeQuery();
                        
                        boolean hasData = false;
                    %>
                    
                    <table id="requestsTable">
                        <thead>
                            <tr>
                                <th>Property</th>
                                <th>Tenant Details</th>
                                <th>Request Date</th>
                                <th>Status</th>
                                <th>Actions</th>
                            </tr>
                        </thead>
                        <tbody>
                            <%
                            while (rs.next()) {
                                int requestId = rs.getInt("request_id");
                                String agreementFile = rs.getString("agreement_file");
                                Date requestDate = rs.getDate("request_date");
                                String formattedDate = new SimpleDateFormat("MMM dd, yyyy").format(requestDate);
                                SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd");
                                Date currentDate = new Date();
                                long diff = currentDate.getTime() - requestDate.getTime();
                                long days = diff / (1000 * 60 * 60 * 24);
                                String daysAgo = days + " day" + (days != 1 ? "s" : "") + " ago";
                                
                                double tenantRating = 0;
                                int tenantReviewCount = 0;
                                String lastComment = "";

                                PreparedStatement fps = con.prepareStatement(
                                    "SELECT IFNULL(AVG(rating),0) AS avg_rating, COUNT(*) AS total_reviews, " +
                                    "MAX(comments) AS last_comment " +
                                    "FROM feedback WHERE to_role='TENANT' AND to_id=?"
                                );
                                fps.setInt(1, rs.getInt("tenant_id"));
                                ResultSet frs = fps.executeQuery();

                                if (frs.next()) {
                                    tenantRating = frs.getDouble("avg_rating");
                                    tenantReviewCount = frs.getInt("total_reviews");
                                    lastComment = frs.getString("last_comment");
                                }

                                frs.close();
                                fps.close();

                                hasData = true;
                                totalCount++;
                                String status = rs.getString("status");
                                if ("PENDING".equals(status)) pendingCount++;
                                if ("COMPLETED".equals(status)) completedCount++;
                                if ("TENANT_ACCEPTED".equals(status) || "COMPLETED".equals(status)) activeAgreementsCount++;
                            %>
                            <tr class="request-row" data-status="<%= status.toLowerCase() %>" 
                                data-property="<%= rs.getString("title").toLowerCase() %>"
                                data-tenant="<%= rs.getString("tenant_name").toLowerCase() %>"
                                data-location="<%= rs.getString("location").toLowerCase() %>">
                                <td class="property-cell">
                                    <div class="property-info">
                                        <div class="property-icon">
                                            <i class="fas fa-home"></i>
                                        </div>
                                        <div class="property-details">
                                            <h4><%= rs.getString("title") %></h4>
                                            <p>
                                                <i class="fas fa-map-marker-alt"></i>
                                                <%= rs.getString("location") %>
                                            </p>
                                        </div>
                                    </div>
                                </td>
                                <td class="tenant-cell">
                                    <div class="tenant-info">
                                        <div class="tenant-avatar">
                                            <%= rs.getString("tenant_name").charAt(0) %>
                                        </div>
                                        <div class="tenant-details">
                                            <h4><%= rs.getString("tenant_name") %></h4>
                                            <div class="tenant-email">
                                                <%= rs.getString("tenant_email") %>
                                            </div>
                                            <% if (tenantReviewCount > 0) { %>
                                                <div class="rating-container">
                                                    <div class="rating-stars">
                                                        <% 
                                                        int stars = (int)Math.round(tenantRating);
                                                        for(int i=1; i<=5; i++) { 
                                                        %>
                                                            <span class="star <%= i <= stars ? "fas fa-star" : "far fa-star empty" %>"></span>
                                                        <% } %>
                                                        <span class="review-count"><%= tenantReviewCount %></span>
                                                    </div>
                                                    <% if (lastComment != null && !lastComment.trim().isEmpty()) { %>
                                                        <div class="tenant-comment" title="<%= lastComment %>">
                                                            <%= lastComment.length() > 50 ? lastComment.substring(0,50) + "..." : lastComment %>
                                                        </div>
                                                    <% } %>
                                                </div>
                                            <% } else { %>
                                                <div style="font-size: 0.75rem; color: var(--gray-400); font-weight: 500;">
                                                    No feedback yet
                                                </div>
                                            <% } %>
                                        </div>
                                    </div>
                                </td>
                                <td class="date-cell">
                                    <div class="request-date">
                                        <span class="date-main"><%= formattedDate %></span>
                                        <span class="date-age"><%= daysAgo %></span>
                                    </div>
                                </td>
                                <td class="status-cell">
                                    <%
                                    String statusClass = "status-" + status.toLowerCase().replace("_", "-");
                                    String statusText = status.replace("_", " ");
                                    %>
                                    <span class="status-badge <%= statusClass %>">
                                        <i class="fas fa-circle"></i>
                                        <%= statusText %>
                                    </span>
                                </td>
                                <td class="action-cell">
                                    <% if ("PENDING".equals(status)) { %>
                                        <div class="action-buttons">
                                            <a href="ownerAgreementForm.jsp?request_id=<%= requestId %>"
                                               class="btn btn-primary">
                                                <i class="fas fa-file-contract"></i> Fill Agreement
                                            </a>
                                            <form action="AcceptRejectServlet" method="post" style="display:inline;">
                                                <input type="hidden" name="request_id" value="<%= requestId %>">
                                                <button class="btn btn-danger" name="action" value="REJECT" onclick="return confirmReject()">
                                                    <i class="fas fa-times"></i> Reject
                                                </button>
                                            </form>
                                        </div>
                                    <% } else if ("OWNER_ACCEPTED".equals(status)) { %>
                                        <div class="action-buttons">
                                            <% if (agreementFile != null) { %>
                                                <a href="<%= request.getContextPath() %>/agreements/<%= agreementFile %>" 
                                                   target="_blank" class="agreement-link">
                                                    <i class="fas fa-file-pdf"></i> View Agreement
                                                </a>
                                            <% } %>
                                            <span class="status-text waiting-text">
                                                <i class="fas fa-user-clock"></i> Awaiting Tenant
                                            </span>
                                        </div>
                                    <% } else if ("TENANT_ACCEPTED".equals(status) || "RENEWED".equals(status)) { %>
                                        <div class="action-buttons">
                                            <% if (agreementFile != null) { %>
                                                <a href="agreements/<%= agreementFile %>?v=<%=System.currentTimeMillis()%>"
                                                   target="_blank" class="agreement-link">
                                                    <i class="fas fa-file-signature"></i> View Agreement
                                                </a>
                                            <% } %>
                                            <form action="SignAgreementServlet" method="post" style="display: inline;">
                                                <input type="hidden" name="request_id" value="<%= requestId %>">
                                                <button class="btn btn-success" type="submit">
                                                    <i class="fas fa-signature"></i> Sign Agreement
                                                </button>
                                            </form>
                                        </div>
                                    <% } else if ("COMPLETED".equals(status)) { %>
                                        <div class="action-buttons">
                                            <span class="status-text completed-text">
                                                <i class="fas fa-check-circle"></i> Agreement Active
                                            </span>
                                            <% if (agreementFile != null) { %>
                                                <a href="agreements/<%= agreementFile %>?v=<%=System.currentTimeMillis()%>"
                                                   target="_blank" class="agreement-link">
                                                    <i class="fas fa-download"></i> Download PDF
                                                </a>
                                            <% } %>
                                        </div>
                                    <% } else { %>
                                        <div class="action-buttons">
                                            <% if (agreementFile != null) { %>
                                                <a href="agreements/<%= agreementFile %>?v=<%=System.currentTimeMillis()%>"
                                                   target="_blank" class="agreement-link">
                                                    <i class="fas fa-file"></i> View Agreement
                                                </a>
                                            <% } else { %>
                                                <span style="color: var(--gray-500); font-size: 0.875rem; font-weight: 500; padding: 0.75rem 1.25rem;">
                                                    <i class="fas fa-file"></i> No agreement file
                                                </span>
                                            <% } %>
                                        </div>
                                    <% } %>
                                </td>
                            </tr>
                            <%
                            }
                            
                            if (!hasData) {
                            %>
                            <tr>
                                <td colspan="5">
                                    <div class="empty-state">
                                        <i class="fas fa-inbox"></i>
                                        <h3>No Tenant Requests Found</h3>
                                        <p>You don't have any tenant requests at the moment. When tenants request your properties, they will appear here.</p>
                                        <a href="ownerDashboard.jsp" class="btn btn-primary">
                                            <i class="fas fa-arrow-left"></i> Back to Dashboard
                                        </a>
                                    </div>
                                </td>
                            </tr>
                            <%
                            }
                            %>
                        </tbody>
                    </table>
                    
                    <%
                    } catch(Exception e) {
                    %>
                    <div class="error-state">
                        <i class="fas fa-exclamation-triangle"></i>
                        <h3>Error Loading Data</h3>
                        <p>There was an error loading the tenant requests. Please try again later.</p>
                        <button onclick="window.location.reload()" class="btn btn-primary">
                            <i class="fas fa-redo"></i> Retry
                        </button>
                    </div>
                    <%
                    }
                    %>
                </div>
            </div>
            
            <!-- Footer -->
            <div class="footer">
                <div class="footer-content">
                    <div>
                        <p style="color: var(--gray-600); font-size: 0.875rem; margin-bottom: 0.5rem;">
                            ©  ProProperty Management
                        </p>
                        <p style="color: var(--gray-500); font-size: 0.75rem;">
                            <i class="fas fa-heart" style="color: var(--danger);"></i> 
                            Professional Property Management System
                        </p>
                    </div>
                    <div style="display: flex; gap: 1rem;">
                        <a href="#" style="color: var(--gray-500); text-decoration: none; font-size: 0.875rem;">Privacy</a>
                        <a href="#" style="color: var(--gray-500); text-decoration: none; font-size: 0.875rem;">Terms</a>
                        <a href="#" style="color: var(--gray-500); text-decoration: none; font-size: 0.875rem;">Support</a>
                    </div>
                </div>
            </div>
        </main>
    </div>
    
    <!-- Mobile Menu Toggle -->
    <button class="mobile-menu-toggle" id="mobileMenuToggle" style="display: none;">
        <i class="fas fa-bars"></i>
    </button>
    
    <script>
        // Update statistics
        const totalRequests = <%= totalCount %>;
        const pendingRequests = <%= pendingCount %>;
        const completedRequests = <%= completedCount %>;
        const activeAgreements = <%= activeAgreementsCount %>;
        
        // Animate counters
        function animateCounter(elementId, targetValue, suffix = '') {
            const element = document.getElementById(elementId);
            if (!element) return;
            
            let current = 0;
            const increment = targetValue / 30;
            const timer = setInterval(() => {
                current += increment;
                if (current >= targetValue) {
                    element.textContent = targetValue + suffix;
                    clearInterval(timer);
                } else {
                    element.textContent = Math.floor(current) + suffix;
                }
            }, 30);
        }
        
        // Initialize counters
        document.addEventListener('DOMContentLoaded', function() {
            animateCounter('totalRequests', totalRequests);
            animateCounter('pendingRequests', pendingRequests);
            animateCounter('completedRequests', completedRequests);
            animateCounter('activeAgreements', activeAgreements);
            animateCounter('sidebarPendingBadge', pendingRequests);
            animateCounter('headerBadge', pendingRequests);
            
            document.getElementById('totalCount').textContent = totalRequests;
            document.getElementById('showingCount').textContent = totalRequests;
            
            // Mobile menu toggle
            const mobileMenuToggle = document.getElementById('mobileMenuToggle');
            const sidebar = document.querySelector('.sidebar');
            
            if (mobileMenuToggle) {
                mobileMenuToggle.addEventListener('click', function() {
                    sidebar.style.transform = sidebar.style.transform === 'translateX(0px)' ? 'translateX(-100%)' : 'translateX(0)';
                    mobileMenuToggle.innerHTML = sidebar.style.transform === 'translateX(0px)' ? 
                        '<i class="fas fa-times"></i>' : '<i class="fas fa-bars"></i>';
                });
            }
            
            // Add fade-in animation to table rows
            const rows = document.querySelectorAll('.request-row');
            rows.forEach((row, index) => {
                row.style.animationDelay = `${index * 0.03}s`;
                row.classList.add('fade-in');
            });
            
            // Add tooltips for comments
            document.querySelectorAll('.tenant-comment').forEach(el => {
                el.title = el.textContent;
            });
            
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
        });
        
        // Filter and search functionality
        document.getElementById('searchInput').addEventListener('input', filterRequests);
        document.getElementById('statusFilter').addEventListener('change', filterRequests);
        
        function filterRequests() {
            const searchTerm = document.getElementById('searchInput').value.toLowerCase();
            const statusFilter = document.getElementById('statusFilter').value;
            const rows = document.querySelectorAll('.request-row');
            let visibleCount = 0;
            
            rows.forEach(row => {
                const propertyText = row.getAttribute('data-property');
                const tenantText = row.getAttribute('data-tenant');
                const locationText = row.getAttribute('data-location');
                const status = row.getAttribute('data-status');
                
                const matchesSearch = searchTerm === '' || 
                    propertyText.includes(searchTerm) || 
                    tenantText.includes(searchTerm) ||
                    locationText.includes(searchTerm);
                
                const matchesStatus = statusFilter === 'all' || 
                    status === statusFilter.toLowerCase().replace('_', '-');
                
                if (matchesSearch && matchesStatus) {
                    row.style.display = '';
                    visibleCount++;
                } else {
                    row.style.display = 'none';
                }
            });
            
            document.getElementById('showingCount').textContent = visibleCount;
        }
        
        // Confirm reject action
        function confirmReject() {
            return confirm('Are you sure you want to reject this tenant request? This action cannot be undone.');
        }
        
        // Add CSS animation for fade-in effect
        const style = document.createElement('style');
        style.textContent = `
            @keyframes fadeIn {
                from { 
                    opacity: 0; 
                    transform: translateY(10px); 
                }
                to { 
                    opacity: 1; 
                    transform: translateY(0); 
                }
            }
            .fade-in {
                animation: fadeIn 0.4s cubic-bezier(0.4, 0, 0.2, 1) forwards;
            }
        `;
        document.head.appendChild(style);
    </script>
</body>
</html>