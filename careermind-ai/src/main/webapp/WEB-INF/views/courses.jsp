<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<jsp:include page="header.jsp" />

<style>
  .courses-container { padding-top: 40px; }
  .page-heading { font-size:34px; font-weight:800; color:#14532d; text-align:center; margin-bottom:8px; }
  .page-sub { color:#6b7280; font-size:16px; text-align:center; max-width:600px; margin:0 auto 40px; }
  .courses-grid { display:grid; grid-template-columns:repeat(auto-fill,minmax(320px,1fr)); gap:24px; }

  .course-card { background:#fff; border:1px solid #e5e7eb; border-radius:20px; overflow:hidden; box-shadow:0 1px 3px rgba(0,0,0,.07); display:flex; flex-direction:column; transition:transform .2s,box-shadow .2s; }
  .course-card:hover { transform:translateY(-4px); box-shadow:0 8px 24px rgba(0,0,0,.12); }

  .course-banner { padding:28px 24px 48px; position:relative; min-height:130px; }
  .banner-tags { display:flex; gap:8px; flex-wrap:wrap; }
  .banner-tag { background:rgba(255,255,255,.22); color:#fff; font-size:11px; font-weight:700; padding:4px 10px; border-radius:999px; }
  .banner-alert { background:#f87171; color:#fff; font-size:11px; font-weight:700; padding:4px 10px; border-radius:999px; position:absolute; top:20px; right:20px; }
  .banner-icon { position:absolute; bottom:16px; left:20px; font-size:28px; }

  .course-body { padding:20px 22px; flex:1; display:flex; flex-direction:column; }
  .course-title { font-size:17px; font-weight:700; color:#1f2937; margin-bottom:10px; }
  .course-meta { display:flex; gap:18px; font-size:13px; color:#6b7280; margin-bottom:20px; }
  .course-footer { display:flex; justify-content:space-between; align-items:center; margin-top:auto; }
  .course-rating { font-weight:700; font-size:14px; color:#f59e0b; }
  .btn-enroll { background:#22c55e; color:#fff; padding:8px 22px; border-radius:999px; font-size:13px; font-weight:700; border:none; cursor:pointer; transition:all .2s cubic-bezier(0.4, 0, 0.2, 1); }
  .btn-enroll:hover { background:#16a34a; transform:scale(1.08); box-shadow:0 4px 12px rgba(22, 163, 74, 0.3); }
  .btn-enroll.enrolled { background:#9ca3af !important; pointer-events:none; transform:scale(1) !important; box-shadow:none !important; }

  .course-actions { display:flex; gap:20px; padding:14px 22px; border-top:1px solid #f3f4f6; justify-content:center; }
  .action-btn { background:none; border:none; cursor:pointer; font-size:13px; font-weight:600; display:flex; align-items:center; gap:6px; padding:0; transition:color .2s; }
  .action-btn.video-btn { color:#ef4444; }
  .action-btn.video-btn:hover { color:#b91c1c; }
  .action-btn.notes-btn { color:#3b82f6; }
  .action-btn.notes-btn:hover { color:#1d4ed8; }

  /* === MODALS === */
  .cm-overlay { display:none; position:fixed; inset:0; background:rgba(0,0,0,.55); z-index:9999; align-items:center; justify-content:center; padding:20px; }
  .cm-overlay.open { display:flex; }
  .cm-box { background:#fff; border-radius:20px; padding:32px; max-width:580px; width:100%; max-height:85vh; overflow-y:auto; position:relative; box-shadow:0 20px 60px rgba(0,0,0,.3); animation:cmUp .25s ease; }
  @keyframes cmUp { from{transform:translateY(30px);opacity:0}to{transform:translateY(0);opacity:1} }
  .cm-close { position:absolute; top:14px; right:18px; background:#f3f4f6; border:none; border-radius:50%; width:32px; height:32px; font-size:18px; cursor:pointer; display:flex; align-items:center; justify-content:center; color:#6b7280; transition:background .2s; }
  .cm-close:hover { background:#e5e7eb; color:#374151; }
  .cm-course-tag { font-size:11px; font-weight:700; color:#16a34a; text-transform:uppercase; letter-spacing:.5px; margin-bottom:6px; }
  .cm-title { font-size:21px; font-weight:800; color:#14532d; margin-bottom:4px; }
  .cm-subtitle { font-size:13px; color:#6b7280; margin-bottom:24px; }

  /* Video links */
  .video-list { display:flex; flex-direction:column; gap:12px; }
  .video-link { display:flex; align-items:center; gap:14px; background:#fff5f5; border:1px solid #fecaca; border-radius:14px; padding:14px 16px; text-decoration:none; color:#1f2937; transition:background .2s,transform .15s; }
  .video-link:hover { background:#fee2e2; transform:translateX(3px); }
  .vthumb { width:44px; height:44px; background:#ef4444; border-radius:10px; display:flex; align-items:center; justify-content:center; flex-shrink:0; }
  .vthumb::after { content:'▶'; color:#fff; font-size:16px; }
  .vinfo strong { display:block; font-size:14px; font-weight:700; margin-bottom:2px; }
  .vinfo span { font-size:12px; color:#6b7280; }

  /* Notes chapters */
  .chapter-list { display:flex; flex-direction:column; gap:12px; }
  .chapter-item { background:#f0fdf4; border:1px solid #bbf7d0; border-left:4px solid #22c55e; border-radius:12px; padding:14px 16px; cursor:pointer; transition:background .2s,transform .15s; }
  .chapter-item:hover { background:#dcfce7; transform:translateX(4px); }
  .ch-num { font-size:11px; font-weight:700; color:#16a34a; text-transform:uppercase; margin-bottom:4px; }
  .ch-title { font-size:15px; font-weight:700; color:#14532d; margin-bottom:4px; display:flex; align-items:center; justify-content:space-between; }
  .ch-title::after { content:'→'; color:#16a34a; font-size:18px; font-weight:400; }
  .ch-desc { font-size:13px; color:#6b7280; line-height:1.5; }

  /* Chapter Reader Modal */
  .reader-header { display:flex; align-items:center; justify-content:space-between; margin-bottom:20px; }
  .reader-chapter-tag { font-size:11px; font-weight:700; color:#fff; background:#16a34a; padding:4px 12px; border-radius:999px; }
  .reader-page-indicator { font-size:12px; font-weight:700; color:#6b7280; }
  .reader-title { font-size:20px; font-weight:800; color:#14532d; margin-bottom:20px; padding-bottom:16px; border-bottom:2px solid #dcfce7; }
  .reader-content { font-size:14px; color:#374151; line-height:1.8; min-height:280px; }
  .reader-content h4 { font-size:16px; font-weight:700; color:#14532d; margin:16px 0 8px; }
  .reader-content h4:first-child { margin-top:0; }
  .reader-content p { margin-bottom:12px; }
  .reader-content ul { padding-left:20px; margin-bottom:12px; }
  .reader-content li { margin-bottom:6px; }
  .reader-content code { background:#f0fdf4; border:1px solid #bbf7d0; padding:2px 6px; border-radius:4px; font-size:13px; color:#166534; }
  .reader-content .highlight-box { background:#eff6ff; border:1px solid #bfdbfe; border-radius:10px; padding:12px 14px; margin:12px 0; font-size:13px; color:#1d4ed8; }
  .reader-content .tip-box { background:#fefce8; border:1px solid #fde68a; border-radius:10px; padding:12px 14px; margin:12px 0; font-size:13px; color:#92400e; }
  .reader-nav { display:flex; justify-content:space-between; align-items:center; margin-top:24px; padding-top:16px; border-top:1px solid #f3f4f6; }
  .reader-btn { padding:10px 24px; border-radius:10px; font-size:14px; font-weight:700; cursor:pointer; border:none; transition:background .2s; }
  .reader-btn-prev { background:#f3f4f6; color:#374151; }
  .reader-btn-prev:hover { background:#e5e7eb; }
  .reader-btn-prev:disabled { opacity:.4; cursor:not-allowed; }
  .reader-btn-next { background:#22c55e; color:#fff; }
  .reader-btn-next:hover { background:#16a34a; }
  .reader-dots { display:flex; gap:6px; }
  .reader-dot { width:10px; height:10px; border-radius:50%; background:#e5e7eb; transition:background .2s; }
  .reader-dot.active { background:#22c55e; }

  /* Enrollment success */
  .enroll-success-icon { font-size:60px; text-align:center; margin-bottom:16px; animation:bounce .5s ease; }
  @keyframes bounce { 0%,100%{transform:scale(1)}50%{transform:scale(1.2)} }
  .enroll-success-title { font-size:24px; font-weight:800; color:#14532d; text-align:center; margin-bottom:8px; }
  .enroll-success-sub { font-size:15px; color:#6b7280; text-align:center; margin-bottom:24px; line-height:1.5; }
  .enroll-course-name { background:#f0fdf4; border:1px solid #bbf7d0; border-radius:12px; padding:14px 18px; text-align:center; font-size:16px; font-weight:700; color:#14532d; margin-bottom:20px; }
  .btn-start-learning { display:block; width:100%; background:#22c55e; color:#fff; padding:14px; border-radius:12px; font-size:16px; font-weight:700; text-align:center; text-decoration:none; cursor:pointer; border:none; transition:background .2s; }
  .btn-start-learning:hover { background:#16a34a; }
</style>

<!-- VIDEO MODAL -->
<div class="cm-overlay" id="videoModal">
  <div class="cm-box">
    <button class="cm-close" onclick="CM.close('videoModal')">✕</button>
    <div class="cm-course-tag">📺 Video Lectures</div>
    <div class="cm-title" id="vmTitle"></div>
    <div class="cm-subtitle">5 handpicked YouTube tutorials — click to watch in YouTube</div>
    <div class="video-list" id="vmList"></div>
  </div>
</div>

<!-- NOTES MODAL -->
<div class="cm-overlay" id="notesModal">
  <div class="cm-box">
    <button class="cm-close" onclick="CM.close('notesModal')">✕</button>
    <div class="cm-course-tag">📝 Course Notes</div>
    <div class="cm-title" id="nmTitle"></div>
    <div class="cm-subtitle">5 structured chapters with key concepts</div>
    <div class="chapter-list" id="nmList"></div>
  </div>
</div>

<!-- CHAPTER READER MODAL -->
<div class="cm-overlay" id="readerModal">
  <div class="cm-box" style="max-width:680px;">
    <button class="cm-close" onclick="CM.close('readerModal')">✕</button>
    <div class="reader-header">
      <span class="reader-chapter-tag" id="readerChTag">CHAPTER 1</span>
      <span class="reader-page-indicator" id="readerPageInd">Page 1 of 5</span>
    </div>
    <div class="reader-title" id="readerTitle">Chapter Title</div>
    <div class="reader-content" id="readerContent"></div>
    <div class="reader-nav">
      <button class="reader-btn reader-btn-prev" id="readerPrev" onclick="CM.readerNav(-1)">← Previous</button>
      <div class="reader-dots" id="readerDots"></div>
      <button class="reader-btn reader-btn-next" id="readerNext" onclick="CM.readerNav(1)">Next →</button>
    </div>
  </div>
</div>

<!-- ENROLL SUCCESS MODAL -->
<div class="cm-overlay" id="enrollModal">
  <div class="cm-box" style="max-width:440px;">
    <button class="cm-close" onclick="CM.close('enrollModal')">✕</button>
    <div class="enroll-success-icon">🎉</div>
    <div class="enroll-success-title">Congratulations!</div>
    <div class="enroll-success-sub">You've successfully enrolled in:</div>
    <div class="enroll-course-name" id="enrollCourseName"></div>
    <div style="background:#eff6ff;border:1px solid #bfdbfe;border-radius:12px;padding:14px 16px;font-size:13px;color:#1d4ed8;margin-bottom:20px;">
      ✅ Access to all video lectures<br>
      ✅ Chapter-wise study notes<br>
      ✅ Certificate on completion<br>
      ✅ Lifetime access
    </div>
    <button class="btn-start-learning" onclick="CM.close('enrollModal')">🚀 Start Learning Now</button>
  </div>
</div>

<!-- LOCKED MODAL -->
<div class="cm-overlay" id="lockedModal">
  <div class="cm-box" style="max-width:400px;text-align:center;">
    <button class="cm-close" onclick="CM.close('lockedModal')">✕</button>
    <div style="font-size:50px;margin-bottom:16px;">🔒</div>
    <div class="cm-title" style="margin-bottom:8px;">Enrollment Required</div>
    <div class="cm-subtitle" style="margin-bottom:24px;">Please enroll in this course first to unlock access to the video lectures and premium study notes.</div>
    <button class="btn-start-learning" onclick="CM.close('lockedModal')">Got it</button>
  </div>
</div>

<div class="app-container courses-container">
  <h1 class="page-heading">Top-Rated Courses</h1>
  <p class="page-sub">Upgrade your skills with industry-relevant courses designed for cracking product-based companies.</p>

  <div class="courses-grid">

    <div class="course-card">
      <div class="course-banner" style="background:linear-gradient(135deg,#14532d,#16a34a);">
        <div class="banner-tags"><span class="banner-tag">Popular</span><span class="banner-tag">Bestseller</span></div>
        <span class="banner-alert">Hot 🔥</span>
        <div class="banner-icon">💻</div>
      </div>
      <div class="course-body">
        <h3 class="course-title">Full Stack Web Development (MERN)</h3>
        <div class="course-meta"><span>🕒 12 weeks</span><span>👤 Traversy Media</span></div>
        <div class="course-footer">
          <div class="course-rating">⭐ 4.9</div>
          <button class="btn-enroll" onclick="CM.enroll('Full Stack Web Development (MERN)')">Enroll</button>
        </div>
      </div>
      <div class="course-actions">
        <button class="action-btn video-btn" onclick="CM.video(0)">▶ Watch Video</button>
        <button class="action-btn notes-btn" onclick="CM.notes(0)">📝 View Notes</button>
      </div>
    </div>

    <div class="course-card">
      <div class="course-banner" style="background:linear-gradient(135deg,#1e3a5f,#3b82f6);">
        <div class="banner-tags"><span class="banner-tag">Must Have</span></div>
        <span class="banner-alert">Trending</span>
        <div class="banner-icon">🧠</div>
      </div>
      <div class="course-body">
        <h3 class="course-title">DSA Mastery for Interviews</h3>
        <div class="course-meta"><span>🕒 8 weeks</span><span>👤 take U forward</span></div>
        <div class="course-footer">
          <div class="course-rating">⭐ 4.8</div>
          <button class="btn-enroll" onclick="CM.enroll('DSA Mastery for Interviews')">Enroll</button>
        </div>
      </div>
      <div class="course-actions">
        <button class="action-btn video-btn" onclick="CM.video(1)">▶ Watch Video</button>
        <button class="action-btn notes-btn" onclick="CM.notes(1)">📝 View Notes</button>
      </div>
    </div>

    <div class="course-card">
      <div class="course-banner" style="background:linear-gradient(135deg,#4c1d95,#7c3aed);">
        <div class="banner-tags"><span class="banner-tag">Advanced</span></div>
        <span class="banner-alert">Limited Seats</span>
        <div class="banner-icon">🏗️</div>
      </div>
      <div class="course-body">
        <h3 class="course-title">System Design for SDE Roles</h3>
        <div class="course-meta"><span>🕒 6 weeks</span><span>👤 Gaurav Sen</span></div>
        <div class="course-footer">
          <div class="course-rating">⭐ 4.9</div>
          <button class="btn-enroll" onclick="CM.enroll('System Design for SDE Roles')">Enroll</button>
        </div>
      </div>
      <div class="course-actions">
        <button class="action-btn video-btn" onclick="CM.video(2)">▶ Watch Video</button>
        <button class="action-btn notes-btn" onclick="CM.notes(2)">📝 View Notes</button>
      </div>
    </div>

    <div class="course-card">
      <div class="course-banner" style="background:linear-gradient(135deg,#7c2d12,#f97316);">
        <div class="banner-tags"><span class="banner-tag">New</span><span class="banner-tag">Certified</span></div>
        <div class="banner-icon">☁️</div>
      </div>
      <div class="course-body">
        <h3 class="course-title">Cloud Computing with AWS</h3>
        <div class="course-meta"><span>🕒 10 weeks</span><span>👤 freeCodeCamp</span></div>
        <div class="course-footer">
          <div class="course-rating">⭐ 4.7</div>
          <button class="btn-enroll" onclick="CM.enroll('Cloud Computing with AWS')">Enroll</button>
        </div>
      </div>
      <div class="course-actions">
        <button class="action-btn video-btn" onclick="CM.video(3)">▶ Watch Video</button>
        <button class="action-btn notes-btn" onclick="CM.notes(3)">📝 View Notes</button>
      </div>
    </div>

    <div class="course-card">
      <div class="course-banner" style="background:linear-gradient(135deg,#0f766e,#14b8a6);">
        <div class="banner-tags"><span class="banner-tag">Trending</span></div>
        <div class="banner-icon">🤖</div>
      </div>
      <div class="course-body">
        <h3 class="course-title">Machine Learning A-Z</h3>
        <div class="course-meta"><span>🕒 14 weeks</span><span>👤 Andrei Neagoie</span></div>
        <div class="course-footer">
          <div class="course-rating">⭐ 4.8</div>
          <button class="btn-enroll" onclick="CM.enroll('Machine Learning A-Z')">Enroll</button>
        </div>
      </div>
      <div class="course-actions">
        <button class="action-btn video-btn" onclick="CM.video(4)">▶ Watch Video</button>
        <button class="action-btn notes-btn" onclick="CM.notes(4)">📝 View Notes</button>
      </div>
    </div>

    <div class="course-card">
      <div class="course-banner" style="background:linear-gradient(135deg,#1e40af,#60a5fa);">
        <div class="banner-tags"><span class="banner-tag">Beginner Friendly</span></div>
        <div class="banner-icon">⚛️</div>
      </div>
      <div class="course-body">
        <h3 class="course-title">React.js — Complete Guide</h3>
        <div class="course-meta"><span>🕒 9 weeks</span><span>👤 Academind</span></div>
        <div class="course-footer">
          <div class="course-rating">⭐ 4.7</div>
          <button class="btn-enroll" onclick="CM.enroll('React.js — Complete Guide')">Enroll</button>
        </div>
      </div>
      <div class="course-actions">
        <button class="action-btn video-btn" onclick="CM.video(5)">▶ Watch Video</button>
        <button class="action-btn notes-btn" onclick="CM.notes(5)">📝 View Notes</button>
      </div>
    </div>

    <div class="course-card">
      <div class="course-banner" style="background:linear-gradient(135deg,#065f46,#34d399);">
        <div class="banner-tags"><span class="banner-tag">DevOps</span></div>
        <div class="banner-icon">🚀</div>
      </div>
      <div class="course-body">
        <h3 class="course-title">DevOps with Docker &amp; Kubernetes</h3>
        <div class="course-meta"><span>🕒 8 weeks</span><span>👤 TechWorld Nana</span></div>
        <div class="course-footer">
          <div class="course-rating">⭐ 4.6</div>
          <button class="btn-enroll" onclick="CM.enroll('DevOps with Docker & Kubernetes')">Enroll</button>
        </div>
      </div>
      <div class="course-actions">
        <button class="action-btn video-btn" onclick="CM.video(6)">▶ Watch Video</button>
        <button class="action-btn notes-btn" onclick="CM.notes(6)">📝 View Notes</button>
      </div>
    </div>

    <div class="course-card">
      <div class="course-banner" style="background:linear-gradient(135deg,#92400e,#d97706);">
        <div class="banner-tags"><span class="banner-tag">Database</span></div>
        <div class="banner-icon">🗄️</div>
      </div>
      <div class="course-body">
        <h3 class="course-title">SQL &amp; Database Design Masterclass</h3>
        <div class="course-meta"><span>🕒 5 weeks</span><span>👤 Alex The Analyst</span></div>
        <div class="course-footer">
          <div class="course-rating">⭐ 4.7</div>
          <button class="btn-enroll" onclick="CM.enroll('SQL & Database Design Masterclass')">Enroll</button>
        </div>
      </div>
      <div class="course-actions">
        <button class="action-btn video-btn" onclick="CM.video(7)">▶ Watch Video</button>
        <button class="action-btn notes-btn" onclick="CM.notes(7)">📝 View Notes</button>
      </div>
    </div>

    <div class="course-card">
      <div class="course-banner" style="background:linear-gradient(135deg,#3b0764,#a855f7);">
        <div class="banner-tags"><span class="banner-tag">AI/ML</span><span class="banner-tag">2024</span></div>
        <div class="banner-icon">🧬</div>
      </div>
      <div class="course-body">
        <h3 class="course-title">Generative AI &amp; Prompt Engineering</h3>
        <div class="course-meta"><span>🕒 6 weeks</span><span>👤 DeepLearning.AI</span></div>
        <div class="course-footer">
          <div class="course-rating">⭐ 4.9</div>
          <button class="btn-enroll" onclick="CM.enroll('Generative AI & Prompt Engineering')">Enroll Free</button>
        </div>
      </div>
      <div class="course-actions">
        <button class="action-btn video-btn" onclick="CM.video(8)">▶ Watch Video</button>
        <button class="action-btn notes-btn" onclick="CM.notes(8)">📝 View Notes</button>
      </div>
    </div>

    <div class="course-card">
      <div class="course-banner" style="background:linear-gradient(135deg,#134e4a,#0d9488);">
        <div class="banner-tags"><span class="banner-tag">Java</span><span class="banner-tag">Spring Boot</span></div>
        <div class="banner-icon">☕</div>
      </div>
      <div class="course-body">
        <h3 class="course-title">Java Spring Boot — Backend Development</h3>
        <div class="course-meta"><span>🕒 10 weeks</span><span>👤 Amigoscode</span></div>
        <div class="course-footer">
          <div class="course-rating">⭐ 4.8</div>
          <button class="btn-enroll" onclick="CM.enroll('Java Spring Boot — Backend Development')">Enroll Free</button>
        </div>
      </div>
      <div class="course-actions">
        <button class="action-btn video-btn" onclick="CM.video(9)">▶ Watch Video</button>
        <button class="action-btn notes-btn" onclick="CM.notes(9)">📝 View Notes</button>
      </div>
    </div>

  </div>
</div>

<script>
var COURSES = [
  {
    name: "Full Stack Web Development (MERN)",
    videos: [
      {title:"MERN Stack Full Course for Beginners (2024)", ch:"freeCodeCamp.org", url:"https://www.youtube.com/watch?v=7CqJlxBYj-M"},
      {title:"MERN Stack Crash Course — Build a Full App", ch:"Traversy Media", url:"https://www.youtube.com/watch?v=ktjafK4SgWM"},
      {title:"Build a MERN Stack Project from Scratch", ch:"Net Ninja", url:"https://www.youtube.com/watch?v=98BzS5Oz5E4"},
      {title:"MongoDB Full Tutorial — Zero to Hero", ch:"Web Dev Simplified", url:"https://www.youtube.com/watch?v=ofme2o29ngU"},
      {title:"Node.js & Express.js Full Course", ch:"Dave Gray", url:"https://www.youtube.com/watch?v=Oe421EPjeBE"}
    ],
    notes: [
      {num:"Chapter 1", title:"HTML & CSS Foundations", desc:"Semantic HTML5, CSS Box model, Flexbox, Grid, Responsive design with media queries."},
      {num:"Chapter 2", title:"JavaScript ES6+ & DOM", desc:"Arrow functions, Promises, Async/Await, Destructuring, Modules, DOM manipulation, Events."},
      {num:"Chapter 3", title:"React.js Core Concepts", desc:"JSX, Functional components, Props, State, Hooks (useState, useEffect, useContext), React Router."},
      {num:"Chapter 4", title:"Node.js & Express Backend", desc:"REST API design, Middleware, JWT auth, bcrypt password hashing, Error handling patterns."},
      {num:"Chapter 5", title:"MongoDB & Mongoose ODM", desc:"CRUD operations, Schema design, Validation, Aggregation pipelines, Indexing, Relationships."}
    ]
  },
  {
    name: "DSA Mastery for Interviews",
    videos: [
      {title:"DSA Full Course — Easy to Advanced", ch:"freeCodeCamp.org", url:"https://www.youtube.com/watch?v=RBSGKlAvoiM"},
      {title:"Dynamic Programming Playlist (Complete)", ch:"Aditya Verma", url:"https://www.youtube.com/watch?v=nqowUJzG-iM"},
      {title:"Graph Series — BFS, DFS, Dijkstra", ch:"take U forward (Striver)", url:"https://www.youtube.com/watch?v=YTtpfjkUfoI"},
      {title:"Top 50 LeetCode Problems Explained", ch:"NeetCode", url:"https://www.youtube.com/watch?v=SVvr3ZjtjI8"},
      {title:"Binary Trees & BST — Full Playlist", ch:"Abdul Bari", url:"https://www.youtube.com/watch?v=LFzAoJJt92M"}
    ],
    notes: [
      {num:"Chapter 1", title:"Arrays & Strings", desc:"Two pointers technique, Sliding window, Prefix sums, Kadane's algorithm, Anagram problems."},
      {num:"Chapter 2", title:"Linked Lists & Stacks", desc:"Reversal, Merge sort on LL, Monotonic stack, LRU cache using HashMap + Doubly linked list."},
      {num:"Chapter 3", title:"Trees & Graphs", desc:"DFS, BFS, Topological sort, Dijkstra's shortest path, Union-Find for MST, Cycle detection."},
      {num:"Chapter 4", title:"Dynamic Programming", desc:"Memoization vs Tabulation, 0/1 Knapsack, LIS, LCS, Coin Change, Matrix Chain Multiplication."},
      {num:"Chapter 5", title:"Greedy & Backtracking", desc:"Activity selection, Interval scheduling, N-Queens, Permutations, Subsets, Pruning strategies."}
    ]
  },
  {
    name: "System Design for SDE Roles",
    videos: [
      {title:"System Design Full Course — Gaurav Sen", ch:"Gaurav Sen", url:"https://www.youtube.com/watch?v=xpDnVSmNFX0"},
      {title:"ByteByteGo — System Design Patterns", ch:"ByteByteGo", url:"https://www.youtube.com/watch?v=i7twT3x5yv8"},
      {title:"Design YouTube — Step by Step", ch:"Sudocode", url:"https://www.youtube.com/watch?v=jPKTo1iGQiE"},
      {title:"Microservices vs Monolith Explained", ch:"TechWorld with Nana", url:"https://www.youtube.com/watch?v=lTAcCNbJ7KE"},
      {title:"Load Balancers, CDNs & Caching Deep Dive", ch:"Fireship", url:"https://www.youtube.com/watch?v=K0Ta65OqQkY"}
    ],
    notes: [
      {num:"Chapter 1", title:"Scalability Fundamentals", desc:"Horizontal vs vertical scaling, CAP theorem, Consistency models (eventual, strong), Latency vs throughput."},
      {num:"Chapter 2", title:"Database Design at Scale", desc:"SQL vs NoSQL, Sharding strategies, Replication, Read replicas, Database indexing, ACID vs BASE."},
      {num:"Chapter 3", title:"Caching & CDN", desc:"Redis data structures, Cache-aside vs write-through, TTL strategies, CDN origins and edge caching."},
      {num:"Chapter 4", title:"Message Queues & Event Streaming", desc:"Kafka architecture, Topics & partitions, RabbitMQ routing, Event-driven microservices, Dead letter queues."},
      {num:"Chapter 5", title:"Real-world Design Cases", desc:"Design Twitter feed, URL shortener (bit.ly), WhatsApp messaging, Netflix streaming, Uber dispatch."}
    ]
  },
  {
    name: "Cloud Computing with AWS",
    videos: [
      {title:"AWS Full Course 2024 — All Services Explained", ch:"freeCodeCamp.org", url:"https://www.youtube.com/watch?v=Ia-UEYYR44s"},
      {title:"AWS Solutions Architect Tutorial", ch:"Simplilearn", url:"https://www.youtube.com/watch?v=k1RI5locZE4"},
      {title:"AWS EC2, S3, RDS Crash Course", ch:"TechWorld with Nana", url:"https://www.youtube.com/watch?v=ulprqHHWlng"},
      {title:"AWS Lambda & Serverless Complete Guide", ch:"Fireship", url:"https://www.youtube.com/watch?v=W_VV2Fx32_Y"},
      {title:"AWS VPC, IAM & Security Groups", ch:"CloudWithRaj", url:"https://www.youtube.com/watch?v=SrwxAScdyT0"}
    ],
    notes: [
      {num:"Chapter 1", title:"AWS Core Services", desc:"EC2 instance types, S3 bucket policies, RDS vs DynamoDB, Lambda triggers, Pricing models."},
      {num:"Chapter 2", title:"Networking in AWS", desc:"VPC subnets (public/private), Security groups vs NACLs, Route 53 DNS, CloudFront CDN, NAT Gateways."},
      {num:"Chapter 3", title:"Serverless Architecture", desc:"Lambda functions, API Gateway REST/HTTP, DynamoDB streams, EventBridge, Step Functions."},
      {num:"Chapter 4", title:"CI/CD Pipeline on AWS", desc:"CodePipeline stages, CodeBuild buildspec.yml, CodeDeploy strategies, Elastic Beanstalk PaaS."},
      {num:"Chapter 5", title:"Monitoring & Security", desc:"CloudWatch metrics & alarms, CloudTrail audit logs, IAM roles/policies, MFA, KMS encryption."}
    ]
  },
  {
    name: "Machine Learning A-Z",
    videos: [
      {title:"Machine Learning Full Course — Stanford (Andrew Ng)", ch:"Stanford Online", url:"https://www.youtube.com/watch?v=jGwO_UgTS7I"},
      {title:"Python for Machine Learning Crash Course", ch:"freeCodeCamp.org", url:"https://www.youtube.com/watch?v=7eh4d6sabA0"},
      {title:"Neural Networks from Scratch — 3Blue1Brown", ch:"3Blue1Brown", url:"https://www.youtube.com/watch?v=aircAruvnKk"},
      {title:"Scikit-Learn Complete Tutorial 2024", ch:"NeuralNine", url:"https://www.youtube.com/watch?v=pqNCD_5r0IU"},
      {title:"Pandas & NumPy — Data Science Foundation", ch:"Keith Galli", url:"https://www.youtube.com/watch?v=vmEHCJofslg"}
    ],
    notes: [
      {num:"Chapter 1", title:"Python & Data Libraries", desc:"NumPy arrays, Pandas DataFrames, Matplotlib/Seaborn visualization, data cleaning, feature engineering."},
      {num:"Chapter 2", title:"Supervised Learning", desc:"Linear & logistic regression, Decision trees, Random forests, SVM, K-NN, gradient boosting (XGBoost)."},
      {num:"Chapter 3", title:"Unsupervised Learning", desc:"K-Means clustering, Hierarchical clustering, PCA dimensionality reduction, Autoencoders, t-SNE."},
      {num:"Chapter 4", title:"Deep Learning Basics", desc:"Feedforward neural nets, Backpropagation, Activation functions, CNNs for images, RNNs for sequences."},
      {num:"Chapter 5", title:"Model Evaluation & MLOps", desc:"Cross-validation, ROC-AUC, Precision-Recall, Flask/FastAPI deployment, MLflow tracking, Docker."}
    ]
  },
  {
    name: "React.js — Complete Guide",
    videos: [
      {title:"React JS Full Course 2024 — Bro Code", ch:"Bro Code", url:"https://www.youtube.com/watch?v=CgkZ7MvWUAA"},
      {title:"React Hooks Explained — useState & useEffect", ch:"Web Dev Simplified", url:"https://www.youtube.com/watch?v=O6P86uwfdR0"},
      {title:"React Redux Toolkit Full Tutorial", ch:"Dave Gray", url:"https://www.youtube.com/watch?v=NqzdVN2tyvQ"},
      {title:"React Router v6 Complete Guide", ch:"Cosden Solutions", url:"https://www.youtube.com/watch?v=oTIJunBa6MA"},
      {title:"Build 5 React Projects — JavaScript Mastery", ch:"JavaScript Mastery", url:"https://www.youtube.com/watch?v=b9eMGE7QtTk"}
    ],
    notes: [
      {num:"Chapter 1", title:"React Fundamentals", desc:"JSX syntax, Rendering, Component types, Props drilling, Conditional rendering, Lists & keys."},
      {num:"Chapter 2", title:"React Hooks Deep Dive", desc:"useState, useEffect lifecycle, useContext global state, useRef DOM access, useMemo, useCallback optimization."},
      {num:"Chapter 3", title:"State Management", desc:"Context API patterns, Redux Toolkit (createSlice, createAsyncThunk), Zustand, React Query for server state."},
      {num:"Chapter 4", title:"Routing & Navigation", desc:"React Router v6, Nested routes, Protected routes with auth, Lazy loading, Outlet, useNavigate."},
      {num:"Chapter 5", title:"Performance & Testing", desc:"React.memo, Code splitting, Bundle optimization, Jest unit tests, React Testing Library, Cypress E2E."}
    ]
  },
  {
    name: "DevOps with Docker & Kubernetes",
    videos: [
      {title:"Docker Full Course for Beginners", ch:"TechWorld with Nana", url:"https://www.youtube.com/watch?v=3c-iBn73dDE"},
      {title:"Kubernetes Tutorial for Beginners (FULL)", ch:"TechWorld with Nana", url:"https://www.youtube.com/watch?v=X48VuDVv0do"},
      {title:"CI/CD Pipeline with GitHub Actions", ch:"Fireship", url:"https://www.youtube.com/watch?v=R8_veQiYBjI"},
      {title:"Jenkins Full CI/CD Tutorial", ch:"Simplilearn", url:"https://www.youtube.com/watch?v=FX322RVNGj4"},
      {title:"Terraform Infrastructure as Code — Full Course", ch:"freeCodeCamp.org", url:"https://www.youtube.com/watch?v=SLB_c_ayRMo"}
    ],
    notes: [
      {num:"Chapter 1", title:"Docker Fundamentals", desc:"Images vs containers, Dockerfile instructions (FROM, RUN, COPY, CMD), docker-compose, Volumes, Networking."},
      {num:"Chapter 2", title:"Kubernetes Core Concepts", desc:"Pods, Deployments, Services (ClusterIP, NodePort, LoadBalancer), ConfigMaps, Secrets, Ingress controllers."},
      {num:"Chapter 3", title:"CI/CD Pipelines", desc:"GitHub Actions workflows, Jenkins pipeline DSL, Automated testing stages, Blue-green deployments."},
      {num:"Chapter 4", title:"Monitoring & Observability", desc:"Prometheus metrics scraping, Grafana dashboards, ELK Stack (Elasticsearch, Logstash, Kibana), Alerting."},
      {num:"Chapter 5", title:"Infrastructure as Code", desc:"Terraform HCL syntax, AWS resource provisioning, Terraform state management, Ansible playbooks."}
    ]
  },
  {
    name: "SQL & Database Design Masterclass",
    videos: [
      {title:"SQL Full Course for Beginners", ch:"freeCodeCamp.org", url:"https://www.youtube.com/watch?v=HXV3zeQKqGY"},
      {title:"Advanced SQL Tutorial — Window Functions", ch:"Alex The Analyst", url:"https://www.youtube.com/watch?v=9URM1_2S0ho"},
      {title:"Database Indexing & Query Optimization", ch:"Hussein Nasser", url:"https://www.youtube.com/watch?v=HubezKbFL7E"},
      {title:"PostgreSQL Full Course 2024", ch:"Amigoscode", url:"https://www.youtube.com/watch?v=qw--VYLpxG4"},
      {title:"MySQL vs PostgreSQL — Deep Comparison", ch:"Fireship", url:"https://www.youtube.com/watch?v=btjBNKP49Rk"}
    ],
    notes: [
      {num:"Chapter 1", title:"SQL Basics & DDL", desc:"CREATE/ALTER/DROP tables, Data types (INT, VARCHAR, DATE, JSON), Constraints (PK, FK, UNIQUE, NOT NULL)."},
      {num:"Chapter 2", title:"Data Manipulation (DML)", desc:"SELECT with WHERE/ORDER BY/GROUP BY/HAVING, INSERT/UPDATE/DELETE, LIMIT/OFFSET pagination."},
      {num:"Chapter 3", title:"Joins & Subqueries", desc:"INNER/LEFT/RIGHT/FULL JOIN, Self-join, Correlated subqueries, CTEs (WITH clause), UNION/INTERSECT."},
      {num:"Chapter 4", title:"Indexing & Performance", desc:"B-tree vs Hash indexes, EXPLAIN ANALYZE, Query planner hints, Partitioning, Vacuum, Materialized views."},
      {num:"Chapter 5", title:"Transactions & ACID", desc:"BEGIN/COMMIT/ROLLBACK, Isolation levels (READ COMMITTED, SERIALIZABLE), Deadlock detection, Locking."}
    ]
  },
  {
    name: "Generative AI & Prompt Engineering",
    videos: [
      {title:"Generative AI Full Course — Google Cloud", ch:"Google Cloud", url:"https://www.youtube.com/watch?v=G2fqAlgmoPo"},
      {title:"ChatGPT Prompt Engineering for Developers", ch:"DeepLearning.AI", url:"https://www.youtube.com/watch?v=H4YK_7MAckk"},
      {title:"Build AI Apps with LangChain — Full Tutorial", ch:"Patrick Loeber", url:"https://www.youtube.com/watch?v=LbT1yp6quS8"},
      {title:"Fine-tuning LLMs — Andrej Karpathy", ch:"Andrej Karpathy", url:"https://www.youtube.com/watch?v=kCc8FmEb1nY"},
      {title:"RAG (Retrieval-Augmented Generation) Full Guide", ch:"Sam Witteveen", url:"https://www.youtube.com/watch?v=T-D1OfcDW1M"}
    ],
    notes: [
      {num:"Chapter 1", title:"Foundations of LLMs", desc:"Transformer architecture, Attention mechanism, Tokenization, BERT vs GPT family, Pre-training vs fine-tuning."},
      {num:"Chapter 2", title:"Prompt Engineering Techniques", desc:"Zero-shot, Few-shot, Chain-of-thought, ReAct, Tree-of-thought, Role prompting, Output formatting tricks."},
      {num:"Chapter 3", title:"RAG & Vector Databases", desc:"Embeddings explained, Vector similarity search, Pinecone/Chroma/Weaviate, Chunking strategies, Hybrid RAG."},
      {num:"Chapter 4", title:"Fine-tuning & PEFT", desc:"LoRA, QLoRA, SFT (Supervised Fine-tuning), RLHF overview, HuggingFace Trainer, Evaluation metrics."},
      {num:"Chapter 5", title:"Building AI Applications", desc:"LangChain agents & tools, LlamaIndex, Gradio UI, FastAPI deployment, LLM evaluation (RAGAS, TruLens)."}
    ]
  },
  {
    name: "Java Spring Boot — Backend Development",
    videos: [
      {title:"Spring Boot Full Course 2024", ch:"Amigoscode", url:"https://www.youtube.com/watch?v=9SGDpanrc8U"},
      {title:"Spring Security 6 with JWT Tutorial", ch:"Daily Code Buffer", url:"https://www.youtube.com/watch?v=b9O9NI-RJ3o"},
      {title:"Microservices with Spring Boot & Docker", ch:"in28minutes", url:"https://www.youtube.com/watch?v=ByzoYX94yjY"},
      {title:"Spring Data JPA — Complete Tutorial", ch:"Amigoscode", url:"https://www.youtube.com/watch?v=8SGI_XS5OPw"},
      {title:"Spring Boot REST API Best Practices", ch:"Dan Vega", url:"https://www.youtube.com/watch?v=1Wl-SM6YKGQ"}
    ],
    notes: [
      {num:"Chapter 1", title:"Spring Boot Fundamentals", desc:"Auto-configuration, Starters, application.properties, Profiles, @SpringBootApplication, Spring MVC request lifecycle."},
      {num:"Chapter 2", title:"Spring Data JPA & Hibernate", desc:"@Entity, @Repository, CrudRepository vs JpaRepository, JPQL, Native queries, @Transactional, N+1 problem."},
      {num:"Chapter 3", title:"Spring Security & JWT", desc:"Authentication vs authorization, UserDetailsService, JWT token generation/validation, OAuth2 resource server."},
      {num:"Chapter 4", title:"Microservices with Spring", desc:"Service discovery (Eureka), API Gateway (Spring Cloud Gateway), Feign client, Circuit breaker (Resilience4j)."},
      {num:"Chapter 5", title:"Testing & Deployment", desc:"JUnit 5 assertions, Mockito mocking, @SpringBootTest integration tests, TestContainers, Docker deployment."}
    ]
  }
];

var CHAPTER_PAGES = COURSES.map(function(c) {
  return c.notes.map(function(n) {
    var topics = n.desc.split(',').map(function(t) { return t.trim(); });
    
    var p1 = '<h4>Introduction to ' + n.title + '</h4>' +
             '<p>This chapter covers the essential building blocks: <strong>' + n.desc + '</strong>.</p>' +
             '<div class="highlight-box">🎯 <strong>Objective:</strong> Master the fundamentals of ' + n.title + ' for product-based company interviews.</div>' +
             '<p>Before diving into advanced implementation, it is crucial to understand the theoretical foundation. Interviewers often test your knowledge on these base concepts before moving to coding rounds.</p>';
             
    var p2 = '<h4>Deep Dive: ' + (topics[0] || 'Core Concepts') + '</h4>' +
             '<p>Understanding <strong>' + (topics[0] || 'the basics') + '</strong> is your first major milestone.</p>' +
             '<ul>' +
               '<li>Defines the primary structure and expected behavior in a production environment.</li>' +
               '<li>Essential for grasping all subsequent advanced topics in ' + c.name + '.</li>' +
               '<li>Highly tested in technical screening rounds.</li>' +
             '</ul>' +
             '<p>Make sure you can explain this concept simply, as if to a junior developer. Communication is key.</p>';
             
    var p3 = '<h4>Exploring ' + (topics[1] || 'Advanced Features') + (topics[2] ? ' & ' + topics[2] : '') + '</h4>' +
             '<p>Once you master the basics, you must understand how to leverage <strong>' + (topics[1] || 'advanced features') + '</strong>.</p>' +
             '<code>// Core implementation pattern<br>function implementFeature() {<br>&nbsp;&nbsp;console.log("Executing ' + (topics[1] || 'logic') + '");<br>&nbsp;&nbsp;return true;<br>}</code>' +
             '<div class="tip-box">💡 <strong>Pro Tip:</strong> Always discuss time (Big O) and space complexity when presenting your solution for this in an interview.</div>';
             
    var p4 = '<h4>Mastering ' + (topics[topics.length-1] || 'Optimization') + '</h4>' +
             '<p>The final piece of the puzzle is <strong>' + (topics[topics.length-1] || 'optimization') + '</strong>.</p>' +
             '<p>In top-tier companies like Google or Amazon, just getting the code to work isn\'t enough. You need to ensure it scales efficiently under heavy load.</p>' +
             '<ul>' +
               '<li>Consider edge cases and null checks.</li>' +
               '<li>Optimize for high traffic and concurrency.</li>' +
               '<li>Maintain clean, readable, and modular code architecture.</li>' +
             '</ul>';
             
    var p5 = '<h4>Chapter Summary & Next Steps</h4>' +
             '<p>You have successfully completed the study notes for <strong>' + n.title + '</strong>.</p>' +
             '<div class="highlight-box">🚀 <strong>Action Item:</strong> Practice at least 3 related problems or build a mini-project applying these concepts today!</div>' +
             '<p>We highly recommend reviewing the video lectures by <strong>' + c.videos[0].ch + '</strong> to see practical, real-world walkthroughs of these exact concepts.</p>';
             
    return [p1, p2, p3, p4, p5];
  });
});

var CM = {
  _enrolled: {},
  open: function(id) { document.getElementById(id).classList.add('open'); },
  close: function(id) { document.getElementById(id).classList.remove('open'); },
  video: function(idx) {
    var c = COURSES[idx];
    if (!CM._enrolled[c.name]) { CM.open('lockedModal'); return; }
    document.getElementById('vmTitle').textContent = c.name;
    var html = '';
    c.videos.forEach(function(v) {
      html += '<a href="' + v.url + '" target="_blank" class="video-link">' +
              '<div class="vthumb"></div>' +
              '<div class="vinfo"><strong>' + v.title + '</strong><span>' + v.ch + '</span></div>' +
              '</a>';
    });
    document.getElementById('vmList').innerHTML = html;
    CM.open('videoModal');
  },
  notes: function(idx) {
    var c = COURSES[idx];
    if (!CM._enrolled[c.name]) { CM.open('lockedModal'); return; }
    document.getElementById('nmTitle').textContent = c.name;
    var html = '';
    c.notes.forEach(function(n, ci) {
      html += '<div class="chapter-item" onclick="CM.openReader(' + idx + ',' + ci + ')">' +
              '<div class="ch-num">' + n.num + '</div>' +
              '<div class="ch-title">' + n.title + '</div>' +
              '<div class="ch-desc">' + n.desc + ' <em style="color:#16a34a;font-size:12px;">(Click to read 5 pages)</em></div>' +
              '</div>';
    });
    document.getElementById('nmList').innerHTML = html;
    CM.open('notesModal');
  },
  enroll: function(name) {
    CM._enrolled[name] = true;
    document.getElementById('enrollCourseName').textContent = name;
    CM.open('enrollModal');
    // Change button text and disable it
    var buttons = document.querySelectorAll('.btn-enroll');
    buttons.forEach(function(btn) {
      if (btn.getAttribute('onclick') && btn.getAttribute('onclick').includes(name)) {
        btn.classList.add('enrolled');
        btn.innerHTML = 'Enrolled ✓';
      }
    });
  },
  _readerCourse: 0,
  _readerChapter: 0,
  _readerPage: 0,
  openReader: function(courseIdx, chapterIdx) {
    CM._readerCourse = courseIdx;
    CM._readerChapter = chapterIdx;
    CM._readerPage = 0;
    CM._renderReader();
    CM.open('readerModal');
  },
  _renderReader: function() {
    var c = COURSES[CM._readerCourse];
    var ch = c.notes[CM._readerChapter];
    var pages = CHAPTER_PAGES[CM._readerCourse][CM._readerChapter];
    var p = CM._readerPage;
    document.getElementById('readerChTag').textContent = ch.num.toUpperCase();
    document.getElementById('readerPageInd').textContent = 'Page ' + (p+1) + ' of ' + pages.length;
    document.getElementById('readerTitle').textContent = ch.title + ' — ' + c.name;
    document.getElementById('readerContent').innerHTML = pages[p];
    document.getElementById('readerPrev').disabled = (p === 0);
    document.getElementById('readerNext').textContent = (p === pages.length - 1) ? 'Finish ✓' : 'Next →';
    var dots = '';
    for (var i = 0; i < pages.length; i++) {
      dots += '<div class="reader-dot' + (i === p ? ' active' : '') + '"></div>';
    }
    document.getElementById('readerDots').innerHTML = dots;
  },
  readerNav: function(dir) {
    var pages = CHAPTER_PAGES[CM._readerCourse][CM._readerChapter];
    var np = CM._readerPage + dir;
    if (np < 0) return;
    if (np >= pages.length) { CM.close('readerModal'); return; }
    CM._readerPage = np;
    CM._renderReader();
  }
};

// Close modals when clicking outside
document.querySelectorAll('.cm-overlay').forEach(function(el) {
  el.addEventListener('click', function(e) {
    if (e.target === this) this.classList.remove('open');
  });
});
</script>

<jsp:include page="footer.jsp" />
