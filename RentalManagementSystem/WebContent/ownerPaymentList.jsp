<%@ page import="java.sql.*" %>
<%@ page import="db.DBConnection" %>
<%@ page import="java.text.NumberFormat" %>
<%@ page session="true" %>

<%
if (session.getAttribute("owner_id") == null) {
    response.sendRedirect("login.jsp");
    return;
}
int ownerId = (Integer) session.getAttribute("owner_id");
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Payment Analytics | ProProperty Dashboard</title>
    
    <!-- Font Awesome -->
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <!-- Google Fonts -->
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800&family=Plus+Jakarta+Sans:wght@500;600;700;800&display=swap" rel="stylesheet">
    
    <style>

    /* Updated Table Styles */
    .analytics-container {
        background: white;
        border-radius: var(--radius-lg);
        overflow: hidden;
        box-shadow: 0 8px 32px rgba(0, 0, 0, 0.04);
        margin-bottom: 2.5rem;
        border: 1px solid rgba(67, 97, 238, 0.1);
    }
    
    .table-header {
        padding: 1.75rem 2rem;
        background: linear-gradient(90deg, var(--primary-light) 0%, #eef2ff 100%);
        border-bottom: 1px solid rgba(67, 97, 238, 0.1);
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
        font-weight: 700;
    }
    
    .table-header h2 i {
        color: white;
        background: linear-gradient(135deg, var(--primary), var(--secondary));
        width: 48px;
        height: 48px;
        border-radius: var(--radius);
        display: flex;
        align-items: center;
        justify-content: center;
        font-size: 1.25rem;
        box-shadow: 0 4px 12px rgba(67, 97, 238, 0.2);
    }
    
    .table-info {
        display: flex;
        align-items: center;
        gap: 1rem;
    }
    
    .showing-count {
        font-size: 0.875rem;
        color: var(--gray-600);
        font-weight: 500;
        background: white;
        padding: 0.5rem 1rem;
        border-radius: 20px;
        border: 1px solid var(--gray-200);
        box-shadow: var(--shadow-sm);
    }
    
    /* Enhanced Table Styling */
    .table-wrapper {
        overflow-x: auto;
        padding: 1rem;
    }
    
    table {
        width: 100%;
        border-collapse: separate;
        border-spacing: 0 0.5rem;
        min-width: 1000px;
    }
    
    thead {
        background: transparent;
    }
    
    th {
        padding: 1.25rem 1.5rem;
        text-align: left;
        color: var(--gray-600);
        font-weight: 600;
        font-size: 0.75rem;
        text-transform: uppercase;
        letter-spacing: 0.05em;
        border-bottom: 2px solid var(--gray-100);
        white-space: nowrap;
        font-family: 'Plus Jakarta Sans', sans-serif;
    }
    
    tbody tr {
        background: white;
        border-radius: var(--radius);
        transition: var(--transition);
        position: relative;
        box-shadow: 0 2px 8px rgba(0, 0, 0, 0.03);
        border: 1px solid var(--gray-100);
    }
    
    tbody tr:hover {
        transform: translateY(-2px);
        box-shadow: 0 8px 25px rgba(0, 0, 0, 0.1);
        border-color: var(--primary-light);
    }
    
    td {
        padding: 1.5rem 1.5rem;
        vertical-align: middle;
        transition: var(--transition);
        border: none;
        position: relative;
    }
    
    td:first-child {
        border-top-left-radius: var(--radius);
        border-bottom-left-radius: var(--radius);
    }
    
    td:last-child {
        border-top-right-radius: var(--radius);
        border-bottom-right-radius: var(--radius);
    }
    
    /* Request ID Column */
    .request-id-cell {
        min-width: 140px;
    }
    
    .request-id {
        font-family: 'Plus Jakarta Sans', sans-serif;
        font-weight: 700;
        color: var(--gray-800);
        display: flex;
        align-items: center;
        gap: 0.75rem;
        font-size: 1rem;
    }
    
    .request-id::before {
        content: '#';
        color: var(--primary);
        font-weight: 800;
        font-size: 1.1rem;
    }
    
    /* Tenant ID Column */
    .tenant-id-cell {
        min-width: 140px;
    }
    
    .tenant-id {
        display: flex;
        align-items: center;
        gap: 0.75rem;
        font-weight: 600;
        color: var(--gray-800);
        font-size: 1rem;
    }
    
    .tenant-id::before {
        content: '';
        width: 8px;
        height: 8px;
        background: linear-gradient(135deg, var(--secondary), var(--accent));
        border-radius: 50%;
    }
    
    /* Agreement Type Column */
    .agreement-cell {
        min-width: 140px;
    }
    
    .agreement-badge {
        display: inline-flex;
        align-items: center;
        gap: 0.5rem;
        padding: 0.625rem 1.125rem;
        border-radius: 20px;
        font-size: 0.75rem;
        font-weight: 700;
        text-transform: uppercase;
        letter-spacing: 0.05em;
        font-family: 'Plus Jakarta Sans', sans-serif;
        border-width: 2px;
        border-style: solid;
        transition: var(--transition);
    }
    
    .agreement-badge:hover {
        transform: translateY(-1px);
        box-shadow: 0 4px 12px rgba(0, 0, 0, 0.1);
    }
    
    .badge-rent {
        background: linear-gradient(135deg, rgba(16, 185, 129, 0.15), rgba(16, 185, 129, 0.1));
        color: #059669;
        border-color: rgba(16, 185, 129, 0.25);
    }
    
    .badge-lease {
        background: linear-gradient(135deg, rgba(124, 58, 237, 0.15), rgba(124, 58, 237, 0.1));
        color: #6d28d9;
        border-color: rgba(124, 58, 237, 0.25);
    }
    
    /* Amount Columns */
    .amount-cell {
        min-width: 160px;
    }
    
    .amount-display {
        font-family: 'SF Mono', 'Roboto Mono', Consolas, monospace;
        font-weight: 600;
        font-size: 1.125rem;
        padding: 0.75rem 1.25rem;
        border-radius: var(--radius);
        display: inline-flex;
        align-items: center;
        gap: 0.5rem;
        transition: var(--transition);
        position: relative;
        overflow: hidden;
        border: 2px solid transparent;
        background: var(--gray-50);
    }
    
    .amount-display::before {
        content: '';
        position: absolute;
        left: 0;
        top: 0;
        bottom: 0;
        width: 4px;
        background: currentColor;
        opacity: 0.3;
    }
    
    .amount-display:hover {
        transform: translateY(-2px);
        box-shadow: 0 4px 15px rgba(0, 0, 0, 0.08);
    }
    
    .amount-expected {
        color: var(--primary);
        background: linear-gradient(135deg, rgba(67, 97, 238, 0.1), rgba(67, 97, 238, 0.05));
        border-color: rgba(67, 97, 238, 0.2);
    }
    
    .amount-paid {
        color: var(--success);
        background: linear-gradient(135deg, rgba(16, 185, 129, 0.1), rgba(16, 185, 129, 0.05));
        border-color: rgba(16, 185, 129, 0.2);
    }
    
    .amount-pending {
        color: var(--danger);
        background: linear-gradient(135deg, rgba(239, 68, 68, 0.1), rgba(239, 68, 68, 0.05));
        border-color: rgba(239, 68, 68, 0.2);
    }
    
    /* Status Column */
    .status-cell {
        min-width: 160px;
    }
    
    .status-badge {
        display: inline-flex;
        align-items: center;
        gap: 0.625rem;
        padding: 0.75rem 1.5rem;
        border-radius: 20px;
        font-size: 0.75rem;
        font-weight: 700;
        text-transform: uppercase;
        letter-spacing: 0.5px;
        font-family: 'Plus Jakarta Sans', sans-serif;
        border-width: 2px;
        border-style: solid;
        min-width: 120px;
        justify-content: center;
        position: relative;
        overflow: hidden;
    }
    
    .status-badge::before {
        content: '';
        position: absolute;
        left: 0;
        top: 0;
        bottom: 0;
        width: 4px;
        background: currentColor;
        opacity: 0.3;
    }
    
    .status-badge i {
        font-size: 0.5rem;
    }
    
    .status-paid {
        background: linear-gradient(135deg, rgba(16, 185, 129, 0.15), rgba(16, 185, 129, 0.1));
        color: #059669;
        border-color: rgba(16, 185, 129, 0.25);
    }
    
    .status-unpaid {
        background: linear-gradient(135deg, rgba(239, 68, 68, 0.15), rgba(239, 68, 68, 0.1));
        color: #dc2626;
        border-color: rgba(239, 68, 68, 0.25);
    }
    
    /* Progress Column */
    .progress-cell {
        min-width: 180px;
    }
    
    .progress-container {
        display: flex;
        align-items: center;
        gap: 1rem;
    }
    
    .progress-bar {
        flex: 1;
        height: 8px;
        background: var(--gray-100);
        border-radius: 4px;
        overflow: hidden;
        box-shadow: inset 0 1px 3px rgba(0, 0, 0, 0.1);
    }
    
    .progress-fill {
        height: 100%;
        border-radius: 4px;
        background: linear-gradient(90deg, var(--success), #22c55e);
        box-shadow: 0 1px 3px rgba(0, 0, 0, 0.2);
        position: relative;
        overflow: hidden;
        transition: width 1.2s cubic-bezier(0.4, 0, 0.2, 1);
    }
    
    .progress-fill::after {
        content: '';
        position: absolute;
        top: 0;
        left: 0;
        right: 0;
        bottom: 0;
        background: linear-gradient(90deg, 
            transparent, 
            rgba(255, 255, 255, 0.4), 
            transparent);
        animation: shimmer 2s infinite;
    }
    
    .progress-text {
        font-family: 'Plus Jakarta Sans', sans-serif;
        font-weight: 800;
        color: var(--gray-700);
        min-width: 50px;
        text-align: right;
        font-size: 1.125rem;
        background: var(--gray-50);
        padding: 0.5rem 1rem;
        border-radius: var(--radius);
        border: 2px solid var(--gray-100);
    }
    
    /* Enhanced Next Due Style */
    .next-due {
        background: linear-gradient(90deg, #fff7ed 0%, #ffedd5 100%);
        border-left: 4px solid var(--danger);
        position: relative;
    }
    
    .next-due::after {
        content: '';
        position: absolute;
        left: 0;
        top: 0;
        bottom: 0;
        width: 4px;
        background: linear-gradient(180deg, var(--danger), #ef4444);
    }
    
    .badge-danger {
        background: linear-gradient(135deg, var(--danger), #dc2626);
        color: white;
        padding: 0.25rem 0.75rem;
        font-size: 0.7rem;
        border-radius: 12px;
        font-weight: 700;
        letter-spacing: 0.5px;
        margin-left: 0.5rem;
        box-shadow: 0 2px 8px rgba(239, 68, 68, 0.3);
        display: inline-flex;
        align-items: center;
        gap: 0.25rem;
    }
    
    .badge-danger::before {
        content: '⚠';
        font-size: 0.6rem;
    }
    
    /* Refresh Button Enhancement */
    .refresh-btn {
        background: linear-gradient(135deg, var(--primary), var(--primary-dark));
        color: white;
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
        box-shadow: 0 4px 12px rgba(67, 97, 238, 0.2);
    }
    
    .refresh-btn:hover {
        background: linear-gradient(135deg, var(--primary-dark), #3046d4);
        transform: rotate(180deg) scale(1.1);
        box-shadow: 0 6px 20px rgba(67, 97, 238, 0.3);
    }
    
    /* Empty State Enhancement */
    .empty-state {
        text-align: center;
        padding: 5rem 2rem;
        background: linear-gradient(135deg, #fafbfe 0%, #f5f7ff 100%);
        border-radius: var(--radius-lg);
        margin: 1rem;
    }
    
    .empty-state i {
        font-size: 4rem;
        margin-bottom: 1.5rem;
        color: var(--gray-300);
        opacity: 0.5;
    }
    
    .empty-state h3 {
        font-family: 'Plus Jakarta Sans', sans-serif;
        font-size: 1.75rem;
        color: var(--gray-700);
        margin-bottom: 1rem;
        font-weight: 700;
    }
    
    .empty-state p {
        color: var(--gray-500);
        max-width: 400px;
        margin: 0 auto 2.5rem;
        font-size: 1.125rem;
        line-height: 1.6;
    }
    
    /* Animation for shimmer effect */
    @keyframes shimmer {
        0% {
            transform: translateX(-100%);
        }
        100% {
            transform: translateX(100%);
        }
    }
    
    /* Responsive adjustments */
    @media (max-width: 768px) {
        .table-header {
            flex-direction: column;
            align-items: flex-start;
            gap: 1rem;
        }
        
        .table-info {
            width: 100%;
            justify-content: space-between;
        }
        
        .amount-display {
            font-size: 1rem;
            padding: 0.625rem 1rem;
        }
        
        .progress-text {
            font-size: 1rem;
            padding: 0.375rem 0.75rem;
        }
    }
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
        .next-due {
		    background: #fff7ed;
		    border-left: 5px solid #ef4444;
		}
		
		.badge-danger {
		    background: #ef4444;
		    color: white;
		    padding: 2px 6px;
		    font-size: 0.65rem;
		    border-radius: 4px;
		    margin-left: 6px;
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
        
        /* Payment Analytics Table Container */
        .analytics-container {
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
        
        /* Request ID Column */
        .request-id-cell {
            min-width: 120px;
        }
        
        .request-id {
            font-family: 'Plus Jakarta Sans', sans-serif;
            font-weight: 700;
            color: var(--primary);
            display: flex;
            align-items: center;
            gap: 0.5rem;
        }
        
        /* Tenant ID Column */
        .tenant-id-cell {
            min-width: 120px;
        }
        
        .tenant-id {
            display: flex;
            align-items: center;
            gap: 0.5rem;
            font-weight: 600;
            color: var(--gray-700);
        }
        
        /* Agreement Type Column */
        .agreement-cell {
            min-width: 120px;
        }
        
        .agreement-badge {
            display: inline-flex;
            align-items: center;
            gap: 0.5rem;
            padding: 0.5rem 1rem;
            border-radius: var(--radius);
            font-size: 0.75rem;
            font-weight: 600;
            text-transform: uppercase;
            letter-spacing: 0.05em;
        }
        
        .badge-rent {
            background: rgba(16, 185, 129, 0.1);
            color: #059669;
            border: 1px solid rgba(16, 185, 129, 0.2);
        }
        
        .badge-lease {
            background: rgba(124, 58, 237, 0.1);
            color: #6d28d9;
            border: 1px solid rgba(124, 58, 237, 0.2);
        }
        
        /* Amount Columns */
        .amount-cell {
            min-width: 140px;
        }
        
        .amount-display {
            font-family: 'SF Mono', 'Roboto Mono', Consolas, monospace;
            font-weight: 600;
            font-size: 0.95rem;
            padding: 0.5rem 0.75rem;
            border-radius: var(--radius);
            background: var(--gray-50);
            border: 1px solid var(--gray-200);
            display: inline-flex;
            align-items: center;
            gap: 0.25rem;
            transition: var(--transition);
        }
        
        .amount-display:hover {
            background: var(--gray-100);
            transform: translateY(-2px);
        }
        
        .amount-expected {
            color: var(--primary);
        }
        
        .amount-paid {
            color: var(--success);
        }
        
        .amount-pending {
            color: var(--danger);
        }
        
        /* Status Column */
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
        
        .status-paid {
            background: rgba(16, 185, 129, 0.1);
            color: #059669;
            border: 1px solid rgba(16, 185, 129, 0.2);
        }
        
        .status-unpaid {
            background: rgba(239, 68, 68, 0.1);
            color: #dc2626;
            border: 1px solid rgba(239, 68, 68, 0.2);
        }
        
        /* Progress Column */
        .progress-cell {
            min-width: 160px;
        }
        
        .progress-container {
            display: flex;
            align-items: center;
            gap: 1rem;
        }
        
        .progress-bar {
            flex: 1;
            height: 6px;
            background: var(--gray-200);
            border-radius: 3px;
            overflow: hidden;
        }
        
        .progress-fill {
            height: 100%;
            border-radius: 3px;
            background: linear-gradient(90deg, var(--success), #059669);
            transition: width 1s cubic-bezier(0.4, 0, 0.2, 1);
        }
        
        .progress-text {
            font-family: 'Plus Jakarta Sans', sans-serif;
            font-weight: 700;
            color: var(--gray-700);
            min-width: 40px;
            text-align: right;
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
        
        .btn {
            padding: 0.75rem 1.5rem;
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
                            <%= session.getAttribute("name") != null ? ((String)session.getAttribute("name")).charAt(0) : "O" %>
                        </div>
                        <div class="profile-details">
                            <h3><%= session.getAttribute("name") != null ? (String)session.getAttribute("name") : "Owner" %></h3>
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
                            <a href="ownerAgreementList.jsp" class="nav-link">
                                <i class="fas fa-file-contract nav-icon"></i>
                                <span>Agreements</span>
                            </a>
                        </li>
                        <li class="nav-item">
                            <a href="ownerPaymentList.jsp" class="nav-link active">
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
                                <i class="fas fa-rupee"></i>
                            </div>
                            Payment Analytics
                        </h1>
                        <p>Track revenue, monitor payments, and analyze financial performance of your properties.</p>
                    </div>
                    <div class="header-actions">
                        <button class="notification-btn">
                            <i class="fas fa-bell"></i>
                            <span class="notification-badge">0</span>
                        </button>
                    </div>
                </div>
            </div>
            
            <!-- Statistics -->
            <%
            Connection con = DBConnection.getConnection();
            double totalExpected = 0;
            double totalPaid = 0;
            double totalPending = 0;
            int totalRecords = 0;
            int paidRecords = 0;
            int notPaidRecords = 0;
            double collectionRate = 0;
            
            String summarySql = 
                "SELECT pr.request_id, pr.tenant_id, a.agreement_type," +
                "a.rent_amount, a.lease_amount, a.advance_amount, pr.status, " +
                "IFNULL(SUM(p.amount), 0) AS paid " +
                "FROM property_request pr " +
                "JOIN agreement a ON pr.request_id = a.request_id " +
                "LEFT JOIN payments p ON pr.request_id = p.request_id " +
                "WHERE pr.owner_id = ? " +
                "GROUP BY pr.request_id, pr.tenant_id, a.agreement_type, a.next_due_date, " +
                "a.rent_amount, a.lease_amount, a.advance_amount, pr.status";
            
            PreparedStatement summaryPs = con.prepareStatement(summarySql);
            summaryPs.setInt(1, ownerId);
            ResultSet summaryRs = summaryPs.executeQuery();
            
            while (summaryRs.next()) {
                String type = summaryRs.getString("agreement_type");
                double expected;
                double paid = summaryRs.getDouble("paid");
                String status = summaryRs.getString("status");
                boolean firstMonth = paid == 0;
                double rent = summaryRs.getDouble("rent_amount");
                double advance = summaryRs.getDouble("advance_amount");

                if ("LEASE".equals(type)) {
                    expected = summaryRs.getDouble("lease_amount");
                } else {
                    expected = rent;
                    if (firstMonth) {
                        expected += advance;
                    }
                }

                double pending = expected - paid;
                if (pending < 0) pending = 0;
                
                if(!("PENDING".equals(status)||"OWNER_ACCEPTED".equals(status)||"TENANT_ACCEPTED".equals(status)||"REJECTED".equals(status))) {
                    totalRecords++;
                    totalExpected += expected;
                    totalPaid += paid;
                    totalPending += pending;
                    
                    if (paid >= expected) {
                        paidRecords++;
                    } else {
                        notPaidRecords++;
                    }
                }
            }
            summaryRs.close();
            summaryPs.close();
            
            if (totalExpected > 0) {
                collectionRate = (totalPaid / totalExpected) * 100;
            }
            %>
            
            <div class="stats-grid">
                <div class="stat-card">
                    <div class="stat-header">
                        <div class="stat-content">
                            <p>Active Properties</p>
                            <h3><%= totalRecords %></h3>
                        </div>
                        <div class="stat-icon">
                            <i class="fas fa-building"></i>
                        </div>
                    </div>
                    <div class="stat-trend up">
                        <i class="fas fa-arrow-up"></i>
                        Active
                    </div>
                </div>
                
                <div class="stat-card">
                    <div class="stat-header">
                        <div class="stat-content">
                            <p>Total Revenue</p>
                            <h3><%= String.format("%.0f", totalExpected) %></h3>
                        </div>
                        <div class="stat-icon">
                            <i class="fas fa-hand-holding-usd"></i>
                        </div>
                    </div>
                    <div class="stat-trend up">
                        <i class="fas fa-trend-up"></i>
                        Expected
                    </div>
                </div>
                
                <div class="stat-card">
                    <div class="stat-header">
                        <div class="stat-content">
                            <p>Collected</p>
                            <h3><%= String.format("%.0f", totalPaid) %></h3>
                        </div>
                        <div class="stat-icon">
                            <i class="fas fa-check-circle"></i>
                        </div>
                    </div>
                    <div class="stat-trend up">
                        <i class="fas fa-arrow-up"></i>
                        <%= String.format("%.1f", collectionRate) %>%
                    </div>
                </div>
                
                <div class="stat-card">
                    <div class="stat-header">
                        <div class="stat-content">
                            <p>Pending</p>
                            <h3><%= String.format("%.0f", totalPending) %></h3>
                        </div>
                        <div class="stat-icon">
                            <i class="fas fa-clock"></i>
                        </div>
                    </div>
                    <div class="stat-trend down">
                        <i class="fas fa-exclamation-circle"></i>
                        <%= notPaidRecords %> pending
                    </div>
                </div>
            </div>
             
            <!-- Payment Analytics Table -->
<div class="analytics-container">
    <div class="table-header">
        <h2><i class="fas fa-table"></i> Payment Analytics</h2>
        <div class="table-info">
            <span class="showing-count">Showing <%= totalRecords %> records</span>
            <button class="refresh-btn" onclick="window.location.reload()">
                <i class="fas fa-redo"></i>
            </button>
        </div>
    </div>

    <div class="table-wrapper">
<%
/* ================= PASS 1: FIND NEAREST UNPAID DUE DATE ================= */
java.sql.Date nearestDueDate = null;

String dueSql =
    "SELECT a.next_due_date, a.agreement_type, " +
    "a.rent_amount, a.lease_amount, a.advance_amount, " +
    "IFNULL(SUM(p.amount),0) AS paid, pr.status " +
    "FROM property_request pr " +
    "JOIN agreement a ON pr.request_id = a.request_id " +
    "LEFT JOIN payments p ON pr.request_id = p.request_id " +
    "WHERE pr.owner_id = ? " +
    "GROUP BY pr.request_id, a.next_due_date, a.agreement_type, " +
    "a.rent_amount, a.lease_amount, a.advance_amount, pr.status";

PreparedStatement duePs = con.prepareStatement(dueSql);
duePs.setInt(1, ownerId);
ResultSet dueRs = duePs.executeQuery();

while (dueRs.next()) {
    String status = dueRs.getString("status");
    if ("PENDING".equals(status) || "OWNER_ACCEPTED".equals(status)
        || "TENANT_ACCEPTED".equals(status) || "REJECTED".equals(status)) {
        continue;
    }

    String type = dueRs.getString("agreement_type");
    double paid = dueRs.getDouble("paid");

    double expected;
    if ("LEASE".equals(type)) {
        expected = dueRs.getDouble("lease_amount");
    } else {
        expected = dueRs.getDouble("rent_amount");
        if (paid == 0) expected += dueRs.getDouble("advance_amount");
    }

    java.sql.Date d = dueRs.getDate("next_due_date");
    if (d != null && paid < expected) {
        if (nearestDueDate == null || d.before(nearestDueDate)) {
            nearestDueDate = d;
        }
    }
}

dueRs.close();
duePs.close();
/* ================= END PASS 1 ================= */


/* ================= PASS 2: FETCH TABLE DATA ================= */
String tableSql =
    "SELECT pr.request_id, pr.tenant_id, pr.status, " +
    "a.next_due_date, a.agreement_type, a.rent_amount, " +
    "a.lease_amount, a.advance_amount, " +
    "IFNULL(SUM(p.amount),0) AS paid " +
    "FROM property_request pr " +
    "JOIN agreement a ON pr.request_id = a.request_id " +
    "LEFT JOIN payments p ON pr.request_id = p.request_id " +
    "WHERE pr.owner_id = ? " +
    "GROUP BY pr.request_id, pr.tenant_id, pr.status, a.next_due_date, " +
    "a.agreement_type, a.rent_amount, a.lease_amount, a.advance_amount";

PreparedStatement ps = con.prepareStatement(tableSql);
ps.setInt(1, ownerId);
ResultSet rs = ps.executeQuery();

boolean hasData = false;
%>

<table>
<thead>
                            <tr>
                                <th>Request ID</th>
                                <th>Tenant ID</th>
                                <th>Agreement</th>
                                <th>Expected</th>
                                <th>Paid</th>
                                <th>Pending</th>
                                <th>Status</th>
                                <th>Progress</th>
                            </tr>
                        </thead>
<!-- Updated Table Content -->
<tbody>
<%
boolean nextDueMarked = false;

while (rs.next()) {
    hasData = true;

    String status = rs.getString("status");
    if ("PENDING".equals(status) || "OWNER_ACCEPTED".equals(status)
        || "TENANT_ACCEPTED".equals(status) || "REJECTED".equals(status)) {
        continue;
    }

    String type = rs.getString("agreement_type");
    double paid = rs.getDouble("paid");

    double expected;
    if ("LEASE".equals(type)) {
        expected = rs.getDouble("lease_amount");
    } else {
        expected = rs.getDouble("rent_amount");
        if (paid == 0) expected += rs.getDouble("advance_amount");
    }

    double pending = Math.max(0, expected - paid);
    boolean fullyPaid = paid >= expected;

    java.sql.Date d = rs.getDate("next_due_date");
    
    boolean isNextDue = false;

    if (!nextDueMarked && d != null && nearestDueDate != null) {
        if (!fullyPaid && d.compareTo(nearestDueDate) == 0) {
            isNextDue = true;
            nextDueMarked = true;
        }
    }

    double progress = expected > 0 ? (paid / expected) * 100 : 0;
%>

<tr class="payment-row <%= isNextDue ? "next-due" : "" %>">
    <td class="request-id-cell">
        <div class="request-id">
            <%= rs.getInt("request_id") %>
        </div>
    </td>
    <td class="tenant-id-cell">
        <div class="tenant-id">
            <%= rs.getInt("tenant_id") %>
        </div>
    </td>
    <td class="agreement-cell">
        <span class="agreement-badge <%= "LEASE".equals(type) ? "badge-lease" : "badge-rent" %>">
            <i class="fas fa-<%= "LEASE".equals(type) ? "file-contract" : "home" %>"></i>
            <%= type %>
        </span>
    </td>
    <td class="amount-cell">
        <div class="amount-display amount-expected">
            <i class="fas fa-arrow-up"></i>
            <%= String.format("%.2f", expected) %>
        </div>
    </td>
    <td class="amount-cell">
        <div class="amount-display amount-paid">
            <i class="fas fa-check-circle"></i>
            <%= String.format("%.2f", paid) %>
        </div>
    </td>
    <td class="amount-cell">
        <div class="amount-display amount-pending">
            <i class="fas fa-clock"></i>
            <%= String.format("%.2f", pending) %>
        </div>
    </td>
    <td class="status-cell">
        <span class="status-badge <%= fullyPaid ? "status-paid" : "status-unpaid" %>">
            <i class="fas fa-<%= fullyPaid ? "check" : "times" %>-circle"></i>
            <%= fullyPaid ? "PAID" : "NOT PAID" %>
        </span>
        <% if (isNextDue && !fullyPaid) { %>
            <span class="badge-danger">NEXT DUE</span>
        <% } %>
    </td>
    <td class="progress-cell">
        <div class="progress-container">
            <div class="progress-bar">
                <div class="progress-fill" style="width:<%= progress %>%"></div>
            </div>
            <div class="progress-text">
                <%= String.format("%.0f", progress) %>%
            </div>
        </div>
    </td>
</tr>

<%
}
if (!hasData) {
%>
<tr>
    <td colspan="8" style="text-align:center; padding: 0;">
        <div class="empty-state">
            <i class="fas fa-chart-line"></i>
            <h3>No Payment Data Available</h3>
            <p>Start by adding properties and accepting tenant requests to see payment analytics here.</p>
            <a href="ownerRequests.jsp" class="btn btn-primary">
                <i class="fas fa-handshake"></i>
                View Tenant Requests
            </a>
        </div>
    </td>
</tr>
<%
}
rs.close();
ps.close();
%>
</tbody>
</table>
    </div>
</div>

            
            <!-- Footer -->
            <div class="footer">
                <div class="footer-content">
                    <div>
                        <p style="color: var(--gray-600); font-size: 0.875rem; margin-bottom: 0.5rem;">
                            © ProProperty Payment Analytics
                        </p>
                        <p style="color: var(--gray-500); font-size: 0.75rem;">
                            <i class="fas fa-heart" style="color: var(--danger);"></i> 
                            Professional Financial Analytics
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
        // Update counters with animation
        document.addEventListener('DOMContentLoaded', function() {
            // Animate progress bars
            document.querySelectorAll('.progress-fill').forEach(bar => {
                const width = bar.style.width;
                bar.style.width = '0%';
                setTimeout(() => {
                    bar.style.width = width;
                }, 100);
            });
            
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
            const rows = document.querySelectorAll('.payment-row');
            rows.forEach((row, index) => {
                row.style.animationDelay = `${index * 0.03}s`;
                row.classList.add('fade-in');
            });
            
            // Add tooltips
            document.querySelectorAll('.amount-display').forEach(display => {
                const amount = display.textContent.trim();
                display.title = `Amount: ${amount}`;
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
        });
        
        // Refresh button functionality
        const refreshBtn = document.querySelector('.refresh-btn');
        if (refreshBtn) {
            refreshBtn.addEventListener('click', function() {
                this.innerHTML = '<i class="fas fa-spinner fa-spin"></i>';
                setTimeout(() => {
                    window.location.reload();
                }, 500);
            });
        }
     
        document.addEventListener("DOMContentLoaded", function () {
            const nextDueRow = document.querySelector(".next-due");
            if (nextDueRow) {
                nextDueRow.scrollIntoView({
                    behavior: "smooth",
                    block: "center"
                });
            }
        });
   

        // Enhanced animations
        document.addEventListener('DOMContentLoaded', function() {
            // Animate progress bars with delay
            document.querySelectorAll('.progress-fill').forEach((bar, index) => {
                const width = bar.style.width;
                bar.style.width = '0%';
                setTimeout(() => {
                    bar.style.width = width;
                }, 100 + (index * 50));
            });
            
            // Add hover effect to table rows
            const rows = document.querySelectorAll('tbody tr:not(:last-child)');
            rows.forEach(row => {
                row.addEventListener('mouseenter', () => {
                    row.style.transform = 'translateY(-2px)';
                });
                row.addEventListener('mouseleave', () => {
                    row.style.transform = 'translateY(0)';
                });
            });
            
            // Animate stat numbers
            document.querySelectorAll('.stat-content h3').forEach(stat => {
                const originalText = stat.textContent;
                const number = parseFloat(originalText.replace(/[^0-9.]/g, ''));
                if (!isNaN(number)) {
                    stat.textContent = '0';
                    let count = 0;
                    const increment = number / 30;
                    const timer = setInterval(() => {
                        count += increment;
                        if (count >= number) {
                            count = number;
                            clearInterval(timer);
                            stat.textContent = originalText;
                        } else {
                            stat.textContent = originalText.replace(/\d+(\.\d+)?/, Math.floor(count));
                        }
                    }, 30);
                }
            });
            
            // Scroll to next due row with animation
            const nextDueRow = document.querySelector('.next-due');
            if (nextDueRow) {
                setTimeout(() => {
                    nextDueRow.scrollIntoView({
                        behavior: 'smooth',
                        block: 'center',
                        inline: 'nearest'
                    });
                    
                    // Add pulse animation to highlight next due row
                    nextDueRow.style.animation = 'pulse 2s ease-in-out';
                }, 1000);
            }
            
            // Add pulse animation style
            const style = document.createElement('style');
            style.textContent = `
                @keyframes pulse {
                    0% { box-shadow: 0 0 0 0 rgba(239, 68, 68, 0.4); }
                    70% { box-shadow: 0 0 0 10px rgba(239, 68, 68, 0); }
                    100% { box-shadow: 0 0 0 0 rgba(239, 68, 68, 0); }
                }
                @keyframes fadeInUp {
                    from { 
                        opacity: 0; 
                        transform: translateY(20px); 
                    }
                    to { 
                        opacity: 1; 
                        transform: translateY(0); 
                    }
                }
                tbody tr {
                    animation: fadeInUp 0.4s cubic-bezier(0.4, 0, 0.2, 1) forwards;
                    animation-delay: calc(var(--row-index) * 0.05s);
                }
            `;
            document.head.appendChild(style);
            
            // Set row index for staggered animation
            document.querySelectorAll('tbody tr').forEach((row, index) => {
                row.style.setProperty('--row-index', index);
            });
        });
        
        // Enhanced refresh button functionality
        const refreshBtn = document.querySelector('.refresh-btn');
        if (refreshBtn) {
            refreshBtn.addEventListener('click', function() {
                const icon = this.querySelector('i');
                icon.className = 'fas fa-spinner fa-spin';
                this.style.pointerEvents = 'none';
                
                setTimeout(() => {
                    window.location.reload();
                }, 800);
            });
        }

    </script>
</body>
</html>