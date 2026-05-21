<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<style>
    .footer { background:#f9fafb; border-top:1px solid #e5e7eb; padding:48px 40px 24px; margin-top:60px; font-family:'Plus Jakarta Sans',sans-serif; }
    .footer-content { max-width:1200px; margin:0 auto; display:flex; flex-wrap:wrap; justify-content:space-between; gap:40px; margin-bottom:32px; }
    .footer-brand { max-width:280px; }
    .footer-logo { display:flex; align-items:center; gap:10px; font-size:20px; font-weight:800; color:#1f2937; text-decoration:none; margin-bottom:12px; }
    .footer-logo span { color:#22c55e; }
    .footer-desc { color:#6b7280; font-size:14px; line-height:1.6; }
    .footer-links-group { display:flex; flex-direction:column; gap:10px; }
    .footer-links-group h4 { color:#1f2937; font-size:15px; font-weight:700; margin-bottom:6px; }
    .footer-links-group a { color:#6b7280; text-decoration:none; font-size:14px; transition:color .2s; }
    .footer-links-group a:hover { color:#22c55e; }
    .footer-bottom { max-width:1200px; margin:0 auto; padding-top:20px; border-top:1px solid #e5e7eb; text-align:center; color:#9ca3af; font-size:14px; }
</style>

<footer class="footer">
    <div class="footer-content">
        <div class="footer-brand">
            <a href="<%= request.getContextPath() %>/" class="footer-logo">🚀 Career<span>Mind AI</span></a>
            <p class="footer-desc">Your ultimate AI companion to crack top-tier product and service-based engineering interviews.</p>
        </div>
        <div class="footer-links-group">
            <h4>Platform</h4>
            <a href="<%= request.getContextPath() %>/chat">AI Mock Interviews</a>
            <a href="<%= request.getContextPath() %>/roadmap">Custom Roadmaps</a>
            <a href="<%= request.getContextPath() %>/skill-gap">Skill Gap Analysis</a>
            <a href="<%= request.getContextPath() %>/resume">Resume Review</a>
        </div>
        <div class="footer-links-group">
            <h4>Resources</h4>
            <a href="<%= request.getContextPath() %>/companies">Top Companies</a>
            <a href="<%= request.getContextPath() %>/courses">Premium Courses</a>
            <a href="<%= request.getContextPath() %>/interview">Interview Prep</a>
            <a href="<%= request.getContextPath() %>/progress">My Progress</a>
        </div>
        <div class="footer-links-group">
            <h4>Legal</h4>
            <a href="#">Privacy Policy</a>
            <a href="#">Terms of Service</a>
            <a href="#">Contact Us</a>
        </div>
    </div>
    <div class="footer-bottom">&copy; 2026 CareerMind AI. All rights reserved.</div>
</footer>
</body>
</html>
