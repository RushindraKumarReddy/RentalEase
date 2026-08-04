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
int terminatedCount = 0;
int totalCount = 0;

try {
    con = DriverManager.getConnection(
        "jdbc:mysql://localhost:3306/rental_management","root","root");

    // Get counts for each status
    PreparedStatement countPs = con.prepareStatement(
        "SELECT status, COUNT(*) as count FROM agreement GROUP BY status");
    ResultSet countRs = countPs.executeQuery();
    
    while (countRs.next()) {
        String status = countRs.getString("status");
        int count = countRs.getInt("count");
        totalCount += count;
        
        if ("Active".equalsIgnoreCase(status)) {
            activeCount = count;
        } else if ("Terminated".equalsIgnoreCase(status)) {
            terminatedCount = count;
        }
    }
    countRs.close();
    countPs.close();

    // Original query
    ps = con.prepareStatement(
        "SELECT a.agreement_id, a.agreement_type, a.status, pr.agreement_file, " +
        "o.name AS owner, t.name AS tenant, p.title, a.start_date " +
        "FROM agreement a " +
        "JOIN property_request pr ON a.request_id = pr.request_id " +
        "JOIN owner o ON pr.owner_id = o.owner_id " +
        "JOIN tenant t ON pr.tenant_id = t.tenant_id " +
        "JOIN properties p ON pr.property_id = p.property_id " +
        "ORDER BY a.start_date DESC");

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
    <title>Rental Agreements | Admin Dashboard</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    <style>
        :root {
            --primary: #3498db;
            --primary-light: #5dade2;
            --primary-dark: #2980b9;
            --secondary: #2c3e50;
            --success: #2ecc71;
            --danger: #e74c3c;
            --warning: #f39c12;
            --light: #f8fafc;
            --gray: #95a5a6;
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
                radial-gradient(circle at 15% 85%, rgba(52, 152, 219, 0.15) 0%, transparent 55%),
                radial-gradient(circle at 85% 15%, rgba(46, 204, 113, 0.12) 0%, transparent 55%),
                radial-gradient(circle at 50% 50%, rgba(243, 156, 18, 0.08) 0%, transparent 60%);
            pointer-events: none;
            z-index: -1;
        }

        .container {
            max-width: 1600px;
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
                #3498db 0%, 
                #2980b9 25%, 
                #5dade2 50%, 
                #3498db 75%, 
                #2980b9 100%);
            background-size: 200% auto;
            animation: gradientShift 8s ease infinite;
        }

        .header-top {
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
            background: linear-gradient(165deg, var(--secondary), #34495e);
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
            box-shadow: 0 12px 40px rgba(52, 152, 219, 0.35);
        }

        /* Premium Stats Cards */
        .stats-container {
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
            position: relative;
            overflow: hidden;
            cursor: pointer;
            transition: var(--transition);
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
        .stat-card.terminated::after { background: linear-gradient(90deg, var(--danger), #c0392b); }

        .stat-content {
            display: flex;
            justify-content: space-between;
            align-items: center;
        }

        .stat-info h3 {
            font-size: 15px;
            color: var(--gray);
            text-transform: uppercase;
            letter-spacing: 1.5px;
            margin-bottom: 8px;
            font-weight: 800;
        }

        .stat-info .count {
            font-size: 40px;
            font-weight: 900;
            background: linear-gradient(165deg, var(--secondary), #34495e);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            line-height: 1;
        }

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
        .stat-icon.terminated { background: linear-gradient(165deg, var(--danger), #c0392b); }

        /* Premium Filters */
        .filters-bar {
            background: linear-gradient(165deg, rgba(255, 255, 255, 0.92), rgba(255, 255, 255, 0.78));
            backdrop-filter: blur(30px);
            border-radius: var(--border-radius);
            padding: 28px;
            margin-bottom: 30px;
            box-shadow: var(--shadow-md);
            border: 1px solid rgba(255, 255, 255, 0.6);
            display: flex;
            gap: 24px;
            flex-wrap: wrap;
            animation: fadeInUp 0.8s cubic-bezier(0.4, 0, 0.2, 1) 0.3s both;
        }

        .filter-group {
            flex: 1;
            min-width: 240px;
        }

        .filter-label {
            display: block;
            font-size: 14px;
            font-weight: 700;
            color: var(--secondary);
            margin-bottom: 12px;
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .filter-select {
            width: 100%;
            padding: 16px 20px;
            border: 1px solid rgba(226, 232, 240, 0.6);
            border-radius: var(--border-radius-sm);
            font-size: 15px;
            background: linear-gradient(165deg, rgba(248, 250, 252, 0.85), rgba(241, 245, 249, 0.7));
            color: var(--secondary);
            font-weight: 600;
            transition: var(--transition);
            cursor: pointer;
        }

        .filter-select:focus {
            outline: none;
            border-color: var(--primary);
            box-shadow: 0 0 0 4px rgba(52, 152, 219, 0.15);
            background: white;
            transform: translateY(-2px);
        }

        .search-box {
            flex: 2;
            min-width: 400px;
            position: relative;
        }

        .search-input {
            width: 100%;
            padding: 16px 20px 16px 56px;
            border: 1px solid rgba(226, 232, 240, 0.6);
            border-radius: var(--border-radius-sm);
            font-size: 15px;
            background: linear-gradient(165deg, rgba(248, 250, 252, 0.85), rgba(241, 245, 249, 0.7));
            color: var(--secondary);
            transition: var(--transition);
        }

        .search-input:focus {
            outline: none;
            border-color: var(--primary);
            box-shadow: 0 0 0 4px rgba(52, 152, 219, 0.15);
            background: white;
            transform: translateY(-2px);
        }

        .search-icon {
            position: absolute;
            left: 20px;
            top: 50%;
            transform: translateY(-50%);
            color: var(--primary);
            font-size: 18px;
        }

        /* Premium Agreements Grid */
        .agreements-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(480px, 1fr));
            gap: 30px;
            animation: fadeInUp 0.8s cubic-bezier(0.4, 0, 0.2, 1) 0.4s both;
        }

        @media (max-width: 1200px) {
            .agreements-grid {
                grid-template-columns: repeat(auto-fill, minmax(420px, 1fr));
            }
        }

        @media (max-width: 768px) {
            .agreements-grid {
                grid-template-columns: 1fr;
            }
        }

        /* Premium Agreement Card */
        .agreement-card {
            background: linear-gradient(165deg, rgba(255, 255, 255, 0.92), rgba(255, 255, 255, 0.78));
            backdrop-filter: blur(30px);
            border-radius: var(--border-radius);
            overflow: hidden;
            box-shadow: var(--shadow-md);
            border: 1px solid rgba(255, 255, 255, 0.6);
            transition: var(--transition);
            position: relative;
            animation: fadeInUp 0.6s ease-out forwards;
            opacity: 0;
            transform: translateY(20px);
        }

        .agreement-card:nth-child(1) { animation-delay: 0.5s; }
        .agreement-card:nth-child(2) { animation-delay: 0.6s; }
        .agreement-card:nth-child(3) { animation-delay: 0.7s; }
        .agreement-card:nth-child(4) { animation-delay: 0.8s; }

        .agreement-card::before {
            content: '';
            position: absolute;
            inset: 0;
            background: linear-gradient(45deg, transparent 40%, rgba(255,255,255,0.3) 50%, transparent 60%);
            transform: translateX(-100%);
        }

        .agreement-card:hover::before {
            animation: shineEffect 1.5s forwards;
        }

        .agreement-card:hover {
            transform: translateY(-10px) scale(1.02);
            box-shadow: var(--shadow-xl);
        }

        .card-header {
            padding: 32px;
            background: linear-gradient(165deg, rgba(248, 250, 252, 0.85), rgba(241, 245, 249, 0.7));
            border-bottom: 1px solid rgba(226, 232, 240, 0.5);
            display: flex;
            justify-content: space-between;
            align-items: flex-start;
            position: relative;
            overflow: hidden;
        }

        .card-header::before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            height: 4px;
            background: linear-gradient(90deg, var(--primary), var(--primary-light));
        }

        .property-info h3 {
            font-size: 24px;
            font-weight: 900;
            color: var(--secondary);
            margin-bottom: 8px;
            letter-spacing: -0.3px;
        }

        .agreement-id {
            font-size: 14px;
            color: var(--gray);
            display: flex;
            align-items: center;
            gap: 8px;
            font-weight: 600;
            background: linear-gradient(165deg, rgba(241, 245, 249, 0.85), rgba(226, 232, 240, 0.7));
            padding: 8px 16px;
            border-radius: 20px;
            border: 1px solid rgba(226, 232, 240, 0.5);
            display: inline-block;
        }

        .status-badge {
            padding: 10px 24px;
            border-radius: 30px;
            font-size: 13px;
            font-weight: 800;
            text-transform: uppercase;
            letter-spacing: 0.5px;
            border: 2px solid transparent;
            backdrop-filter: blur(10px);
            box-shadow: 0 4px 16px rgba(0, 0, 0, 0.08);
            transition: var(--transition);
        }

        .status-badge:hover {
            transform: translateY(-2px) scale(1.05);
        }

        .status-active {
            background: linear-gradient(165deg, rgba(46, 204, 113, 0.15), rgba(46, 204, 113, 0.05));
            color: #065f46;
            border-color: rgba(46, 204, 113, 0.2);
        }

        .status-terminated {
            background: linear-gradient(165deg, rgba(231, 76, 60, 0.15), rgba(231, 76, 60, 0.05));
            color: #991b1b;
            border-color: rgba(231, 76, 60, 0.2);
        }

        .card-body {
            padding: 32px;
        }

        .info-row {
            display: flex;
            justify-content: space-between;
            margin-bottom: 20px;
            padding-bottom: 20px;
            border-bottom: 1px solid rgba(226, 232, 240, 0.5);
        }

        .info-row:last-child {
            margin-bottom: 0;
            padding-bottom: 0;
            border-bottom: none;
        }

        .info-label {
            font-size: 14px;
            color: var(--gray);
            font-weight: 700;
            text-transform: uppercase;
            letter-spacing: 0.5px;
            display: flex;
            align-items: center;
            gap: 8px;
        }

        .info-value {
            font-size: 18px;
            font-weight: 700;
            color: var(--secondary);
        }

        .owner-tenant-info {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 24px;
            margin-top: 24px;
        }

        .contact-card {
            background: linear-gradient(165deg, rgba(248, 250, 252, 0.85), rgba(241, 245, 249, 0.7));
            border-radius: var(--border-radius-sm);
            padding: 20px;
            border: 1px solid rgba(226, 232, 240, 0.5);
            transition: var(--transition);
        }

        .contact-card:hover {
            transform: translateY(-4px);
            border-color: var(--primary);
            box-shadow: var(--shadow-sm);
        }

        .contact-label {
            font-size: 12px;
            color: var(--gray);
            text-transform: uppercase;
            letter-spacing: 1px;
            margin-bottom: 8px;
            font-weight: 700;
        }

        .contact-name {
            font-size: 18px;
            font-weight: 800;
            color: var(--secondary);
            margin-bottom: 8px;
        }

        .contact-type {
            font-size: 14px;
            color: var(--primary);
            display: flex;
            align-items: center;
            gap: 8px;
            font-weight: 600;
        }

        .card-footer {
            padding: 24px 32px;
            border-top: 1px solid rgba(226, 232, 240, 0.5);
            background: linear-gradient(165deg, rgba(248, 250, 252, 0.85), rgba(241, 245, 249, 0.7));
            display: flex;
            justify-content: flex-end;
            gap: 16px;
        }

        .action-btn {
            padding: 12px 24px;
            border-radius: var(--border-radius-sm);
            border: none;
            font-size: 14px;
            font-weight: 800;
            cursor: pointer;
            display: flex;
            align-items: center;
            gap: 10px;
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

        .action-btn.view {
            background: linear-gradient(165deg, var(--primary), var(--primary-light));
            color: white;
            box-shadow: 0 6px 20px rgba(52, 152, 219, 0.3);
            border: 2px solid rgba(255, 255, 255, 0.3);
        }

        .action-btn.view:hover {
            box-shadow: 0 12px 32px rgba(52, 152, 219, 0.4);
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
            grid-column: 1 / -1;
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
            background: linear-gradient(165deg, var(--secondary), #34495e);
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

        .btn {
            padding: 16px 32px;
            border-radius: var(--border-radius);
            border: none;
            font-weight: 800;
            cursor: pointer;
            display: inline-flex;
            align-items: center;
            gap: 12px;
            transition: var(--transition);
            font-size: 15px;
            letter-spacing: 0.3px;
            position: relative;
            overflow: hidden;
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
            box-shadow: 0 12px 40px rgba(52, 152, 219, 0.35);
            border: 2px solid rgba(255, 255, 255, 0.3);
        }

        .btn-primary:hover {
            transform: translateY(-6px) scale(1.05);
            box-shadow: 0 20px 60px rgba(52, 152, 219, 0.45);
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
            .filters-bar {
                flex-direction: column;
            }
            
            .search-box, .filter-group {
                min-width: 100%;
            }
        }

        @media (max-width: 992px) {
            body {
                padding: 20px;
            }
            
            .dashboard-header {
                padding: 30px;
            }
            
            .stats-container {
                grid-template-columns: repeat(2, 1fr);
            }
            
            .page-title h1 {
                font-size: 30px;
            }
            
            .page-title i {
                width: 60px;
                height: 60px;
                font-size: 28px;
            }
        }

        @media (max-width: 768px) {
            .agreements-grid {
                grid-template-columns: 1fr;
            }
            
            .owner-tenant-info {
                grid-template-columns: 1fr;
            }
            
            .stats-container {
                grid-template-columns: 1fr;
            }
            
            .stat-info .count {
                font-size: 36px;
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

        @media (max-width: 576px) {
            body {
                padding: 15px;
            }
            
            .dashboard-header {
                padding: 24px;
            }
            
            .card-header {
                flex-direction: column;
                gap: 20px;
                align-items: flex-start;
            }
            
            .card-footer {
                flex-direction: column;
                gap: 12px;
            }
            
            .action-btn {
                width: 100%;
                justify-content: center;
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
            <div class="header-top">
                <div class="page-title">
                    <i class="fas fa-file-contract"></i>
                    <h1>Rental Agreements</h1>
                </div>
            </div>

            <!-- Premium Statistics Cards -->
            <div class="stats-container">
                <div class="stat-card total">
                    <div class="stat-content">
                        <div class="stat-info">
                            <h3>Total Agreements</h3>
                            <div class="count"><%= totalCount %></div>
                        </div>
                        <div class="stat-icon total">
                            <i class="fas fa-file-contract"></i>
                        </div>
                    </div>
                </div>
                <div class="stat-card active">
                    <div class="stat-content">
                        <div class="stat-info">
                            <h3>Active</h3>
                            <div class="count"><%= activeCount %></div>
                        </div>
                        <div class="stat-icon active">
                            <i class="fas fa-check-circle"></i>
                        </div>
                    </div>
                </div>
                <div class="stat-card terminated">
                    <div class="stat-content">
                        <div class="stat-info">
                            <h3>Terminated</h3>
                            <div class="count"><%= terminatedCount %></div>
                        </div>
                        <div class="stat-icon terminated">
                            <i class="fas fa-times-circle"></i>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Premium Filters -->
            <div class="filters-bar">
                <div class="search-box">
                    <i class="fas fa-search search-icon"></i>
                    <input type="text" class="search-input" id="searchInput" placeholder="Search agreements by property, owner, tenant...">
                </div>
                <div class="filter-group">
                    <label class="filter-label">
                        <i class="fas fa-filter"></i> Status
                    </label>
                    <select class="filter-select" id="statusFilter">
                        <option value="">All Status</option>
                        <option value="Active">Active</option>
                        <option value="Terminated">Terminated</option>
                        <option value="Pending">Pending</option>
                    </select>
                </div>
                <div class="filter-group">
                    <label class="filter-label">
                        <i class="fas fa-sort-amount-down"></i> Sort By
                    </label>
                    <select class="filter-select" id="sortFilter">
                        <option value="newest">Newest First</option>
                        <option value="oldest">Oldest First</option>
                        <option value="property">Property Name</option>
                    </select>
                </div>
            </div>
        </div>

        <!-- Premium Agreements Grid -->
        <div class="agreements-grid" id="agreementsContainer">
            <%
            SimpleDateFormat dateFormat = new SimpleDateFormat("MMM dd, yyyy");
            if (rs != null && totalCount > 0) {
                while (rs.next()) { 
                    String status = rs.getString("status");
                    String statusClass = "status-" + status.toLowerCase().replace(" ", "-");
                    String startDate = rs.getDate("start_date") != null ? 
                        dateFormat.format(rs.getDate("start_date")) : "N/A";
            %>
            <div class="agreement-card" data-status="<%= status %>" 
                 data-property="<%= rs.getString("title").toLowerCase() %>"
                 data-owner="<%= rs.getString("owner").toLowerCase() %>"
                 data-tenant="<%= rs.getString("tenant").toLowerCase() %>">
                <div class="card-header">
                    <div class="property-info">
                        <h3><%= rs.getString("title") %></h3>
                        <div class="agreement-id">
                            <i class="fas fa-hashtag"></i> Agreement #<%= rs.getInt("agreement_id") %>
                        </div>
                    </div>
                    <span class="status-badge <%= statusClass %>">
                        <i class="fas fa-circle" style="font-size: 8px; margin-right: 8px;"></i>
                        <%= status %>
                    </span>
                </div>
                
                <div class="card-body">
                    <div class="info-row">
                        <span class="info-label">
                            <i class="fas fa-file-signature"></i> Agreement Type
                        </span>
                        <span class="info-value"><%= rs.getString("agreement_type") %></span>
                    </div>
                    <div class="info-row">
                        <span class="info-label">
                            <i class="fas fa-calendar-alt"></i> Start Date
                        </span>
                        <span class="info-value"><%= startDate %></span>
                    </div>
                    
                    <div class="owner-tenant-info">
                        <div class="contact-card">
                            <div class="contact-label">Owner</div>
                            <div class="contact-name"><%= rs.getString("owner") %></div>
                            <div class="contact-type">
                                <i class="fas fa-user-tie"></i> Property Owner
                            </div>
                        </div>
                        <div class="contact-card">
                            <div class="contact-label">Tenant</div>
                            <div class="contact-name"><%= rs.getString("tenant") %></div>
                            <div class="contact-type">
                                <i class="fas fa-user"></i> Renter
                            </div>
                        </div>
                    </div>
                </div>
                
                <div class="card-footer">
                    <button class="action-btn view"
                            onclick="window.open('<%= request.getContextPath() %>/agreements/<%= rs.getString("agreement_file") %>', '_blank')">
                        <i class="fas fa-eye"></i> View Agreement
                    </button>
                </div>
            </div>
            <% 
                }
            } else if (totalCount == 0) { 
            %>
            <div class="empty-state">
                <div class="empty-icon">
                    <i class="fas fa-file-contract"></i>
                </div>
                <h2 class="empty-title">No Rental Agreements</h2>
                <p class="empty-message">There are no rental agreements in the system yet. Create your first agreement to get started.</p>
                <button class="btn btn-primary" onclick="createAgreement()">
                    <i class="fas fa-plus"></i> Create First Agreement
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

        const toastContainer =
            document.getElementById('toastContainer') ||
            (() => {
                const c = document.createElement('div');
                c.id = 'toastContainer';
                c.className = 'toast-container';
                document.body.appendChild(c);
                return c;
            })();

        // ✅ JS LOGIC (NO JSP EL)
        let iconClass, iconColor;

        if (type === 'success') {
            iconClass = 'fa-check-circle';
            iconColor = 'var(--success)';
        } else if (type === 'error') {
            iconClass = 'fa-exclamation-circle';
            iconColor = 'var(--danger)';
        } else if (type === 'warning') {
            iconClass = 'fa-exclamation-triangle';
            iconColor = 'var(--warning)';
        } else {
            iconClass = 'fa-info-circle';
            iconColor = 'var(--primary)';
        }

        const toast = document.createElement('div');
        toast.className = 'toast ' + type;

        // ✅ TEMPLATE STRING SAFE (ONLY VARIABLES)
        toast.innerHTML = `
            <div style="display:flex;align-items:center;gap:20px;">
                <i class="fas ${iconClass}"
                   style="font-size:24px;color:${iconColor};"></i>
                <div>
                    <h4 style="font-weight:900;margin-bottom:6px;font-size:16px;">
                        ${title}
                    </h4>
                    <p style="font-size:14px;margin:0;">
                        ${message}
                    </p>
                </div>
            </div>
            <button onclick="this.parentElement.remove()"
                style="background:none;border:none;font-size:18px;cursor:pointer;">
                <i class="fas fa-times"></i>
            </button>
        `;

        toastContainer.appendChild(toast);

        setTimeout(() => toast.classList.add('show'), 10);

        setTimeout(() => {
            if (toast.parentElement) toast.remove();
        }, duration);
    }
}

        // Initialize filtering
        document.addEventListener('DOMContentLoaded', function() {
            // Add event listeners for filtering
            document.getElementById('searchInput').addEventListener('input', filterAgreements);
            document.getElementById('statusFilter').addEventListener('change', filterAgreements);
            document.getElementById('sortFilter').addEventListener('change', sortAgreements);
            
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
            
            // Add hover effects to contact cards
            const contactCards = document.querySelectorAll('.contact-card');
            contactCards.forEach(card => {
                card.addEventListener('mouseenter', () => {
                    card.style.transform = 'translateY(-4px)';
                });
                card.addEventListener('mouseleave', () => {
                    card.style.transform = 'translateY(0)';
                });
            });
            
            // Check for URL parameters to show toast
            const urlParams = new URLSearchParams(window.location.search);
            if (urlParams.has('created')) {
                ToastManager.showToast('Agreement Created', 'New agreement created successfully!', 'success');
            } else if (urlParams.has('terminated')) {
                ToastManager.showToast('Agreement Terminated', 'Agreement has been terminated.', 'error');
            }
        });

        // Filter agreements
        function filterAgreements() {
            const searchTerm = document.getElementById('searchInput').value.toLowerCase();
            const statusFilter = document.getElementById('statusFilter').value;
            
            const cards = document.querySelectorAll('.agreement-card');
            let visibleCount = 0;
            
            cards.forEach(card => {
                const cardStatus = card.getAttribute('data-status');
                const cardProperty = card.getAttribute('data-property');
                const cardOwner = card.getAttribute('data-owner');
                const cardTenant = card.getAttribute('data-tenant');
                const cardText = card.textContent.toLowerCase();
                
                const matchesSearch = !searchTerm || 
                    cardText.includes(searchTerm) || 
                    cardProperty.includes(searchTerm) || 
                    cardOwner.includes(searchTerm) || 
                    cardTenant.includes(searchTerm);
                    
                const matchesStatus = !statusFilter || cardStatus === statusFilter;
                
                if (matchesSearch && matchesStatus) {
                    card.style.display = 'block';
                    card.style.animation = 'fadeInUp 0.4s ease-out';
                    visibleCount++;
                } else {
                    card.style.display = 'none';
                }
            });
            
            // Show empty state if no cards are visible
            const container = document.getElementById('agreementsContainer');
            const existingEmptyState = container.querySelector('.empty-state');
            
            if (visibleCount === 0 && !existingEmptyState) {
                container.innerHTML = `
                    <div class="empty-state">
                        <div class="empty-icon">
                            <i class="fas fa-search"></i>
                        </div>
                        <h2 class="empty-title">No Agreements Found</h2>
                        <p class="empty-message">No agreements match your search criteria. Try different filters.</p>
                        <button class="btn btn-primary" onclick="clearFilters()">
                            <i class="fas fa-times"></i> Clear Filters
                        </button>
                    </div>
                `;
            } else if (visibleCount > 0 && existingEmptyState) {
                // Restore original content
                window.location.reload();
            }
            
            // Animate stats update
            const totalCountElement = document.querySelector('.stat-card.total .count');
            if (totalCountElement) {
                const currentValue = parseInt(totalCountElement.textContent);
                animateNumber(totalCountElement, currentValue, visibleCount);
            }
        }

        // Sort agreements
        function sortAgreements() {
            const sortBy = document.getElementById('sortFilter').value;
            const container = document.getElementById('agreementsContainer');
            const cards = Array.from(container.querySelectorAll('.agreement-card'));
            
            cards.sort((a, b) => {
                switch(sortBy) {
                    case 'newest':
                        // Already sorted by newest in SQL query
                        return 0;
                    case 'oldest':
                        return 0; // Implement proper date sorting
                    case 'property':
                        const propertyA = a.querySelector('.property-info h3').textContent.toLowerCase();
                        const propertyB = b.querySelector('.property-info h3').textContent.toLowerCase();
                        return propertyA.localeCompare(propertyB);
                    default:
                        return 0;
                }
            });
            
            // Reappend sorted cards with animation
            cards.forEach((card, index) => {
                container.appendChild(card);
                card.style.animationDelay = `${index * 0.1}s`;
                card.style.animation = 'fadeInUp 0.6s ease-out forwards';
            });
            
            ToastManager.showToast('Sorted', `Agreements sorted by ${sortBy}`, 'info', 2000);
        }

        // Animate number change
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
                    element.style.transform = 'scale(1.2)';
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

        // Clear all filters
        function clearFilters() {
            document.getElementById('searchInput').value = '';
            document.getElementById('statusFilter').value = '';
            document.getElementById('sortFilter').value = 'newest';
            
            ToastManager.showToast('Filters Cleared', 'All filters have been reset.', 'info', 2000);
            
            // Show all cards
            const cards = document.querySelectorAll('.agreement-card');
            cards.forEach(card => {
                card.style.display = 'block';
                card.style.animation = 'fadeInUp 0.4s ease-out';
            });
            
            // Restore original empty state if needed
            const container = document.getElementById('agreementsContainer');
            const existingEmptyState = container.querySelector('.empty-state');
            
            if (<%= totalCount %> === 0 && !existingEmptyState) {
                container.innerHTML = `
                    <div class="empty-state">
                        <div class="empty-icon">
                            <i class="fas fa-file-contract"></i>
                        </div>
                        <h2 class="empty-title">No Rental Agreements</h2>
                        <p class="empty-message">There are no rental agreements in the system yet. Create your first agreement to get started.</p>
                        <button class="btn btn-primary" onclick="createAgreement()">
                            <i class="fas fa-plus"></i> Create First Agreement
                        </button>
                    </div>
                `;
            } else if (<%= totalCount %> > 0 && existingEmptyState) {
                window.location.reload();
            }
        }

        // Agreement actions
        function viewAgreement(agreementId) {
            ToastManager.showToast('View Agreement', `Loading details for agreement #${agreementId}...`, 'info', 2000);
            setTimeout(() => {
                ToastManager.showToast('Agreement Details', `Showing details for agreement #${agreementId}`, 'success', 3000);
            }, 500);
        }

        function createAgreement() {
            ToastManager.showToast('Create Agreement', 'Opening agreement creation form...', 'info', 2000);
            // In real application: open modal or redirect
        }

        function exportAgreements() {
            ToastManager.showToast('Export Agreements', 'Generating agreement report...', 'info', 2000);
            setTimeout(() => {
                ToastManager.showToast('Export Complete', 'Agreement report downloaded successfully!', 'success');
            }, 1500);
        }

        // Real-time stats updates simulation
        setInterval(() => {
            const randomStat = Math.floor(Math.random() * 3);
            const statCards = document.querySelectorAll('.stat-card .count');
            if (statCards[randomStat]) {
                const currentValue = parseInt(statCards[randomStat].textContent);
                if (Math.random() > 0.8 && currentValue < 100) {
                    const newValue = currentValue + 1;
                    animateNumber(statCards[randomStat], currentValue, newValue);
                }
            }
        }, 30000);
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