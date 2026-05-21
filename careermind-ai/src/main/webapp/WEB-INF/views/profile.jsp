<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.careermind.model.User" %>
<%
    User user = (User) request.getAttribute("user");
    if (user == null) {
        response.sendRedirect(request.getContextPath() + "/login");
        return;
    }
%>
<jsp:include page="header.jsp" />

<style>
    .profile-container {
        max-width: 800px;
        margin: 0 auto;
        padding: 40px 24px;
        min-height: calc(100vh - 76px);
    }
    
    .profile-header {
        text-align: center;
        margin-bottom: 40px;
    }
    
    .profile-title {
        font-family: var(--font-display);
        font-size: 32px;
        font-weight: 800;
        margin-bottom: 12px;
    }
    
    .profile-card {
        background: var(--glass-bg);
        border: 1px solid var(--glass-border);
        border-radius: 24px;
        padding: 40px;
        box-shadow: var(--shadow-premium);
    }
    
    .avatar-section {
        display: flex;
        flex-direction: column;
        align-items: center;
        margin-bottom: 40px;
        padding-bottom: 32px;
        border-bottom: 1px solid rgba(0,0,0,0.05);
    }
    
    .avatar-circle {
        width: 100px;
        height: 100px;
        background: linear-gradient(135deg, var(--primary) 0%, var(--accent) 100%);
        border-radius: 50%;
        display: flex;
        align-items: center;
        justify-content: center;
        font-family: var(--font-display);
        font-size: 40px;
        font-weight: 800;
        color: var(--text-main);
        margin-bottom: 16px;
        border: 4px solid rgba(0,0,0,0.1);
    }
    
    .profile-name {
        font-family: var(--font-display);
        font-size: 24px;
        font-weight: 700;
        margin-bottom: 4px;
    }
    
    .profile-email {
        color: var(--text-muted);
        font-size: 15px;
    }
    
    .info-grid {
        display: grid;
        grid-template-columns: 1fr 1fr;
        gap: 24px;
        margin-bottom: 40px;
    }
    
    .info-group {
        display: flex;
        flex-direction: column;
        gap: 8px;
    }
    
    .info-label {
        font-size: 13px;
        color: var(--text-muted);
        text-transform: uppercase;
        letter-spacing: 0.5px;
        font-weight: 600;
    }
    
    .info-value {
        font-size: 16px;
        font-weight: 500;
        color: var(--text-main);
        background: rgba(255,255,255,0.02);
        padding: 12px 16px;
        border-radius: 12px;
        border: 1px solid rgba(0,0,0,0.05);
    }
    
    .action-buttons {
        display: flex;
        gap: 16px;
        justify-content: center;
    }
    
    .btn-logout {
        background: rgba(239, 68, 68, 0.1);
        color: #f87171;
        border: 1px solid rgba(239, 68, 68, 0.2);
        padding: 12px 32px;
        border-radius: 12px;
        font-family: var(--font-display);
        font-weight: 700;
        font-size: 15px;
        text-decoration: none;
        transition: all 0.3s;
    }
    
    .btn-logout:hover {
        background: rgba(239, 68, 68, 0.2);
        transform: translateY(-2px);
    }
    
    @media (max-width: 600px) {
        .info-grid {
            grid-template-columns: 1fr;
        }
    }
</style>

<div class="profile-container">
    <div class="profile-header">
        <h1 class="profile-title">Your Profile</h1>
    </div>
    
    <div class="profile-card">
        <div class="avatar-section">
            <div class="avatar-circle">
                <%= user.getFullName().substring(0,1).toUpperCase() %>
            </div>
            <div class="profile-name"><%= user.getFullName() %></div>
            <div class="profile-email"><%= user.getEmail() %></div>
        </div>
        
        <div class="info-grid">
            <div class="info-group">
                <div class="info-label">Phone Number</div>
                <div class="info-value"><%= user.getPhone() != null ? user.getPhone() : "Not provided" %></div>
            </div>
            
            <div class="info-group">
                <div class="info-label">Target Role</div>
                <div class="info-value"><%= user.getTargetRole() != null ? user.getTargetRole() : "Not specified" %></div>
            </div>
            
            <div class="info-group">
                <div class="info-label">College</div>
                <div class="info-value"><%= user.getCollege() != null ? user.getCollege() : "Not specified" %></div>
            </div>
            
            <div class="info-group">
                <div class="info-label">Branch & Year</div>
                <div class="info-value">
                    <%= user.getBranch() != null ? user.getBranch() : "N/A" %> 
                    • Year: <%= user.getYearOfStudy() != null ? user.getYearOfStudy() : "N/A" %>
                </div>
            </div>
        </div>
        
        <div class="action-buttons">
            <a href="<%= request.getContextPath() %>/logout" class="btn-logout">Sign Out</a>
        </div>
    </div>
</div>

<jsp:include page="footer.jsp" />
