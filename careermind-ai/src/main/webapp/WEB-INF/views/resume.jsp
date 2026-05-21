<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.careermind.model.User" %>
<%
    User user = (User) request.getAttribute("user");
    String text = (String) request.getAttribute("text");
    String type = (String) request.getAttribute("type");
    String enhancedText = (String) request.getAttribute("enhancedText");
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
    
    .form-group {
        display: flex;
        flex-direction: column;
        gap: 8px;
        margin-bottom: 24px;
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
    
    .form-textarea {
        resize: vertical;
        min-height: 120px;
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
        display: flex;
        align-items: center;
        justify-content: center;
        gap: 8px;
    }
    
    .btn-submit:hover {
        background: var(--primary-hover);
        transform: translateY(-2px);
    }
    
    .result-card {
        background: rgba(16, 185, 129, 0.05);
        border: 1px solid rgba(16, 185, 129, 0.2);
        border-radius: 20px;
        padding: 32px;
    }
    
    .result-title {
        font-family: var(--font-display);
        font-size: 20px;
        font-weight: 700;
        margin-bottom: 16px;
        color: var(--primary);
        display: flex;
        align-items: center;
        gap: 8px;
    }
    
    .result-text {
        font-size: 15px;
        line-height: 1.6;
        white-space: pre-wrap;
        color: var(--text-main);
        background: rgba(255,255,255,0.8);
        padding: 20px;
        border-radius: 12px;
        border: 1px solid rgba(0,0,0,0.05);
    }
</style>

<div class="page-container">
    <div class="page-header">
        <h1 class="page-title">AI Resume Enhancer</h1>
        <p class="page-subtitle">Transform your resume bullets, summaries, and skills with impactful, ATS-friendly phrasing.</p>
    </div>
    
    <div class="form-card">
        <form action="<%= request.getContextPath() %>/resume/enhance" method="post">
            <div class="form-group">
                <label class="form-label">What would you like to enhance?</label>
                <select name="type" class="form-select">
                    <option value="summary" <%= "summary".equals(type) ? "selected" : "" %>>Professional Summary</option>
                    <option value="project" <%= "project".equals(type) ? "selected" : "" %>>Project Description</option>
                    <option value="skills" <%= "skills".equals(type) ? "selected" : "" %>>Skill Keywords (List generation)</option>
                </select>
            </div>
            
            <div class="form-group">
                <label class="form-label">Original Text / Details</label>
                <textarea name="text" class="form-input form-textarea" placeholder="Paste your draft text here, or describe what you want generated..." required><%= text != null ? text : "" %></textarea>
            </div>
            
            <button type="submit" class="btn-submit">✨ Enhance with AI</button>
        </form>
    </div>
    
    <% String error = (String) request.getAttribute("error"); 
       if (error != null) { %>
        <div class="alert-box alert-error">
            ⚠️ <%= error %>
        </div>
    <% } %>
    
    <% if (enhancedText != null && !enhancedText.trim().isEmpty()) { %>
        <div class="result-card">
            <div class="result-title">✨ Enhanced Result</div>
            <div class="result-text"><%= enhancedText %></div>
        </div>
    <% } %>
</div>

<jsp:include page="footer.jsp" />
