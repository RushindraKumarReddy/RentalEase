<%@ page import="java.sql.*" %>
<%@ page import="db.DBConnection" %>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Owner Approvals | Admin Dashboard</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    <style>
        :root {
            --primary-color: #1a237e;
            --primary-light: #534bae;
            --accent-color: #3949ab;
            --success-color: #00c853;
            --warning-color: #ff9100;
            --danger-color: #ff1744;
            --info-color: #2979ff;
            --glass-bg: rgba(255, 255, 255, 0.1);
            --glass-border: rgba(255, 255, 255, 0.2);
            --border-radius: 24px;
            --border-radius-sm: 16px;
            --border-radius-lg: 32px;
            --shadow-sm: 0 4px 24px rgba(0,0,0,0.06);
            --shadow-md: 0 8px 40px rgba(0,0,0,0.10);
            --shadow-lg: 0 16px 56px rgba(0,0,0,0.14);
            --shadow-xl: 0 24px 72px rgba(0,0,0,0.18);
            --transition: all 0.5s cubic-bezier(0.4, 0, 0.2, 1);
        }
        
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
            font-family: 'Inter', -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, Oxygen, Ubuntu, sans-serif;
        }
        
        body {
            background: linear-gradient(165deg, #f0f4f8 0%, #e8eff5 100%);
            color: #1e293b;
            min-height: 100vh;
            padding: 0;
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
                radial-gradient(circle at 15% 85%, rgba(57, 73, 171, 0.15) 0%, transparent 55%),
                radial-gradient(circle at 85% 15%, rgba(0, 200, 83, 0.12) 0%, transparent 55%),
                radial-gradient(circle at 50% 50%, rgba(255, 145, 0, 0.08) 0%, transparent 60%);
            pointer-events: none;
            z-index: -1;
        }
        
        .dashboard-container {
            max-width: 1800px;
            margin: 0 auto;
            padding: 0 40px;
            position: relative;
        }
        
        /* Glass Header */
        .header {
            background: linear-gradient(165deg, rgba(255, 255, 255, 0.92), rgba(255, 255, 255, 0.78));
            backdrop-filter: blur(30px) saturate(200%);
            -webkit-backdrop-filter: blur(30px) saturate(200%);
            padding: 35px 45px;
            border-radius: var(--border-radius-lg);
            box-shadow: var(--shadow-lg);
            margin: 40px 0 50px;
            display: flex;
            justify-content: space-between;
            align-items: center;
            border: 1px solid rgba(255, 255, 255, 0.6);
            position: relative;
            overflow: hidden;
            animation: slideInDown 0.9s cubic-bezier(0.4, 0, 0.2, 1);
        }
        
        .header::before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            height: 6px;
            background: linear-gradient(90deg, 
                #667eea 0%, 
                #764ba2 25%, 
                #f093fb 50%, 
                #f5576c 75%, 
                #4facfe 100%);
            background-size: 200% auto;
            animation: gradientShift 8s ease infinite;
        }
        
        .header-left h1 {
            font-size: 38px;
            background: linear-gradient(165deg, var(--primary-color), var(--primary-light));
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            margin-bottom: 14px;
            font-weight: 900;
            letter-spacing: -0.8px;
            display: flex;
            align-items: center;
            gap: 18px;
            position: relative;
        }
        
        .header-left h1::after {
            content: '';
            position: absolute;
            bottom: -10px;
            left: 0;
            width: 80px;
            height: 4px;
            background: linear-gradient(90deg, var(--accent-color), var(--primary-light));
            border-radius: 2px;
        }
        
        .header-left p {
            color: #64748b;
            font-size: 17px;
            font-weight: 500;
            display: flex;
            align-items: center;
            gap: 14px;
            padding-left: 12px;
            opacity: 0.9;
        }
        
        .header-right {
            display: flex;
            align-items: center;
            gap: 30px;
        }
        
        .back-btn {
            background: linear-gradient(165deg, var(--accent-color), var(--primary-light));
            color: white;
            border: none;
            padding: 18px 36px;
            border-radius: var(--border-radius);
            font-weight: 800;
            cursor: pointer;
            display: flex;
            align-items: center;
            gap: 14px;
            transition: var(--transition);
            box-shadow: 0 12px 40px rgba(57, 73, 171, 0.35);
            text-decoration: none;
            position: relative;
            overflow: hidden;
            letter-spacing: 0.4px;
            border: 2px solid rgba(255, 255, 255, 0.3);
        }
        
        .back-btn::before {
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
        
        .back-btn:hover {
            transform: translateY(-6px) scale(1.05);
            box-shadow: 0 20px 60px rgba(57, 73, 171, 0.45);
        }
        
        .back-btn:hover::before {
            left: 150%;
        }
        
        /* Enhanced Stats Cards */
        .stats-cards {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(300px, 1fr));
            gap: 35px;
            margin-bottom: 50px;
            animation: fadeInUp 0.9s cubic-bezier(0.4, 0, 0.2, 1) 0.2s both;
        }
        
        .stat-card {
            background: linear-gradient(165deg, rgba(255, 255, 255, 0.92), rgba(255, 255, 255, 0.78));
            backdrop-filter: blur(30px);
            border-radius: var(--border-radius);
            padding: 38px;
            box-shadow: var(--shadow-md);
            transition: var(--transition);
            border: 1px solid rgba(255, 255, 255, 0.6);
            position: relative;
            overflow: hidden;
            cursor: pointer;
            transform-style: preserve-3d;
            perspective: 1000px;
        }
        
        .stat-card::before {
            content: '';
            position: absolute;
            inset: 0;
            background: linear-gradient(45deg, transparent 30%, rgba(255,255,255,0.4) 50%, transparent 70%);
            transform: translateX(-100%);
            transition: 0.8s;
        }
        
        .stat-card:hover::before {
            transform: translateX(100%);
        }
        
        .stat-card:hover {
            transform: translateY(-15px) rotateX(5deg) scale(1.03);
            box-shadow: var(--shadow-xl);
            border-color: var(--accent-color);
        }
        
        .stat-card::after {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            height: 6px;
            background: linear-gradient(90deg, var(--accent-color), var(--primary-light));
            border-radius: 6px 6px 0 0;
        }
        
        .stat-icon {
            width: 72px;
            height: 72px;
            border-radius: var(--border-radius);
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 32px;
            color: white;
            margin-bottom: 28px;
            box-shadow: 0 16px 40px rgba(0, 0, 0, 0.25);
            position: relative;
            overflow: hidden;
            transition: var(--transition);
        }
        
        .stat-icon::after {
            content: '';
            position: absolute;
            inset: 0;
            background: linear-gradient(45deg, transparent 30%, rgba(255,255,255,0.4) 50%, transparent 70%);
            transform: translateX(-100%);
            animation: shineEffect 3s infinite;
        }
        
        .stat-card:hover .stat-icon {
            transform: scale(1.15) rotate(10deg);
        }
        
        .stat-content h3 {
            font-size: 16px;
            color: #64748b;
            text-transform: uppercase;
            letter-spacing: 2px;
            margin-bottom: 14px;
            font-weight: 800;
            position: relative;
            display: inline-block;
        }
        
        .stat-content h3::after {
            content: '';
            position: absolute;
            bottom: -6px;
            left: 0;
            width: 40px;
            height: 3px;
            background: linear-gradient(90deg, var(--accent-color), transparent);
            border-radius: 2px;
        }
        
        .stat-value {
            font-size: 52px;
            font-weight: 900;
            background: linear-gradient(165deg, var(--primary-color), var(--primary-light));
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            margin-bottom: 18px;
            line-height: 1;
            letter-spacing: -1.5px;
            text-shadow: 2px 2px 4px rgba(0,0,0,0.05);
        }
        
        /* Glass Main Content */
        .main-content {
            background: linear-gradient(165deg, rgba(255, 255, 255, 0.92), rgba(255, 255, 255, 0.78));
            backdrop-filter: blur(30px);
            border-radius: var(--border-radius-lg);
            box-shadow: var(--shadow-lg);
            border: 1px solid rgba(255, 255, 255, 0.6);
            overflow: hidden;
            margin-bottom: 50px;
            animation: fadeInUp 0.9s cubic-bezier(0.4, 0, 0.2, 1) 0.4s both;
            transform-style: preserve-3d;
        }
        
        .content-header {
            background: linear-gradient(165deg, rgba(248, 250, 252, 0.85), rgba(241, 245, 249, 0.7));
            backdrop-filter: blur(20px);
            padding: 35px 45px;
            border-bottom: 1px solid rgba(226, 232, 240, 0.6);
            display: flex;
            justify-content: space-between;
            align-items: center;
            position: relative;
            transform: translateZ(20px);
        }
        
        .content-header::before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            height: 5px;
            background: linear-gradient(90deg, 
                #667eea 0%, 
                #764ba2 50%, 
                #667eea 100%);
            background-size: 200% auto;
            animation: gradientShift 6s ease infinite;
        }
        
        .content-header h2 {
            font-size: 32px;
            color: var(--primary-color);
            font-weight: 900;
            display: flex;
            align-items: center;
            gap: 20px;
            letter-spacing: -0.6px;
            position: relative;
        }
        
        .content-header h2 i {
            background: linear-gradient(165deg, var(--accent-color), var(--primary-light));
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            font-size: 32px;
            animation: bounce 3s infinite;
        }
        
        .pending-badge {
            background: linear-gradient(165deg, var(--warning-color), #ff6b00);
            color: white;
            padding: 12px 28px;
            border-radius: 30px;
            font-size: 16px;
            font-weight: 800;
            display: flex;
            align-items: center;
            gap: 12px;
            box-shadow: 0 12px 32px rgba(255, 145, 0, 0.35);
            border: 2px solid rgba(255, 255, 255, 0.4);
            animation: pulse 2.5s infinite;
            position: relative;
            overflow: hidden;
        }
        
        .pending-badge::before {
            content: '';
            position: absolute;
            top: -50%;
            left: -50%;
            width: 200%;
            height: 200%;
            background: linear-gradient(45deg, transparent 30%, rgba(255,255,255,0.3) 50%, transparent 70%);
            transform: rotate(45deg);
            animation: badgeShine 4s infinite;
        }
        
        /* Premium Owners Grid */
        .owners-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(420px, 1fr));
            gap: 35px;
            padding: 45px;
        }
        
        .owner-card {
            background: linear-gradient(165deg, rgba(255, 255, 255, 0.92), rgba(255, 255, 255, 0.78));
            backdrop-filter: blur(30px);
            border-radius: var(--border-radius);
            padding: 40px;
            border: 1px solid rgba(226, 232, 240, 0.7);
            transition: var(--transition);
            position: relative;
            overflow: hidden;
            animation: fadeInUp 0.7s cubic-bezier(0.4, 0, 0.2, 1) forwards;
            opacity: 0;
            transform: translateY(30px) rotateX(5deg);
            transform-style: preserve-3d;
            perspective: 1000px;
        }
        
        .owner-card:nth-child(1) { animation-delay: 0.5s; }
        .owner-card:nth-child(2) { animation-delay: 0.6s; }
        .owner-card:nth-child(3) { animation-delay: 0.7s; }
        .owner-card:nth-child(4) { animation-delay: 0.8s; }
        .owner-card:nth-child(5) { animation-delay: 0.9s; }
        .owner-card:nth-child(6) { animation-delay: 1.0s; }
        
        .owner-card:hover {
            transform: translateY(-15px) rotateX(0deg) scale(1.03);
            box-shadow: var(--shadow-xl);
            border-color: var(--accent-color);
        }
        
        .owner-card::before {
            content: '';
            position: absolute;
            left: 0;
            top: 0;
            bottom: 0;
            width: 6px;
            background: linear-gradient(180deg, var(--warning-color), #ff6b00, #ff9100);
            border-radius: 6px 0 0 6px;
        }
        
        .owner-card::after {
            content: '';
            position: absolute;
            inset: 0;
            background: linear-gradient(45deg, transparent 40%, rgba(255,255,255,0.3) 50%, transparent 60%);
            transform: translateX(-150%);
        }
        
        .owner-card:hover::after {
            animation: cardShine 1.5s forwards;
        }
        
        .owner-header {
            display: flex;
            align-items: center;
            gap: 28px;
            margin-bottom: 35px;
            position: relative;
            z-index: 2;
        }
        
        .owner-avatar {
            width: 84px;
            height: 84px;
            border-radius: 26px;
            background: linear-gradient(165deg, var(--accent-color), var(--primary-light));
            color: white;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 32px;
            font-weight: 800;
            box-shadow: 0 16px 48px rgba(57, 73, 171, 0.45);
            position: relative;
            overflow: hidden;
            transition: var(--transition);
        }
        
        .owner-avatar::after {
            content: '';
            position: absolute;
            inset: 0;
            background: linear-gradient(45deg, transparent 30%, rgba(255,255,255,0.4) 50%, transparent 70%);
            transform: translateX(-100%);
            animation: shineEffect 4s infinite;
        }
        
        .owner-card:hover .owner-avatar {
            transform: scale(1.1) rotate(15deg);
            box-shadow: 0 20px 56px rgba(57, 73, 171, 0.55);
        }
        
        .owner-info h3 {
            font-size: 26px;
            color: var(--primary-color);
            margin-bottom: 10px;
            font-weight: 900;
            letter-spacing: -0.4px;
            position: relative;
            display: inline-block;
        }
        
        .owner-info h3::after {
            content: '';
            position: absolute;
            bottom: -6px;
            left: 0;
            width: 60px;
            height: 4px;
            background: linear-gradient(90deg, var(--accent-color), transparent);
            border-radius: 2px;
        }
        
        .owner-id {
            color: #64748b;
            font-size: 15px;
            font-weight: 700;
            background: linear-gradient(165deg, rgba(241, 245, 249, 0.85), rgba(226, 232, 240, 0.7));
            padding: 8px 18px;
            border-radius: 24px;
            border: 1px solid rgba(226, 232, 240, 0.5);
            display: inline-block;
            box-shadow: 0 4px 16px rgba(0,0,0,0.05);
            transition: var(--transition);
        }
        
        .owner-id:hover {
            transform: translateY(-3px);
            box-shadow: 0 8px 24px rgba(0,0,0,0.1);
        }
        
        /* Enhanced Detail Items */
        .owner-details {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 28px;
            margin-bottom: 35px;
        }
        
        .detail-item {
            display: flex;
            align-items: center;
            gap: 18px;
            padding: 20px;
            background: linear-gradient(165deg, rgba(248, 250, 252, 0.85), rgba(241, 245, 249, 0.7));
            border-radius: var(--border-radius-sm);
            border: 1px solid rgba(226, 232, 240, 0.6);
            transition: var(--transition);
            transform-style: preserve-3d;
        }
        
        .detail-item:hover {
            transform: translateY(-8px) translateZ(10px);
            border-color: var(--accent-color);
            box-shadow: var(--shadow-md);
        }
        
        .detail-icon {
            width: 52px;
            height: 52px;
            border-radius: 18px;
            background: linear-gradient(165deg, var(--accent-color), var(--primary-light));
            display: flex;
            align-items: center;
            justify-content: center;
            color: white;
            font-size: 22px;
            box-shadow: 0 8px 28px rgba(57, 73, 171, 0.35);
            flex-shrink: 0;
        }
        
        .detail-content h4 {
            font-size: 14px;
            color: #64748b;
            text-transform: uppercase;
            letter-spacing: 1.5px;
            margin-bottom: 8px;
            font-weight: 800;
        }
        
        .detail-content p {
            color: var(--primary-color);
            font-size: 18px;
            font-weight: 700;
            line-height: 1.4;
        }
        
        /* Premium Status Badge */
        .status-badge {
            display: inline-flex;
            align-items: center;
            gap: 12px;
            padding: 12px 24px;
            border-radius: 30px;
            font-size: 15px;
            font-weight: 800;
            background: linear-gradient(165deg, rgba(255, 145, 0, 0.2), rgba(255, 145, 0, 0.1));
            color: var(--warning-color);
            border: 2px solid rgba(255, 145, 0, 0.3);
            backdrop-filter: blur(20px);
            animation: pulse 2s infinite;
            box-shadow: 0 8px 24px rgba(255, 145, 0, 0.15);
        }
        
        /* Premium Action Buttons */
        .action-buttons {
            display: flex;
            gap: 24px;
            margin-top: 35px;
        }
        
        .action-btn {
            flex: 1;
            padding: 22px;
            border-radius: var(--border-radius);
            border: none;
            font-weight: 800;
            cursor: pointer;
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 14px;
            transition: var(--transition);
            text-decoration: none;
            font-size: 16px;
            position: relative;
            overflow: hidden;
            letter-spacing: 0.4px;
            transform-style: preserve-3d;
            border: 2px solid transparent;
        }
        
        .action-btn::before {
            content: '';
            position: absolute;
            top: 0;
            left: -150%;
            width: 150%;
            height: 100%;
            background: linear-gradient(90deg, 
                transparent 0%, 
                rgba(255, 255, 255, 0.4) 50%, 
                transparent 100%);
            transform: skewX(-25deg);
            transition: 0.8s;
        }
        
        .action-btn:hover::before {
            left: 150%;
        }
        
        .action-btn.approve {
            background: linear-gradient(165deg, var(--success-color), #00a844);
            color: white;
            box-shadow: 0 12px 40px rgba(0, 200, 83, 0.35);
            border-color: rgba(0, 200, 83, 0.3);
        }
        
        .action-btn.approve:hover {
            transform: translateY(-8px) scale(1.08) translateZ(20px);
            box-shadow: 0 20px 60px rgba(0, 200, 83, 0.45);
        }
        
        .action-btn.reject {
            background: linear-gradient(165deg, var(--danger-color), #d50000);
            color: white;
            box-shadow: 0 12px 40px rgba(255, 23, 68, 0.35);
            border-color: rgba(255, 23, 68, 0.3);
        }
        
        .action-btn.reject:hover {
            transform: translateY(-8px) scale(1.08) translateZ(20px);
            box-shadow: 0 20px 60px rgba(255, 23, 68, 0.45);
        }
        
        /* Premium No Pending State */
        .no-pending {
            grid-column: 1 / -1;
            text-align: center;
            padding: 120px 45px;
            background: linear-gradient(165deg, rgba(248, 250, 252, 0.85), rgba(241, 245, 249, 0.7));
            backdrop-filter: blur(30px);
            border-radius: var(--border-radius);
            border: 2px dashed rgba(226, 232, 240, 0.7);
            position: relative;
            overflow: hidden;
        }
        
        .no-pending::before {
            content: '';
            position: absolute;
            inset: 0;
            background: linear-gradient(45deg, transparent 45%, rgba(255,255,255,0.3) 50%, transparent 55%);
            animation: shineEffect 3s infinite;
        }
        
        .no-pending-icon {
            width: 160px;
            height: 160px;
            background: linear-gradient(165deg, rgba(226, 232, 240, 0.85), rgba(203, 213, 224, 0.7));
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            margin: 0 auto 45px;
            color: var(--success-color);
            font-size: 64px;
            box-shadow: 0 20px 56px rgba(0, 0, 0, 0.15);
            animation: float 4s ease-in-out infinite;
            position: relative;
            overflow: hidden;
        }
        
        .no-pending-icon::after {
            content: '';
            position: absolute;
            inset: 0;
            background: linear-gradient(45deg, transparent 40%, rgba(255,255,255,0.4) 50%, transparent 60%);
            animation: rotateShine 6s linear infinite;
        }
        
        .no-pending h3 {
            font-size: 38px;
            background: linear-gradient(165deg, var(--primary-color), var(--primary-light));
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            margin-bottom: 24px;
            font-weight: 900;
            letter-spacing: -0.8px;
        }
        
        .no-pending p {
            color: #64748b;
            font-size: 20px;
            max-width: 560px;
            margin: 0 auto 45px;
            line-height: 1.8;
            font-weight: 500;
        }
        
        /* Premium Toast Notification */
        .toast-container {
            position: fixed;
            top: 45px;
            right: 45px;
            z-index: 9999;
            display: flex;
            flex-direction: column;
            gap: 24px;
            max-width: 450px;
        }
        
        .toast {
            background: linear-gradient(165deg, rgba(255, 255, 255, 0.95), rgba(255, 255, 255, 0.9));
            backdrop-filter: blur(30px);
            border-radius: var(--border-radius);
            padding: 28px 35px;
            box-shadow: var(--shadow-xl);
            border: 1px solid rgba(255, 255, 255, 0.6);
            animation: slideInRight 0.5s cubic-bezier(0.4, 0, 0.2, 1);
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 28px;
            transform-origin: top right;
            border-left: 6px solid var(--success-color);
            position: relative;
            overflow: hidden;
            transform-style: preserve-3d;
        }
        
        .toast::before {
            content: '';
            position: absolute;
            inset: 0;
            background: linear-gradient(45deg, transparent 40%, rgba(255,255,255,0.4) 50%, transparent 60%);
            transform: translateX(-150%);
        }
        
        .toast.show::before {
            animation: toastShine 2s forwards;
        }
        
        .toast.success {
            border-left-color: var(--success-color);
        }
        
        .toast.error {
            border-left-color: var(--danger-color);
        }
        
        .toast.warning {
            border-left-color: var(--warning-color);
        }
        
        .toast.info {
            border-left-color: var(--info-color);
        }
        
        /* Premium Footer */
        footer {
            text-align: center;
            padding: 40px;
            color: #64748b;
            font-size: 16px;
            font-weight: 600;
            border-top: 1px solid rgba(226, 232, 240, 0.6);
            margin-top: 70px;
            background: linear-gradient(165deg, rgba(255, 255, 255, 0.85), rgba(255, 255, 255, 0.7));
            backdrop-filter: blur(30px);
            border-radius: var(--border-radius);
            border: 1px solid rgba(255, 255, 255, 0.6);
            box-shadow: var(--shadow-sm);
            position: relative;
            overflow: hidden;
        }
        
        footer::before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            height: 4px;
            background: linear-gradient(90deg, 
                var(--accent-color) 0%, 
                var(--primary-light) 50%, 
                var(--accent-color) 100%);
            background-size: 200% auto;
            animation: gradientShift 8s ease infinite;
        }
        
        /* Premium Animations */
        @keyframes fadeInUp {
            from {
                opacity: 0;
                transform: translateY(50px) rotateX(10deg);
            }
            to {
                opacity: 1;
                transform: translateY(0) rotateX(0deg);
            }
        }
        
        @keyframes slideInDown {
            from {
                opacity: 0;
                transform: translateY(-50px) scale(0.95);
            }
            to {
                opacity: 1;
                transform: translateY(0) scale(1);
            }
        }
        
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
        
        @keyframes gradientShift {
            0% { background-position: 0% 50%; }
            50% { background-position: 100% 50%; }
            100% { background-position: 0% 50%; }
        }
        
        @keyframes shineEffect {
            0% { transform: translateX(-100%); }
            100% { transform: translateX(200%); }
        }
        
        @keyframes cardShine {
            0% { transform: translateX(-150%); }
            100% { transform: translateX(150%); }
        }
        
        @keyframes toastShine {
            0% { transform: translateX(-150%); }
            100% { transform: translateX(150%); }
        }
        
        @keyframes badgeShine {
            0% { transform: translateX(-100%) translateY(-100%) rotate(45deg); }
            100% { transform: translateX(100%) translateY(100%) rotate(45deg); }
        }
        
        @keyframes rotateShine {
            0% { transform: rotate(0deg); }
            100% { transform: rotate(360deg); }
        }
        
        @keyframes pulse {
            0%, 100% {
                transform: scale(1);
                box-shadow: 0 8px 32px rgba(255, 145, 0, 0.25);
            }
            50% {
                transform: scale(1.05);
                box-shadow: 0 12px 40px rgba(255, 145, 0, 0.35);
            }
        }
        
        @keyframes bounce {
            0%, 100% {
                transform: translateY(0);
            }
            50% {
                transform: translateY(-12px);
            }
        }
        
        @keyframes float {
            0%, 100% {
                transform: translateY(0) rotate(0deg);
            }
            50% {
                transform: translateY(-20px) rotate(5deg);
            }
        }
        
        /* Responsive Design */
        @media (max-width: 1600px) {
            .owners-grid {
                grid-template-columns: repeat(auto-fill, minmax(380px, 1fr));
            }
        }
        
        @media (max-width: 1400px) {
            .dashboard-container {
                padding: 0 35px;
            }
            
            .owners-grid {
                grid-template-columns: repeat(auto-fill, minmax(360px, 1fr));
            }
        }
        
        @media (max-width: 1200px) {
            .dashboard-container {
                padding: 0 30px;
            }
            
            .owners-grid {
                grid-template-columns: repeat(auto-fill, minmax(340px, 1fr));
                padding: 40px;
                gap: 30px;
            }
            
            .owner-card {
                padding: 35px;
            }
        }
        
        @media (max-width: 992px) {
            .header {
                flex-direction: column;
                align-items: flex-start;
                gap: 28px;
                padding: 30px 35px;
            }
            
            .header-right {
                width: 100%;
                justify-content: flex-start;
            }
            
            .owners-grid {
                grid-template-columns: repeat(auto-fill, minmax(320px, 1fr));
                gap: 28px;
                padding: 35px;
            }
            
            .owner-details {
                grid-template-columns: 1fr;
            }
            
            .action-buttons {
                flex-direction: column;
                gap: 20px;
            }
            
            .content-header {
                flex-direction: column;
                align-items: flex-start;
                gap: 24px;
            }
        }
        
        @media (max-width: 768px) {
            body {
                padding: 20px;
            }
            
            .dashboard-container {
                padding: 0 25px;
            }
            
            .header {
                margin: 30px 0 40px;
                padding: 28px;
            }
            
            .stats-cards {
                grid-template-columns: repeat(auto-fit, minmax(280px, 1fr));
                gap: 30px;
            }
            
            .stat-value {
                font-size: 42px;
            }
            
            .content-header {
                padding: 28px 32px;
            }
            
            .pending-badge {
                align-self: flex-start;
            }
            
            .owner-card {
                padding: 32px;
            }
            
            .owner-avatar {
                width: 72px;
                height: 72px;
                font-size: 28px;
            }
            
            .owner-info h3 {
                font-size: 22px;
            }
        }
        
        @media (max-width: 576px) {
            .dashboard-container {
                padding: 0 20px;
            }
            
            .header {
                padding: 24px;
            }
            
            .header-left h1 {
                font-size: 32px;
            }
            
            .stats-cards {
                grid-template-columns: 1fr;
            }
            
            .stat-value {
                font-size: 38px;
            }
            
            .content-header h2 {
                font-size: 28px;
            }
            
            .owners-grid {
                padding: 28px;
                grid-template-columns: 1fr;
            }
            
            .owner-card {
                padding: 28px;
            }
            
            .owner-header {
                flex-direction: column;
                text-align: center;
                gap: 24px;
            }
            
            .owner-avatar {
                width: 68px;
                height: 68px;
                font-size: 26px;
            }
            
            .no-pending {
                padding: 80px 30px;
            }
            
            .no-pending-icon {
                width: 120px;
                height: 120px;
                font-size: 48px;
            }
            
            .no-pending h3 {
                font-size: 32px;
            }
            
            .no-pending p {
                font-size: 18px;
            }
            
            .toast-container {
                top: 25px;
                right: 25px;
                left: 25px;
                max-width: none;
            }
        }
        
        @media (max-width: 480px) {
            .dashboard-container {
                padding: 0 15px;
            }
            
            .header {
                padding: 20px;
            }
            
            .back-btn {
                width: 100%;
                justify-content: center;
            }
            
            .stat-card {
                padding: 30px;
            }
            
            .owners-grid {
                padding: 24px;
            }
        }
        
        /* Custom Scrollbar */
        ::-webkit-scrollbar {
            width: 14px;
            height: 14px;
        }
        
        ::-webkit-scrollbar-track {
            background: rgba(241, 245, 249, 0.7);
            border-radius: 12px;
            backdrop-filter: blur(20px);
            border: 1px solid rgba(226, 232, 240, 0.5);
        }
        
        ::-webkit-scrollbar-thumb {
            background: linear-gradient(165deg, var(--accent-color), var(--primary-light));
            border-radius: 12px;
            border: 3px solid transparent;
            background-clip: padding-box;
        }
        
        ::-webkit-scrollbar-thumb:hover {
            background: linear-gradient(165deg, var(--primary-light), var(--accent-color));
        }
        
        /* Selection Style */
        ::selection {
            background: rgba(57, 73, 171, 0.3);
            color: white;
        }
        
        /* Focus States */
        *:focus {
            outline: 3px solid rgba(57, 73, 171, 0.3);
            outline-offset: 3px;
        }
        
        /* Loading States */
        .loading-skeleton {
            background: linear-gradient(90deg, 
                rgba(255, 255, 255, 0.1) 25%, 
                rgba(255, 255, 255, 0.3) 50%, 
                rgba(255, 255, 255, 0.1) 75%);
            background-size: 200% 100%;
            animation: shimmer 2s infinite;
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
        
        /* Filter Bar */
        .filter-bar {
            background: linear-gradient(165deg, rgba(255, 255, 255, 0.92), rgba(255, 255, 255, 0.78));
            backdrop-filter: blur(30px);
            padding: 24px 35px;
            border-radius: var(--border-radius);
            border: 1px solid rgba(226, 232, 240, 0.6);
            margin-bottom: 35px;
            display: flex;
            align-items: center;
            gap: 24px;
            flex-wrap: wrap;
            box-shadow: var(--shadow-sm);
            animation: fadeInUp 0.9s cubic-bezier(0.4, 0, 0.2, 1) 0.3s both;
        }
        
        .filter-group {
            display: flex;
            align-items: center;
            gap: 14px;
            padding: 14px 24px;
            background: linear-gradient(165deg, rgba(248, 250, 252, 0.85), rgba(241, 245, 249, 0.7));
            border-radius: var(--border-radius-sm);
            border: 1px solid rgba(226, 232, 240, 0.5);
            transition: var(--transition);
        }
        
        .filter-group:hover {
            transform: translateY(-4px);
            border-color: var(--accent-color);
            box-shadow: var(--shadow-sm);
        }
        
        .filter-group label {
            color: #64748b;
            font-size: 15px;
            font-weight: 700;
            display: flex;
            align-items: center;
            gap: 8px;
        }
        
        .filter-group select {
            background: transparent;
            border: none;
            color: var(--primary-color);
            font-weight: 700;
            outline: none;
            cursor: pointer;
            font-size: 15px;
            padding: 6px 12px;
            border-radius: 8px;
            transition: var(--transition);
        }
        
        .filter-group select:hover {
            background: rgba(57, 73, 171, 0.1);
        }
        
        .filter-group select:focus {
            background: rgba(57, 73, 171, 0.15);
        }
    </style>
</head>
<body>
    <div class="dashboard-container">
        <!-- Premium Header -->
        <header class="header">
            <div class="header-left">
                <h1><i class="fas fa-user-shield"></i> Owner Approvals</h1>
                <p>Review and approve pending owner registrations</p>
            </div>
            <div class="header-right">
                <a href="adminDashboard.jsp" class="back-btn">
                    <i class="fas fa-arrow-left"></i> Back to Dashboard
                </a>
            </div>
        </header>
        
        <!-- Premium Stats Cards -->
        <div class="stats-cards">
            <%
                Connection con = DBConnection.getConnection();
                String countSql = "SELECT COUNT(*) as count FROM owner WHERE status='PENDING'";
                Statement countSt = con.createStatement();
                ResultSet countRs = countSt.executeQuery(countSql);
                int pendingCount = 0;
                if(countRs.next()) {
                    pendingCount = countRs.getInt("count");
                }
                countSt.close();
                
                // Get total owners count
                String totalSql = "SELECT COUNT(*) as total FROM owner";
                Statement totalSt = con.createStatement();
                ResultSet totalRs = totalSt.executeQuery(totalSql);
                int totalOwners = 0;
                if(totalRs.next()) {
                    totalOwners = totalRs.getInt("total");
                }
                totalSt.close();
                
                // Get approved owners count
                String approvedSql = "SELECT COUNT(*) as approved FROM owner WHERE status='APPROVED'";
                Statement approvedSt = con.createStatement();
                ResultSet approvedRs = approvedSt.executeQuery(approvedSql);
                int approvedOwners = 0;
                if(approvedRs.next()) {
                    approvedOwners = approvedRs.getInt("approved");
                }
                approvedSt.close();
            %>
            
            <div class="stat-card" onclick="window.location.href='#pending'">
                <div class="stat-icon" style="background: linear-gradient(165deg, #667eea 0%, #764ba2 100%);">
                    <i class="fas fa-clock"></i>
                </div>
                <div class="stat-content">
                    <h3>Pending Approvals</h3>
                    <div class="stat-value" id="pendingCount"><%= pendingCount %></div>
                    <p>Awaiting review</p>
                </div>
            </div>
            
            <div class="stat-card" onclick="window.location.href='#all'">
                <div class="stat-icon" style="background: linear-gradient(165deg, #4facfe 0%, #00f2fe 100%);">
                    <i class="fas fa-users"></i>
                </div>
                <div class="stat-content">
                    <h3>Total Owners</h3>
                    <div class="stat-value"><%= totalOwners %></div>
                    <p>Registered in system</p>
                </div>
            </div>
            
            <div class="stat-card" onclick="window.location.href='#approved'">
                <div class="stat-icon" style="background: linear-gradient(165deg, #43e97b 0%, #38f9d7 100%);">
                    <i class="fas fa-check-circle"></i>
                </div>
                <div class="stat-content">
                    <h3>Approved Owners</h3>
                    <div class="stat-value"><%= approvedOwners %></div>
                    <p>Actively using system</p>
                </div>
            </div>
            
            <div class="stat-card" onclick="window.location.href='#metrics'">
                <div class="stat-icon" style="background: linear-gradient(165deg, #f093fb 0%, #f5576c 100%);">
                    <i class="fas fa-chart-line"></i>
                </div>
                <div class="stat-content">
                    <h3>Approval Rate</h3>
                    <div class="stat-value">
                        <% 
                            double approvalRate = totalOwners > 0 ? (approvedOwners * 100.0) / totalOwners : 0;
                        %>
                        <%= String.format("%.1f", approvalRate) %>%
                    </div>
                    <p>Overall approval percentage</p>
                </div>
            </div>
        </div>
        
        <!-- Premium Filter Bar -->
        <div class="filter-bar">
            <div class="filter-group">
                <label for="sortBy"><i class="fas fa-sort-amount-down"></i> Sort By:</label>
                <select id="sortBy">
                    <option value="newest">Newest First</option>
                    <option value="oldest">Oldest First</option>
                    <option value="name">Name A-Z</option>
                    <option value="name_desc">Name Z-A</option>
                </select>
            </div>
            
            <div class="filter-group">
                <label for="statusFilter"><i class="fas fa-filter"></i> Status:</label>
                <select id="statusFilter">
                    <option value="all">All Status</option>
                    <option value="pending" selected>Pending Only</option>
                    <option value="approved">Approved Only</option>
                    <option value="rejected">Rejected Only</option>
                </select>
            </div>
            
            <div class="filter-group" style="margin-left: auto;">
                <button class="action-btn approve" style="padding: 12px 24px;" onclick="selectAll()">
                    <i class="fas fa-check-double"></i>
                    Select All
                </button>
            </div>
        </div>
        
        <!-- Premium Main Content -->
        <main class="main-content">
            <div class="content-header">
                <h2><i class="fas fa-user-check"></i> Pending Owner Approvals</h2>
                <div class="pending-badge">
                    <i class="fas fa-exclamation-circle"></i>
                    <span id="pendingBadge"><%= pendingCount %></span> Pending Reviews
                </div>
            </div>
            
            <div class="owners-grid">
                <%
                    String sql = "SELECT * FROM owner WHERE status='PENDING' ORDER BY owner_id DESC";
                    Statement st = con.createStatement();
                    ResultSet rs = st.executeQuery(sql);
                    
                    boolean hasPending = false;
                    
                    while(rs.next()){
                        hasPending = true;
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
                
                <div class="owner-card" data-owner-id="<%= rs.getInt("owner_id") %>">
                    <div class="owner-header">
                        <div class="owner-avatar">
                            <%= initials %>
                        </div>
                        <div class="owner-info">
                            <h3><%= ownerName %></h3>
                            <span class="owner-id">ID: <%= rs.getInt("owner_id") %></span>
                        </div>
                    </div>
                    
                    <div class="owner-details">
                        <div class="detail-item">
                            <div class="detail-icon">
                                <i class="fas fa-envelope"></i>
                            </div>
                            <div class="detail-content">
                                <h4>Email</h4>
                                <p><%= rs.getString("email") %></p>
                            </div>
                        </div>
                        
                        <div class="detail-item">
                            <div class="detail-icon">
                                <i class="fas fa-phone"></i>
                            </div>
                            <div class="detail-content">
                                <h4>Phone</h4>
                                <p><%= rs.getString("phone") %></p>
                            </div>
                        </div>
                        
                        <div class="detail-item">
                            <div class="detail-icon">
                                <i class="fas fa-calendar-alt"></i>
                            </div>
                            <div class="detail-content">
                                <h4>Registered</h4>

                            </div>
                        </div>
                        
                        <div class="detail-item">
                            <div class="detail-icon">
                                <i class="fas fa-info-circle"></i>
                            </div>
                            <div class="detail-content">
                                <h4>Status</h4>
                                <span class="status-badge">
                                    <i class="fas fa-clock"></i>
                                    <%= rs.getString("status") %>
                                </span>
                            </div>
                        </div>
                    </div>
                    
                    <div class="action-buttons">
                        <a href="ApproveOwnerServlet?id=<%= rs.getInt("owner_id") %>" 
                           class="action-btn approve"
                           onclick="return confirmAction(this, 'approve', '<%= ownerName.replace("'", "\\'") %>')">
                            <i class="fas fa-check-circle"></i>
                            Approve
                        </a>
                        <a href="RejectOwnerServlet?id=<%= rs.getInt("owner_id") %>" 
                           class="action-btn reject"
                           onclick="return confirmAction(this, 'reject', '<%= ownerName.replace("'", "\\'") %>')">
                            <i class="fas fa-times-circle"></i>
                            Reject
                        </a>
                    </div>
                </div>
                
                <% 
                    }
                    
                    if (!hasPending) {
                %>
                
                <div class="no-pending">
                    <div class="no-pending-icon">
                        <i class="fas fa-check-circle"></i>
                    </div>
                    <h3>No Pending Approvals</h3>
                    <p>All owner registrations have been reviewed and processed. New registrations will appear here automatically.</p>
                    <a href="adminDashboard.jsp" class="back-btn" style="display: inline-flex; margin-top: 28px;">
                        <i class="fas fa-tachometer-alt"></i>
                        Go to Dashboard
                    </a>
                </div>
                
                <% 
                    }
                    rs.close();
                    st.close();
                    con.close();
                %>
            </div>
        </main>
        
        <footer>
            <p>Admin Dashboard &copy; 2024 | Owner Approval System v3.0</p>
        </footer>
    </div>
    
    <!-- Premium Toast Container -->
    <div class="toast-container" id="toastContainer"></div>

    <script>
        // Premium Toast Manager
        class ToastManager {
    static showToast(title, message, type = 'success', duration = 5000) {

        const toastContainer = document.getElementById('toastContainer') ||
            (() => {
                const container = document.createElement('div');
                container.className = 'toast-container';
                container.id = 'toastContainer';
                document.body.appendChild(container);
                return container;
            })();

        const toast = document.createElement('div');
        toast.className = `toast \${type}`;

        toast.innerHTML = `
            <div style="display:flex;align-items:center;gap:24px;">
                <i class="fas \${type === 'success' ? 'fa-check-circle' :
                               type === 'error' ? 'fa-exclamation-circle' :
                               type === 'warning' ? 'fa-exclamation-triangle' :
                               'fa-info-circle'}"
                   style="
                        font-size:28px;
                        color:\${type === 'success' ? 'var(--success-color)' :
                               type === 'error' ? 'var(--danger-color)' :
                               type === 'warning' ? 'var(--warning-color)' :
                               'var(--info-color)'};
                   ">
                </i>

                <div>
                    <h4 style="font-weight:900;font-size:18px;">\${title}</h4>
                    <p style="margin:0;">\${message}</p>
                </div>
            </div>

            <button onclick="this.parentElement.remove()">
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
        
        // Initialize animations and effects
        document.addEventListener('DOMContentLoaded', function() {
            // Check for URL parameters to show toast
            const urlParams = new URLSearchParams(window.location.search);
            if (urlParams.has('approved')) {
                ToastManager.showToast('Owner Approved', 'Owner has been approved successfully and can now access the system.', 'success');
            } else if (urlParams.has('rejected')) {
                ToastManager.showToast('Owner Rejected', 'Owner registration has been rejected.', 'error');
            }
            
            // Add hover effects to all interactive elements
            const interactiveElements = document.querySelectorAll('.stat-card, .owner-card, .detail-item, .filter-group');
            interactiveElements.forEach(el => {
                el.addEventListener('mouseenter', () => {
                    el.style.transform = el.style.transform.replace(/scale\([^)]*\)/, 'scale(1.03)');
                });
                el.addEventListener('mouseleave', () => {
                    el.style.transform = el.style.transform.replace(/scale\([^)]*\)/, 'scale(1)');
                });
            });
            
            // Add parallax effect on mouse move
            document.addEventListener('mousemove', (e) => {
                const cards = document.querySelectorAll('.stat-card, .owner-card');
                const xAxis = (window.innerWidth / 2 - e.pageX) / 25;
                const yAxis = (window.innerHeight / 2 - e.pageY) / 25;
                
                cards.forEach(card => {
                    card.style.transform = `rotateY(${xAxis}deg) rotateX(${yAxis}deg)`;
                });
            });
        });
        
        // Premium confirmation action
        function confirmAction(element, action, ownerName) {
            const actionText = action === 'approve' ? 'approve' : 'reject';
            const confirmText = action === 'approve' 
                ? `Approve ${ownerName}? This will grant them full access to the system.`
                : `Reject ${ownerName}? This will prevent them from accessing the system.`;
            
            // Show premium custom confirmation modal
            if (!showPremiumConfirm(confirmText, actionText.charAt(0).toUpperCase() + actionText.slice(1))) {
                return false;
            }
            
            // Add premium loading state
            const originalHTML = element.innerHTML;
            element.innerHTML = `<i class="fas fa-spinner fa-spin"></i> Processing...`;
            element.style.opacity = '0.8';
            element.style.pointerEvents = 'none';
            
            // Show processing toast
            ToastManager.showToast('Processing', `${actionText.charAt(0).toUpperCase() + actionText.slice(1)}ing ${ownerName}...`, 'info', 3000);
            
            // Reset after 3 seconds if something goes wrong
            setTimeout(() => {
                element.innerHTML = originalHTML;
                element.style.opacity = '1';
                element.style.pointerEvents = 'auto';
            }, 3000);
            
            return true;
        }
        
        // Premium custom confirmation modal
        function showPremiumConfirm(message, action) {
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
                
                const modalContent = `
    <div style="
        background: linear-gradient(165deg, rgba(255,255,255,0.95), rgba(255,255,255,0.9));
    ">
        <div style="
            height:6px;
            background: linear-gradient(90deg,
                \${action === 'Approve'
                    ? 'var(--success-color), #00a844'
                    : 'var(--danger-color), #d50000'}
            );
        "></div>

        <div style="
            background: linear-gradient(165deg,
                \${action === 'Approve'
                    ? 'var(--success-color), #00a844'
                    : 'var(--danger-color), #d50000'}
            );
        ">
            <i class="fas \${action === 'Approve'
                ? 'fa-check-circle'
                : 'fa-exclamation-triangle'}">
            </i>
        </div>

        <h3>Confirm \${action}</h3>
        <p>\${message}</p>
    </div>
`;

                
                modal.innerHTML = modalContent;
                document.body.appendChild(modal);
                
                // Add event listeners with animations
                const cancelBtn = modal.querySelector('#confirmCancel');
                const proceedBtn = modal.querySelector('#confirmProceed');
                
                cancelBtn.addEventListener('click', () => {
                    modal.style.animation = 'fadeInUp 0.4s cubic-bezier(0.4, 0, 0.2, 1) reverse';
                    setTimeout(() => modal.remove(), 400);
                    resolve(false);
                });
                
                proceedBtn.addEventListener('click', () => {
                    modal.style.animation = 'fadeInUp 0.4s cubic-bezier(0.4, 0, 0.2, 1) reverse';
                    setTimeout(() => modal.remove(), 400);
                    resolve(true);
                });
                
                // Close on background click
                modal.addEventListener('click', (e) => {
                    if (e.target === modal) {
                        modal.style.animation = 'fadeInUp 0.4s cubic-bezier(0.4, 0, 0.2, 1) reverse';
                        setTimeout(() => modal.remove(), 400);
                        resolve(false);
                    }
                });
            });
        }
        
        // Real-time updates (simulated)
        setInterval(() => {
            fetchUpdatedCounts();
        }, 30000);
        
        function fetchUpdatedCounts() {
            // Simulate API call
            setTimeout(() => {
                const newCount = Math.max(0, Math.floor(Math.random() * 5));
                if (newCount > 0) {
                    ToastManager.showToast('New Registrations', `${newCount} new owner(s) need approval`, 'info', 3000);
                    
                    // Animate count update with premium effect
                    const countElement = document.getElementById('pendingCount');
                    const badgeElement = document.getElementById('pendingBadge');
                    const currentCount = parseInt(countElement.textContent);
                    const newTotal = currentCount + newCount;
                    
                    // Animate the number change with premium effect
                    animateNumberPremium(countElement, currentCount, newTotal);
                    animateNumberPremium(badgeElement, currentCount, newTotal);
                }
            }, 1000);
        }
        
        function animateNumberPremium(element, start, end) {
            const duration = 1200;
            const steps = 40;
            const increment = (end - start) / steps;
            let currentStep = 0;
            let currentDisplay = start;
            
            const timer = setInterval(() => {
                currentStep++;
                currentDisplay += increment;
                
                if (currentStep === steps) {
                    element.textContent = end;
                    clearInterval(timer);
                    // Add premium animation
                    element.style.transform = 'scale(1.3)';
                    element.style.color = 'var(--warning-color)';
                    setTimeout(() => {
                        element.style.transform = 'scale(1)';
                        element.style.color = '';
                    }, 500);
                } else {
                    element.textContent = Math.round(currentDisplay);
                }
            }, duration / steps);
        }
        
        // Select All functionality
        function selectAll() {
            const checkboxes = document.querySelectorAll('.owner-checkbox');
            checkboxes.forEach(checkbox => {
                checkbox.checked = true;
            });
            ToastManager.showToast('Selected All', 'All owners have been selected for bulk action', 'info', 2000);
        }
        
        // Premium keyboard shortcuts
        document.addEventListener('keydown', function(e) {
            // Ctrl/Cmd + Enter to approve first pending
            if ((e.ctrlKey || e.metaKey) && e.key === 'Enter') {
                e.preventDefault();
                const firstApproveBtn = document.querySelector('.action-btn.approve');
                if (firstApproveBtn) {
                    firstApproveBtn.click();
                }
            }
            
            // Esc to go back
            if (e.key === 'Escape') {
                window.location.href = 'adminDashboard.jsp';
            }
            
            // Ctrl/Cmd + A to select all
            if ((e.ctrlKey || e.metaKey) && e.key === 'a') {
                e.preventDefault();
                selectAll();
            }
            
            // Ctrl/Cmd + Shift + F to focus filter
            if ((e.ctrlKey || e.metaKey) && e.shiftKey && e.key === 'F') {
                e.preventDefault();
                document.getElementById('statusFilter').focus();
            }
        });
        
        // Premium filter functionality
document.getElementById('sortBy').addEventListener('change', function () {
    ToastManager.showToast(
        'Sorting Applied',
        `Sorted by: \${this.options[this.selectedIndex].text}`,
        'info',
        2000
    );
});


        
document.getElementById('statusFilter').addEventListener('change', function () {
    ToastManager.showToast(
        'Filter Applied',
        `Showing: \${this.options[this.selectedIndex].text} owners`,
        'info',
        2000
    );
});

    </script>
</body>
</html>