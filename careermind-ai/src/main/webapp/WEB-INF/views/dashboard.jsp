<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.careermind.model.User" %>
<jsp:include page="header.jsp" />

<%
    User user = (User) request.getAttribute("user");
    if (user == null) {
        user = (User) session.getAttribute("userId") != null ? 
            ((org.springframework.context.ApplicationContext) application.getAttribute(org.springframework.web.context.WebApplicationContext.ROOT_WEB_APPLICATION_CONTEXT_ATTRIBUTE))
            .getBean(com.careermind.repository.UserRepository.class).findById((Long) session.getAttribute("userId")).orElse(null) : null;
    }
%>

<style>
    .dashboard-container {
        padding-top: 40px;
    }

    /* Welcome Banner */
    .welcome-banner {
        background: #14532D; /* Dark Green */
        border-radius: 24px;
        padding: 40px;
        color: white;
        position: relative;
        overflow: hidden;
        margin-bottom: 40px;
        box-shadow: var(--shadow-lg);
    }

    .banner-content {
        position: relative;
        z-index: 10;
    }

    .banner-title {
        font-family: var(--font-display);
        font-size: 32px;
        font-weight: 700;
        margin-bottom: 8px;
    }

    .banner-subtitle {
        color: rgba(255, 255, 255, 0.8);
        font-size: 16px;
        margin-bottom: 24px;
    }

    .banner-circles {
        position: absolute;
        right: -5%;
        top: -50%;
        width: 400px;
        height: 400px;
        border-radius: 50%;
        border: 40px solid rgba(255, 255, 255, 0.1);
        pointer-events: none;
    }
    
    .banner-circles::after {
        content: '';
        position: absolute;
        inset: 40px;
        border-radius: 50%;
        border: 40px solid rgba(255, 255, 255, 0.05);
    }

    /* Dashboard Layout */
    .dashboard-grid {
        display: grid;
        grid-template-columns: 2fr 1fr;
        gap: 32px;
    }

    /* Stats Row */
    .stats-container {
        display: grid;
        grid-template-columns: repeat(3, 1fr);
        gap: 20px;
        margin-bottom: 40px;
    }

    .stat-card {
        background: white;
        border: 1px solid var(--border-light);
        border-radius: 16px;
        padding: 24px;
        display: flex;
        align-items: center;
        gap: 16px;
        box-shadow: var(--shadow-sm);
    }

    .stat-icon {
        width: 48px;
        height: 48px;
        border-radius: 12px;
        display: flex;
        align-items: center;
        justify-content: center;
        font-size: 24px;
    }

    .stat-blue .stat-icon { background: #eff6ff; color: #3b82f6; }
    .stat-green .stat-icon { background: #f0fdf4; color: #22c55e; }
    .stat-purple .stat-icon { background: #faf5ff; color: #a855f7; }

    .stat-info h4 {
        font-size: 24px;
        font-weight: 700;
        color: var(--text-main);
        margin: 0;
    }

    .stat-info p {
        font-size: 14px;
        color: var(--text-muted);
        margin: 0;
    }

    /* Recommended Section */
    .section-title {
        font-family: var(--font-display);
        font-size: 20px;
        font-weight: 700;
        margin-bottom: 20px;
        color: var(--text-main);
    }

    .recommended-grid {
        display: grid;
        grid-template-columns: repeat(2, 1fr);
        gap: 20px;
    }

    .course-card {
        background: white;
        border: 1px solid var(--border-light);
        border-radius: 16px;
        padding: 20px;
        transition: transform 0.2s;
    }
    .course-card:hover {
        transform: translateY(-2px);
        box-shadow: var(--shadow-md);
    }

    .course-tag {
        font-size: 12px;
        font-weight: 600;
        color: #10b981;
        background: #ecfdf5;
        padding: 4px 10px;
        border-radius: 6px;
        display: inline-block;
        margin-bottom: 12px;
    }

    .course-title {
        font-weight: 600;
        font-size: 16px;
        margin-bottom: 8px;
    }
    .course-meta {
        font-size: 13px;
        color: var(--text-muted);
    }

    /* Profile Side Card */
    .profile-card {
        background: white;
        border: 1px solid var(--border-light);
        border-radius: 20px;
        padding: 32px 24px;
        text-align: center;
        box-shadow: var(--shadow-sm);
    }

    .profile-avatar {
        width: 80px;
        height: 80px;
        background: #14532D;
        color: white;
        border-radius: 50%;
        display: flex;
        align-items: center;
        justify-content: center;
        font-size: 32px;
        font-family: var(--font-display);
        font-weight: 700;
        margin: 0 auto 16px auto;
    }

    .profile-name {
        font-family: var(--font-display);
        font-size: 20px;
        font-weight: 700;
        margin-bottom: 4px;
    }

    .profile-email {
        color: var(--text-muted);
        font-size: 14px;
        margin-bottom: 24px;
    }

    .profile-details {
        text-align: left;
        margin-bottom: 24px;
        border-top: 1px solid var(--border-light);
        padding-top: 24px;
    }

    .detail-row {
        display: flex;
        justify-content: space-between;
        font-size: 14px;
        margin-bottom: 12px;
    }

    .detail-label {
        color: var(--text-muted);
    }

    .detail-value {
        font-weight: 500;
        color: var(--text-main);
    }

    .btn-edit-profile {
        display: block;
        width: 100%;
        background: #f9fafb;
        color: #14532D;
        text-align: center;
        padding: 10px;
        border-radius: 8px;
        font-weight: 600;
        text-decoration: none;
        transition: background 0.2s;
    }
    .btn-edit-profile:hover {
        background: #f3f4f6;
    }

    @media (max-width: 900px) {
        .dashboard-grid {
            grid-template-columns: 1fr;
        }
        .stats-container {
            grid-template-columns: 1fr;
        }
        .recommended-grid {
            grid-template-columns: 1fr;
        }
    }
</style>

<div class="app-container dashboard-container">
    
    <!-- Welcome Banner -->
    <div class="welcome-banner">
        <div class="banner-circles"></div>
        <div class="banner-content">
            <h1 class="banner-title">Hello, <%= user != null ? user.getFullName() : "User" %>! 👋</h1>
            <p class="banner-subtitle">Ready to crack your next interview for a <strong><%= user != null && user.getTargetRole() != null ? user.getTargetRole() : "Software Engineer" %></strong> role?</p>
            <a href="<%= request.getContextPath() %>/chat" class="btn btn-accent" style="background:#ef4444; border-radius:9999px;">
                <svg xmlns="http://www.w3.org/2000/svg" width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" style="margin-right:6px;"><path d="M22 11.08V12a10.06 10.06 0 1 1-5.93-9.14"></path><polyline points="22 4 12 14.01 9 11.01"></polyline></svg>
                Start Mock Interview
            </a>
        </div>
    </div>

    <div class="dashboard-grid">
        <!-- Main Content -->
        <div>
            <!-- Stats -->
            <div class="stats-container">
                <div class="stat-card stat-blue">
                    <div class="stat-icon">📚</div>
                    <div class="stat-info">
                        <h4>0</h4>
                        <p>Enrolled Courses</p>
                    </div>
                </div>
                <div class="stat-card stat-green">
                    <div class="stat-icon">🎯</div>
                    <div class="stat-info">
                        <h4>0</h4>
                        <p>Mock Interviews</p>
                    </div>
                </div>
                <div class="stat-card stat-purple">
                    <div class="stat-icon">🤖</div>
                    <div class="stat-info">
                        <h4>12</h4>
                        <p>AI Chats</p>
                    </div>
                </div>
            </div>

            <!-- Recommended -->
            <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom: 20px;">
                <h3 class="section-title" style="margin:0;">Recommended for you</h3>
                <a href="<%= request.getContextPath() %>/courses" style="color:var(--primary); font-size:14px; font-weight:500; text-decoration:none;">View all &rarr;</a>
            </div>
            
            <div class="recommended-grid">
                <div class="course-card">
                    <div class="course-tag">8 weeks</div>
                    <h4 class="course-title">DSA Mastery for Interviews</h4>
                    <div class="course-meta">👤 Alex Algo</div>
                </div>
                <div class="course-card">
                    <div class="course-tag">6 weeks</div>
                    <h4 class="course-title">System Design for SDE</h4>
                    <div class="course-meta">👤 Sarah System</div>
                </div>
            </div>
        </div>

        <!-- Sidebar -->
        <div>
            <div class="profile-card">
                <div class="profile-avatar">
                    <%= user != null && user.getFullName() != null && user.getFullName().length() > 0 ? user.getFullName().substring(0, 1).toUpperCase() : "U" %>
                </div>
                <h3 class="profile-name"><%= user != null ? user.getFullName() : "User Name" %></h3>
                <p class="profile-email"><%= user != null ? user.getEmail() : "user@example.com" %></p>

                <div class="profile-details">
                    <div class="detail-row">
                        <span class="detail-label">College</span>
                        <span class="detail-value"><%= user != null && user.getCollege() != null ? user.getCollege() : "-" %></span>
                    </div>
                    <div class="detail-row">
                        <span class="detail-label">Branch</span>
                        <span class="detail-value"><%= user != null && user.getBranch() != null ? user.getBranch() : "-" %></span>
                    </div>
                    <div class="detail-row">
                        <span class="detail-label">Year</span>
                        <span class="detail-value"><%= user != null && user.getYearOfStudy() != null ? user.getYearOfStudy() : "-" %></span>
                    </div>
                </div>

                <a href="<%= request.getContextPath() %>/profile" class="btn-edit-profile">
                    Edit Profile
                </a>
            </div>
        </div>
    </div>
</div>

<!-- Floating AI Chat Button -->
<a href="<%= request.getContextPath() %>/chat" style="position:fixed; bottom:30px; right:30px; background:#ef4444; width:60px; height:60px; border-radius:50%; display:flex; align-items:center; justify-content:center; color:white; box-shadow:var(--shadow-lg); transition:transform 0.2s;">
    <svg xmlns="http://www.w3.org/2000/svg" width="28" height="28" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><rect x="3" y="11" width="18" height="10" rx="2"></rect><circle cx="12" cy="5" r="2"></circle><path d="M12 7v4"></path><line x1="8" y1="16" x2="8" y2="16"></line><line x1="16" y1="16" x2="16" y2="16"></line></svg>
</a>

<jsp:include page="footer.jsp" />
