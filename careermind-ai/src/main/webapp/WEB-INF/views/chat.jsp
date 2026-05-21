<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.careermind.model.User" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Map" %>
<%
    User user = (User) request.getAttribute("user");
    List<Map<String, String>> chatHistory = (List<Map<String, String>>) request.getAttribute("chatHistory");
%>
<jsp:include page="header.jsp" />

<style>
    .chat-container {
        display: flex;
        flex-direction: column;
        height: calc(100vh - 76px);
        max-width: 1000px;
        margin: 0 auto;
        padding: 24px;
    }
    
    .chat-header {
        display: flex;
        align-items: center;
        justify-content: space-between;
        padding: 20px 24px;
        background: var(--glass-bg);
        border: 1px solid var(--glass-border);
        border-radius: 20px 20px 0 0;
        border-bottom: none;
    }
    
    .chat-header-title {
        display: flex;
        align-items: center;
        gap: 12px;
        font-family: var(--font-display);
        font-weight: 700;
        font-size: 18px;
    }
    
    .chat-header-icon {
        width: 40px;
        height: 40px;
        background: var(--primary);
        border-radius: 12px;
        display: flex;
        align-items: center;
        justify-content: center;
        font-size: 20px;
        color: var(--text-main)fff;
    }
    
    .chat-actions a {
        font-size: 13px;
        color: #ef4444;
        text-decoration: none;
        padding: 6px 12px;
        border-radius: 8px;
        background: rgba(239, 68, 68, 0.1);
        border: 1px solid rgba(239, 68, 68, 0.2);
        transition: all 0.3s;
    }
    
    .chat-actions a:hover {
        background: rgba(239, 68, 68, 0.2);
    }
    
    .chat-history {
        flex: 1;
        background: rgba(0,0,0,0.02);
        border-left: 1px solid var(--glass-border);
        border-right: 1px solid var(--glass-border);
        padding: 24px;
        overflow-y: auto;
        display: flex;
        flex-direction: column;
        gap: 20px;
    }
    
    .chat-message {
        display: flex;
        gap: 16px;
        max-width: 85%;
    }
    
    .msg-user {
        align-self: flex-end;
        flex-direction: row-reverse;
    }
    
    .msg-assistant {
        align-self: flex-start;
    }
    
    .msg-avatar {
        width: 36px;
        height: 36px;
        border-radius: 50%;
        display: flex;
        align-items: center;
        justify-content: center;
        font-size: 16px;
        flex-shrink: 0;
    }
    
    .msg-user .msg-avatar {
        background: rgba(0,0,0,0.1);
        border: 1px solid rgba(255,255,255,0.8);
    }
    
    .msg-assistant .msg-avatar {
        background: var(--primary);
        color: var(--text-main)fff;
    }
    
    .msg-bubble {
        padding: 14px 18px;
        border-radius: 16px;
        font-size: 15px;
        line-height: 1.5;
        white-space: pre-wrap;
    }
    
    .msg-user .msg-bubble {
        background: var(--accent);
        color: var(--text-main);
        border-top-right-radius: 4px;
    }
    
    .msg-assistant .msg-bubble {
        background: var(--glass-bg);
        border: 1px solid var(--glass-border);
        color: var(--text-main);
        border-top-left-radius: 4px;
    }
    
    .chat-input-area {
        padding: 20px;
        background: var(--glass-bg);
        border: 1px solid var(--glass-border);
        border-radius: 0 0 20px 20px;
        border-top: none;
    }
    
    .chat-form {
        display: flex;
        gap: 12px;
    }
    
    .chat-input {
        flex: 1;
        background: rgba(0,0,0,0.05);
        border: 1px solid rgba(0,0,0,0.1);
        border-radius: 12px;
        padding: 14px 16px;
        color: var(--text-main);
        font-family: var(--font-body);
        font-size: 15px;
        resize: none;
    }
    
    .chat-input:focus {
        outline: none;
        border-color: var(--primary);
    }
    
    .chat-submit {
        background: var(--primary);
        color: var(--text-main)fff;
        border: none;
        border-radius: 12px;
        width: 50px;
        display: flex;
        align-items: center;
        justify-content: center;
        font-size: 20px;
        cursor: pointer;
        transition: all 0.3s;
    }
    
    .chat-submit:hover {
        background: var(--primary-hover);
        transform: translateY(-2px);
    }
    
    .empty-state {
        margin: auto;
        text-align: center;
        color: var(--text-muted);
    }
    
    .empty-state h3 {
        color: var(--text-main);
        margin-top: 16px;
        margin-bottom: 8px;
    }
</style>

<div class="chat-container">
    <div class="chat-header">
        <div class="chat-header-title">
            <div class="chat-header-icon">🤖</div>
            <div>
                <div>AI Coding Coach</div>
                <div style="font-size: 12px; color: var(--text-muted); font-weight: 400;">Powered by Local Generative Intelligence</div>
            </div>
        </div>
        <div class="chat-actions">
            <a href="<%= request.getContextPath() %>/chat/clear">🧹 Clear Chat</a>
        </div>
    </div>
    
    <div class="chat-history">
        <% if (chatHistory == null || chatHistory.isEmpty()) { %>
            <div class="empty-state">
                <div style="font-size: 48px;">✨</div>
                <h3>Start a conversation</h3>
                <p>Ask me about LeetCode problems, System Design, or DSA concepts.</p>
            </div>
        <% } else { 
            for (Map<String, String> msg : chatHistory) { 
                boolean isUser = "user".equals(msg.get("role"));
        %>
            <div class="chat-message <%= isUser ? "msg-user" : "msg-assistant" %>">
                <div class="msg-avatar">
                    <%= isUser ? "👤" : "🤖" %>
                </div>
                <div class="msg-bubble"><%= msg.get("content") %></div>
            </div>
        <%  }
           } %>
           
        <% String error = (String) request.getAttribute("error"); 
           if (error != null) { %>
            <div class="alert-box alert-error" style="margin: 0;">
                ⚠️ <%= error %>
            </div>
        <% } %>
    </div>
    
    <div class="chat-input-area">
        <form action="<%= request.getContextPath() %>/chat" method="post" class="chat-form">
            <input type="text" name="message" class="chat-input" placeholder="Type your message here..." required autofocus autocomplete="off">
            <button type="submit" class="chat-submit">➔</button>
        </form>
    </div>
</div>

<jsp:include page="footer.jsp" />
