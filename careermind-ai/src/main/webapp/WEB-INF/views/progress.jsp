<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.careermind.model.User" %>
<jsp:include page="header.jsp" />

<style>
  .progress-page { padding-top: 40px; }
  .page-heading { font-size: 24px; font-weight: 800; color: #1f2937; margin-bottom: 32px; display: flex; align-items: center; gap: 10px; }

  .progress-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 28px; }
  @media(max-width:768px){ .progress-grid{grid-template-columns:1fr;} }

  /* Activity Log */
  .activity-card { background: #fff; border: 1px solid #e5e7eb; border-radius: 20px; padding: 28px; box-shadow: 0 1px 3px rgba(0,0,0,.06); }
  .card-title { font-size: 16px; font-weight: 700; color: #1f2937; margin-bottom: 20px; display: flex; align-items: center; gap: 8px; }

  .activity-table { width: 100%; border-collapse: collapse; }
  .activity-table th { font-size: 11px; font-weight: 700; color: #9ca3af; text-transform: uppercase; letter-spacing: .5px; padding: 8px 12px; text-align: left; border-bottom: 1px solid #f3f4f6; }
  .activity-table td { padding: 14px 12px; font-size: 14px; color: #374151; border-bottom: 1px solid #f9fafb; vertical-align: middle; }
  .activity-table tr:last-child td { border-bottom: none; }

  .category-badge { font-size: 12px; font-weight: 600; padding: 4px 10px; border-radius: 999px; }
  .cat-explore { background: #fff7ed; color: #ea580c; }
  .cat-learning { background: #eff6ff; color: #3b82f6; }
  .cat-ai { background: #fdf2f8; color: #9333ea; }
  .cat-interview { background: #f0fdf4; color: #16a34a; }
  .cat-course { background: #fef3c7; color: #d97706; }

  .status-badge { font-size: 12px; font-weight: 600; padding: 4px 12px; border-radius: 999px; display: inline-flex; align-items: center; gap: 6px; }
  .status-visited { background: #f0fdf4; color: #16a34a; }
  .status-not-visited { background: #f9fafb; color: #9ca3af; }
  .status-in-progress { background: #fff7ed; color: #ea580c; }
  .status-dot { width: 7px; height: 7px; border-radius: 50%; display: inline-block; }
  .dot-green { background: #22c55e; }
  .dot-gray { background: #d1d5db; }
  .dot-orange { background: #f97316; }

  /* Calendar */
  .calendar-section { margin-top: 24px; padding-top: 24px; border-top: 1px solid #f3f4f6; }
  .cal-label { font-size: 13px; font-weight: 700; color: #6b7280; margin-bottom: 14px; display: flex; align-items: center; gap: 6px; }
  .cal-grid { display: grid; grid-template-columns: repeat(7, 1fr); gap: 6px; }
  .cal-day { height: 28px; border-radius: 6px; display: flex; align-items: center; justify-content: center; font-size: 11px; font-weight: 600; }
  .cal-active { background: #14532d; color: #fff; }
  .cal-mid { background: #bbf7d0; color: #166534; }
  .cal-empty { background: #f3f4f6; color: #d1d5db; }

  /* Stats panel */
  .stats-panel { display: flex; flex-direction: column; gap: 20px; }
  .stat-box { background: #fff; border: 1px solid #e5e7eb; border-radius: 16px; padding: 22px; box-shadow: 0 1px 3px rgba(0,0,0,.06); display: flex; align-items: center; gap: 16px; }
  .stat-icon-box { width: 48px; height: 48px; border-radius: 12px; display: flex; align-items: center; justify-content: center; font-size: 22px; flex-shrink: 0; }
  .stat-info h4 { font-size: 26px; font-weight: 800; color: #1f2937; margin: 0; }
  .stat-info p { font-size: 13px; color: #6b7280; margin: 0; }

  /* Progress bars */
  .progress-bar-section { background: #fff; border: 1px solid #e5e7eb; border-radius: 16px; padding: 24px; box-shadow: 0 1px 3px rgba(0,0,0,.06); }
  .progress-item { margin-bottom: 18px; }
  .progress-item:last-child { margin-bottom: 0; }
  .progress-label { display: flex; justify-content: space-between; font-size: 14px; font-weight: 600; color: #374151; margin-bottom: 8px; }
  .progress-track { height: 8px; background: #f3f4f6; border-radius: 999px; overflow: hidden; }
  .progress-fill { height: 100%; border-radius: 999px; transition: width 1s ease; }
</style>

<%
    User user = (User) request.getAttribute("user");
    String userName = (user != null && user.getFullName() != null) ? user.getFullName() : "User";
%>

<div class="app-container progress-page">
  <div class="page-heading">
    <svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="#14532d" stroke-width="2"><polyline points="22 12 18 12 15 21 9 3 6 12 2 12"></polyline></svg>
    Real-Time Activity Log
  </div>

  <div class="progress-grid">
    <!-- Left: Activity Table -->
    <div>
      <div class="activity-card">
        <div class="card-title">
          <svg xmlns="http://www.w3.org/2000/svg" width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#14532d" stroke-width="2"><rect x="3" y="4" width="18" height="18" rx="2" ry="2"></rect><line x1="16" y1="2" x2="16" y2="6"></line><line x1="8" y1="2" x2="8" y2="6"></line><line x1="3" y1="10" x2="21" y2="10"></line></svg>
          Activity Log
        </div>

        <table class="activity-table">
          <thead>
            <tr>
              <th>Page / Course Name</th>
              <th>Category</th>
              <th>Status</th>
            </tr>
          </thead>
          <tbody>
            <tr>
              <td>Explore Top Companies</td>
              <td><span class="category-badge cat-explore">Exploration</span></td>
              <td><span class="status-badge status-visited"><span class="status-dot dot-green"></span>Visited</span></td>
            </tr>
            <tr>
              <td>Browse Courses</td>
              <td><span class="category-badge cat-learning">Learning</span></td>
              <td><span class="status-badge status-visited"><span class="status-dot dot-green"></span>Visited</span></td>
            </tr>
            <tr>
              <td>Talk to AI Agent</td>
              <td><span class="category-badge cat-ai">AI Chatbot</span></td>
              <td><span class="status-badge status-not-visited"><span class="status-dot dot-gray"></span>Not Visited</span></td>
            </tr>
            <tr>
              <td>Mock Interview Practice</td>
              <td><span class="category-badge cat-interview">Interview</span></td>
              <td><span class="status-badge status-not-visited"><span class="status-dot dot-gray"></span>Not Visited</span></td>
            </tr>
            <tr>
              <td>Data Structures Module 1</td>
              <td><span class="category-badge cat-course">Course</span></td>
              <td><span class="status-badge status-in-progress"><span class="status-dot dot-orange"></span>In Progress</span></td>
            </tr>
            <tr>
              <td>System Design Basics</td>
              <td><span class="category-badge cat-course">Course</span></td>
              <td><span class="status-badge status-visited"><span class="status-dot dot-green"></span>Visited</span></td>
            </tr>
            <tr>
              <td>Resume Builder</td>
              <td><span class="category-badge cat-learning">Learning</span></td>
              <td><span class="status-badge status-not-visited"><span class="status-dot dot-gray"></span>Not Visited</span></td>
            </tr>
            <tr>
              <td>Skill Gap Analyzer</td>
              <td><span class="category-badge cat-ai">AI Chatbot</span></td>
              <td><span class="status-badge status-visited"><span class="status-dot dot-green"></span>Visited</span></td>
            </tr>
          </tbody>
        </table>

        <!-- 14-Day Calendar -->
        <div class="calendar-section">
          <div class="cal-label">📅 14-Day Visit Calendar</div>
          <div class="cal-grid">
            <div class="cal-day cal-active">1</div>
            <div class="cal-day cal-mid">2</div>
            <div class="cal-day cal-active">3</div>
            <div class="cal-day cal-empty">4</div>
            <div class="cal-day cal-mid">5</div>
            <div class="cal-day cal-active">6</div>
            <div class="cal-day cal-empty">7</div>
            <div class="cal-day cal-active">8</div>
            <div class="cal-day cal-mid">9</div>
            <div class="cal-day cal-empty">10</div>
            <div class="cal-day cal-active">11</div>
            <div class="cal-day cal-mid">12</div>
            <div class="cal-day cal-active">13</div>
            <div class="cal-day cal-empty">14</div>
          </div>
        </div>
      </div>
    </div>

    <!-- Right: Stats + Progress Bars -->
    <div class="stats-panel">
      <div style="display:grid;grid-template-columns:1fr 1fr;gap:20px;">
        <div class="stat-box">
          <div class="stat-icon-box" style="background:#eff6ff;">📚</div>
          <div class="stat-info"><h4>3</h4><p>Courses Viewed</p></div>
        </div>
        <div class="stat-box">
          <div class="stat-icon-box" style="background:#f0fdf4;">🎯</div>
          <div class="stat-info"><h4>1</h4><p>Interviews Done</p></div>
        </div>
        <div class="stat-box">
          <div class="stat-icon-box" style="background:#fdf2f8;">🤖</div>
          <div class="stat-info"><h4>12</h4><p>AI Chats</p></div>
        </div>
        <div class="stat-box">
          <div class="stat-icon-box" style="background:#fff7ed;">🏢</div>
          <div class="stat-info"><h4>5</h4><p>Companies Explored</p></div>
        </div>
      </div>

      <div class="progress-bar-section">
        <div class="card-title" style="margin-bottom:20px;">
          <svg xmlns="http://www.w3.org/2000/svg" width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#14532d" stroke-width="2"><polyline points="22 12 18 12 15 21 9 3 6 12 2 12"></polyline></svg>
          Career Readiness Score
        </div>
        <div class="progress-item">
          <div class="progress-label"><span>DSA Fundamentals</span><span>65%</span></div>
          <div class="progress-track"><div class="progress-fill" style="width:65%;background:#3b82f6;"></div></div>
        </div>
        <div class="progress-item">
          <div class="progress-label"><span>System Design</span><span>30%</span></div>
          <div class="progress-track"><div class="progress-fill" style="width:30%;background:#8b5cf6;"></div></div>
        </div>
        <div class="progress-item">
          <div class="progress-label"><span>Behavioral / HR</span><span>50%</span></div>
          <div class="progress-track"><div class="progress-fill" style="width:50%;background:#f97316;"></div></div>
        </div>
        <div class="progress-item">
          <div class="progress-label"><span>Mock Interviews</span><span>20%</span></div>
          <div class="progress-track"><div class="progress-fill" style="width:20%;background:#22c55e;"></div></div>
        </div>
        <div class="progress-item">
          <div class="progress-label"><span>Resume Strength</span><span>80%</span></div>
          <div class="progress-track"><div class="progress-fill" style="width:80%;background:#14532d;"></div></div>
        </div>
      </div>

      <div style="text-align:center;">
        <a href="<%= request.getContextPath() %>/chat" style="background:#14532d;color:#fff;padding:14px 32px;border-radius:999px;font-weight:700;font-size:15px;text-decoration:none;display:inline-block;">
          🚀 Continue Preparing
        </a>
      </div>
    </div>
  </div>
</div>

<jsp:include page="footer.jsp" />
