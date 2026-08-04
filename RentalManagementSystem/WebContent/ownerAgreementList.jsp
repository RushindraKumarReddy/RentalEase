<%@ page import="java.sql.*" %>
<%@ page import="java.util.Map" %>

<%@ page import="db.DBConnection" %>


<%
HttpSession s = request.getSession(false);
if (s == null || s.getAttribute("owner_id") == null) {
    response.sendRedirect("login.jsp");
    return;
}

int ownerId = (Integer) s.getAttribute("owner_id");

Connection con = null;
PreparedStatement ps = null;
ResultSet rs = null;
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Agreements Management | ProProperty</title>
    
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
            text-decoration: none;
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
            align-items: center;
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
            text-decoration: none;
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
        
        /* Stats Cards Grid */
        .stats-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
            gap: 1.5rem;
            margin-bottom: 2rem;
        }
        
        .stats-card {
            background: white;
            border-radius: var(--radius-lg);
            padding: 1.5rem;
            box-shadow: var(--shadow);
            border: 1px solid var(--gray-100);
            display: flex;
            align-items: center;
            gap: 1rem;
            transition: var(--transition);
        }
        
        .stats-card:hover {
            transform: translateY(-4px);
            box-shadow: var(--shadow-lg);
        }
        
        .stats-icon {
            width: 60px;
            height: 60px;
            border-radius: var(--radius);
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 1.5rem;
            color: white;
        }
        
        .stats-primary .stats-icon {
            background: linear-gradient(135deg, var(--primary), var(--primary-dark));
        }
        
        .stats-success .stats-icon {
            background: linear-gradient(135deg, var(--success), #059669);
        }
        
        .stats-warning .stats-icon {
            background: linear-gradient(135deg, var(--warning), #d97706);
        }
        
        .stats-info .stats-icon {
            background: linear-gradient(135deg, var(--info), #1d4ed8);
        }
        
        .stats-content h3 {
            font-family: 'Plus Jakarta Sans', sans-serif;
            font-size: 2rem;
            font-weight: 800;
            color: var(--gray-900);
            margin-bottom: 0.25rem;
            line-height: 1;
        }
        
        .stats-content p {
            color: var(--gray-500);
            font-size: 0.875rem;
        }
        
        /* Search and Filter */
        .search-filter-bar {
            display: flex;
            gap: 1rem;
            margin-bottom: 2rem;
            align-items: center;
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
        
        .refresh-btn {
            background: var(--primary-light);
            color: var(--primary);
            border: none;
            width: 48px;
            height: 48px;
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
        
        /* Agreements Table Container */
        .agreements-container {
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
        
        /* Table Styling */
        .table-wrapper {
            overflow-x: auto;
            padding: 1rem;
        }
        
        table {
            width: 100%;
            border-collapse: separate;
            border-spacing: 0;
            min-width: 1200px;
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
        
        /* Tenant Info */
        .tenant-cell {
            min-width: 180px;
        }
        
        .tenant-info {
            display: flex;
            flex-direction: column;
            gap: 0.25rem;
        }
        
        .tenant-info strong {
            font-family: 'Plus Jakarta Sans', sans-serif;
            font-size: 1rem;
            color: var(--gray-900);
            font-weight: 600;
        }
        
        .tenant-id {
            font-size: 0.875rem;
            color: var(--gray-500);
        }
        
        /* Property Cell */
        .property-cell {
            min-width: 200px;
        }
        
        .property-info {
            font-size: 0.95rem;
            color: var(--gray-700);
            font-weight: 500;
        }
        
        /* File Cell */
        .file-cell {
            min-width: 160px;
        }
        
        .file-link {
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
        
        .file-link:hover {
            background: var(--primary);
            color: white;
            transform: translateY(-2px);
            box-shadow: 0 6px 20px rgba(67, 97, 238, 0.25);
        }
        
        /* Blockchain Cell */
        .blockchain-cell {
            min-width: 160px;
        }
        
        .blockchain-tx {
            font-family: 'Monaco', 'Consolas', monospace;
            font-size: 0.875rem;
            color: var(--primary);
            background: var(--primary-light);
            padding: 0.5rem 0.75rem;
            border-radius: var(--radius-sm);
            display: inline-block;
            max-width: 120px;
            overflow: hidden;
            text-overflow: ellipsis;
            white-space: nowrap;
            border: 1px solid rgba(67, 97, 238, 0.2);
            cursor: pointer;
            transition: var(--transition);
        }
        
        .blockchain-tx:hover {
            background: var(--primary);
            color: white;
        }
        
        .tx-na {
            color: var(--gray-400);
            font-style: italic;
            font-size: 0.875rem;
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
        
        .status-active {
            background: rgba(16, 185, 129, 0.1);
            color: #059669;
            border: 1px solid rgba(16, 185, 129, 0.2);
        }
        
        .status-terminated {
            background: rgba(245, 158, 11, 0.1);
            color: #d97706;
            border: 1px solid rgba(245, 158, 11, 0.2);
        }
        
        .status-settlement_paid {
            background: rgba(59, 130, 246, 0.1);
            color: #1d4ed8;
            border: 1px solid rgba(59, 130, 246, 0.2);
        }
        
        /* Action Cell */
        .action-cell {
            min-width: 200px;
        }
        
        .action-buttons {
            display: flex;
            flex-direction: column;
            gap: 0.5rem;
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
            width: 100%;
            justify-content: center;
        }
        
        .btn-refund {
            background: linear-gradient(135deg, var(--success), #059669);
            color: white;
        }
        
        .btn-refund:hover {
            transform: translateY(-2px);
            box-shadow: 0 6px 20px rgba(16, 185, 129, 0.3);
        }
        
        .btn-approve {
            background: linear-gradient(135deg, var(--info), #1d4ed8);
            color: white;
        }
        
        .btn-approve:hover {
            transform: translateY(-2px);
            box-shadow: 0 6px 20px rgba(59, 130, 246, 0.3);
        }
        
        .status-text {
            display: inline-flex;
            align-items: center;
            gap: 0.5rem;
            padding: 0.75rem 1.25rem;
            border-radius: var(--radius);
            font-size: 0.875rem;
            font-weight: 600;
            width: 100%;
            justify-content: center;
        }
        
        .text-closed {
            background: rgba(16, 185, 129, 0.1);
            color: #059669;
            border: 1px solid rgba(16, 185, 129, 0.2);
        }
        
        .text-none {
            color: var(--gray-400);
            font-style: italic;
            font-size: 0.875rem;
            text-align: center;
            display: block;
        }
        
        /* Feedback Cell */
        .feedback-cell {
            min-width: 140px;
        }
        
        .feedback-btn {
            display: inline-flex;
            align-items: center;
            gap: 0.5rem;
            padding: 0.75rem 1.25rem;
            background: linear-gradient(135deg, var(--secondary), #6d28d9);
            color: white;
            border-radius: var(--radius);
            text-decoration: none;
            font-weight: 600;
            font-size: 0.875rem;
            transition: var(--transition);
            width: 100%;
            justify-content: center;
        }
        
        .feedback-btn:hover {
            transform: translateY(-2px);
            box-shadow: 0 6px 20px rgba(124, 58, 237, 0.3);
        }
        
        /* Verification Cell */
        .verification-cell {
            min-width: 250px;
        }
        
        .verification-form {
            display: flex;
            flex-direction: column;
            gap: 0.75rem;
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
            z-index: 2;
        }
        
        .file-upload-label {
            padding: 0.75rem 1.25rem;
            background: var(--primary-light);
            color: var(--primary);
            border: 2px dashed var(--primary);
            border-radius: var(--radius);
            display: flex;
            align-items: center;
            gap: 0.5rem;
            justify-content: center;
            cursor: pointer;
            transition: var(--transition);
        }
        
        .file-upload-label:hover {
            background: var(--primary);
            color: white;
        }
        
        .btn-success {
            background: linear-gradient(135deg, var(--success), #059669);
            color: white;
        }
        
        .btn-success:hover {
            transform: translateY(-2px);
            box-shadow: 0 6px 20px rgba(16, 185, 129, 0.3);
        }
        
        .status-message {
            padding: 0.75rem 1rem;
            border-radius: var(--radius);
            font-size: 0.875rem;
            font-weight: 500;
            border: 1px solid;
            margin-top: 0.5rem;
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
            
            .sidebar {
                transform: translateX(-100%);
            }
            
            .main-content {
                margin-left: 0;
            }
        }
        
        @media (max-width: 992px) {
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
            
            .stats-grid {
                grid-template-columns: 1fr;
            }
        }
        
        @media (max-width: 576px) {
            .main-content {
                padding: 1rem;
            }
            
            .footer-content {
                flex-direction: column;
                gap: 1rem;
            }
        }
        
        /* Animation */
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
                            <%= s.getAttribute("name") != null ? ((String)s.getAttribute("name")).charAt(0) : "O" %>
                        </div>
                        <div class="profile-details">
                            <h3><%= s.getAttribute("name") != null ? (String)s.getAttribute("name") : "Owner" %></h3>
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
                            <a href="ownerRequests.jsp" class="nav-link">
                                <i class="fas fa-handshake nav-icon"></i>
                                <span>Tenant Requests</span>
                            </a>
                        </li>
                    </ul>
                </div>
                
                <div class="nav-group">
                    <div class="nav-label">MANAGEMENT</div>
                    <ul class="nav-menu">
                        <li class="nav-item">
                            <a href="ownerAgreementList.jsp" class="nav-link active">
                                <i class="fas fa-file-contract nav-icon"></i>
                                <span>Agreements</span>
                                <span class="nav-badge" id="sidebarAgreementBadge">0</span>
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
                                <i class="fas fa-file-contract"></i>
                            </div>
                            Agreements Management
                        </h1>
                        <p>Manage and monitor all your rental agreements in one centralized dashboard.</p>
                    </div>
                    <div class="header-actions">
                        <a href="#" class="notification-btn">
                            <i class="fas fa-bell"></i>
                            <span class="notification-badge">0</span>
                        </a>
                    </div>
                </div>
                
                <!-- Stats Cards Grid -->
                <div class="stats-grid">
                    <div class="stats-card stats-primary">
                        <div class="stats-icon">
                            <i class="fas fa-file-signature"></i>
                        </div>
                        <div class="stats-content">
                            <h3 id="agreementCount">0</h3>
                            <p>Total Agreements</p>
                        </div>
                    </div>
                    
                    <div class="stats-card stats-success">
                        <div class="stats-icon">
                            <i class="fas fa-check-circle"></i>
                        </div>
                        <div class="stats-content">
                            <h3 id="activeCount">0</h3>
                            <p>Active Agreements</p>
                        </div>
                    </div>
                    
                    <div class="stats-card stats-warning">
                        <div class="stats-icon">
                            <i class="fas fa-exclamation-triangle"></i>
                        </div>
                        <div class="stats-content">
                            <h3 id="terminatedCount">0</h3>
                            <p>Terminated</p>
                        </div>
                    </div>
                    
                    <div class="stats-card stats-info">
                        <div class="stats-icon">
                            <i class="fas fa-lock"></i>
                        </div>
                        <div class="stats-content">
                            <h3 id="closedCount">0</h3>
                            <p>Settled & Closed</p>
                        </div>
                    </div>
                </div>
                
                <!-- Search and Filter -->
                <div class="search-filter-bar">
                    <div class="search-box">
                        <i class="fas fa-search"></i>
                        <input type="text" id="searchInput" placeholder="Search agreements by tenant or property...">
                    </div>
                    <button class="refresh-btn" onclick="window.location.reload()">
                        <i class="fas fa-redo"></i>
                    </button>
                </div>
            </div>
            
            <!-- Agreements Table -->
            <div class="agreements-container">
                <div class="table-header">
                    <h2><i class="fas fa-list-alt"></i> All Signed Agreements</h2>
                    <div class="table-info">
                        <span class="showing-count">Showing <span id="showingCount">0</span> agreements</span>
                    </div>
                </div>
                
                <div class="table-wrapper">
                    <%
                    int agreementCount = 0;
                    int activeCount = 0;
                    int terminatedCount = 0;
                    int closedCount = 0;
                    
                    try {
                        con = DBConnection.getConnection();

                        ps = con.prepareStatement(
                            "SELECT a.agreement_id ,r.request_id ,a.tenant_id, r.status, r.blockchain_tx, r.agreement_file, " +
                            "r.deposit_amount, r.settlement_amount, r.payment_status, " +
                            "t.name AS tenant, p.title " +
                            "FROM agreement a " +
                            "JOIN property_request r ON a.request_id = r.request_id " +
                            "JOIN tenant t ON r.tenant_id = t.tenant_id " +
                            "JOIN properties p ON r.property_id = p.property_id " +
                            "WHERE r.owner_id=?"
                        );

                        ps.setInt(1, ownerId);
                        rs = ps.executeQuery();
                    %>
                    
                    <table id="agreementsTable">
                        <thead>
                            <tr>
                                <th>Tenant</th>
                                <th>Property</th>
                                <th>Agreement PDF</th>
                                <th>Blockchain TX</th>
                                <th>Status</th>
                                <th>Action</th>
                                <th>Feedback</th>
                                <th>Verify</th>
                            </tr>
                        </thead>
                        <tbody>
                            <%
                            while (rs.next()) {
                                int agreementId = rs.getInt("agreement_id");
                                int tenantId = rs.getInt("tenant_id");
                                String status = rs.getString("status");
                                String paymentStatus = rs.getString("payment_status");
                                double deposit = rs.getDouble("deposit_amount");
                                double settlement = rs.getDouble("settlement_amount");
                                double refundAmount = settlement - deposit;
                                boolean needsRefund = refundAmount >= 0;
                                
                                // Update status counters
                                switch(status) {
                                    case "ACTIVE":
                                        activeCount++;
                                        break;
                                    case "TERMINATED":
                                        terminatedCount++;
                                        break;
                                    case "SETTLEMENT_PAID":
                                        closedCount++;
                                        break;
                                }
                         
                                String tx = rs.getString("blockchain_tx");
                                String shortTx = tx != null && tx.length() > 12 ? tx.substring(0, 12) + "..." : tx;
                                
                                agreementCount++;
                            %>
                            <tr class="agreement-row" data-tenant="<%= rs.getString("tenant").toLowerCase() %>" data-property="<%= rs.getString("title").toLowerCase() %>" data-status="<%= status.toLowerCase() %>">
                                <!-- Tenant Column -->
                                <td class="tenant-cell">
                                    <div class="tenant-info">
                                        <strong><%= rs.getString("tenant") %></strong>
                                        <span class="tenant-id">ID: <%= tenantId %></span>
                                    </div>
                                </td>
                                
                                <!-- Property Column -->
                                <td class="property-cell">
                                    <span class="property-info"><%= rs.getString("title") %></span>
                                </td>
                                
                                <!-- Agreement PDF Column -->
                                <td class="file-cell">
                                    <% if (rs.getString("agreement_file") != null) { %>
                                       <a href="<%= request.getContextPath() %>/agreements/<%= rs.getString("agreement_file") %>"
                                               target="_blank" class="file-link">
                                            <i class="fas fa-file-pdf"></i> View PDF
                                        </a>
                                    <% } else { %>
                                        <span class="text-none">Not available</span>
                                    <% } %>
                                </td>
                                
                                <!-- Blockchain TX Column -->
                                <td class="blockchain-cell">
                                    <% if (rs.getString("blockchain_tx") != null) { %>
                                       <span class="blockchain-tx" title="<%= tx %>">
                                            <%= shortTx %>
                                        </span>
                                    <% } else { %>
                                        <span class="tx-na">Not available</span>
                                    <% } %>
                                </td>
                                
                                <!-- Status Column -->
                                <td class="status-cell">
                                    <span class="status-badge status-<%= status.toLowerCase().replace("_", "-") %>">
                                        <i class="fas fa-circle"></i>
                                        <%= status.replace("_", " ") %>
                                    </span>
                                </td>
                                
                                <!-- Action Column -->
                                <td class="action-cell">
                                    <div class="action-buttons">
                                    <% if ("TERMINATED".equals(status)) { %>
                                        <% if (needsRefund) { %>
                                            <form action="ownerRefundPage.jsp" method="get" style="display:inline;">
                                                <input type="hidden" name="agreement_id" value="<%= agreementId %>">
                                                <input type="hidden" name="settlementAmount" value="<%= refundAmount %>">
                                                <button class="btn btn-refund">
                                                    <i class="fas fa-rupee-sign"></i>
                                                    Refund ₹<%= String.format("%.2f", settlement) %>
                                                </button>
                                            </form>
                                        <% } else if ("PENDING".equals(paymentStatus)) { %>
                                            <form action="ownerSettlementApproval.jsp" method="get" style="display:inline;">
                                                <input type="hidden" name="agreement_id" value="<%= agreementId %>">
                                                <button class="btn btn-approve">
                                                    <i class="fas fa-check-circle"></i> Approve Settlement
                                                </button>
                                            </form>
                                        <% } %>
                                    <% } else if ("SETTLEMENT_PAID".equals(status)) { %>
                                        <span class="status-text text-closed">
                                            <i class="fas fa-lock"></i> Closed
                                        </span>
                                    <% } else { %>
                                        <span class="text-none">-</span>
                                    <% } %>
                                    </div>
                                </td>
                                
                                <!-- Feedback Column -->
                                <td class="feedback-cell">
                                    <a href="ownerFeedback.jsp?agreement_id=<%= agreementId %>&tenant_id=<%= tenantId %>" class="feedback-btn">
                                        <i class="fas fa-comment-alt"></i> Feedback
                                    </a>
                                </td>
                                
                                <!-- Verification Column -->
                                <td class="verification-cell">
                                    <form action="CheckOwnerAgreementPDFServlet"
                                          method="post"
                                          enctype="multipart/form-data"
                                          class="verification-form">
                                        
                                        <input type="hidden" name="filename" value="<%= rs.getString("agreement_file") %>">
                                        <input type="hidden" name="agreementId" value="<%=  agreementId %>">
                                        <input type="hidden" name="request_id" value="<%=  rs.getString("request_id") %>">
                                    
                                        <div class="file-upload">
                                            <input type="file"
                                                   name="file"
                                                   accept="application/pdf"
                                                   required>
                                    
                                            <div class="file-upload-label">
                                                <i class="fas fa-cloud-upload-alt"></i>
                                                <span>Upload PDF to Verify</span>
                                            </div>
                                        </div>
                                    
                                        <button type="submit" class="btn btn-success">
                                            <i class="fas fa-check-circle"></i> Verify
                                        </button>
                                    </form>
                                    
                                    <%
                                    Map<Integer, String> verificationResults =
                                        (Map<Integer, String>) session.getAttribute("verificationResults");
                                    
                                    String verificationMessage = null;
                                    if (verificationResults != null) {
                                        verificationMessage = verificationResults.get(agreementId);
                                    }
                                    %>
                                    
                                    <% if (verificationMessage != null) { %>
                                        <div class="status-message"
                                             style="background:#ecfeff;border-color:#67e8f9;color:#0369a1;font-size:0.75rem;padding:0.5rem;">
                                            <i class="fas fa-info-circle"></i> <%= verificationMessage %>
                                        </div>
                                    <% } %>
                                </td>
                            </tr>
                            <%
                            }
                            
                            if (agreementCount == 0) {
                            %>
                            <tr>
                                <td colspan="8">
                                    <div class="empty-state">
                                        <i class="fas fa-file-contract"></i>
                                        <h3>No Agreements Found</h3>
                                        <p>You don't have any signed agreements yet. Signed agreements will appear here.</p>
                                    </div>
                                </td>
                            </tr>
                            <%
                            }
                            %>
                        </tbody>
                    </table>
                    
                    <%
                    } catch (Exception e) {
                        e.printStackTrace();
                    %>
                    <div class="error-state">
                        <i class="fas fa-exclamation-triangle"></i>
                        <h3>Error Loading Agreements</h3>
                        <p>There was an error loading the agreements data. Please try again later.</p>
                        <button onclick="window.location.reload()" class="btn" style="background: linear-gradient(135deg, var(--primary), var(--primary-dark)); color: white;">
                            <i class="fas fa-redo"></i> Retry
                        </button>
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
            
            <!-- Footer -->
            <div class="footer">
                <div class="footer-content">
                    <div>
                        <p style="color: var(--gray-600); font-size: 0.875rem; margin-bottom: 0.5rem;">
                            © ProProperty Agreements Management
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
        // Update all counts
        document.addEventListener('DOMContentLoaded', function() {
            const agreementCount = <%= agreementCount %>;
            const activeCount = <%= activeCount %>;
            const terminatedCount = <%= terminatedCount %>;
            const closedCount = <%= closedCount %>;
            
            // Update all counters
            document.getElementById('agreementCount').textContent = agreementCount;
            document.getElementById('activeCount').textContent = activeCount;
            document.getElementById('terminatedCount').textContent = terminatedCount;
            document.getElementById('closedCount').textContent = closedCount;
            document.getElementById('sidebarAgreementBadge').textContent = agreementCount;
            document.getElementById('showingCount').textContent = agreementCount;
            
            // Animate counters
            function animateCounter(elementId, targetValue) {
                const element = document.getElementById(elementId);
                if (!element) return;
                
                let current = 0;
                const increment = targetValue / 30;
                const timer = setInterval(() => {
                    current += increment;
                    if (current >= targetValue) {
                        element.textContent = targetValue;
                        clearInterval(timer);
                    } else {
                        element.textContent = Math.floor(current);
                    }
                }, 30);
            }
            
            // Animate all counters
            animateCounter('agreementCount', agreementCount);
            animateCounter('activeCount', activeCount);
            animateCounter('terminatedCount', terminatedCount);
            animateCounter('closedCount', closedCount);
            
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
            const rows = document.querySelectorAll('.agreement-row');
            rows.forEach((row, index) => {
                row.style.animationDelay = `${index * 0.03}s`;
                row.classList.add('fade-in');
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
            
            // Add status filtering
            setupStatusFiltering();
        });
        
        // Filter and search functionality
        document.getElementById('searchInput').addEventListener('input', function() {
            const searchTerm = this.value.toLowerCase();
            const rows = document.querySelectorAll('.agreement-row');
            let visibleCount = 0;
            
            rows.forEach(row => {
                const tenant = row.getAttribute('data-tenant');
                const property = row.getAttribute('data-property');
                
                if (tenant.includes(searchTerm) || property.includes(searchTerm)) {
                    row.style.display = '';
                    visibleCount++;
                } else {
                    row.style.display = 'none';
                }
            });
            
            document.getElementById('showingCount').textContent = visibleCount;
        });
        
        // Status filtering functionality
        function setupStatusFiltering() {
            // This function can be extended to add status filter buttons
            console.log('Status filtering available');
        }
        
        // Confirm actions
        document.addEventListener('submit', function(e) {
            if (e.target.action && e.target.action.includes('ownerRefundPage')) {
                if (!confirm('Are you sure you want to process this refund?')) {
                    e.preventDefault();
                }
            }
            
            if (e.target.action && e.target.action.includes('ownerSettlementApproval')) {
                if (!confirm('Are you sure you want to approve this settlement?')) {
                    e.preventDefault();
                }
            }
            
            if (e.target.action && e.target.action.includes('CheckOwnerAgreementPDFServlet')) {
                const fileInput = e.target.querySelector('input[type="file"]');
                if (fileInput && fileInput.files.length > 0) {
                    const fileName = fileInput.files[0].name;
                    if (!fileName.toLowerCase().endsWith('.pdf')) {
                        alert('Please upload a PDF file');
                        e.preventDefault();
                    }
                }
            }
        });
        
        // File upload feedback
        document.querySelectorAll('input[type="file"]').forEach(input => {
            input.addEventListener('change', function(e) {
                const label = this.closest('.file-upload').querySelector('.file-upload-label span');
                if (this.files.length > 0) {
                    const fileName = this.files[0].name;
                    label.textContent = fileName.length > 20 ? 
                        fileName.substring(0, 20) + '...' : fileName;
                    label.closest('.file-upload-label').style.background = '#d1fae5';
                    label.closest('.file-upload-label').style.color = '#059669';
                } else {
                    label.textContent = 'Upload PDF to Verify';
                    label.closest('.file-upload-label').style.background = '';
                    label.closest('.file-upload-label').style.color = '';
                }
            });
        });
    </script>
</body>
</html>