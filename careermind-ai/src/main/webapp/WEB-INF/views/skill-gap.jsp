<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.fasterxml.jackson.databind.JsonNode" %>
<jsp:include page="header.jsp" />

<style>
  .skillgap-page { padding-top: 36px; }
  .skillgap-grid { display: grid; grid-template-columns: 1fr 1.4fr; gap: 28px; align-items: start; }
  @media(max-width:800px){ .skillgap-grid{grid-template-columns:1fr;} }

  /* Left panel */
  .input-card { background: #fff; border: 1px solid #e5e7eb; border-radius: 20px; padding: 28px; box-shadow: 0 1px 3px rgba(0,0,0,.06); }
  .input-label { font-size: 13px; font-weight: 700; color: #374151; margin-bottom: 10px; display: block; }
  .input-field { width: 100%; padding: 14px 16px; border: 1px solid #e5e7eb; border-radius: 12px; font-size: 14px; font-family: inherit; background: #f9fafb; margin-bottom: 18px; box-sizing: border-box; }
  .input-field:focus { outline: none; border-color: #22c55e; box-shadow: 0 0 0 3px rgba(34,197,94,.15); }
  .btn-analyze { width: 100%; padding: 14px; background: #22c55e; color: #fff; border: none; border-radius: 12px; font-size: 16px; font-weight: 700; cursor: pointer; display: flex; align-items: center; justify-content: center; gap: 8px; transition: background .2s; }
  .btn-analyze:hover { background: #16a34a; }

  /* Right panel */
  .result-card { background: #fff; border: 1px solid #e5e7eb; border-radius: 20px; padding: 28px; box-shadow: 0 1px 3px rgba(0,0,0,.06); }

  /* Circular score */
  .score-ring-wrap { display: flex; flex-direction: column; align-items: center; margin-bottom: 28px; }
  .score-ring { position: relative; width: 130px; height: 130px; }
  .score-ring svg { transform: rotate(-90deg); }
  .score-inner { position: absolute; inset: 0; display: flex; flex-direction: column; align-items: center; justify-content: center; }
  .score-pct { font-size: 30px; font-weight: 900; color: #14532d; line-height: 1; }
  .score-lbl { font-size: 12px; color: #6b7280; font-weight: 600; }
  .skill-match-label { font-size: 16px; font-weight: 700; color: #1f2937; margin-top: 10px; }

  /* Skills section */
  .skills-section { margin-bottom: 22px; }
  .section-head { display: flex; align-items: center; gap: 8px; font-size: 15px; font-weight: 700; color: #1f2937; margin-bottom: 12px; }
  .pill-group { display: flex; flex-wrap: wrap; gap: 8px; }
  .pill { font-size: 12px; font-weight: 600; padding: 6px 13px; border-radius: 999px; }
  .pill-blue { background: #eff6ff; color: #3b82f6; border: 1px solid #bfdbfe; }
  .pill-green { color: #15803d; font-size: 13px; display: flex; align-items: center; gap: 6px; }
  .pill-green::before { content: "✓"; font-weight: 900; color: #22c55e; }
  .pill-red { color: #dc2626; font-size: 13px; display: flex; align-items: center; gap: 6px; }
  .pill-red::before { content: "✗"; font-weight: 900; color: #ef4444; }
  .learning-item { background: #eff6ff; border: 1px solid #bfdbfe; border-radius: 12px; padding: 12px 14px; font-size: 14px; color: #1d4ed8; margin-bottom: 8px; }

  /* Empty state */
  .empty-state { text-align: center; padding: 40px 20px; color: #9ca3af; }
  .empty-state .icon { font-size: 48px; margin-bottom: 12px; }
  .empty-state p { font-size: 15px; }
</style>

<div class="app-container skillgap-page">
  <div class="skillgap-grid">

    <!-- Left: Form -->
    <div class="input-card">
      <form action="<%= request.getContextPath() %>/skill-gap" method="POST">
        <label class="input-label">Target Role</label>
        <input type="text" name="targetRole" class="input-field" placeholder="e.g. Software Engineer, Data Scientist..."
          value="<%= request.getAttribute("targetRole") != null ? request.getAttribute("targetRole") : "" %>" required />

        <label class="input-label">Current Skills &amp; Experience</label>
        <textarea name="currentSkills" class="input-field" style="min-height:140px;resize:vertical;" 
          placeholder="e.g. Java, HTML, Full Stack, Flutter, 1 year experience..." required><%= request.getAttribute("currentSkills") != null ? request.getAttribute("currentSkills") : "" %></textarea>

        <button type="submit" class="btn-analyze">
          <svg xmlns="http://www.w3.org/2000/svg" width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="11" cy="11" r="8"></circle><line x1="21" y1="21" x2="16.65" y2="16.65"></line></svg>
          Analyze Gap
        </button>
      </form>

      <% if (request.getAttribute("error") != null) { %>
        <div style="margin-top:14px;background:#fee2e2;color:#dc2626;padding:12px;border-radius:10px;font-size:14px;">
          ⚠️ <%= request.getAttribute("error") %>
        </div>
      <% } %>
    </div>

    <!-- Right: Results -->
    <div class="result-card">
      <%
        JsonNode analysis = (JsonNode) request.getAttribute("analysis");
        if (analysis == null) {
      %>
      <div class="empty-state">
        <div class="icon">🎯</div>
        <p>Enter your target role and current skills to see your personalized skill gap analysis.</p>
      </div>
      <%
        } else {
          int matchPct = analysis.path("matchPercentage").asInt(50);
          int circumference = 314;
          int offset = (int)(circumference - (matchPct / 100.0) * circumference);
          String arcColor = matchPct >= 70 ? "#22c55e" : matchPct >= 40 ? "#f97316" : "#ef4444";
      %>

      <!-- Score Ring -->
      <div class="score-ring-wrap">
        <div class="score-ring">
          <svg width="130" height="130" viewBox="0 0 130 130">
            <circle cx="65" cy="65" r="50" fill="none" stroke="#e5e7eb" stroke-width="12"/>
            <circle cx="65" cy="65" r="50" fill="none" stroke="<%= arcColor %>" stroke-width="12"
              stroke-dasharray="<%= circumference %>" stroke-dashoffset="<%= offset %>" stroke-linecap="round"/>
          </svg>
          <div class="score-inner">
            <div class="score-pct"><%= matchPct %>%</div>
            <div class="score-lbl">Match</div>
          </div>
        </div>
        <div class="skill-match-label">Skill Match</div>
      </div>

      <!-- Required Skills -->
      <div class="skills-section">
        <div class="section-head">
          <svg xmlns="http://www.w3.org/2000/svg" width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#3b82f6" stroke-width="2"><rect x="2" y="7" width="20" height="14" rx="2"/><path d="M16 21V5a2 2 0 0 0-2-2h-4a2 2 0 0 0-2 2v16"/></svg>
          Required Skills for Role
        </div>
        <div class="pill-group">
          <% for (JsonNode skill : analysis.path("requiredSkills")) { %>
            <span class="pill pill-blue"><%= skill.asText() %></span>
          <% } %>
        </div>
      </div>

      <!-- Current Strengths -->
      <div class="skills-section">
        <div class="section-head">
          <svg xmlns="http://www.w3.org/2000/svg" width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#22c55e" stroke-width="2"><polyline points="20 6 9 17 4 12"></polyline></svg>
          Current Strengths
        </div>
        <div style="display:flex;flex-wrap:wrap;gap:14px;">
          <% for (JsonNode strength : analysis.path("currentStrengths")) { %>
            <div class="pill-green"><%= strength.asText() %></div>
          <% } %>
        </div>
      </div>

      <!-- Missing Skills -->
      <div class="skills-section">
        <div class="section-head">
          <svg xmlns="http://www.w3.org/2000/svg" width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#ef4444" stroke-width="2"><circle cx="12" cy="12" r="10"/><line x1="12" y1="8" x2="12" y2="12"/><line x1="12" y1="16" x2="12.01" y2="16"/></svg>
          Missing Skills
        </div>
        <div style="display:grid;grid-template-columns:1fr 1fr;gap:10px;">
          <% for (JsonNode skill : analysis.path("missingSkills")) { %>
            <div class="pill-red"><%= skill.asText() %></div>
          <% } %>
        </div>
      </div>

      <!-- Learning Path -->
      <div class="skills-section">
        <div class="section-head">
          <svg xmlns="http://www.w3.org/2000/svg" width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#3b82f6" stroke-width="2"><polyline points="22 12 18 12 15 21 9 3 6 12 2 12"></polyline></svg>
          Recommended Learning Path
        </div>
        <% for (JsonNode step : analysis.path("learningPath")) { %>
          <div class="learning-item">📌 <%= step.asText() %></div>
        <% } %>
      </div>

      <a href="<%= request.getContextPath() %>/courses" style="display:block;text-align:center;background:#14532d;color:#fff;padding:12px;border-radius:10px;font-weight:700;text-decoration:none;">
        Browse Relevant Courses →
      </a>

      <% } %>
    </div>
  </div>
</div>

<jsp:include page="footer.jsp" />
