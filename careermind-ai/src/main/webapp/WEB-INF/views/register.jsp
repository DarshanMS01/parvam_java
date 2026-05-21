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
        max-width: 600px;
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

    .form-grid {
        display: grid;
        grid-template-columns: 1fr 1fr;
        gap: 20px;
    }

    .form-group {
        margin-bottom: 20px;
    }
    
    .form-group.full-width {
        grid-column: span 2;
    }

    .form-label {
        display: block;
        font-size: 14px;
        font-weight: 500;
        color: var(--text-main);
        margin-bottom: 8px;
    }

    .form-input, .form-select {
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
    
    .form-select option {
        background: var(--bg-secondary);
        color: var(--text-main);
    }

    .form-input:focus, .form-select:focus {
        outline: none;
        border-color: var(--primary);
        background: rgba(0,0,0,0.08);
        box-shadow: 0 0 0 4px rgba(16, 185, 129, 0.1);
    }

    .submit-btn {
        grid-column: span 2;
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

    @media (max-width: 600px) {
        .form-grid {
            grid-template-columns: 1fr;
        }
        .form-group.full-width {
            grid-column: span 1;
        }
        .submit-btn {
            grid-column: span 1;
        }
    }
</style>

<div class="auth-container">
    <div class="auth-overlay"></div>
    <div class="auth-card">
        <div class="auth-header">
            <h2 class="auth-title">Create an Account</h2>
            <p class="auth-subtitle">Already have an account? <a href="<%= request.getContextPath() %>/login">Sign in</a></p>
        </div>

        <% String error = (String) request.getAttribute("error"); 
           if (error != null) { %>
            <div class="alert-box alert-error">
                ⚠️ <%= error %>
            </div>
        <% } %>

        <form action="<%= request.getContextPath() %>/register" method="post" class="form-grid">
            <div class="form-group">
                <label class="form-label">Full Name</label>
                <input type="text" name="fullName" class="form-input" placeholder="John Doe" required>
            </div>
            
            <div class="form-group">
                <label class="form-label">Email</label>
                <input type="email" name="email" class="form-input" placeholder="john@example.com" required>
            </div>
            
            <div class="form-group">
                <label class="form-label">Password</label>
                <input type="password" name="password" class="form-input" placeholder="••••••••" required>
            </div>
            
            <div class="form-group">
                <label class="form-label">Phone Number</label>
                <input type="tel" name="phone" class="form-input" placeholder="10-digit number" required>
            </div>

            <div class="form-group">
                <label class="form-label">College / University</label>
                <input type="text" name="college" class="form-input" placeholder="VIT, SRM, etc." required>
            </div>
            
            <div class="form-group">
                <label class="form-label">Branch</label>
                <input type="text" name="branch" class="form-input" placeholder="CSE, ECE, etc." required>
            </div>

            <div class="form-group">
                <label class="form-label">Year of Study</label>
                <select name="yearOfStudy" class="form-select" required>
                    <option value="" disabled selected>Select Year</option>
                    <option value="1">1st Year</option>
                    <option value="2">2nd Year</option>
                    <option value="3">3rd Year</option>
                    <option value="4">4th Year</option>
                    <option value="Graduated">Graduated</option>
                </select>
            </div>

            <div class="form-group">
                <label class="form-label">Target Role</label>
                <select name="targetRole" class="form-select" required>
                    <option value="" disabled selected>Select Role</option>
                    <option value="Software Engineer">Software Engineer (SDE)</option>
                    <option value="Frontend Developer">Frontend Developer</option>
                    <option value="Backend Developer">Backend Developer</option>
                    <option value="Data Scientist">Data Scientist</option>
                    <option value="Product Manager">Product Manager</option>
                    <option value="Other">Other</option>
                </select>
            </div>
            
            <button type="submit" class="submit-btn">Register</button>
        </form>
    </div>
</div>

<jsp:include page="footer.jsp" />
