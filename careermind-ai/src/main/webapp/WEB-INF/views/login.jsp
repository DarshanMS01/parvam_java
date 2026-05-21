<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<jsp:include page="header.jsp" />

<style>
    .auth-container {
        min-height: calc(100vh - 76px);
        display: flex;
        align-items: center;
        justify-content: center;
        padding: 40px 24px;
        background: url('https://images.unsplash.com/photo-1517486808906-6ca8b3f04846?q=80&w=2049&auto=format&fit=crop') center/cover;
        position: relative;
    }
    
    .auth-overlay {
        position: absolute;
        inset: 0;
        background: rgba(255,255,255,0.85);
        backdrop-filter: blur(8px);
    }

    .auth-card {
        position: relative;
        z-index: 10;
        width: 100%;
        max-width: 420px;
        background: var(--glass-bg);
        border: 1px solid var(--glass-border);
        border-radius: 24px;
        padding: 40px 32px;
        box-shadow: var(--shadow-premium);
    }

    .auth-header {
        text-align: center;
        margin-bottom: 32px;
    }

    .auth-title {
        font-family: var(--font-display);
        font-size: 28px;
        font-weight: 800;
        color: var(--text-main);
        margin-bottom: 8px;
    }

    .auth-subtitle {
        color: var(--text-muted);
        font-size: 14px;
    }

    .auth-subtitle a {
        color: var(--primary);
        text-decoration: none;
        font-weight: 600;
    }

    .form-group {
        margin-bottom: 20px;
    }

    .form-label {
        display: block;
        font-size: 14px;
        font-weight: 500;
        color: var(--text-main);
        margin-bottom: 8px;
    }

    .form-input {
        width: 100%;
        padding: 12px 16px;
        background: rgba(0,0,0,0.05);
        border: 1px solid rgba(0,0,0,0.1);
        border-radius: 12px;
        color: var(--text-main);
        font-family: var(--font-body);
        font-size: 15px;
        transition: all 0.3s ease;
    }

    .form-input:focus {
        outline: none;
        border-color: var(--primary);
        background: rgba(0,0,0,0.08);
        box-shadow: 0 0 0 4px rgba(16, 185, 129, 0.1);
    }

    .submit-btn {
        width: 100%;
        padding: 14px;
        border-radius: 12px;
        background: var(--primary);
        color: var(--text-main)fff;
        font-family: var(--font-display);
        font-weight: 700;
        font-size: 16px;
        border: none;
        cursor: pointer;
        transition: all 0.3s ease;
        margin-top: 10px;
    }

    .submit-btn:hover {
        background: var(--primary-hover);
        transform: translateY(-2px);
    }

    /* CSS-only Tabs using Radio buttons */
    .tab-inputs {
        display: none;
    }
    
    .tab-labels {
        display: flex;
        background: rgba(0,0,0,0.05);
        border-radius: 12px;
        padding: 4px;
        margin-bottom: 24px;
    }

    .tab-label {
        flex: 1;
        text-align: center;
        padding: 8px 16px;
        font-size: 14px;
        font-weight: 600;
        color: var(--text-muted);
        border-radius: 8px;
        cursor: pointer;
        transition: all 0.3s ease;
    }

    /* Target specific tab contents */
    .tab-content {
        display: none;
    }

    #tab-email:checked ~ .tab-labels label[for="tab-email"],
    #tab-phone:checked ~ .tab-labels label[for="tab-phone"] {
        background: var(--primary);
        color: var(--text-main)fff;
    }

    #tab-email:checked ~ #content-email,
    #tab-phone:checked ~ #content-phone {
        display: block;
    }
</style>

<div class="auth-container">
    <div class="auth-overlay"></div>
    <div class="auth-card">
        <div class="auth-header">
            <h2 class="auth-title">Welcome back</h2>
            <p class="auth-subtitle">Or <a href="<%= request.getContextPath() %>/register">create a new account</a></p>
        </div>

        <% String error = (String) request.getAttribute("error"); 
           if (error != null) { %>
            <div class="alert-box alert-error">
                ⚠️ <%= error %>
            </div>
        <% } %>

        <% String infoMsg = (String) request.getAttribute("infoMsg"); 
           if (infoMsg != null) { %>
            <div class="alert-box alert-info">
                ℹ️ <%= infoMsg %>
            </div>
        <% } %>

        <!-- Hidden Radio Inputs for CSS Tabs -->
        <% boolean otpSent = request.getAttribute("otpSent") != null && (Boolean) request.getAttribute("otpSent"); %>
        <input type="radio" name="auth-tabs" id="tab-email" class="tab-inputs" <%= !otpSent ? "checked" : "" %>>
        <input type="radio" name="auth-tabs" id="tab-phone" class="tab-inputs" <%= otpSent ? "checked" : "" %>>

        <div class="tab-labels">
            <label for="tab-email" class="tab-label">Email</label>
            <label for="tab-phone" class="tab-label">Phone & OTP</label>
        </div>

        <!-- Email Login Form -->
        <div id="content-email" class="tab-content">
            <form action="<%= request.getContextPath() %>/login" method="post">
                <input type="hidden" name="loginType" value="email">
                
                <div class="form-group">
                    <label class="form-label">Email address</label>
                    <input type="email" name="email" class="form-input" placeholder="john@example.com" required>
                </div>
                
                <div class="form-group">
                    <label class="form-label">Password</label>
                    <input type="password" name="password" class="form-input" placeholder="••••••••" required>
                </div>
                
                <button type="submit" class="submit-btn">Sign in with Email</button>
            </form>
        </div>

        <!-- Phone Login Form -->
        <div id="content-phone" class="tab-content">
            <% if (!otpSent) { %>
                <form action="<%= request.getContextPath() %>/send-otp" method="post">
                    <div class="form-group">
                        <label class="form-label">Phone Number</label>
                        <input type="tel" name="phone" class="form-input" placeholder="Enter your 10-digit number" required>
                    </div>
                    <button type="submit" class="submit-btn">Send OTP</button>
                </form>
            <% } else { %>
                <form action="<%= request.getContextPath() %>/login" method="post">
                    <input type="hidden" name="loginType" value="phone">
                    <input type="hidden" name="phone" value="<%= request.getAttribute("phone") %>">
                    <input type="hidden" name="sessionOtp" value="<%= request.getAttribute("simulatedOtp") %>">
                    
                    <div class="form-group">
                        <label class="form-label">OTP Sent to <%= request.getAttribute("phone") %></label>
                        <input type="text" name="otp" class="form-input" placeholder="Enter 4-digit OTP" required>
                    </div>
                    
                    <button type="submit" class="submit-btn">Verify & Login</button>
                    
                    <div style="text-align: center; margin-top: 16px;">
                        <a href="<%= request.getContextPath() %>/login" style="color: var(--primary); text-decoration: none; font-size: 14px;">Use a different number</a>
                    </div>
                </form>
            <% } %>
        </div>

    </div>
</div>

<jsp:include page="footer.jsp" />
