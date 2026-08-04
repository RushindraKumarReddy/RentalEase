<%@ page language="java" %>
<%@ page language="java" isELIgnored="true" %>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Admin Dashboard | Rental Agreement System</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&display=swap" rel="stylesheet">
    <style>
        :root {
            --primary-color: #1a237e;
            --primary-light: #534bae;
            --primary-dark: #000051;
            --secondary-color: #283593;
            --accent-color: #3949ab;
            --success-color: #00c853;
            --warning-color: #ff9100;
            --danger-color: #ff1744;
            --info-color: #2979ff;
            --light-color: #f8f9fa;
            --dark-color: #121826;
            --sidebar-width: 280px;
            --header-height: 80px;
            --border-radius: 20px;
            --border-radius-sm: 12px;
            --border-radius-lg: 28px;
            --shadow-sm: 0 2px 16px rgba(0,0,0,0.04);
            --shadow-md: 0 4px 32px rgba(0,0,0,0.08);
            --shadow-lg: 0 12px 48px rgba(0,0,0,0.12);
            --shadow-xl: 0 24px 64px rgba(0,0,0,0.16);
            --transition: all 0.4s cubic-bezier(0.4, 0, 0.2, 1);
            --glass-bg: rgba(255, 255, 255, 0.1);
            --glass-border: rgba(255, 255, 255, 0.2);
        }
        
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
            font-family: 'Inter', -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, Oxygen, Ubuntu, sans-serif;
        }
        
        body {
            background: linear-gradient(135deg, #f0f4f8 0%, #e8eff5 100%);
            color: #1e293b;
            min-height: 100vh;
            overflow-x: hidden;
        }
        
        .dashboard-container {
            display: flex;
            min-height: 100vh;
            position: relative;
        }
        
        /* Glass Morphism Sidebar */
        .sidebar {
            width: var(--sidebar-width);
            background: linear-gradient(165deg, rgba(26, 35, 126, 0.95) 0%, rgba(26, 35, 126, 0.85) 100%);
            backdrop-filter: blur(20px) saturate(180%);
            -webkit-backdrop-filter: blur(20px) saturate(180%);
            color: white;
            position: fixed;
            height: 100vh;
            z-index: 1000;
            transition: var(--transition);
            border-right: 1px solid var(--glass-border);
            box-shadow: var(--shadow-xl);
            display: flex;
            flex-direction: column;
        }
        
        .sidebar-header {
            padding: 40px 30px 30px;
            border-bottom: 1px solid var(--glass-border);
            background: linear-gradient(180deg, rgba(0, 0, 0, 0.15) 0%, transparent 100%);
        }
        
        .admin-profile {
            display: flex;
            align-items: center;
            gap: 18px;
        }
        
        .admin-avatar {
            width: 64px;
            height: 64px;
            border-radius: 20px;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 26px;
            box-shadow: 0 12px 40px rgba(102, 126, 234, 0.5);
            border: 2px solid rgba(255, 255, 255, 0.3);
            position: relative;
            overflow: hidden;
        }
        
        .admin-avatar::after {
            content: '';
            position: absolute;
            inset: 0;
            background: linear-gradient(45deg, transparent, rgba(255,255,255,0.1), transparent);
            animation: shine 3s infinite;
        }
        
        .admin-info h3 {
            font-size: 17px;
            font-weight: 700;
            margin-bottom: 8px;
            letter-spacing: -0.2px;
        }
        
        .admin-info p {
            font-size: 13px;
            opacity: 0.95;
            display: flex;
            align-items: center;
            gap: 8px;
            background: rgba(255, 255, 255, 0.15);
            padding: 8px 14px;
            border-radius: 20px;
            width: fit-content;
            backdrop-filter: blur(10px);
            border: 1px solid rgba(255, 255, 255, 0.1);
            font-weight: 500;
        }
        
        .sidebar-menu {
            padding: 30px 0;
            flex: 1;
            overflow-y: auto;
        }
        
        .menu-section {
            padding: 0 20px;
            margin-bottom: 30px;
        }
        
        .section-title {
            font-size: 12px;
            text-transform: uppercase;
            letter-spacing: 1.5px;
            color: rgba(255, 255, 255, 0.7);
            margin-bottom: 18px;
            font-weight: 700;
            display: flex;
            align-items: center;
            gap: 10px;
        }
        
        .section-title::before {
            content: '';
            width: 4px;
            height: 16px;
            background: linear-gradient(180deg, #667eea, #764ba2);
            border-radius: 2px;
        }
        
        .menu-item {
            display: flex;
            align-items: center;
            padding: 16px 22px;
            color: rgba(255, 255, 255, 0.95);
            text-decoration: none;
            transition: var(--transition);
            border-radius: var(--border-radius-sm);
            margin: 8px 0;
            position: relative;
            overflow: hidden;
            background: transparent;
            border: 1px solid transparent;
        }
        
        .menu-item:hover {
            background: linear-gradient(90deg, rgba(255,255,255,0.15) 0%, rgba(255,255,255,0.08) 100%);
            color: white;
            transform: translateX(12px) scale(1.02);
            border-color: rgba(255, 255, 255, 0.1);
            box-shadow: 0 8px 24px rgba(0, 0, 0, 0.2);
        }
        
        .menu-item.active {
            background: linear-gradient(90deg, rgba(57, 73, 171, 0.4) 0%, rgba(57, 73, 171, 0.2) 100%);
            color: white;
            font-weight: 600;
            box-shadow: 0 8px 32px rgba(57, 73, 171, 0.3);
            border-color: rgba(255, 255, 255, 0.2);
        }
        
        .menu-item.active::before {
            content: '';
            position: absolute;
            left: 0;
            top: 0;
            bottom: 0;
            width: 4px;
            background: linear-gradient(180deg, #667eea, #764ba2);
            border-radius: 0 4px 4px 0;
        }
        
        .menu-item i {
            font-size: 20px;
            margin-right: 18px;
            width: 28px;
            text-align: center;
            transition: var(--transition);
        }
        
        .menu-item:hover i {
            transform: scale(1.2);
        }
        
        .menu-label {
            font-size: 15px;
            font-weight: 500;
            flex: 1;
        }
        
        .menu-badge {
            background: linear-gradient(135deg, var(--accent-color), var(--primary-light));
            color: white;
            padding: 6px 12px;
            border-radius: 20px;
            font-size: 12px;
            font-weight: 700;
            box-shadow: 0 4px 16px rgba(57, 73, 171, 0.4);
            border: 2px solid rgba(255, 255, 255, 0.2);
            animation: pulse 2s infinite;
        }
        
        .sidebar-footer {
            padding: 25px 30px;
            border-top: 1px solid var(--glass-border);
            background: linear-gradient(0deg, rgba(0, 0, 0, 0.2) 0%, transparent 100%);
            backdrop-filter: blur(10px);
        }
        
        .system-status {
            display: flex;
            align-items: center;
            justify-content: space-between;
        }
        
        .status-indicator {
            display: flex;
            align-items: center;
            gap: 12px;
        }
        
        .status-dot {
            width: 10px;
            height: 10px;
            background: var(--success-color);
            border-radius: 50%;
            position: relative;
            animation: pulseDot 2s infinite;
        }
        
        /* Main Content */
        .main-content {
            flex: 1;
            margin-left: var(--sidebar-width);
            padding: 30px;
            transition: var(--transition);
            animation: contentSlideIn 0.6s ease-out;
        }
        
        /* Glass Header */
        .header {
            background: linear-gradient(135deg, rgba(255, 255, 255, 0.9) 0%, rgba(255, 255, 255, 0.7) 100%);
            backdrop-filter: blur(20px) saturate(180%);
            -webkit-backdrop-filter: blur(20px) saturate(180%);
            padding: 28px 35px;
            border-radius: var(--border-radius-lg);
            box-shadow: var(--shadow-md);
            margin-bottom: 35px;
            display: flex;
            justify-content: space-between;
            align-items: center;
            position: sticky;
            top: 0;
            z-index: 100;
            border: 1px solid rgba(255, 255, 255, 0.4);
        }
        
        .header-left {
            display: flex;
            align-items: center;
            gap: 25px;
        }
        
        .menu-toggle {
            display: none;
            font-size: 26px;
            cursor: pointer;
            background: linear-gradient(135deg, var(--accent-color), var(--primary-light));
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            padding: 12px;
            border-radius: var(--border-radius-sm);
            transition: var(--transition);
            background: linear-gradient(135deg, rgba(57, 73, 171, 0.1), rgba(57, 73, 171, 0.05));
            border: 1px solid rgba(57, 73, 171, 0.1);
        }
        
        .menu-toggle:hover {
            transform: scale(1.1) rotate(5deg);
            background: linear-gradient(135deg, rgba(57, 73, 171, 0.2), rgba(57, 73, 171, 0.1));
        }
        
        .header-content h1 {
            font-size: 32px;
            background: linear-gradient(135deg, var(--primary-color), var(--primary-light));
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            margin-bottom: 8px;
            font-weight: 800;
            letter-spacing: -0.5px;
        }
        
        .header-content p {
            color: #64748b;
            font-size: 16px;
            display: flex;
            align-items: center;
            gap: 12px;
        }
        
        .date-badge {
            background: linear-gradient(135deg, rgba(57, 73, 171, 0.1), rgba(57, 73, 171, 0.05));
            color: var(--primary-color);
            padding: 8px 18px;
            border-radius: 25px;
            font-size: 14px;
            font-weight: 600;
            border: 1px solid rgba(57, 73, 171, 0.15);
            backdrop-filter: blur(10px);
            animation: float 6s ease-in-out infinite;
        }
        
        .header-right {
            display: flex;
            align-items: center;
            gap: 30px;
        }
        
        .search-bar {
            position: relative;
        }
        
        .search-bar input {
            padding: 16px 24px 16px 56px;
            border: 1px solid rgba(226, 232, 240, 0.6);
            border-radius: var(--border-radius);
            width: 360px;
            font-size: 15px;
            transition: var(--transition);
            background: linear-gradient(135deg, rgba(248, 250, 252, 0.8), rgba(241, 245, 249, 0.6));
            color: #334155;
            backdrop-filter: blur(10px);
        }
        
        .search-bar input:focus {
            outline: none;
            border-color: var(--accent-color);
            box-shadow: 0 0 0 4px rgba(57, 73, 171, 0.1), 0 8px 32px rgba(57, 73, 171, 0.2);
            background: white;
            transform: translateY(-2px);
        }
        
        .search-bar i {
            position: absolute;
            left: 24px;
            top: 50%;
            transform: translateY(-50%);
            color: var(--accent-color);
            font-size: 18px;
        }
        
        .notification-area {
            display: flex;
            align-items: center;
            gap: 25px;
        }
        
        .notification-bell {
            position: relative;
            font-size: 22px;
            color: var(--primary-color);
            cursor: pointer;
            padding: 14px;
            background: linear-gradient(135deg, rgba(248, 250, 252, 0.8), rgba(241, 245, 249, 0.6));
            border-radius: var(--border-radius-sm);
            transition: var(--transition);
            border: 1px solid rgba(226, 232, 240, 0.6);
            backdrop-filter: blur(10px);
        }
        
        .notification-bell:hover {
            background: linear-gradient(135deg, rgba(241, 245, 249, 0.9), rgba(226, 232, 240, 0.8));
            transform: translateY(-3px) scale(1.05) rotate(5deg);
            box-shadow: var(--shadow-md);
            color: var(--accent-color);
        }
        
        .notification-badge {
            position: absolute;
            top: -8px;
            right: -8px;
            background: linear-gradient(135deg, var(--danger-color), #d50000);
            color: white;
            width: 26px;
            height: 26px;
            border-radius: 50%;
            font-size: 12px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-weight: bold;
            box-shadow: 0 6px 20px rgba(255, 23, 68, 0.4);
            border: 3px solid white;
            animation: bounce 2s infinite;
        }
        
        .logout-btn {
            background: linear-gradient(135deg, var(--danger-color) 0%, #d50000 100%);
            color: white;
            border: none;
            padding: 16px 32px;
            border-radius: var(--border-radius);
            font-weight: 700;
            cursor: pointer;
            display: flex;
            align-items: center;
            gap: 12px;
            transition: var(--transition);
            box-shadow: 0 8px 32px rgba(255, 23, 68, 0.3);
            letter-spacing: 0.3px;
        }
        
        .logout-btn:hover {
            transform: translateY(-4px);
            box-shadow: 0 16px 48px rgba(255, 23, 68, 0.4);
        }
        
        /* Enhanced Dashboard Grid */
        .dashboard-grid {
            display: grid;
            grid-template-columns: repeat(12, 1fr);
            grid-template-rows: auto;
            gap: 30px;
            margin-top: 20px;
        }
        
        /* Modern Stats Cards */
        .stat-card {
            background: linear-gradient(135deg, rgba(255, 255, 255, 0.9), rgba(255, 255, 255, 0.7));
            backdrop-filter: blur(20px);
            border-radius: var(--border-radius);
            padding: 32px;
            box-shadow: var(--shadow-md);
            transition: var(--transition);
            border: 1px solid rgba(255, 255, 255, 0.4);
            position: relative;
            overflow: hidden;
            grid-column: span 3;
            cursor: pointer;
        }
        
        .stat-card::before {
            content: '';
            position: absolute;
            inset: 0;
            background: linear-gradient(45deg, transparent, rgba(255,255,255,0.3), transparent);
            transform: translateX(-100%);
        }
        
        .stat-card:hover::before {
            animation: shine 2s forwards;
        }
        
        .stat-card:hover {
            transform: translateY(-10px) scale(1.02);
            box-shadow: var(--shadow-xl);
            border-color: var(--accent-color);
        }
        
        .stat-card::after {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            height: 5px;
            background: linear-gradient(90deg, var(--accent-color), var(--primary-light));
            border-radius: 5px 5px 0 0;
        }
        
        .stat-header {
            display: flex;
            align-items: center;
            justify-content: space-between;
            margin-bottom: 28px;
        }
        
        .stat-icon {
            width: 64px;
            height: 64px;
            border-radius: var(--border-radius);
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 28px;
            color: white;
            box-shadow: 0 12px 32px rgba(0, 0, 0, 0.2);
            position: relative;
            overflow: hidden;
        }
        
        .stat-icon::after {
            content: '';
            position: absolute;
            inset: 0;
            background: linear-gradient(45deg, transparent, rgba(255,255,255,0.3), transparent);
            transform: translateX(-100%);
            animation: shine 3s infinite;
        }
        
        .stat-trend {
            display: flex;
            align-items: center;
            gap: 8px;
            font-size: 15px;
            font-weight: 700;
            padding: 8px 16px;
            border-radius: 25px;
            background: linear-gradient(135deg, rgba(0, 200, 83, 0.15), rgba(0, 200, 83, 0.05));
            backdrop-filter: blur(10px);
            border: 1px solid rgba(0, 200, 83, 0.1);
        }
        
        .stat-trend.up {
            color: var(--success-color);
        }
        
        .stat-trend.down {
            color: var(--danger-color);
            background: linear-gradient(135deg, rgba(255, 23, 68, 0.15), rgba(255, 23, 68, 0.05));
            border-color: rgba(255, 23, 68, 0.1);
        }
        
        .stat-content h3 {
            font-size: 15px;
            color: #64748b;
            text-transform: uppercase;
            letter-spacing: 1.5px;
            margin-bottom: 12px;
            font-weight: 700;
        }
        
        .stat-value {
            font-size: 44px;
            font-weight: 900;
            background: linear-gradient(135deg, var(--primary-color), var(--primary-light));
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            margin-bottom: 18px;
            line-height: 1;
            letter-spacing: -1px;
        }
        
        .stat-progress {
            display: flex;
            align-items: center;
            justify-content: space-between;
            margin-top: 28px;
        }
        
        .progress-bar {
            flex: 1;
            height: 10px;
            background: rgba(226, 232, 240, 0.6);
            border-radius: 5px;
            overflow: hidden;
            margin-right: 20px;
            position: relative;
            overflow: hidden;
        }
        
        .progress-bar::before {
            content: '';
            position: absolute;
            inset: 0;
            background: linear-gradient(90deg, transparent, rgba(255,255,255,0.4), transparent);
            transform: translateX(-100%);
            animation: shine 2s infinite;
        }
        
        .progress-fill {
            height: 100%;
            border-radius: 5px;
            background: linear-gradient(90deg, var(--accent-color), var(--primary-light));
            width: 75%;
            position: relative;
            transition: width 1.5s cubic-bezier(0.4, 0, 0.2, 1);
        }
        
        /* Enhanced Metrics Container */
        .metrics-container {
            background: linear-gradient(135deg, rgba(255, 255, 255, 0.9), rgba(255, 255, 255, 0.7));
            backdrop-filter: blur(20px);
            border-radius: var(--border-radius);
            padding: 40px;
            box-shadow: var(--shadow-md);
            border: 1px solid rgba(255, 255, 255, 0.4);
            grid-column: span 8;
            margin-top: 30px;
            animation: fadeInUp 0.8s ease-out 0.3s both;
        }
        
        .metrics-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 25px;
            margin-top: 30px;
        }
        
        .metric-item {
            background: linear-gradient(135deg, rgba(248, 250, 252, 0.8), rgba(241, 245, 249, 0.6));
            backdrop-filter: blur(10px);
            padding: 28px 24px;
            border-radius: var(--border-radius-sm);
            border: 1px solid rgba(226, 232, 240, 0.6);
            transition: var(--transition);
            text-align: center;
            cursor: pointer;
        }
        
        .metric-item:hover {
            transform: translateY(-8px) scale(1.05);
            border-color: var(--accent-color);
            box-shadow: var(--shadow-lg);
            background: linear-gradient(135deg, rgba(255, 255, 255, 0.9), rgba(255, 255, 255, 0.7));
        }
        
        .metric-value {
            font-size: 40px;
            font-weight: 900;
            background: linear-gradient(135deg, var(--primary-color), var(--primary-light));
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            margin-bottom: 12px;
            line-height: 1;
        }
        
        .metric-label {
            color: #64748b;
            font-size: 15px;
            font-weight: 600;
            letter-spacing: 0.5px;
        }
        
        /* System Overview */
        .system-overview {
            grid-column: span 4;
            margin-top: 30px;
            animation: fadeInUp 0.8s ease-out 0.5s both;
        }
        
        .system-info {
            background: linear-gradient(135deg, rgba(255, 255, 255, 0.9), rgba(255, 255, 255, 0.7));
            backdrop-filter: blur(20px);
            border-radius: var(--border-radius);
            padding: 40px;
            box-shadow: var(--shadow-md);
            border: 1px solid rgba(255, 255, 255, 0.4);
            height: 100%;
        }
        
        .info-item {
            display: flex;
            align-items: center;
            justify-content: space-between;
            padding: 20px 0;
            border-bottom: 1px solid rgba(241, 245, 249, 0.8);
            transition: var(--transition);
        }
        
        .info-item:hover {
            transform: translateX(10px);
            border-bottom-color: var(--accent-color);
        }
        
        .info-item:last-child {
            border-bottom: none;
        }
        
        .info-label {
            color: #64748b;
            font-size: 15px;
            font-weight: 500;
            display: flex;
            align-items: center;
            gap: 10px;
        }
        
        .info-label i {
            font-size: 18px;
            color: var(--accent-color);
        }
        
        .info-value {
            color: var(--primary-color);
            font-weight: 700;
            font-size: 16px;
        }
        
        .info-status {
            padding: 8px 16px;
            border-radius: 25px;
            font-size: 13px;
            font-weight: 700;
            backdrop-filter: blur(10px);
        }
        
        .status-good {
            background: linear-gradient(135deg, rgba(0, 200, 83, 0.15), rgba(0, 200, 83, 0.05));
            color: var(--success-color);
            border: 1px solid rgba(0, 200, 83, 0.1);
        }
        
        .status-warning {
            background: linear-gradient(135deg, rgba(255, 145, 0, 0.15), rgba(255, 145, 0, 0.05));
            color: var(--warning-color);
            border: 1px solid rgba(255, 145, 0, 0.1);
        }
        
        /* Quick Actions */
        .section-header {
            display: flex;
            align-items: center;
            justify-content: space-between;
            margin: 50px 0 35px;
            padding: 0 10px;
        }
        
        .section-title-main {
            font-size: 32px;
            color: var(--primary-color);
            font-weight: 800;
            display: flex;
            align-items: center;
            gap: 16px;
            letter-spacing: -0.5px;
        }
        
        .section-title-main i {
            background: linear-gradient(135deg, var(--accent-color), var(--primary-light));
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            font-size: 32px;
            animation: bounce 3s infinite;
        }
        
        .section-header a {
            color: var(--accent-color);
            font-weight: 600;
            text-decoration: none;
            font-size: 15px;
            display: flex;
            align-items: center;
            gap: 10px;
            padding: 12px 24px;
            border-radius: var(--border-radius);
            background: linear-gradient(135deg, rgba(57, 73, 171, 0.1), rgba(57, 73, 171, 0.05));
            border: 1px solid rgba(57, 73, 171, 0.1);
            transition: var(--transition);
        }
        
        .section-header a:hover {
            transform: translateX(8px);
            background: linear-gradient(135deg, rgba(57, 73, 171, 0.2), rgba(57, 73, 171, 0.1));
        }
        
        .actions-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(320px, 1fr));
            gap: 30px;
            margin-bottom: 50px;
        }
        
        .action-card {
            background: linear-gradient(135deg, rgba(255, 255, 255, 0.9), rgba(255, 255, 255, 0.7));
            backdrop-filter: blur(20px);
            border-radius: var(--border-radius);
            padding: 40px 32px;
            box-shadow: var(--shadow-md);
            transition: var(--transition);
            border: 1px solid rgba(255, 255, 255, 0.4);
            cursor: pointer;
            position: relative;
            overflow: hidden;
            text-align: center;
            text-decoration: none;
            display: block;
        }
        
        .action-card::before {
            content: '';
            position: absolute;
            inset: 0;
            background: linear-gradient(45deg, transparent, rgba(255,255,255,0.3), transparent);
            transform: translateX(-100%);
        }
        
        .action-card:hover::before {
            animation: shine 2s forwards;
        }
        
        .action-card:hover {
            transform: translateY(-12px) scale(1.03);
            box-shadow: var(--shadow-xl);
            border-color: var(--accent-color);
        }
        
        .action-card::after {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            height: 5px;
            background: linear-gradient(90deg, #667eea, #764ba2);
            border-radius: 5px 5px 0 0;
        }
        
        .action-icon {
            width: 80px;
            height: 80px;
            border-radius: 24px;
            background: linear-gradient(135deg, var(--accent-color), var(--primary-light));
            display: flex;
            align-items: center;
            justify-content: center;
            margin: 0 auto 30px;
            color: white;
            font-size: 32px;
            box-shadow: 0 16px 40px rgba(57, 73, 171, 0.4);
            transition: var(--transition);
            position: relative;
            overflow: hidden;
        }
        
        .action-icon::after {
            content: '';
            position: absolute;
            inset: 0;
            background: linear-gradient(45deg, transparent, rgba(255,255,255,0.3), transparent);
            transform: translateX(-100%);
            animation: shine 3s infinite;
        }
        
        .action-card:hover .action-icon {
            transform: scale(1.15) rotate(10deg);
        }
        
        .action-card h3 {
            font-size: 24px;
            color: var(--primary-color);
            margin-bottom: 18px;
            font-weight: 800;
            letter-spacing: -0.5px;
        }
        
        .action-card p {
            color: #64748b;
            font-size: 16px;
            line-height: 1.7;
            margin-bottom: 28px;
        }
        
        .action-card .action-footer {
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 12px;
            color: var(--accent-color);
            font-weight: 700;
            font-size: 15px;
            padding: 12px 24px;
            border-radius: 25px;
            background: linear-gradient(135deg, rgba(57, 73, 171, 0.1), rgba(57, 73, 171, 0.05));
            border: 1px solid rgba(57, 73, 171, 0.1);
            backdrop-filter: blur(10px);
            transition: var(--transition);
        }
        
        .action-card:hover .action-footer {
            background: linear-gradient(135deg, rgba(57, 73, 171, 0.2), rgba(57, 73, 171, 0.1));
            transform: translateY(-5px);
        }
        
        /* Responsive Design */
        @media (max-width: 1400px) {
            .stat-card {
                grid-column: span 4;
            }
        }
        
        @media (max-width: 1200px) {
            .stat-card {
                grid-column: span 6;
            }
            
            .metrics-container {
                grid-column: span 12;
            }
            
            .system-overview {
                grid-column: span 12;
                margin-top: 0;
            }
        }
        
        @media (max-width: 992px) {
            .sidebar {
                transform: translateX(-100%);
                width: 300px;
            }
            
            .sidebar.open {
                transform: translateX(0);
                box-shadow: var(--shadow-xl);
            }
            
            .main-content {
                margin-left: 0;
                padding: 20px;
            }
            
            .menu-toggle {
                display: flex;
            }
            
            .search-bar input {
                width: 280px;
            }
            
            .dashboard-grid {
                grid-template-columns: repeat(6, 1fr);
            }
            
            .stat-card {
                grid-column: span 6;
            }
            
            .header {
                flex-direction: column;
                align-items: flex-start;
                gap: 25px;
            }
            
            .header-right {
                width: 100%;
                justify-content: space-between;
                flex-wrap: wrap;
            }
            
            .section-title-main {
                font-size: 28px;
            }
        }
        
        @media (max-width: 768px) {
            .search-bar {
                width: 100%;
            }
            
            .search-bar input {
                width: 100%;
            }
            
            .actions-grid {
                grid-template-columns: 1fr;
            }
            
            .metrics-grid {
                grid-template-columns: repeat(2, 1fr);
            }
            
            .stat-value {
                font-size: 36px;
            }
            
            .action-card {
                padding: 32px 24px;
            }
        }
        
        @media (max-width: 576px) {
            .main-content {
                padding: 15px;
            }
            
            .stat-card {
                grid-column: span 6;
            }
            
            .metrics-grid {
                grid-template-columns: 1fr;
            }
            
            .header-left h1 {
                font-size: 28px;
            }
            
            .stat-value {
                font-size: 32px;
            }
            
            .notification-area {
                flex-wrap: wrap;
            }
            
            .logout-btn {
                padding: 14px 24px;
                font-size: 14px;
            }
        }
        
        /* Animations */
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
        
        @keyframes contentSlideIn {
            from {
                opacity: 0;
                transform: translateX(20px);
            }
            to {
                opacity: 1;
                transform: translateX(0);
            }
        }
        
        @keyframes shine {
            to {
                transform: translateX(100%);
            }
        }
        
        @keyframes pulse {
            0%, 100% {
                transform: scale(1);
                opacity: 1;
            }
            50% {
                transform: scale(1.1);
                opacity: 0.8;
            }
        }
        
        @keyframes pulseDot {
            0%, 100% {
                box-shadow: 0 0 0 0 rgba(0, 200, 83, 0.4);
            }
            50% {
                box-shadow: 0 0 0 8px rgba(0, 200, 83, 0);
            }
        }
        
        @keyframes bounce {
            0%, 100% {
                transform: translateY(0);
            }
            50% {
                transform: translateY(-10px);
            }
        }
        
        @keyframes float {
            0%, 100% {
                transform: translateY(0);
            }
            50% {
                transform: translateY(-8px);
            }
        }
        
        /* Mobile overlay */
        .sidebar-overlay {
            position: fixed;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            background: rgba(0, 0, 0, 0.6);
            z-index: 999;
            display: none;
            backdrop-filter: blur(5px);
            animation: fadeInUp 0.3s ease;
        }
        
        .sidebar-overlay.active {
            display: block;
        }
        
        /* Floating Action Button */
        .floating-button {
            position: fixed;
            bottom: 40px;
            right: 40px;
            width: 70px;
            height: 70px;
            background: linear-gradient(135deg, var(--accent-color), var(--primary-light));
            color: white;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 28px;
            box-shadow: 0 16px 48px rgba(57, 73, 171, 0.4);
            cursor: pointer;
            z-index: 100;
            transition: var(--transition);
            border: 3px solid white;
            animation: bounce 3s infinite;
            display: none;
        }
        
        .floating-button:hover {
            transform: scale(1.15) rotate(15deg);
            box-shadow: 0 24px 64px rgba(57, 73, 171, 0.5);
        }
        
        @media (max-width: 992px) {
            .floating-button {
                display: flex;
            }
        }
        
        /* Custom scrollbar */
        ::-webkit-scrollbar {
            width: 12px;
            height: 12px;
        }
        
        ::-webkit-scrollbar-track {
            background: rgba(241, 245, 249, 0.6);
            border-radius: 10px;
            backdrop-filter: blur(10px);
        }
        
        ::-webkit-scrollbar-thumb {
            background: linear-gradient(135deg, var(--accent-color), var(--primary-light));
            border-radius: 10px;
            border: 3px solid transparent;
            background-clip: padding-box;
        }
        
        ::-webkit-scrollbar-thumb:hover {
            background: linear-gradient(135deg, var(--primary-light), var(--accent-color));
        }
        
        /* Toast Notifications */
        .toast-container {
            position: fixed;
            top: 30px;
            right: 30px;
            z-index: 9999;
            display: flex;
            flex-direction: column;
            gap: 15px;
            max-width: 400px;
        }
        
        .toast {
            background: linear-gradient(135deg, rgba(255, 255, 255, 0.95), rgba(255, 255, 255, 0.9));
            backdrop-filter: blur(20px);
            border-radius: var(--border-radius);
            padding: 20px 25px;
            box-shadow: var(--shadow-lg);
            border: 1px solid rgba(255, 255, 255, 0.4);
            animation: slideInRight 0.4s ease;
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 20px;
            transform-origin: top right;
        }
        
        .toast.success {
            border-left: 5px solid var(--success-color);
        }
        
        .toast.error {
            border-left: 5px solid var(--danger-color);
        }
        
        .toast.info {
            border-left: 5px solid var(--info-color);
        }
        
        @keyframes slideInRight {
            from {
                transform: translateX(100%) scale(0.8);
                opacity: 0;
            }
            to {
                transform: translateX(0) scale(1);
                opacity: 1;
            }
        }
        
        /* Loading Skeleton */
        .skeleton {
            background: linear-gradient(90deg, 
                rgba(255, 255, 255, 0.1) 25%, 
                rgba(255, 255, 255, 0.3) 50%, 
                rgba(255, 255, 255, 0.1) 75%);
            background-size: 200% 100%;
            animation: shimmer 1.5s infinite;
            border-radius: var(--border-radius-sm);
        }
        
        @keyframes shimmer {
            from {
                background-position: -200% 0;
            }
            to {
                background-position: 200% 0;
            }
        }
        
        /* Hover effects for all interactive elements */
        .interactive-element {
            transition: var(--transition);
            cursor: pointer;
        }
        
        .interactive-element:hover {
            transform: translateY(-4px);
            box-shadow: var(--shadow-md);
        }
    </style>
</head>
<body>
    <div class="dashboard-container">
        <!-- Sidebar Overlay -->
        <div class="sidebar-overlay" id="sidebarOverlay"></div>
        
        <!-- Sidebar -->
        <nav class="sidebar" id="sidebar">
            <div class="sidebar-header">
                <div class="admin-profile">
                    <div class="admin-avatar">
                        <i class="fas fa-user-shield"></i>
                    </div>
                    <div class="admin-info">
                        <h3>Administrator</h3>
                        <p><i class="fas fa-shield-alt"></i> Super Admin</p>
                    </div>
                </div>
            </div>
            
            <div class="sidebar-menu">
                <div class="menu-section">
                    <div class="section-title">Main</div>
                    <a href="#" class="menu-item active">
                        <i class="fas fa-tachometer-alt"></i>
                        <span class="menu-label">Dashboard</span>
                        <div class="menu-badge">NEW</div>
                    </a>
                </div>
                
                <div class="menu-section">
                    <div class="section-title">Management</div>
                    <a href="viewOwners.jsp" class="menu-item">
                        <i class="fas fa-user-check"></i>
                        <span class="menu-label">Owner Approvals</span>
                        <div class="menu-badge" id="pendingBadge">12</div>
                    </a>
                    
                    <a href="manageUsers.jsp" class="menu-item">
                        <i class="fas fa-users-cog"></i>
                        <span class="menu-label">User Management</span>
                    </a>
                    
                    <a href="manageAgreements.jsp" class="menu-item">
                        <i class="fas fa-file-contract"></i>
                        <span class="menu-label">Agreements</span>
                        <div class="menu-badge">127</div>
                    </a>
                </div>
            </div>
            
            <div class="sidebar-footer">
                <div class="system-status">
                    <div class="status-indicator">
                        <div class="status-dot"></div>
                        <span>System Online</span>
                    </div>
                    <span>v3.2.1</span>
                </div>
            </div>
        </nav>
        
        <!-- Main Content -->
        <main class="main-content">
            <!-- Header -->
            <header class="header">
                <div class="header-left">
                    <div class="menu-toggle" id="menuToggle">
                        <i class="fas fa-bars"></i>
                    </div>
                    <div class="header-content">
                        <h1>Dashboard Overview</h1>
                        <p>
                            Welcome back, Administrator 
                            <span class="date-badge" id="currentDate"></span>
                        </p>
                    </div>
                </div>
                
                <div class="header-right">
                    <div class="search-bar">
                        <i class="fas fa-search"></i>
                        <input type="text" placeholder="Search users, agreements, reports...">
                    </div>
                    
                    <div class="notification-area">
                        <div class="notification-bell" id="notificationBell">
                            <i class="fas fa-bell"></i>
                            <span class="notification-badge" id="notificationBadge">3</span>
                        </div>
                        
                        <button class="logout-btn" onclick="handleLogout()">
                            <i class="fas fa-sign-out-alt"></i>
                            Logout
                        </button>
                    </div>
                </div>
            </header>
            
            <!-- Dashboard Grid -->
            <div class="dashboard-grid">
                <!-- Stats Cards -->
                <div class="stat-card" onclick="navigateTo('owners')">
                    <div class="stat-header">
                        <div class="stat-icon" style="background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);">
                            <i class="fas fa-users"></i>
                        </div>
                        <div class="stat-trend up">
                            <i class="fas fa-arrow-up"></i>
                            <span>12.5%</span>
                        </div>
                    </div>
                    <div class="stat-content">
                        <h3>Total Owners</h3>
                        <div class="stat-value" id="totalOwners">48</div>
                        <p>Active property owners in system</p>
                    </div>
                    <div class="stat-progress">
                        <div class="progress-bar">
                            <div class="progress-fill" style="width: 75%"></div>
                        </div>
                        <span style="font-weight: 700; color: var(--primary-color);">75% growth</span>
                    </div>
                </div>
                
                <div class="stat-card" onclick="navigateTo('approvals')">
                    <div class="stat-header">
                        <div class="stat-icon" style="background: linear-gradient(135deg, #f093fb 0%, #f5576c 100%);">
                            <i class="fas fa-clock"></i>
                        </div>
                        <div class="stat-trend up">
                            <i class="fas fa-arrow-up"></i>
                            <span>5.2%</span>
                        </div>
                    </div>
                    <div class="stat-content">
                        <h3>Pending Approvals</h3>
                        <div class="stat-value" id="pendingApprovals">12</div>
                        <p>Awaiting admin approval</p>
                    </div>
                    <div class="stat-progress">
                        <div class="progress-bar">
                            <div class="progress-fill" style="width: 60%; background: linear-gradient(to right, #f093fb, #f5576c);"></div>
                        </div>
                        <span style="font-weight: 700; color: #f5576c;">60% completed</span>
                    </div>
                </div>
                
                <div class="stat-card" onclick="navigateTo('agreements')">
                    <div class="stat-header">
                        <div class="stat-icon" style="background: linear-gradient(135deg, #4facfe 0%, #00f2fe 100%);">
                            <i class="fas fa-file-contract"></i>
                        </div>
                        <div class="stat-trend up">
                            <i class="fas fa-arrow-up"></i>
                            <span>18.3%</span>
                        </div>
                    </div>
                    <div class="stat-content">
                        <h3>Active Agreements</h3>
                        <div class="stat-value" id="activeAgreements">127</div>
                        <p>Currently active rentals</p>
                    </div>
                    <div class="stat-progress">
                        <div class="progress-bar">
                            <div class="progress-fill" style="width: 85%; background: linear-gradient(to right, #4facfe, #00f2fe);"></div>
                        </div>
                        <span style="font-weight: 700; color: #4facfe;">85% capacity</span>
                    </div>
                </div>
                
                <div class="stat-card" onclick="showRevenueReport()">
                    <div class="stat-header">
                        <div class="stat-icon" style="background: linear-gradient(135deg, #43e97b 0%, #38f9d7 100%);">
                            <i class="fas fa-chart-line"></i>
                        </div>
                        <div class="stat-trend up">
                            <i class="fas fa-arrow-up"></i>
                            <span>22.7%</span>
                        </div>
                    </div>
                    <div class="stat-content">
                        <h3>Revenue</h3>
                        <div class="stat-value">$24.8K</div>
                        <p>Total revenue this month</p>
                    </div>
                    <div class="stat-progress">
                        <div class="progress-bar">
                            <div class="progress-fill" style="width: 90%; background: linear-gradient(to right, #43e97b, #38f9d7);"></div>
                        </div>
                        <span style="font-weight: 700; color: #43e97b;">90% target</span>
                    </div>
                </div>
                
                <!-- Metrics Container -->
                <section class="metrics-container">
                    <div class="section-header">
                        <h2 class="section-title-main">
                            <i class="fas fa-chart-bar"></i>
                            Performance Metrics
                        </h2>
                    </div>
                    <div class="metrics-grid">
                        <div class="metric-item" onclick="showMetricDetails('uptime')">
                            <div class="metric-value">98.2%</div>
                            <div class="metric-label">System Uptime</div>
                        </div>
                        <div class="metric-item" onclick="showMetricDetails('response')">
                            <div class="metric-value">2.4s</div>
                            <div class="metric-label">Avg. Response Time</div>
                        </div>
                        <div class="metric-item" onclick="showMetricDetails('users')">
                            <div class="metric-value">245</div>
                            <div class="metric-label">Active Users</div>
                        </div>
                        <div class="metric-item" onclick="showMetricDetails('satisfaction')">
                            <div class="metric-value">89%</div>
                            <div class="metric-label">User Satisfaction</div>
                        </div>
                    </div>
                </section>
                
                <!-- System Overview -->
                <aside class="system-overview">
                    <article class="system-info">
                        <h2 class="section-title-main">
                            <i class="fas fa-server"></i>
                            System Status
                        </h2>
                        
                        <div style="margin-top: 30px;">
                            <div class="info-item">
                                <span class="info-label"><i class="fas fa-arrow-up"></i> System Uptime</span>
                                <span class="info-value">99.8%</span>
                            </div>
                            
                            <div class="info-item">
                                <span class="info-label"><i class="fas fa-user-clock"></i> Active Sessions</span>
                                <span class="info-value">42</span>
                            </div>
                            
                            <div class="info-item">
                                <span class="info-label"><i class="fas fa-database"></i> Database Size</span>
                                <span class="info-value">2.4 GB</span>
                            </div>
                            
                            <div class="info-item">
                                <span class="info-label"><i class="fas fa-history"></i> Last Backup</span>
                                <span class="info-value">Today, 02:00 AM</span>
                            </div>
                            
                            <div class="info-item">
                                <span class="info-label"><i class="fas fa-shield-alt"></i> Security Level</span>
                                <span class="info-status status-good">High</span>
                            </div>
                            
                            <div class="info-item">
                                <span class="info-label"><i class="fas fa-tachometer-alt"></i> Response Time</span>
                                <span class="info-status status-good">Optimal</span>
                            </div>
                        </div>
                        
                        <button class="logout-btn" style="width: 100%; margin-top: 35px; background: linear-gradient(135deg, var(--accent-color), var(--primary-light));"
                                onclick="runSystemDiagnostics()">
                            <i class="fas fa-sync-alt"></i>
                            Run System Diagnostics
                        </button>
                    </article>
                </aside>
            </div>
            
            <!-- Quick Actions -->
            <section class="quick-actions">
                <div class="section-header">
                    <h2 class="section-title-main">
                        <i class="fas fa-bolt"></i>
                        Quick Actions
                    </h2>

                </div>
                
                <div class="actions-grid">
                    <a href="viewOwners.jsp" class="action-card">
                        <div class="action-icon">
                            <i class="fas fa-user-check"></i>
                        </div>
                        <h3>Approve Owners</h3>
                        <p>Review and approve pending owner registrations with detailed verification</p>
                        <div class="action-footer">
                            <i class="fas fa-clock"></i>
                            <span id="pendingCount">12 pending</span>
                        </div>
                    </a>
                    
                    <a href="manageUsers.jsp" class="action-card">
                        <div class="action-icon">
                            <i class="fas fa-users-cog"></i>
                        </div>
                        <h3>Manage Users</h3>
                        <p>View, edit, or remove user accounts from the system with granular permissions</p>
                        <div class="action-footer">
                            <i class="fas fa-user"></i>
                            <span>245 total users</span>
                        </div>
                    </a>
                </div>
            </section>
        </main>
        
        <!-- Floating Action Button (Mobile Only) -->
        <button class="floating-button" onclick="window.location.href='viewOwners.jsp'">
            <i class="fas fa-user-check"></i>
        </button>
        
        <!-- Toast Container -->
        <div class="toast-container" id="toastContainer"></div>
    </div>

    <script>
        // Professional Dashboard Controller
        class DashboardController {
            constructor() {
                this.initialize();
            }
            
            initialize() {
                this.setupSidebar();
                this.setupSearch();
                this.setupNotifications();
                this.loadDashboardData();
                this.setupKeyboardShortcuts();
                this.setupAnimations();
                this.updateDate();
            }
            
            setupSidebar() {
                const menuToggle = document.getElementById('menuToggle');
                const sidebar = document.getElementById('sidebar');
                const sidebarOverlay = document.getElementById('sidebarOverlay');
                
                menuToggle.addEventListener('click', () => this.toggleSidebar());
                sidebarOverlay.addEventListener('click', () => this.toggleSidebar());
                
                // Close sidebar on mobile when clicking outside
                document.addEventListener('click', (e) => {
                    if (window.innerWidth < 992 && 
                        !sidebar.contains(e.target) && 
                        !menuToggle.contains(e.target) &&
                        sidebar.classList.contains('open')) {
                        this.toggleSidebar();
                    }
                });
            }
            
            toggleSidebar() {
                const sidebar = document.getElementById('sidebar');
                const sidebarOverlay = document.getElementById('sidebarOverlay');
                
                sidebar.classList.toggle('open');
                sidebarOverlay.classList.toggle('active');
                
                // Add animation class
                if (sidebar.classList.contains('open')) {
                    sidebar.style.animation = 'slideInRight 0.4s ease';
                }
            }
            
            setupSearch() {
                const searchInput = document.querySelector('.search-bar input');
                let searchTimeout;
                
                searchInput.addEventListener('input', (e) => {
                    clearTimeout(searchTimeout);
                    searchTimeout = setTimeout(() => {
                        if (e.target.value.trim().length > 2) {
                            this.performSearch(e.target.value.trim());
                        }
                    }, 500);
                });
                
                searchInput.addEventListener('keypress', (e) => {
                    if (e.key === 'Enter' && e.target.value.trim()) {
                        this.performSearch(e.target.value.trim());
                    }
                });
            }
            
            async performSearch(query) {
                this.showToast(`Searching for: "${query}"`, 'info');
                
                // Simulate API call
                try {
                    await new Promise(resolve => setTimeout(resolve, 800));
                    // In real app: await fetch(`/api/search?q=${encodeURIComponent(query)}`);
                    
                    this.showToast(`Found results for "${query}"`, 'success');
                } catch (error) {
                    this.showToast('Search failed. Please try again.', 'error');
                }
            }
            
            setupNotifications() {
                const notificationBell = document.getElementById('notificationBell');
                
                notificationBell.addEventListener('click', () => {
                    this.showNotifications();
                });
                
                // Simulate real-time notifications
                setInterval(() => {
                    this.simulateNewNotification();
                }, 30000);
            }
            
            showNotifications() {
                const notifications = [
                    { id: 1, text: 'New owner registration pending review', time: '2 min ago', type: 'approval' },
                    { id: 2, text: 'System maintenance scheduled for Sunday', time: '1 hour ago', type: 'system' },
                    { id: 3, text: '3 new agreements created today', time: '2 hours ago', type: 'agreement' },
                    { id: 4, text: 'Database backup completed successfully', time: '3 hours ago', type: 'system' },
                    { id: 5, text: 'User satisfaction survey results available', time: '1 day ago', type: 'feedback' }
                ];
                
                const modalHTML = `
                    <div class="notification-modal" style="
                        position: fixed;
                        top: 100px;
                        right: 50px;
                        background: linear-gradient(135deg, rgba(255, 255, 255, 0.95), rgba(255, 255, 255, 0.9));
                        backdrop-filter: blur(20px);
                        border-radius: var(--border-radius);
                        padding: 30px;
                        box-shadow: var(--shadow-xl);
                        z-index: 9999;
                        width: 400px;
                        max-height: 600px;
                        overflow-y: auto;
                        animation: fadeInUp 0.3s ease;
                        border: 1px solid rgba(255, 255, 255, 0.4);
                    ">
                        <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 25px;">
                            <h3 style="color: var(--primary-color); font-size: 20px; font-weight: 700;">
                                <i class="fas fa-bell" style="margin-right: 10px;"></i>
                                Notifications
                            </h3>
                            <button onclick="this.parentElement.parentElement.remove()" style="
                                background: none;
                                border: none;
                                color: #64748b;
                                cursor: pointer;
                                font-size: 18px;
                                padding: 8px;
                                border-radius: 50%;
                                transition: var(--transition);
                            ">
                                <i class="fas fa-times"></i>
                            </button>
                        </div>
                        <div style="display: flex; flex-direction: column; gap: 15px;">
                            ${notifications.map(notif => `
                                <div class="notification-item" style="
                                    padding: 18px;
                                    background: ${notif.type === 'approval' ? 'rgba(57, 73, 171, 0.05)' : 
                                                notif.type === 'system' ? 'rgba(0, 200, 83, 0.05)' : 
                                                'rgba(41, 121, 255, 0.05)'};
                                    border-radius: var(--border-radius-sm);
                                    border-left: 4px solid ${notif.type === 'approval' ? 'var(--accent-color)' : 
                                                       notif.type === 'system' ? 'var(--success-color)' : 
                                                       'var(--info-color)'};
                                    cursor: pointer;
                                    transition: var(--transition);
                                " onclick="dashboard.markNotificationAsRead(${notif.id})">
                                    <div style="display: flex; justify-content: space-between; margin-bottom: 8px;">
                                        <span style="font-weight: 600; color: var(--primary-color);">${notif.text}</span>
                                        <span style="font-size: 12px; color: #64748b;">${notif.time}</span>
                                    </div>
                                    <div style="display: flex; align-items: center; gap: 10px;">
                                        <span style="padding: 4px 12px; background: ${notif.type === 'approval' ? 'rgba(57, 73, 171, 0.1)' : 
                                                                           notif.type === 'system' ? 'rgba(0, 200, 83, 0.1)' : 
                                                                           'rgba(41, 121, 255, 0.1)'}; 
                                               border-radius: 20px; 
                                               font-size: 12px; 
                                               color: ${notif.type === 'approval' ? 'var(--accent-color)' : 
                                                      notif.type === 'system' ? 'var(--success-color)' : 
                                                      'var(--info-color)'};
                                               font-weight: 600;">
                                            ${notif.type}
                                        </span>
                                    </div>
                                </div>
                            `).join('')}
                        </div>
                        <button onclick="dashboard.clearAllNotifications()" style="
                            width: 100%;
                            margin-top: 25px;
                            padding: 14px;
                            background: linear-gradient(135deg, var(--accent-color), var(--primary-light));
                            color: white;
                            border: none;
                            border-radius: var(--border-radius);
                            font-weight: 600;
                            cursor: pointer;
                            transition: var(--transition);
                        ">
                            <i class="fas fa-check-double" style="margin-right: 10px;"></i>
                            Mark All as Read
                        </button>
                    </div>
                `;
                
                const modal = document.createElement('div');
                modal.innerHTML = modalHTML;
                document.body.appendChild(modal.firstElementChild);
                
                // Update badge
                document.getElementById('notificationBadge').textContent = '0';
            }
            
            simulateNewNotification() {
                const badges = ['approval', 'system', 'agreement'];
                const randomBadge = badges[Math.floor(Math.random() * badges.length)];
                const badge = document.getElementById('notificationBadge');
                const currentCount = parseInt(badge.textContent);
                
                if (currentCount < 5) { // Limit to 5 notifications
                    badge.textContent = currentCount + 1;
                    badge.style.animation = 'bounce 0.5s';
                    setTimeout(() => {
                        badge.style.animation = '';
                    }, 500);
                    
                    // Show subtle notification toast
                    if (currentCount === 0) {
                        this.showToast('New notification received', 'info');
                    }
                }
            }
            
            markNotificationAsRead(id) {
                this.showToast(`Notification ${id} marked as read`, 'success');
                // In real app: API call to mark notification as read
            }
            
            clearAllNotifications() {
                document.getElementById('notificationBadge').textContent = '0';
                this.showToast('All notifications cleared', 'success');
                
                // Remove notification modal
                const modal = document.querySelector('.notification-modal');
                if (modal) modal.remove();
            }
            
            async loadDashboardData() {
                try {
                    // Show loading state
                    this.showLoading();
                    
                    // Simulate API call
                    const data = await this.fetchDashboardData();
                    
                    // Update UI with new data
                    this.updateDashboard(data);
                    
                    // Hide loading state
                    this.hideLoading();
                    
                    // Schedule next update
                    setTimeout(() => this.loadDashboardData(), 30000);
                    
                } catch (error) {
                    this.showToast('Failed to load dashboard data', 'error');
                    console.error('Dashboard load error:', error);
                }
            }
            
            async fetchDashboardData() {
                // Simulate API delay
                await new Promise(resolve => setTimeout(resolve, 1200));
                
                // Mock data - replace with actual API call
                return {
                    totalOwners: 48 + Math.floor(Math.random() * 10),
                    pendingApprovals: Math.floor(Math.random() * 15) + 5,
                    activeAgreements: 127 + Math.floor(Math.random() * 20),
                    revenue: 24800 + Math.floor(Math.random() * 5000),
                    systemUptime: 99.8 - Math.random() * 0.5,
                    activeUsers: 245 + Math.floor(Math.random() * 15),
                    responseTime: 2.4 + Math.random() * 0.5,
                    userSatisfaction: 89 + Math.random() * 10
                };
            }
            
            updateDashboard(data) {
                this.animateValue('totalOwners', data.totalOwners);
                this.animateValue('pendingApprovals', data.pendingApprovals);
                this.animateValue('activeAgreements', data.activeAgreements);
                this.animateValue('pendingCount', `${data.pendingApprovals} pending`);
                this.animateValue('pendingBadge', data.pendingApprovals);
                
                // Update other metrics
                const metricElements = {
                    'metric-uptime': `${data.systemUptime.toFixed(1)}%`,
                    'metric-response': `${data.responseTime.toFixed(1)}s`,
                    'metric-users': data.activeUsers,
                    'metric-satisfaction': `${Math.min(data.userSatisfaction, 100).toFixed(0)}%`
                };
                
                Object.entries(metricElements).forEach(([id, value]) => {
                    const element = document.getElementById(id);
                    if (element) {
                        this.animateValue(id, value);
                    }
                });
            }
            
            animateValue(elementId, newValue) {
                const element = document.getElementById(elementId);
                if (!element) return;
                
                const currentValue = parseFloat(element.textContent.replace(/[^0-9.]/g, '')) || 0;
                const isNumeric = typeof newValue === 'number';
                const targetValue = isNumeric ? newValue : parseFloat(newValue.replace(/[^0-9.]/g, '')) || 0;
                
                if (currentValue === targetValue) return;
                
                const duration = 1500;
                const steps = 60;
                const increment = (targetValue - currentValue) / steps;
                let currentStep = 0;
                let currentDisplay = currentValue;
                
                const timer = setInterval(() => {
                    currentStep++;
                    currentDisplay += increment;
                    
                    if (currentStep === steps) {
                        element.textContent = isNumeric ? Math.round(targetValue) : newValue;
                        clearInterval(timer);
                        
                        // Add success animation
                        element.style.transform = 'scale(1.2)';
                        setTimeout(() => {
                            element.style.transform = 'scale(1)';
                        }, 300);
                    } else {
                        element.textContent = isNumeric ? Math.round(currentDisplay) : 
                            `${Math.round(currentDisplay)}${newValue.toString().replace(/[0-9.]/g, '')}`;
                    }
                }, duration / steps);
            }
            
            showLoading() {
                // Add loading skeletons to empty states
                const skeletonHTML = `<div class="skeleton" style="width: 100%; height: 100%;"></div>`;
                // Implement skeleton loading as needed
            }
            
            hideLoading() {
                // Remove skeletons
                const skeletons = document.querySelectorAll('.skeleton');
                skeletons.forEach(skeleton => skeleton.remove());
            }
            
            setupKeyboardShortcuts() {
                document.addEventListener('keydown', (e) => {
                    // Ctrl/Cmd + K for search
                    if ((e.ctrlKey || e.metaKey) && e.key === 'k') {
                        e.preventDefault();
                        const searchInput = document.querySelector('.search-bar input');
                        searchInput.focus();
                        searchInput.select();
                    }
                    
                    // Esc to close modals/sidebar
                    if (e.key === 'Escape') {
                        const modal = document.querySelector('.notification-modal');
                        if (modal) modal.remove();
                        
                        if (window.innerWidth < 992) {
                            this.toggleSidebar();
                        }
                    }
                    
                    // Numbers 1-4 for quick navigation
                    if (e.key >= '1' && e.key <= '4' && !e.ctrlKey && !e.metaKey) {
                        const actions = ['owners', 'approvals', 'agreements', 'revenue'];
                        this.navigateTo(actions[parseInt(e.key) - 1]);
                    }
                });
            }
            
            setupAnimations() {
                // Add intersection observer for scroll animations
                const observer = new IntersectionObserver((entries) => {
                    entries.forEach(entry => {
                        if (entry.isIntersecting) {
                            entry.target.style.animationPlayState = 'running';
                            observer.unobserve(entry.target);
                        }
                    });
                }, { threshold: 0.1 });
                
                // Observe all stat cards and action cards
                document.querySelectorAll('.stat-card, .action-card, .metric-item').forEach(el => {
                    observer.observe(el);
                });
            }
            
            updateDate() {
                const now = new Date();
                const options = { 
                    weekday: 'long', 
                    year: 'numeric', 
                    month: 'long', 
                    day: 'numeric',
                    hour: '2-digit',
                    minute: '2-digit'
                };
                document.getElementById('currentDate').textContent = 
                    now.toLocaleDateString('en-US', options);
                
                // Update time every minute
                setInterval(() => this.updateDate(), 60000);
            }
            
            showToast(message, type = 'info') {
                const toastContainer = document.getElementById('toastContainer') || 
                    (() => {
                        const container = document.createElement('div');
                        container.className = 'toast-container';
                        container.id = 'toastContainer';
                        document.body.appendChild(container);
                        return container;
                    })();
                
                const toast = document.createElement('div');
                toast.className = `toast ${type}`;
                toast.innerHTML = `
                    <div style="display: flex; align-items: center; gap: 15px;">
                        <i class="fas ${type === 'success' ? 'fa-check-circle' : 
                                       type === 'error' ? 'fa-exclamation-circle' : 
                                       'fa-info-circle'}" 
                           style="font-size: 20px; 
                                  color: ${type === 'success' ? 'var(--success-color)' : 
                                         type === 'error' ? 'var(--danger-color)' : 
                                         'var(--info-color)'};">
                        </i>
                        <span style="font-weight: 500;">${message}</span>
                    </div>
                    <button onclick="this.parentElement.remove()" style="
                        background: none;
                        border: none;
                        color: #64748b;
                        cursor: pointer;
                        font-size: 18px;
                        padding: 4px;
                        border-radius: 50%;
                        transition: var(--transition);
                    ">
                        <i class="fas fa-times"></i>
                    </button>
                `;
                
                toastContainer.appendChild(toast);
                
                // Auto remove after 5 seconds
                setTimeout(() => {
                    if (toast.parentElement) {
                        toast.style.animation = 'slideInRight 0.4s ease reverse';
                        setTimeout(() => toast.remove(), 400);
                    }
                }, 5000);
            }
            
            navigateTo(destination) {
                const routes = {
                    'owners': 'viewOwners.jsp',
                    'approvals': 'viewOwners.jsp',
                    'agreements': 'manageAgreements.jsp',
                    'revenue': '#reports'
                };
                
                if (routes[destination]) {
                    this.showToast(`Navigating to ${destination}...`, 'info');
                    setTimeout(() => {
                        window.location.href = routes[destination];
                    }, 300);
                }
            }
            
            showRevenueReport() {
                this.showToast('Opening revenue report...', 'info');
                // In real app: window.open('/reports/revenue', '_blank');
            }
            
            showMetricDetails(metric) {
                const details = {
                    'uptime': 'System uptime indicates overall reliability',
                    'response': 'Average response time for API calls',
                    'users': 'Number of currently active user sessions',
                    'satisfaction': 'User satisfaction score from surveys'
                };
                
                this.showToast(`Metric: ${details[metric]}`, 'info');
            }
            
            runSystemDiagnostics() {
                this.showToast('Running system diagnostics...', 'info');
                
                // Simulate diagnostics
                setTimeout(() => {
                    this.showToast('System diagnostics completed successfully', 'success');
                }, 2000);
            }
        }
        
        // Navigation helper functions (kept for compatibility)
        function navigateTo(destination) {
            dashboard.navigateTo(destination);
        }
        
        function showRevenueReport() {
            dashboard.showRevenueReport();
        }
        
        function showMetricDetails(metric) {
            dashboard.showMetricDetails(metric);
        }
        
        function runSystemDiagnostics() {
            dashboard.runSystemDiagnostics();
        }
        
        function handleLogout() {
            if (confirm('Are you sure you want to logout?')) {
                const logoutBtn = document.querySelector('.logout-btn');
                const originalHTML = logoutBtn.innerHTML;
                
                logoutBtn.innerHTML = '<i class="fas fa-spinner fa-spin"></i> Logging out...';
                logoutBtn.disabled = true;
                
                // Simulate logout process
                setTimeout(() => {
                    window.location.href = 'LogoutServlet';
                }, 1500);
            }
        }
        
        // Initialize dashboard when DOM is loaded
        document.addEventListener('DOMContentLoaded', () => {
            window.dashboard = new DashboardController();
        });
    </script>
</body>
</html>