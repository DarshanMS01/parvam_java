<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.careermind.model.User" %>
<%@ page import="com.fasterxml.jackson.databind.JsonNode" %>
<%
    User user = (User) request.getAttribute("user");
    JsonNode roadmap = (JsonNode) request.getAttribute("roadmap");
    String companyName = (String) request.getAttribute("companyName");
    String companyType = (String) request.getAttribute("companyType");
    String roles = (String) request.getAttribute("roles");
%>
<jsp:include page="header.jsp" />

<style>
    .page-container {
        max-width: 1000px;
        margin: 0 auto;
        padding: 40px 24px;
        min-height: calc(100vh - 76px);
    }
    
    .page-header {
        text-align: center;
        margin-bottom: 40px;
    }
    
    .page-title {
        font-family: var(--font-display);
        font-size: 32px;
        font-weight: 800;
        margin-bottom: 12px;
    }
    
    .page-subtitle {
        color: var(--text-muted);
        font-size: 16px;
    }
    
    .form-card {
        background: var(--glass-bg);
        border: 1px solid var(--glass-border);
        border-radius: 20px;
        padding: 32px;
        margin-bottom: 40px;
    }
    
    .input-grid {
        display: grid;
        grid-template-columns: 1fr 1fr 1fr;
        gap: 20px;
        margin-bottom: 24px;
    }
    
    .form-group {
        display: flex;
        flex-direction: column;
        gap: 8px;
    }
    
    .form-label {
        font-size: 14px;
        font-weight: 500;
        color: var(--text-main);
    }
    
    .form-input, .form-select {
        padding: 12px 16px;
        background: rgba(0,0,0,0.05);
        border: 1px solid rgba(0,0,0,0.1);
        border-radius: 12px;
        color: var(--text-main);
        font-family: var(--font-body);
        font-size: 14px;
    }
    
    .form-select option {
        background: var(--bg-secondary);
    }
    
    .btn-submit {
        background: var(--primary);
        color: var(--text-main)fff;
        border: none;
        padding: 14px 28px;
        border-radius: 12px;
        font-family: var(--font-display);
        font-weight: 700;
        font-size: 16px;
        cursor: pointer;
        transition: all 0.3s;
        width: 100%;
    }
    
    .btn-submit:hover {
        background: var(--primary-hover);
        transform: translateY(-2px);
    }
    
    .roadmap-result {
        background: rgba(255, 255, 255, 0.02);
        border: 1px solid var(--glass-border);
        border-radius: 20px;
        padding: 40px;
    }
    
    .roadmap-title {
        font-family: var(--font-display);
        font-size: 28px;
        font-weight: 800;
        margin-bottom: 32px;
        color: var(--primary);
        text-align: center;
    }
    
    .phase-card {
        background: var(--glass-bg);
        border: 1px solid rgba(0,0,0,0.05);
        border-radius: 16px;
        padding: 24px;
        margin-bottom: 20px;
        position: relative;
    }
    
    .phase-card::before {
        content: '';
        position: absolute;
        left: -1px;
        top: 24px;
        bottom: 24px;
        width: 4px;
        background: var(--primary);
        border-radius: 0 4px 4px 0;
    }
    
    .phase-header {
        display: flex;
        justify-content: space-between;
        align-items: center;
        margin-bottom: 16px;
    }
    
    .phase-name {
        font-size: 18px;
        font-weight: 700;
    }
    
    .phase-duration {
        font-size: 12px;
        background: rgba(16, 185, 129, 0.1);
        color: var(--primary);
        padding: 4px 12px;
        border-radius: 100px;
        font-weight: 600;
    }
    
    .step-list {
        list-style: none;
        padding: 0;
        margin: 0;
    }
    
    .step-list li {
        position: relative;
        padding-left: 24px;
        margin-bottom: 12px;
        color: var(--text-muted);
        font-size: 15px;
    }
    
    .step-list li::before {
        content: '→';
        position: absolute;
        left: 0;
        color: var(--primary);
    }
    
    .tips-section {
        margin-top: 40px;
        background: rgba(37, 99, 235, 0.1);
        border: 1px solid rgba(37, 99, 235, 0.2);
        border-radius: 16px;
        padding: 24px;
    }
    
    .tips-title {
        font-size: 18px;
        font-weight: 700;
        color: #60a5fa;
        margin-bottom: 16px;
        display: flex;
        align-items: center;
        gap: 8px;
    }
    
    @media (max-width: 768px) {
        .input-grid {
            grid-template-columns: 1fr;
        }
    }
