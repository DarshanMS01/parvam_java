<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.fasterxml.jackson.databind.JsonNode" %>
<jsp:include page="header.jsp" />

<style>
    .jobmatch-container {
        padding-top: 40px;
    }

    .section-title {
        font-family: var(--font-body);
        font-size: 32px;
        font-weight: 800;
        color: #1b4332;
        text-align: center;
        margin-bottom: 12px;
    }

    .section-desc {
        color: #6b7280;
        font-size: 16px;
        max-width: 600px;
        margin: 0 auto 40px auto;
        text-align: center;
    }

    .grid-container {
        display: grid;
        grid-template-columns: 1fr 1fr;
        gap: 32px;
    }

    .card {
        background: white;
        border: 1px solid #e5e7eb;
        border-radius: 20px;
        padding: 32px;
        box-shadow: var(--shadow-sm);
    }

    .form-group {
        margin-bottom: 24px;
    }

    .form-label {
        display: block;
        font-size: 14px;
        font-weight: 600;
        color: #374151;
        margin-bottom: 12px;
    }

    .form-textarea {
        width: 100%;
        min-height: 150px;
        padding: 16px;
        border: 1px solid #e5e7eb;
        border-radius: 12px;
        font-family: var(--font-body);
        font-size: 14px;
        resize: vertical;
        background: #f9fafb;
    }

    .form-textarea:focus {
        outline: none;
        border-color: #3b82f6; /* blue-500 */
        box-shadow: 0 0 0 3px rgba(59, 130, 246, 0.1);
    }

    .btn-suggest {
        width: 100%;
        background: #3b82f6; /* blue-500 */
        color: white;
        padding: 14px;
        border-radius: 12px;
        font-size: 16px;
        font-weight: 600;
        border: none;
        cursor: pointer;
        display: flex;
        justify-content: center;
        align-items: center;
        gap: 8px;
    }

    .btn-suggest:hover {
        background: #2563eb; /* blue-600 */
    }

    .card-header {
        display: flex;
        align-items: center;
        gap: 12px;
        margin-bottom: 24px;
        font-size: 20px;
        font-weight: 700;
        color: #1f2937;
    }

    .role-item {
        margin-bottom: 24px;
        padding-bottom: 24px;
        border-bottom: 1px solid #f3f4f6;
    }
    .role-item:last-child {
        border-bottom: none;
        margin-bottom: 0;
        padding-bottom: 0;
    }

    .role-header {
        display: flex;
        justify-content: space-between;
        align-items: center;
        margin-bottom: 12px;
    }

    .role-title {
        font-size: 18px;
        font-weight: 700;
        color: #374151;
    }

    .match-badge {
        background: #3b82f6;
        color: white;
        font-size: 12px;
        font-weight: 700;
        padding: 4px 12px;
        border-radius: 9999px;
    }

    .role-desc {
        font-size: 13px;
        color: #6b7280;
        margin-bottom: 16px;
    }

    .key-skills-label {
        font-size: 11px;
        text-transform: uppercase;
        font-weight: 700;
        color: #9ca3af;
        margin-bottom: 8px;
    }

    .skills-list {
        display: flex;
        flex-wrap: wrap;
        gap: 8px;
    }

    .skill-tag {
        font-size: 12px;
        color: #4b5563;
        background: #f3f4f6;
        padding: 4px 10px;
        border-radius: 6px;
    }

    @media (max-width: 768px) {
        .grid-container {
            grid-template-columns: 1fr;
        }
    }
</style>

<div class="app-container jobmatch-container">
    <p class="section-desc" style="margin-top:20px;">Tell us what you're good at, and our AI will suggest the best job roles for your unique skill set.</p>

    <div class="grid-container">
        <!-- Input Section -->
        <div class="card" style="align-self: start;">
            <form action="<%= request.getContextPath() %>/job-match" method="POST">
                <div class="form-group">
                    <label class="form-label">Your Skills & Expertise</label>
                    <textarea name="skills" class="form-textarea" placeholder="e.g. Java, Spring Boot, React, Python, Data Analysis..."><%= request.getAttribute("skills") != null ? request.getAttribute("skills") : "java" %></textarea>
                </div>
                
                <button type="submit" class="btn-suggest">
                    <svg xmlns="http://www.w3.org/2000/svg" width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><polygon points="12 2 15.09 8.26 22 9.27 17 14.14 18.18 21.02 12 17.77 5.82 21.02 7 14.14 2 9.27 8.91 8.26 12 2"></polygon></svg>
                    Suggest Roles
                </button>
            </form>
        </div>

        <!-- Results Section -->
        <div class="card">
            <div class="card-header">
                <svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="#3b82f6" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><rect x="2" y="7" width="20" height="14" rx="2" ry="2"></rect><path d="M16 21V5a2 2 0 0 0-2-2h-4a2 2 0 0 0-2 2v16"></path></svg>
                Top Suggested Roles
            </div>
            
            <% 
                Object resultObj = request.getAttribute("result");
                if (resultObj == null) { 
            %>
            <!-- Static Example Data from Screenshot -->
            <div class="role-item">
                <div class="role-header">
                    <div class="role-title">Java Developer</div>
                    <div class="match-badge">95% Match</div>
                </div>
                <div class="role-desc">Why it fits: Direct application of Java skills for software development</div>
                <div class="key-skills-label">KEY SKILLS UTILIZED</div>
                <div class="skills-list">
                    <span class="skill-tag">Java programming</span>
                    <span class="skill-tag">Object-Oriented Programming</span>
                </div>
            </div>

            <div class="role-item">
                <div class="role-header">
                    <div class="role-title">Android App Developer</div>
                    <div class="match-badge">90% Match</div>
                </div>
                <div class="role-desc">Why it fits: Utilization of Java for mobile app development</div>
                <div class="key-skills-label">KEY SKILLS UTILIZED</div>
                <div class="skills-list">
                    <span class="skill-tag">Java programming</span>
                    <span class="skill-tag">Android SDK</span>
                </div>
            </div>

            <div class="role-item">
                <div class="role-header">
                    <div class="role-title">Backend Engineer</div>
                    <div class="match-badge">85% Match</div>
                </div>
                <div class="role-desc">Why it fits: Can leverage Java for server-side logic and APIs</div>
                <div class="key-skills-label">KEY SKILLS UTILIZED</div>
                <div class="skills-list">
                    <span class="skill-tag">Java programming</span>
                    <span class="skill-tag">Backend architecture</span>
                </div>
            </div>
            <% } else { 
                JsonNode result = (JsonNode) resultObj;
                if (result.isArray()) {
                    for (JsonNode roleNode : result) {
            %>
                <div class="role-item">
                    <div class="role-header">
                        <div class="role-title"><%= roleNode.path("roleName").asText() %></div>
                        <div class="match-badge"><%= roleNode.path("matchPercentage").asText() %>% Match</div>
                    </div>
                    <div class="role-desc">Why it fits: <%= roleNode.path("reason").asText() %></div>
                    <div class="key-skills-label">KEY SKILLS UTILIZED</div>
                    <div class="skills-list">
                        <% for (JsonNode skill : roleNode.path("keySkills")) { %>
                            <span class="skill-tag"><%= skill.asText() %></span>
                        <% } %>
                    </div>
                </div>
            <%      }
                }
               } %>
        </div>
    </div>
</div>

<jsp:include page="footer.jsp" />
