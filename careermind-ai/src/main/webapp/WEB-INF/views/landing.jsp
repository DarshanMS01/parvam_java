<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<jsp:include page="header.jsp" />

<style>
    .hero-section {
        display: flex;
        flex-direction: column;
        align-items: center;
        text-align: center;
        padding: 80px 24px 60px 24px;
        max-width: 900px;
        margin: 0 auto;
    }

    .badge {
        background: #ecfdf5; /* Tailwind emerald-50 */
        color: #10b981; /* Tailwind emerald-500 */
        padding: 6px 16px;
        border-radius: 9999px;
        font-family: var(--font-body);
        font-size: 13px;
        font-weight: 500;
        margin-bottom: 24px;
        display: inline-flex;
        align-items: center;
    }

    .hero-title {
        font-family: var(--font-body);
        font-size: 56px;
        font-weight: 800;
        line-height: 1.2;
        letter-spacing: -1px;
        margin-bottom: 24px;
        color: #1b4332; /* Dark green */
    }

    .hero-title span {
        color: #78a28f; /* Lighter greenish gray, wait, in screenshot the whole title is dark green except "|" cursor at the end */
    }

    .hero-desc {
        font-size: 18px;
        color: #6b7280; /* Gray 500 */
        max-width: 650px;
        margin-bottom: 40px;
        font-weight: 400;
    }

    .hero-actions {
        display: flex;
        gap: 16px;
        margin-bottom: 80px;
    }

    .btn-lg {
        padding: 12px 28px;
        font-size: 16px;
        border-radius: 9999px;
    }

    .btn-green {
        background-color: #22c55e;
        color: white;
    }

    .btn-green:hover {
        background-color: #16a34a;
    }

    .btn-orange {
        background-color: #fb923c; /* orange-400 */
        color: white;
    }

    .btn-orange:hover {
        background-color: #f97316; /* orange-500 */
    }

    .stats-row {
        display: flex;
        justify-content: space-between;
        width: 100%;
        max-width: 800px;
        border-top: 1px solid #e5e7eb;
        padding-top: 40px;
    }

    .stat-item {
        text-align: center;
    }

    .stat-value {
        font-size: 32px;
        font-weight: 700;
        color: #374151; /* gray-700 */
        margin-bottom: 4px;
    }

    .stat-label {
        font-size: 14px;
        color: #9ca3af; /* gray-400 */
        font-weight: 500;
    }

    @media (max-width: 768px) {
        .hero-title {
            font-size: 40px;
        }
        .stats-row {
            flex-direction: column;
            gap: 32px;
        }
    }
</style>

<div class="app-container" style="min-height: 80vh; display: flex; flex-direction: column; justify-content: center;">
    <!-- Hero Section -->
    <div class="hero-section">
        <div class="badge">
            CareerMind AI Beta is Live!
        </div>
        <h1 class="hero-title">Your AI-Powered Career Advisor<span style="color:#22c55e;">|</span></h1>
        <p class="hero-desc">Get job-ready with AI mock interviews, curated engineering notes, and expert courses designed to land your dream role.</p>
        
        <div class="hero-actions">
            <a href="<%= request.getContextPath() %>/register" class="btn btn-green btn-lg">
                Start Free &rarr;
            </a>
            <a href="<%= request.getContextPath() %>/chat" class="btn btn-orange btn-lg">
                Talk to AI Agent 
                <svg xmlns="http://www.w3.org/2000/svg" width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" style="margin-left:6px; display:inline-block; vertical-align:-3px;"><rect x="3" y="11" width="18" height="10" rx="2"></rect><circle cx="12" cy="5" r="2"></circle><path d="M12 7v4"></path><line x1="8" y1="16" x2="8" y2="16"></line><line x1="16" y1="16" x2="16" y2="16"></line></svg>
            </a>
        </div>

        <div class="stats-row">
            <div class="stat-item">
                <div class="stat-value">10,000+</div>
                <div class="stat-label">Students Enrolled</div>
            </div>
            <div class="stat-item">
                <div class="stat-value">500+</div>
                <div class="stat-label">Interview Questions</div>
            </div>
            <div class="stat-item">
                <div class="stat-value">50+</div>
                <div class="stat-label">Premium Courses</div>
            </div>
        </div>
    </div>
</div>

<jsp:include page="footer.jsp" />