</style>

<div class="page-container">
    <div class="page-header">
        <h1 class="page-title">Generate Company Roadmaps</h1>
        <p class="page-subtitle">Get a customized, step-by-step preparation plan tailored to specific tech companies.</p>
    </div>
    
    <div class="form-card">
        <form action="<%= request.getContextPath() %>/roadmap" method="post">
            <div class="input-grid">
                <div class="form-group">
                    <label class="form-label">Company Name</label>
                    <input type="text" name="companyName" class="form-input" placeholder="e.g. Google, Amazon" value="<%= companyName != null ? companyName : "" %>" required>
                </div>
                
                <div class="form-group">
                    <label class="form-label">Company Type</label>
                    <select name="companyType" class="form-select">
                        <option value="Product" <%= "Product".equals(companyType) ? "selected" : "" %>>Product Based</option>
                        <option value="Service" <%= "Service".equals(companyType) ? "selected" : "" %>>Service Based</option>
                        <option value="Fintech" <%= "Fintech".equals(companyType) ? "selected" : "" %>>Fintech</option>
                        <option value="Startup" <%= "Startup".equals(companyType) ? "selected" : "" %>>Startup</option>
                    </select>
                </div>
                
                <div class="form-group">
                    <label class="form-label">Target Roles</label>
                    <input type="text" name="roles" class="form-input" placeholder="e.g. SDE, Data Analyst" value="<%= roles != null ? roles : "" %>" required>
                </div>
            </div>
            
            <button type="submit" class="btn-submit">✨ Generate Roadmap with AI</button>
        </form>
    </div>
    
    <% String error = (String) request.getAttribute("error"); 
       if (error != null) { %>
        <div class="alert-box alert-error">
            ⚠️ <%= error %>
        </div>
    <% } %>
    
    <% if (roadmap != null) { %>
        <div class="roadmap-result">
            <h2 class="roadmap-title"><%= roadmap.has("title") ? roadmap.get("title").asText() : "Your Career Roadmap" %></h2>
            
            <% if (roadmap.has("phases") && roadmap.get("phases").isArray()) {
                for (JsonNode phase : roadmap.get("phases")) { %>
                    <div class="phase-card">
                        <div class="phase-header">
                            <div class="phase-name"><%= phase.has("name") ? phase.get("name").asText() : "Phase" %></div>
                            <% if (phase.has("duration")) { %>
                                <div class="phase-duration">⏳ <%= phase.get("duration").asText() %></div>
                            <% } %>
                        </div>
                        
                        <ul class="step-list">
                            <% if (phase.has("steps") && phase.get("steps").isArray()) {
                                for (JsonNode step : phase.get("steps")) { %>
                                    <li><%= step.asText() %></li>
                            <%  }
                               } %>
                        </ul>
                    </div>
            <%  }
               } %>
               
            <% if (roadmap.has("tips") && roadmap.get("tips").isArray() && roadmap.get("tips").size() > 0) { %>
                <div class="tips-section">
                    <div class="tips-title">💡 Pro Tips for <%= companyName %></div>
                    <ul class="step-list">
                        <% for (JsonNode tip : roadmap.get("tips")) { %>
                            <li style="color: #bfdbfe;"><%= tip.asText() %></li>
                        <% } %>
                    </ul>
                </div>
            <% } %>
        </div>
    <% } %>
</div>

<jsp:include page="footer.jsp" />
