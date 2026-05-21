<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.careermind.model.User" %>
<%
    User loggedInUser = (User) request.getAttribute("user");
    if (loggedInUser == null) {
        loggedInUser = session.getAttribute("userId") != null ? 
            ((org.springframework.context.ApplicationContext) application.getAttribute(org.springframework.web.context.WebApplicationContext.ROOT_WEB_APPLICATION_CONTEXT_ATTRIBUTE))
            .getBean(com.careermind.repository.UserRepository.class).findById((Long) session.getAttribute("userId")).orElse(null) : null;
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>CareerMind AI - Your Engineering Career Advisor</title>
    
    <!-- Modern Typography -->
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Outfit:wght@300;400;500;600;700;800&family=Plus+Jakarta+Sans:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    
    <!-- Custom Premium CSS Design System (Original UI Match) -->
    <style>
        :root {
            --bg-body: #f9fafb;
            --navbar-bg: #ffffff;
            --primary: #22c55e;
            --primary-hover: #16a34a;
            --accent-orange: #ff7b54;
            --accent-orange-hover: #fa6c42;
            --text-main: #1f2937;
            --text-muted: #6b7280;
            --border-light: #e5e7eb;
            --banner-green: #14532D;
            
            --font-display: 'Outfit', sans-serif;
            --font-body: 'Plus Jakarta Sans', sans-serif;
            
            --shadow-sm: 0 1px 2px 0 rgba(0, 0, 0, 0.05);
            --shadow-md: 0 4px 6px -1px rgba(0, 0, 0, 0.1), 0 2px 4px -1px rgba(0, 0, 0, 0.06);
            --shadow-lg: 0 10px 15px -3px rgba(0, 0, 0, 0.1), 0 4px 6px -2px rgba(0, 0, 0, 0.05);
        }

        * {
            box-sizing: border-box;
            margin: 0;
            padding: 0;
        }

        body {
            background-color: var(--bg-body);
            color: var(--text-main);
            font-family: var(--font-body);
            min-height: 100vh;
            line-height: 1.5;
            -webkit-font-smoothing: antialiased;
        }

        /* Navbar */
        .navbar {
            position: fixed;
            top: 0;
            left: 0;
            right: 0;
            height: 64px;
            background: var(--navbar-bg);
            border-bottom: 1px solid var(--border-light);
            z-index: 50;
            display: flex;
            align-items: center;
            justify-content: space-between;
            padding: 0 2rem;
        }

        .nav-logo {
            display: flex;
            align-items: center;
            gap: 8px;
            text-decoration: none;
            font-family: var(--font-display);
            font-size: 20px;
            font-weight: 700;
            color: #374151; /* gray-700 */
        }
        .nav-logo svg {
            width: 24px;
            height: 24px;
            color: #4b5563;
        }

        .nav-links {
            display: flex;
            align-items: center;
            gap: 24px;
            list-style: none;
        }

        .nav-item a {
            text-decoration: none;
            font-size: 14px;
            font-weight: 500;
            color: var(--text-muted);
            transition: color 0.2s ease;
        }

        .nav-item a:hover, .nav-item.active a {
            color: var(--text-main);
        }

        .nav-actions {
            display: flex;
            align-items: center;
            gap: 16px;
        }

        /* Shared Button Styles */
        .btn {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            gap: 8px;
            padding: 8px 16px;
            border-radius: 8px;
            font-size: 14px;
            font-weight: 600;
            text-decoration: none;
            cursor: pointer;
            transition: all 0.2s;
            border: none;
        }

        .btn-primary {
            background: var(--primary);
            color: #ffffff;
            border-radius: 9999px; /* pill */
            padding: 6px 20px;
        }
        .btn-primary:hover {
            background: var(--primary-hover);
        }

        .btn-accent {
            background: var(--accent-orange);
            color: #ffffff;
            border-radius: 9999px; /* Fully rounded pill */
            padding: 8px 24px;
        }
        .btn-accent:hover {
            background: var(--accent-orange-hover);
        }

        .btn-outline {
            background: transparent;
            color: var(--text-muted);
            font-weight: 500;
        }
        .btn-outline:hover {
            color: var(--text-main);
        }

        /* Container & Layout */
        .app-container {
            max-width: 1280px;
            margin: 0 auto;
            padding: 88px 24px 60px 24px; /* Padding top accounts for navbar */
        }

        /* Cards */
        .card {
            background: #ffffff;
            border-radius: 16px;
            border: 1px solid var(--border-light);
            padding: 24px;
            box-shadow: var(--shadow-sm);
        }

        .alert-box {
            padding: 12px 16px;
            border-radius: 8px;
            margin-bottom: 24px;
            font-size: 14px;
        }
        .alert-error {
            background: #fef2f2;
            color: #b91c1c;
            border: 1px solid #fecaca;
        }
        .alert-info {
            background: #eff6ff;
            color: #1d4ed8;
            border: 1px solid #bfdbfe;
        }
    </style>
</head>
<body>
    <!-- Navbar -->
    <nav class="navbar">
        <a href="<%= request.getContextPath() %>/" class="nav-logo">
            <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                <rect x="3" y="11" width="18" height="10" rx="2"></rect>
                <circle cx="12" cy="5" r="2"></circle>
                <path d="M12 7v4"></path>
                <line x1="8" y1="16" x2="8" y2="16"></line>
                <line x1="16" y1="16" x2="16" y2="16"></line>
            </svg>
            CareerMind AI
        </a>

        <ul class="nav-links">
            <li class="nav-item"><a href="<%= request.getContextPath() %>/">Home</a></li>
            <li class="nav-item"><a href="<%= request.getContextPath() %>/courses">Courses</a></li>
            <li class="nav-item"><a href="<%= request.getContextPath() %>/companies">Top Companies</a></li>
            <li class="nav-item"><a href="<%= request.getContextPath() %>/progress">Progress</a></li>
            <li class="nav-item"><a href="<%= request.getContextPath() %>/interview">Interview Prep</a></li>
            <li class="nav-item"><a href="<%= request.getContextPath() %>/resume">Resume Builder</a></li>
            <li class="nav-item"><a href="<%= request.getContextPath() %>/skill-gap">Skill Gap</a></li>
            <li class="nav-item"><a href="<%= request.getContextPath() %>/job-match">Job Match</a></li>
        </ul>

        <div class="nav-actions">
            <% if (loggedInUser != null) { %>
                <a href="<%= request.getContextPath() %>/chat" class="btn btn-accent">
                    Talk to AI Agent
                </a>
                <a href="<%= request.getContextPath() %>/profile" class="btn btn-outline" style="display:flex; align-items:center; gap:8px;">
                    Dashboard
                    <svg xmlns="http://www.w3.org/2000/svg" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2"></path><circle cx="12" cy="7" r="4"></circle></svg>
                </a>
                <a href="<%= request.getContextPath() %>/logout" class="btn btn-outline">Log Out</a>
            <% } else { %>
                <a href="<%= request.getContextPath() %>/login" class="btn btn-outline">Log In</a>
                <a href="<%= request.getContextPath() %>/register" class="btn btn-primary">Sign Up</a>
            <% } %>
        </div>
    </nav>
