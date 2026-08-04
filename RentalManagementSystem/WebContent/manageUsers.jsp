<%@ page import="java.sql.*" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page session="true" %>

<%
if (session.getAttribute("admin") == null) {
    response.sendRedirect("adminlogin.jsp");
    return;
}

Connection con = null;
PreparedStatement ps = null;
ResultSet rs = null;
int activeCount = 0;
int pendingCount = 0;
int blockedCount = 0;
int totalCount = 0;

try {
    con = DriverManager.getConnection(
        "jdbc:mysql://localhost:3306/rental_management","root","root");

    // Get counts for each status
    PreparedStatement countPs = con.prepareStatement(
        "SELECT status, COUNT(*) as count FROM owner GROUP BY status");
    ResultSet countRs = countPs.executeQuery();
    
    while (countRs.next()) {
        String status = countRs.getString("status");
        int count = countRs.getInt("count");
        totalCount += count;
        
        switch(status.toLowerCase()) {
            case "active": activeCount = count; break;
            case "pending": pendingCount = count; break;
            case "blocked": blockedCount = count; break;
        }
    }
    countRs.close();
    countPs.close();

    // Original query
    ps = con.prepareStatement(
        "SELECT owner_id, name, email, phone, aadhar_number, status, property_address " +
        "FROM owner ORDER BY owner_id DESC");
    rs = ps.executeQuery();
    
} catch (SQLException e) {
    e.printStackTrace();
}
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>User Management | Rental System Admin</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    <style>
        :root {
            --primary: #4361ee;
            --primary-light: #4895ef;
            --secondary: #3a0ca3;
            --success: #2ecc71;
            --warning: #f39c12;
            --danger: #e74c3c;
            --dark: #1e293b;
            --light: #f8fafc;
            --gray: #64748b;
            --border: rgba(226, 232, 240, 0.6);
            --glass-bg: rgba(255, 255, 255, 0.1);
            --glass-border: rgba(255, 255, 255, 0.2);
            --border-radius: 20px;
            --border-radius-sm: 12px;
            --border-radius-lg: 28px;
            --shadow-sm: 0 4px 24px rgba(0,0,0,0.06);
            --shadow-md: 0 8px 40px rgba(0,0,0,0.10);
            --shadow-lg: 0 16px 56px rgba(0,0,0,0.14);
            --shadow-xl: 0 24px 72px rgba(0,0,0,0.18);
            --transition: all 0.4s cubic-bezier(0.4, 0, 0.2, 1);
        }

        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
            font-family: 'Inter', system-ui, -apple-system, sans-serif;
        }

        body {
            background: linear-gradient(165deg, #f0f4f8 0%, #e8eff5 100%);
            min-height: 100vh;
            padding: 30px;
            position: relative;
            overflow-x: hidden;
        }

        body::before {
            content: '';
            position: fixed;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            background: 
                radial-gradient(circle at 15% 85%, rgba(67, 97, 238, 0.15) 0%, transparent 55%),
                radial-gradient(circle at 85% 15%, rgba(46, 204, 113, 0.12) 0%, transparent 55%),
                radial-gradient(circle at 50% 50%, rgba(243, 156, 18, 0.08) 0%, transparent 60%);
            pointer-events: none;
            z-index: -1;
        }

        .container {
            max-width: 1800px;
            margin: 0 auto;
            position: relative;
        }

        /* Premium Header */
        .dashboard-header {
            background: linear-gradient(165deg, rgba(255, 255, 255, 0.92), rgba(255, 255, 255, 0.78));
            backdrop-filter: blur(30px) saturate(200%);
            -webkit-backdrop-filter: blur(30px) saturate(200%);
            border-radius: var(--border-radius-lg);
            padding: 40px;
            margin-bottom: 35px;
            box-shadow: var(--shadow-lg);
            border: 1px solid rgba(255, 255, 255, 0.6);
            position: relative;
            overflow: hidden;
            animation: slideInDown 0.8s cubic-bezier(0.4, 0, 0.2, 1);
        }

        .dashboard-header::before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            height: 6px;
            background: linear-gradient(90deg, 
                #4361ee 0%, 
                #3a0ca3 25%, 
                #4895ef 50%, 
                #4361ee 75%, 
                #3a0ca3 100%);
            background-size: 200% auto;
            animation: gradientShift 8s ease infinite;
        }

        .header-content {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 40px;
        }

        .page-title {
            display: flex;
            align-items: center;
            gap: 20px;
        }

        .page-title h1 {
            font-size: 36px;
            background: linear-gradient(165deg, var(--dark), #334155);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            font-weight: 900;
            letter-spacing: -0.8px;
            position: relative;
        }

        .page-title h1::after {
            content: '';
            position: absolute;
            bottom: -12px;
            left: 0;
            width: 80px;
            height: 4px;
            background: linear-gradient(90deg, var(--primary), var(--primary-light));
            border-radius: 2px;
        }

        .page-title i {
            width: 72px;
            height: 72px;
            background: linear-gradient(165deg, var(--primary), var(--primary-light));
            border-radius: 20px;
            display: flex;
            align-items: center;
            justify-content: center;
            color: white;
            font-size: 32px;
            box-shadow: 0 12px 40px rgba(67, 97, 238, 0.35);
        }

        .header-actions {
            display: flex;
            gap: 20px;
        }

        .btn {
            padding: 16px 32px;
            border-radius: var(--border-radius);
            border: none;
            font-weight: 800;
            cursor: pointer;
            display: flex;
            align-items: center;
            gap: 12px;
            transition: var(--transition);
            font-size: 15px;
            letter-spacing: 0.3px;
            position: relative;
            overflow: hidden;
            transform-style: preserve-3d;
        }

        .btn::before {
            content: '';
            position: absolute;
            top: 0;
            left: -150%;
            width: 150%;
            height: 100%;
            background: linear-gradient(90deg, 
                transparent 0%, 
                rgba(255, 255, 255, 0.3) 50%, 
                transparent 100%);
            transform: skewX(-25deg);
            transition: 0.8s;
        }

        .btn:hover::before {
            left: 150%;
        }

        .btn-primary {
            background: linear-gradient(165deg, var(--primary), var(--primary-light));
            color: white;
            box-shadow: 0 12px 40px rgba(67, 97, 238, 0.35);
            border: 2px solid rgba(255, 255, 255, 0.3);
        }

        .btn-primary:hover {
            transform: translateY(-6px) scale(1.05);
            box-shadow: 0 20px 60px rgba(67, 97, 238, 0.45);
        }

        .btn-export {
            background: white;
            color: var(--primary);
            border: 2px solid var(--primary);
            box-shadow: 0 8px 32px rgba(0, 0, 0, 0.1);
        }

        .btn-export:hover {
            background: var(--primary);
            color: white;
            transform: translateY(-6px);
            box-shadow: 0 16px 48px rgba(67, 97, 238, 0.35);
        }

        /* Premium Stats Cards */
        .stats-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(260px, 1fr));
            gap: 30px;
            margin-bottom: 40px;
            animation: fadeInUp 0.8s cubic-bezier(0.4, 0, 0.2, 1) 0.2s both;
        }

        .stat-card {
            background: linear-gradient(165deg, rgba(255, 255, 255, 0.92), rgba(255, 255, 255, 0.78));
            backdrop-filter: blur(30px);
            border-radius: var(--border-radius);
            padding: 32px;
            box-shadow: var(--shadow-md);
            border: 1px solid rgba(255, 255, 255, 0.6);
            display: flex;
            align-items: center;
            gap: 24px;
            transition: var(--transition);
            position: relative;
            overflow: hidden;
            cursor: pointer;
        }

        .stat-card::before {
            content: '';
            position: absolute;
            inset: 0;
            background: linear-gradient(45deg, transparent 30%, rgba(255,255,255,0.4) 50%, transparent 70%);
            transform: translateX(-100%);
        }

        .stat-card:hover::before {
            animation: shineEffect 2s forwards;
        }

        .stat-card:hover {
            transform: translateY(-12px) scale(1.03);
            box-shadow: var(--shadow-xl);
        }

        .stat-card::after {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            height: 5px;
            border-radius: 5px 5px 0 0;
        }

        .stat-card.total::after { background: linear-gradient(90deg, var(--primary), var(--primary-light)); }
        .stat-card.active::after { background: linear-gradient(90deg, var(--success), #27ae60); }
        .stat-card.pending::after { background: linear-gradient(90deg, var(--warning), #e67e22); }
        .stat-card.blocked::after { background: linear-gradient(90deg, var(--danger), #c0392b); }

        .stat-icon {
            width: 72px;
            height: 72px;
            border-radius: 20px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 28px;
            color: white;
            box-shadow: 0 12px 32px rgba(0, 0, 0, 0.25);
            position: relative;
            overflow: hidden;
        }

        .stat-icon::after {
            content: '';
            position: absolute;
            inset: 0;
            background: linear-gradient(45deg, transparent 30%, rgba(255,255,255,0.4) 50%, transparent 70%);
            transform: translateX(-100%);
            animation: shineEffect 3s infinite;
        }

        .stat-icon.total { background: linear-gradient(165deg, var(--primary), var(--primary-light)); }
        .stat-icon.active { background: linear-gradient(165deg, var(--success), #27ae60); }
        .stat-icon.pending { background: linear-gradient(165deg, var(--warning), #e67e22); }
        .stat-icon.blocked { background: linear-gradient(165deg, var(--danger), #c0392b); }

        .stat-info h3 {
            font-size: 15px;
            color: var(--gray);
            text-transform: uppercase;
            letter-spacing: 1.5px;
            margin-bottom: 8px;
            font-weight: 800;
        }

        .stat-info p {
            font-size: 40px;
            font-weight: 900;
            background: linear-gradient(165deg, var(--dark), #334155);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            line-height: 1;
        }

        /* Premium Controls Bar */
        .controls-bar {
            background: linear-gradient(165deg, rgba(255, 255, 255, 0.92), rgba(255, 255, 255, 0.78));
            backdrop-filter: blur(30px);
            border-radius: var(--border-radius);
            padding: 28px;
            box-shadow: var(--shadow-md);
            border: 1px solid rgba(255, 255, 255, 0.6);
            display: flex;
            gap: 24px;
            flex-wrap: wrap;
            animation: fadeInUp 0.8s cubic-bezier(0.4, 0, 0.2, 1) 0.3s both;
        }

        .search-box {
            flex: 1;
            min-width: 400px;
            position: relative;
        }

        .search-input {
            width: 100%;
            padding: 18px 24px 18px 60px;
            border: 1px solid rgba(226, 232, 240, 0.6);
            border-radius: var(--border-radius);
            font-size: 16px;
            background: linear-gradient(165deg, rgba(248, 250, 252, 0.85), rgba(241, 245, 249, 0.7));
            color: var(--dark);
            transition: var(--transition);
        }

        .search-input:focus {
            outline: none;
            border-color: var(--primary);
            box-shadow: 0 0 0 4px rgba(67, 97, 238, 0.15), 0 8px 32px rgba(67, 97, 238, 0.2);
            background: white;
            transform: translateY(-2px);
        }

        .search-icon {
            position: absolute;
            left: 24px;
            top: 50%;
            transform: translateY(-50%);
            color: var(--primary);
            font-size: 20px;
        }

        .filter-select {
            padding: 18px 24px;
            border: 1px solid rgba(226, 232, 240, 0.6);
            border-radius: var(--border-radius);
            font-size: 16px;
            background: linear-gradient(165deg, rgba(248, 250, 252, 0.85), rgba(241, 245, 249, 0.7));
            color: var(--dark);
            min-width: 240px;
            cursor: pointer;
            transition: var(--transition);
            font-weight: 600;
        }

        .filter-select:focus {
            outline: none;
            border-color: var(--primary);
            box-shadow: 0 0 0 4px rgba(67, 97, 238, 0.15);
            background: white;
        }

        /* Premium Table Container */
        .table-container {
            background: linear-gradient(165deg, rgba(255, 255, 255, 0.92), rgba(255, 255, 255, 0.78));
            backdrop-filter: blur(30px);
            border-radius: var(--border-radius-lg);
            padding: 40px;
            box-shadow: var(--shadow-lg);
            border: 1px solid rgba(255, 255, 255, 0.6);
            overflow: hidden;
            animation: fadeInUp 0.8s cubic-bezier(0.4, 0, 0.2, 1) 0.4s both;
        }

        .table-container::before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            height: 5px;
            background: linear-gradient(90deg, 
                #4361ee 0%, 
                #3a0ca3 50%, 
                #4361ee 100%);
            background-size: 200% auto;
            animation: gradientShift 6s ease infinite;
        }

        /* Premium Table Styles */
        .data-table {
            width: 100%;
            border-collapse: separate;
            border-spacing: 0;
        }

        .data-table thead {
            background: linear-gradient(165deg, rgba(30, 41, 59, 0.95), rgba(30, 41, 59, 0.85));
            backdrop-filter: blur(20px);
        }

        .data-table th {
            padding: 22px 20px;
            text-align: left;
            font-weight: 800;
            color: white;
            text-transform: uppercase;
            font-size: 14px;
            letter-spacing: 1px;
            border-bottom: 3px solid rgba(255, 255, 255, 0.1);
        }

        .data-table th:first-child {
            border-radius: var(--border-radius-sm) 0 0 0;
        }

        .data-table th:last-child {
            border-radius: 0 var(--border-radius-sm) 0 0;
        }

        .data-table tbody tr {
            border-bottom: 1px solid rgba(226, 232, 240, 0.3);
            transition: var(--transition);
            animation: fadeInUp 0.6s ease-out forwards;
            opacity: 0;
            transform: translateY(20px);
        }

        .data-table tbody tr:nth-child(1) { animation-delay: 0.5s; }
        .data-table tbody tr:nth-child(2) { animation-delay: 0.6s; }
        .data-table tbody tr:nth-child(3) { animation-delay: 0.7s; }
        .data-table tbody tr:nth-child(4) { animation-delay: 0.8s; }

        .data-table tbody tr:hover {
            background: linear-gradient(165deg, rgba(248, 250, 252, 0.85), rgba(241, 245, 249, 0.7));
            transform: translateY(-4px);
            box-shadow: var(--shadow-sm);
        }

        .data-table td {
            padding: 22px 20px;
            color: var(--dark);
            font-weight: 500;
            position: relative;
        }

        /* Premium Badge Styles */
        .status-badge {
            padding: 10px 22px;
            border-radius: 30px;
            font-size: 13px;
            font-weight: 800;
            text-transform: uppercase;
            letter-spacing: 0.5px;
            display: inline-flex;
            align-items: center;
            gap: 8px;
            border: 2px solid transparent;
            backdrop-filter: blur(10px);
            box-shadow: 0 4px 16px rgba(0, 0, 0, 0.08);
            transition: var(--transition);
        }

        .status-badge:hover {
            transform: translateY(-2px) scale(1.05);
        }

        .badge-active {
            background: linear-gradient(165deg, rgba(46, 204, 113, 0.15), rgba(46, 204, 113, 0.05));
            color: #065f46;
            border-color: rgba(46, 204, 113, 0.2);
        }

        .badge-pending {
            background: linear-gradient(165deg, rgba(243, 156, 18, 0.15), rgba(243, 156, 18, 0.05));
            color: #92400e;
            border-color: rgba(243, 156, 18, 0.2);
        }

        .badge-blocked {
            background: linear-gradient(165deg, rgba(231, 76, 60, 0.15), rgba(231, 76, 60, 0.05));
            color: #991b1b;
            border-color: rgba(231, 76, 60, 0.2);
        }

        .status-badge i {
            font-size: 8px;
            animation: pulse 2s infinite;
        }

        /* Premium Action Buttons */
        .action-buttons {
            display: flex;
            gap: 12px;
            flex-wrap: wrap;
        }

        .action-btn {
            padding: 10px 20px;
            border-radius: var(--border-radius-sm);
            border: none;
            font-size: 13px;
            font-weight: 800;
            cursor: pointer;
            display: flex;
            align-items: center;
            gap: 8px;
            transition: var(--transition);
            text-decoration: none;
            position: relative;
            overflow: hidden;
            letter-spacing: 0.3px;
        }

        .action-btn::before {
            content: '';
            position: absolute;
            top: 0;
            left: -100%;
            width: 100%;
            height: 100%;
            background: linear-gradient(90deg, transparent, rgba(255,255,255,0.3), transparent);
            transition: 0.6s;
        }

        .action-btn:hover::before {
            left: 100%;
        }

        .action-btn:hover {
            transform: translateY(-3px) scale(1.05);
            box-shadow: 0 8px 24px rgba(0, 0, 0, 0.15);
        }

        .btn-view {
            background: linear-gradient(165deg, rgba(67, 97, 238, 0.1), rgba(67, 97, 238, 0.05));
            color: var(--primary);
            border: 2px solid rgba(67, 97, 238, 0.2);
        }

        .btn-edit {
            background: linear-gradient(165deg, rgba(46, 204, 113, 0.1), rgba(46, 204, 113, 0.05));
            color: #065f46;
            border: 2px solid rgba(46, 204, 113, 0.2);
        }

        .btn-approve {
            background: linear-gradient(165deg, var(--success), #27ae60);
            color: white;
            box-shadow: 0 6px 20px rgba(46, 204, 113, 0.3);
            border: 2px solid rgba(255, 255, 255, 0.3);
        }

        .btn-approve:hover {
            box-shadow: 0 12px 32px rgba(46, 204, 113, 0.4);
        }

        .btn-block {
            background: linear-gradient(165deg, var(--danger), #c0392b);
            color: white;
            box-shadow: 0 6px 20px rgba(231, 76, 60, 0.3);
            border: 2px solid rgba(255, 255, 255, 0.3);
        }

        .btn-block:hover {
            box-shadow: 0 12px 32px rgba(231, 76, 60, 0.4);
        }

        /* Premium Empty State */
        .empty-state {
            text-align: center;
            padding: 80px 40px;
            background: linear-gradient(165deg, rgba(248, 250, 252, 0.85), rgba(241, 245, 249, 0.7));
            backdrop-filter: blur(30px);
            border-radius: var(--border-radius);
            border: 2px dashed rgba(226, 232, 240, 0.6);
            position: relative;
            overflow: hidden;
        }

        .empty-state::before {
            content: '';
            position: absolute;
            inset: 0;
            background: linear-gradient(45deg, transparent 40%, rgba(255,255,255,0.3) 50%, transparent 60%);
            animation: shineEffect 3s infinite;
        }

        .empty-icon {
            width: 120px;
            height: 120px;
            background: linear-gradient(165deg, rgba(226, 232, 240, 0.85), rgba(203, 213, 224, 0.7));
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            margin: 0 auto 30px;
            color: var(--gray);
            font-size: 48px;
            box-shadow: 0 16px 40px rgba(0, 0, 0, 0.12);
            animation: float 4s ease-in-out infinite;
        }

        .empty-title {
            font-size: 32px;
            background: linear-gradient(165deg, var(--dark), #334155);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            margin-bottom: 16px;
            font-weight: 900;
            letter-spacing: -0.5px;
        }

        .empty-message {
            color: var(--gray);
            font-size: 18px;
            margin-bottom: 35px;
            max-width: 500px;
            margin-left: auto;
            margin-right: auto;
            line-height: 1.6;
        }

        /* Premium Animations */
        @keyframes fadeInUp {
            from {
                opacity: 0;
                transform: translateY(40px);
            }
            to {
                opacity: 1;
                transform: translateY(0);
            }
        }

        @keyframes slideInDown {
            from {
                opacity: 0;
                transform: translateY(-40px) scale(0.95);
            }
            to {
                opacity: 1;
                transform: translateY(0) scale(1);
            }
        }

        @keyframes gradientShift {
            0% { background-position: 0% 50%; }
            50% { background-position: 100% 50%; }
            100% { background-position: 0% 50%; }
        }

        @keyframes shineEffect {
            to {
                transform: translateX(100%);
            }
        }

        @keyframes pulse {
            0%, 100% {
                opacity: 1;
                transform: scale(1);
            }
            50% {
                opacity: 0.7;
                transform: scale(1.1);
            }
        }

        @keyframes float {
            0%, 100% {
                transform: translateY(0) rotate(0deg);
            }
            50% {
                transform: translateY(-15px) rotate(5deg);
            }
        }

        /* Responsive Design */
        @media (max-width: 1400px) {
            .container {
                padding: 0 20px;
            }
        }

        @media (max-width: 1200px) {
            .search-box {
                min-width: 350px;
            }
        }

        @media (max-width: 992px) {
            body {
                padding: 20px;
            }
            
            .header-content {
                flex-direction: column;
                align-items: flex-start;
                gap: 24px;
            }
            
            .header-actions {
                width: 100%;
                justify-content: flex-start;
            }
            
            .stats-grid {
                grid-template-columns: repeat(2, 1fr);
            }
            
            .controls-bar {
                flex-direction: column;
            }
            
            .search-box {
                min-width: 100%;
            }
        }

        @media (max-width: 768px) {
            .dashboard-header {
                padding: 28px;
            }
            
            .stats-grid {
                grid-template-columns: 1fr;
            }
            
            .stat-info p {
                font-size: 36px;
            }
            
            .table-container {
                padding: 24px;
                overflow-x: auto;
            }
            
            .data-table {
                min-width: 1000px;
            }
            
            .page-title h1 {
                font-size: 28px;
            }
            
            .page-title i {
                width: 60px;
                height: 60px;
                font-size: 26px;
            }
        }

        @media (max-width: 576px) {
            body {
                padding: 15px;
            }
            
            .dashboard-header {
                padding: 24px;
            }
            
            .btn {
                width: 100%;
                justify-content: center;
            }
            
            .header-actions {
                flex-direction: column;
            }
            
            .empty-icon {
                width: 100px;
                height: 100px;
                font-size: 40px;
            }
            
            .empty-title {
                font-size: 28px;
            }
            
            .empty-message {
                font-size: 16px;
            }
        }

        /* Custom Scrollbar */
        ::-webkit-scrollbar {
            width: 12px;
            height: 12px;
        }

        ::-webkit-scrollbar-track {
            background: rgba(241, 245, 249, 0.7);
            border-radius: 10px;
            backdrop-filter: blur(10px);
            border: 1px solid rgba(226, 232, 240, 0.5);
        }

        ::-webkit-scrollbar-thumb {
            background: linear-gradient(165deg, var(--primary), var(--primary-light));
            border-radius: 10px;
            border: 3px solid transparent;
            background-clip: padding-box;
        }

        ::-webkit-scrollbar-thumb:hover {
            background: linear-gradient(165deg, var(--primary-light), var(--primary));
        }

        /* User Avatar in Table */
        .user-avatar {
            width: 48px;
            height: 48px;
            border-radius: 14px;
            background: linear-gradient(165deg, var(--primary), var(--primary-light));
            color: white;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 20px;
            font-weight: 700;
            margin-right: 15px;
            box-shadow: 0 6px 20px rgba(67, 97, 238, 0.3);
        }

        .user-info {
            display: flex;
            align-items: center;
        }

        .user-name {
            font-weight: 800;
            color: var(--dark);
            font-size: 16px;
            margin-bottom: 4px;
        }

        /* Toast Notification */
        .toast-container {
            position: fixed;
            top: 40px;
            right: 40px;
            z-index: 9999;
            display: flex;
            flex-direction: column;
            gap: 20px;
            max-width: 400px;
        }

        .toast {
            background: linear-gradient(165deg, rgba(255, 255, 255, 0.95), rgba(255, 255, 255, 0.9));
            backdrop-filter: blur(30px);
            border-radius: var(--border-radius);
            padding: 24px 30px;
            box-shadow: var(--shadow-xl);
            border: 1px solid rgba(255, 255, 255, 0.6);
            animation: slideInRight 0.4s ease;
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 20px;
            border-left: 6px solid var(--success);
            position: relative;
            overflow: hidden;
        }

        .toast::before {
            content: '';
            position: absolute;
            inset: 0;
            background: linear-gradient(45deg, transparent 40%, rgba(255,255,255,0.3) 50%, transparent 60%);
            transform: translateX(-100%);
        }

        .toast.show::before {
            animation: shineEffect 2s forwards;
        }

        .toast.success { border-left-color: var(--success); }
        .toast.error { border-left-color: var(--danger); }
        .toast.warning { border-left-color: var(--warning); }
        .toast.info { border-left-color: var(--primary); }

        @keyframes slideInRight {
            from {
                opacity: 0;
                transform: translateX(100px) scale(0.9);
            }
            to {
                opacity: 1;
                transform: translateX(0) scale(1);
            }
        }

        /* Loading Skeleton */
        .loading-skeleton {
            background: linear-gradient(90deg, 
                rgba(255, 255, 255, 0.1) 25%, 
                rgba(255, 255, 255, 0.3) 50%, 
                rgba(255, 255, 255, 0.1) 75%);
            background-size: 200% 100%;
            animation: shimmer 1.5s infinite;
            border-radius: var(--border-radius-sm);
        }

        @keyframes shimmer {
            0% {
                background-position: -200% 0;
            }
            100% {
                background-position: 200% 0;
            }
        }
    </style>
</head>
<body>
    <div class="container">
        <!-- Premium Header -->
        <div class="dashboard-header">
            <div class="header-content">
                <div class="page-title">
                    <i class="fas fa-users-cog"></i>
                    <h1>User Management</h1>
                </div>
                <div class="header-actions">
                    <button class="btn btn-export" onclick="exportUsers()">
                        <i class="fas fa-download"></i> Export Users
                    </button>
                    <button class="btn btn-primary" onclick="addNewUser()">
                        <i class="fas fa-user-plus"></i> Add User
                    </button>
                </div>
            </div>

            <!-- Premium Stats Cards -->
            <div class="stats-grid">
                <div class="stat-card total">
                    <div class="stat-icon total">
                        <i class="fas fa-users"></i>
                    </div>
                    <div class="stat-info">
                        <h3>Total Users</h3>
                        <p><%= totalCount %></p>
                    </div>
                </div>
                <div class="stat-card active">
                    <div class="stat-icon active">
                        <i class="fas fa-user-check"></i>
                    </div>
                    <div class="stat-info">
                        <h3>Active</h3>
                        <p><%= activeCount %></p>
                    </div>
                </div>
                <div class="stat-card pending">
                    <div class="stat-icon pending">
                        <i class="fas fa-clock"></i>
                    </div>
                    <div class="stat-info">
                        <h3>Pending</h3>
                        <p><%= pendingCount %></p>
                    </div>
                </div>
                <div class="stat-card blocked">
                    <div class="stat-icon blocked">
                        <i class="fas fa-user-slash"></i>
                    </div>
                    <div class="stat-info">
                        <h3>Blocked</h3>
                        <p><%= blockedCount %></p>
                    </div>
                </div>
            </div>

            <!-- Premium Search and Filters -->
            <div class="controls-bar">
                <div class="search-box">
                    <i class="fas fa-search search-icon"></i>
                    <input type="text" class="search-input" id="searchInput" placeholder="Search users by name, email, phone, or address...">
                </div>
                <select class="filter-select" id="statusFilter" onchange="filterUsers()">
                    <option value="">All Status</option>
                    <option value="active">Active</option>
                    <option value="pending">Pending</option>
                    <option value="blocked">Blocked</option>
                </select>
            </div>
        </div>

        <!-- Premium Table Container -->
        <div class="table-container">
            <% if (rs != null && totalCount > 0) { %>
            <table class="data-table" id="usersTable">
                <thead>
                    <tr>
                        <th>ID</th>
                        <th>Name</th>
                        <th>Contact Information</th>
                        <th>Aadhar Number</th>
                        <th>Status</th>
                        <th>Address</th>
                        <th>Actions</th>
                    </tr>
                </thead>
                <tbody>
                    <% 
                    while (rs.next()) { 
                        String status = rs.getString("status").toLowerCase();
                        String badgeClass = "status-badge badge-" + status;
                        String ownerName = rs.getString("name");
                        String initials = "";
                        if (ownerName != null && !ownerName.trim().isEmpty()) {
                            String[] nameParts = ownerName.split(" ");
                            for (String part : nameParts) {
                                if (!part.isEmpty()) {
                                    initials += part.substring(0, 1).toUpperCase();
                                }
                            }
                            if (initials.length() > 2) {
                                initials = initials.substring(0, 2);
                            }
                        } else {
                            initials = "OU";
                        }
                    %>
                    <tr data-status="<%= status %>">
                        <td><strong>#<%= rs.getInt("owner_id") %></strong></td>
                        <td>
                            <div class="user-info">
                                <div class="user-avatar">
                                    <%= initials %>
                                </div>
                                <div>
                                    <div class="user-name"><%= ownerName %></div>
                                    <div style="font-size: 13px; color: var(--gray);">
                                        Owner #<%= rs.getInt("owner_id") %>
                                    </div>
                                </div>
                            </div>
                        </td>
                        <td>
                            <div style="margin-bottom: 10px;">
                                <i class="fas fa-envelope" style="color: var(--primary); margin-right: 10px; font-size: 14px;"></i>
                                <span style="font-size: 14px; color: var(--dark);"><%= rs.getString("email") %></span>
                            </div>
                            <div>
                                <i class="fas fa-phone" style="color: var(--success); margin-right: 10px; font-size: 14px;"></i>
                                <span style="font-size: 14px; color: var(--dark);"><%= rs.getString("phone") %></span>
                            </div>
                        </td>
                        <td>
                            <div style="background: linear-gradient(165deg, rgba(248, 250, 252, 0.85), rgba(241, 245, 249, 0.7)); 
                                 padding: 10px 16px; border-radius: var(--border-radius-sm); 
                                 border: 1px solid rgba(226, 232, 240, 0.5); font-family: 'Courier New', monospace;
                                 font-weight: 600; color: var(--dark);">
                                <%= rs.getString("aadhar_number") %>
                            </div>
                        </td>
                        <td>
                            <span class="<%= badgeClass %>">
                                <i class="fas fa-circle"></i>
                                <%= status.toUpperCase() %>
                            </span>
                        </td>
                        <td>
                            <div style="max-width: 240px; padding: 10px 14px; 
                                 background: linear-gradient(165deg, rgba(248, 250, 252, 0.85), rgba(241, 245, 249, 0.7));
                                 border-radius: var(--border-radius-sm); border: 1px solid rgba(226, 232, 240, 0.5);">
                                <i class="fas fa-map-marker-alt" style="color: var(--danger); margin-right: 10px; font-size: 14px;"></i>
                                <span style="font-size: 14px; color: var(--dark);"><%= rs.getString("property_address") %></span>
                            </div>
                        </td>
                        <td>
                            <div class="action-buttons">
                                <button class="action-btn btn-view" onclick="viewUser(<%= rs.getInt("owner_id") %>)" title="View Details">
                                    <i class="fas fa-eye"></i> View
                                </button>
                                <% if ("pending".equalsIgnoreCase(status)) { %>
                                <form action="<%= request.getContextPath() %>/ApproveOwnerServlet"
                                      method="get"
                                      style="display:inline;">
                                
                                    <input type="hidden" name="owner_id"
                                           value="<%= rs.getInt("owner_id") %>">
                                
                                    <button type="submit"
                                            class="action-btn btn-approve"
                                            title="Approve User">
                                        <i class="fas fa-check"></i> Approve
                                    </button>
                                </form>
                                <% } else if ("active".equalsIgnoreCase(status)) { %>
                                <button class="action-btn btn-block" onclick="blockUser(<%= rs.getInt("owner_id") %>)" title="Block User">
                                    <i class="fas fa-ban"></i> Block
                                </button>
                                <% } else if ("blocked".equalsIgnoreCase(status)) { %>
                                <button class="action-btn btn-approve" onclick="unblockUser(<%= rs.getInt("owner_id") %>)" title="Unblock User">
                                    <i class="fas fa-check-circle"></i> Unblock
                                </button>
                                <% } %>
                            </div>
                        </td>
                    </tr>
                    <% } %>
                </tbody>
            </table>
            <% } else { %>
            <div class="empty-state">
                <div class="empty-icon">
                    <i class="fas fa-users-slash"></i>
                </div>
                <h2 class="empty-title">No Users Found</h2>
                <p class="empty-message">There are no users in the system yet. Add your first user to get started.</p>
                <button class="btn btn-primary" onclick="addNewUser()">
                    <i class="fas fa-user-plus"></i> Add First User
                </button>
            </div>
            <% } %>
        </div>
    </div>

    <!-- Toast Container -->
    <div class="toast-container" id="toastContainer"></div>

    <script>
        // Premium Toast Manager
        class ToastManager {
    static showToast(title, message, type = 'success', duration = 5000) {

        let iconClass = 'fa-info-circle';
        let color = 'var(--primary)';

        if (type === 'success') {
            iconClass = 'fa-check-circle';
            color = 'var(--success)';
        } else if (type === 'error') {
            iconClass = 'fa-exclamation-circle';
            color = 'var(--danger)';
        } else if (type === 'warning') {
            iconClass = 'fa-exclamation-triangle';
            color = 'var(--warning)';
        }

        let toastContainer = document.getElementById('toastContainer');
        if (!toastContainer) {
            toastContainer = document.createElement('div');
            toastContainer.className = 'toast-container';
            toastContainer.id = 'toastContainer';
            document.body.appendChild(toastContainer);
        }

        const toast = document.createElement('div');
        toast.className = 'toast ' + type;

        toast.innerHTML =
            '<div style="display:flex;align-items:center;gap:20px;">' +
                '<i class="fas ' + iconClass + '" style="font-size:24px;color:' + color + ';"></i>' +
                '<div>' +
                    '<h4 style="font-weight:900;margin-bottom:6px;">' + title + '</h4>' +
                    '<p style="margin:0;color:var(--gray);">' + message + '</p>' +
                '</div>' +
            '</div>' +
            '<button onclick="this.parentElement.remove()" style="background:none;border:none;font-size:18px;">' +
                '<i class="fas fa-times"></i>' +
            '</button>';

        toastContainer.appendChild(toast);

        setTimeout(() => toast.classList.add('show'), 10);

        setTimeout(() => {
            if (toast.parentElement) toast.remove();
        }, duration);
    }
}
        // Search functionality
        document.getElementById('searchInput').addEventListener('input', function() {
            filterUsers();
        });

        function filterUsers() {
            const searchTerm = document.getElementById('searchInput').value.toLowerCase();
            const statusFilter = document.getElementById('statusFilter').value;
            
            const rows = document.querySelectorAll('#usersTable tbody tr');
            let visibleCount = 0;
            
            rows.forEach(row => {
                const rowText = row.textContent.toLowerCase();
                const rowStatus = row.getAttribute('data-status');
                
                const matchesSearch = !searchTerm || rowText.includes(searchTerm);
                const matchesStatus = !statusFilter || rowStatus === statusFilter;
                
                if (matchesSearch && matchesStatus) {
                    row.style.display = '';
                    visibleCount++;
                } else {
                    row.style.display = 'none';
                }
            });
            
            // Update table header count
            const table = document.getElementById('usersTable');
            if (table) {
                const thead = table.querySelector('thead');
                if (thead) {
                    const countSpan = thead.querySelector('.user-count') || document.createElement('span');
                    countSpan.className = 'user-count';
                    countSpan.textContent = ` (${visibleCount} users)`;
                    countSpan.style.fontSize = '13px';
                    countSpan.style.fontWeight = '600';
                    countSpan.style.color = 'rgba(255, 255, 255, 0.8)';
                    countSpan.style.marginLeft = '10px';
                    
                    const th = thead.querySelector('th');
                    if (th && !th.querySelector('.user-count')) {
                        th.appendChild(countSpan);
                    }
                }
            }
            
            // Update stats with filtered count
            const totalStat = document.querySelector('.stat-card.total .stat-info p');
            if (totalStat && visibleCount > 0) {
                totalStat.textContent = visibleCount;
                totalStat.style.color = 'var(--primary)';
                setTimeout(() => {
                    totalStat.style.color = '';
                }, 1000);
            }
        }

        // User action functions with premium UI
        function viewUser(userId) {
            ToastManager.showToast('View User', `Loading details for user #${userId}...`, 'info', 2000);
            // In real application: fetch user details and show modal
            setTimeout(() => {
                ToastManager.showToast('User Details', `Showing details for user #${userId}`, 'success', 3000);
            }, 500);
        }

        function approveUser(userId) {
            if (showPremiumConfirm(`Approve user #${userId}?`, 'This will grant the user full system access.', 'Approve')) {
                ToastManager.showToast('Processing', `Approving user #${userId}...`, 'info', 2000);
                // In real application: send approval request
                setTimeout(() => {
                    ToastManager.showToast('Success', `User #${userId} approved successfully!`, 'success');
                    // location.reload();
                }, 1500);
            }
        }

        function blockUser(userId) {
            if (showPremiumConfirm(`Block user #${userId}?`, 'This will prevent the user from accessing the system.', 'Block')) {
                ToastManager.showToast('Processing', `Blocking user #${userId}...`, 'warning', 2000);
                // In real application: send block request
                setTimeout(() => {
                    ToastManager.showToast('Blocked', `User #${userId} has been blocked.`, 'error');
                    // location.reload();
                }, 1500);
            }
        }

        function unblockUser(userId) {
            if (showPremiumConfirm(`Unblock user #${userId}?`, 'This will restore user access to the system.', 'Unblock')) {
                ToastManager.showToast('Processing', `Unblocking user #${userId}...`, 'info', 2000);
                // In real application: send unblock request
                setTimeout(() => {
                    ToastManager.showToast('Unblocked', `User #${userId} has been unblocked.`, 'success');
                    // location.reload();
                }, 1500);
            }
        }

        function addNewUser() {
            ToastManager.showToast('Add User', 'Opening user creation form...', 'info', 2000);
            // In real application: open modal or redirect
        }

        function exportUsers() {
            ToastManager.showToast('Export Users', 'Generating user report...', 'info', 2000);
            // In real application: generate and download file
            setTimeout(() => {
                ToastManager.showToast('Export Complete', 'User report downloaded successfully!', 'success');
            }, 1500);
        }

        /// Premium confirmation modal
function showPremiumConfirm(title, message, action) {
    return new Promise((resolve) => {

        const modal = document.createElement('div');

        modal.style.cssText = `
            position: fixed;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            background: rgba(0, 0, 0, 0.6);
            backdrop-filter: blur(10px);
            display: flex;
            align-items: center;
            justify-content: center;
            z-index: 9999;
            animation: fadeInUp 0.4s cubic-bezier(0.4, 0, 0.2, 1);
        `;

        const isPositive = (action === 'Approve' || action === 'Unblock');

        const gradientColor = isPositive
            ? 'var(--success), #27ae60'
            : 'var(--danger), #c0392b';

        const shadowColor = isPositive
            ? '46, 204, 113'
            : '231, 76, 60';

        const iconClass = isPositive
            ? 'fa-check-circle'
            : 'fa-exclamation-triangle';

        const modalContent = `
            <div style="
                background: linear-gradient(165deg, rgba(255,255,255,0.95), rgba(255,255,255,0.9));
                backdrop-filter: blur(30px);
                border-radius: 16px;
                padding: 40px;
                width: 90%;
                max-width: 480px;
                box-shadow: 0 30px 80px rgba(0,0,0,0.25);
                position: relative;
                overflow: hidden;
            ">

                <div style="
                    position:absolute;
                    top:0;
                    left:0;
                    right:0;
                    height:6px;
                    background: linear-gradient(90deg, ${gradientColor});
                "></div>

                <div style="text-align:center; margin-bottom:30px;">
                    <div style="
                        width:80px;
                        height:80px;
                        background: linear-gradient(165deg, ${gradientColor});
                        border-radius:50%;
                        display:flex;
                        align-items:center;
                        justify-content:center;
                        margin:0 auto 25px;
                        color:white;
                        font-size:32px;
                        box-shadow: 0 12px 40px rgba(${shadowColor},0.4);
                    ">
                        <i class="fas ${iconClass}"></i>
                    </div>

                    <h3 style="font-size:24px; font-weight:900; margin-bottom:15px;">
                        ${title}
                    </h3>

                    <p style="font-size:16px; margin-bottom:10px;">
                        ${message}
                    </p>

                    <p style="font-size:14px; opacity:0.7;">
                        This action cannot be undone.
                    </p>
                </div>

                <div style="display:flex; gap:20px;">
                    <button id="confirmCancel" style="
                        flex:1;
                        padding:16px;
                        border-radius:12px;
                        border:2px solid #e2e8f0;
                        background:#f1f5f9;
                        font-weight:800;
                        cursor:pointer;
                    ">
                        Cancel
                    </button>

                    <button id="confirmProceed" style="
                        flex:1;
                        padding:16px;
                        border-radius:12px;
                        border:none;
                        color:white;
                        font-weight:800;
                        cursor:pointer;
                        background: linear-gradient(165deg, ${gradientColor});
                        box-shadow: 0 12px 40px rgba(${shadowColor},0.35);
                    ">
                        ${action}
                    </button>
                </div>
            </div>
        `;

        modal.innerHTML = modalContent;
        document.body.appendChild(modal);

        modal.querySelector('#confirmCancel').onclick = () => {
            modal.remove();
            resolve(false);
        };

        modal.querySelector('#confirmProceed').onclick = () => {
            modal.remove();
            resolve(true);
        };

        modal.onclick = (e) => {
            if (e.target === modal) {
                modal.remove();
                resolve(false);
            }
        };
    });
}


        // Initialize page
        document.addEventListener('DOMContentLoaded', function() {
            filterUsers();
            
            // Add hover effects to stat cards
            const statCards = document.querySelectorAll('.stat-card');
            statCards.forEach(card => {
                card.addEventListener('mouseenter', () => {
                    card.style.transform = card.style.transform.replace(/scale\([^)]*\)/, 'scale(1.05)');
                });
                card.addEventListener('mouseleave', () => {
                    card.style.transform = card.style.transform.replace(/scale\([^)]*\)/, 'scale(1)');
                });
            });
            
            // Check for URL parameters to show toast
            const urlParams = new URLSearchParams(window.location.search);
            if (urlParams.has('approved')) {
                ToastManager.showToast('User Approved', 'User has been approved successfully!', 'success');
            } else if (urlParams.has('blocked')) {
                ToastManager.showToast('User Blocked', 'User has been blocked successfully!', 'error');
            } else if (urlParams.has('unblocked')) {
                ToastManager.showToast('User Unblocked', 'User access has been restored!', 'success');
            }
            
            // Real-time updates simulation
            setInterval(() => {
                const randomStat = Math.floor(Math.random() * 4);
                const statCards = document.querySelectorAll('.stat-card .stat-info p');
                if (statCards[randomStat]) {
                    const currentValue = parseInt(statCards[randomStat].textContent);
                    if (Math.random() > 0.7 && currentValue < 100) {
                        const newValue = currentValue + 1;
                        animateNumber(statCards[randomStat], currentValue, newValue);
                    }
                }
            }, 30000);
        });

        function animateNumber(element, start, end) {
            const duration = 1000;
            const steps = 30;
            const increment = (end - start) / steps;
            let currentStep = 0;
            let currentDisplay = start;
            
            const timer = setInterval(() => {
                currentStep++;
                currentDisplay += increment;
                
                if (currentStep === steps) {
                    element.textContent = end;
                    clearInterval(timer);
                    // Add animation effect
                    element.style.transform = 'scale(1.3)';
                    element.style.color = 'var(--primary)';
                    setTimeout(() => {
                        element.style.transform = 'scale(1)';
                        element.style.color = '';
                    }, 500);
                } else {
                    element.textContent = Math.round(currentDisplay);
                }
            }, duration / steps);
        }
    </script>
</body>
</html>

<%
// Close database resources
try {
    if (rs != null) rs.close();
    if (ps != null) ps.close();
    if (con != null) con.close();
} catch (SQLException e) {
    e.printStackTrace();
}
%>