<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<jsp:include page="header.jsp" />

<style>
  .companies-container { padding-top: 40px; }
  .page-heading { font-size:32px; font-weight:800; color:#14532d; margin-bottom:8px; }
  .page-sub { color:#6b7280; font-size:15px; margin-bottom:32px; }
  .companies-grid { display:grid; grid-template-columns:repeat(auto-fill,minmax(480px,1fr)); gap:24px; }

  .company-card { background:#fff; border:1px solid #e5e7eb; border-radius:20px; padding:24px; box-shadow:0 1px 3px rgba(0,0,0,.07); transition:box-shadow .2s; }
  .company-card:hover { box-shadow:0 8px 24px rgba(0,0,0,.1); }

  .company-top { display:flex; gap:16px; position:relative; margin-bottom:16px; }
  .company-logo { width:52px; height:52px; border-radius:12px; display:flex; align-items:center; justify-content:center; font-size:22px; font-weight:800; color:#fff; flex-shrink:0; }
  .company-info h3 { font-size:18px; font-weight:700; color:#1f2937; margin:0 0 4px; }
  .company-loc { font-size:13px; color:#6b7280; display:flex; align-items:center; gap:4px; margin-bottom:4px; }
  .company-desc { font-size:13px; color:#9ca3af; line-height:1.5; }

  .company-badge { position:absolute; top:0; right:0; text-align:right; }
  .rating { color:#f59e0b; font-weight:700; font-size:14px; }
  .industry-tag { font-size:11px; color:#10b981; font-weight:600; display:block; }

  .company-stats { display:flex; gap:20px; font-size:13px; color:#6b7280; margin:12px 0 16px; padding:12px 0; border-top:1px solid #f3f4f6; border-bottom:1px solid #f3f4f6; }

  .roles-section { margin-bottom:16px; }
  .role-row { margin-bottom:14px; }
  .role-title { font-size:14px; font-weight:600; color:#374151; margin-bottom:8px; display:flex; justify-content:space-between; align-items:center; }
  .emp-badge { font-size:11px; font-weight:600; color:#10b981; background:#f0fdf4; padding:2px 8px; border-radius:999px; }
  .skill-tags { display:flex; flex-wrap:wrap; gap:6px; }
  .skill-tag { font-size:11px; color:#4b5563; background:#f3f4f6; padding:4px 9px; border-radius:6px; }

  .company-actions { display:grid; grid-template-columns:1fr 1fr 1fr 1fr; gap:8px; border-top:1px solid #f3f4f6; padding-top:16px; }
  .action-link { display:flex; flex-direction:column; align-items:center; justify-content:center; gap:4px; padding:10px 6px; border-radius:10px; font-size:11px; font-weight:700; text-decoration:none; text-align:center; transition:all .2s; border:1px solid transparent; cursor:pointer; }
  .action-link.ats { background:#eff6ff; color:#3b82f6; border-color:#bfdbfe; }
  .action-link.ats:hover { background:#dbeafe; }
  .action-link.roadmap { background:#f0fdf4; color:#16a34a; border-color:#bbf7d0; }
  .action-link.roadmap:hover { background:#dcfce7; }
  .action-link.website { background:#fafafa; color:#6b7280; border-color:#e5e7eb; }
  .action-link.website:hover { background:#f3f4f6; }
  .action-link.apply { background:#14532d; color:#fff; }
  .action-link.apply:hover { background:#166534; }
  .action-link span.icon { font-size:18px; }

  /* ATS Modal */
  .modal-overlay { display:none; position:fixed; inset:0; background:rgba(0,0,0,.55); z-index:1000; align-items:center; justify-content:center; }
  .modal-overlay.active { display:flex; }
  .modal-box { background:#fff; border-radius:20px; padding:32px; max-width:520px; width:92%; position:relative; box-shadow:0 20px 60px rgba(0,0,0,.3); animation:slideUp .25s ease; }
  @keyframes slideUp { from{transform:translateY(30px);opacity:0}to{transform:translateY(0);opacity:1} }
  .modal-close { position:absolute; top:16px; right:20px; background:none; border:none; font-size:24px; cursor:pointer; color:#9ca3af; }
  .modal-close:hover { color:#374151; }

  .ats-score-ring { width:120px; height:120px; margin:0 auto 20px; position:relative; }
  .ats-score-ring svg { transform:rotate(-90deg); }
  .ats-score-text { position:absolute; inset:0; display:flex; flex-direction:column; align-items:center; justify-content:center; }
  .ats-score-text .score-num { font-size:28px; font-weight:800; color:#14532d; line-height:1; }
  .ats-score-text .score-label { font-size:11px; color:#6b7280; font-weight:600; }

  .ats-tips { margin-top:16px; }
  .ats-tip { display:flex; gap:10px; align-items:flex-start; margin-bottom:10px; font-size:14px; }
  .ats-tip .tip-dot { width:8px; height:8px; border-radius:50%; background:#22c55e; margin-top:5px; flex-shrink:0; }
  .ats-tip.warn .tip-dot { background:#f97316; }

  @media(max-width:640px){ .companies-grid{grid-template-columns:1fr;} .company-actions{grid-template-columns:1fr 1fr;} }
</style>

<!-- ATS Modal -->
<div class="modal-overlay" id="atsModal">
  <div class="modal-box">
    <button class="modal-close" onclick="closeModal('atsModal')">✕</button>
    <h2 style="font-size:20px;font-weight:800;color:#14532d;margin-bottom:4px;" id="atsCompanyName">ATS Resume Score</h2>
    <p style="font-size:13px;color:#6b7280;margin-bottom:20px;">How well your resume matches this company's JD</p>

    <div class="ats-score-ring">
      <svg width="120" height="120" viewBox="0 0 120 120">
        <circle cx="60" cy="60" r="50" fill="none" stroke="#e5e7eb" stroke-width="10"/>
        <circle id="atsArc" cx="60" cy="60" r="50" fill="none" stroke="#22c55e" stroke-width="10" stroke-dasharray="314" stroke-dashoffset="94" stroke-linecap="round"/>
      </svg>
      <div class="ats-score-text">
        <div class="score-num" id="atsScoreNum">70%</div>
        <div class="score-label">ATS Match</div>
      </div>
    </div>

    <div class="ats-tips" id="atsTips">
      <div class="ats-tip"><div class="tip-dot"></div><div>Strong keywords: Java, Spring Boot, REST APIs detected ✓</div></div>
      <div class="ats-tip"><div class="tip-dot"></div><div>Education section well-structured ✓</div></div>
      <div class="ats-tip warn"><div class="tip-dot"></div><div>Add quantified achievements (e.g., "Reduced latency by 40%")</div></div>
      <div class="ats-tip warn"><div class="tip-dot"></div><div>Include System Design keywords for senior roles</div></div>
    </div>
    <a href="<%= request.getContextPath() %>/resume" style="display:block;text-align:center;margin-top:20px;background:#14532d;color:#fff;padding:12px;border-radius:10px;font-weight:700;text-decoration:none;">Improve My Resume →</a>
  </div>
</div>

<div class="app-container companies-container">
  <h1 class="page-heading">Top Companies</h1>
  <p class="page-sub">Explore top tech companies, understand their hiring process, and apply with confidence.</p>

  <div class="companies-grid">

    <!-- Google -->
    <div class="company-card">
      <div class="company-top">
        <div class="company-logo" style="background:#4285f4;">G</div>
        <div class="company-info">
          <h3>Google (Alphabet)</h3>
          <div class="company-loc">📍 Bangalore, Hyderabad</div>
          <div class="company-desc">Hires via DSA + system design interviews for SDE, Cloud & AI roles.</div>
        </div>
        <div class="company-badge"><div class="rating">⭐ 4.5</div><span class="industry-tag">Product</span></div>
      </div>
      <div class="company-stats"><span>👥 190,000+</span><span>💼 3 Open Roles</span><span>💰 ₹25–60 LPA</span></div>
      <div class="roles-section">
        <div class="role-row">
          <div class="role-title">Software Engineer (L3/L4) <span class="emp-badge">Full time</span></div>
          <div class="skill-tags"><span class="skill-tag">DSA</span><span class="skill-tag">System Design</span><span class="skill-tag">C++/Java</span><span class="skill-tag">Distributed Systems</span></div>
        </div>
      </div>
      <div class="company-actions">
        <button class="action-link ats" onclick="showATS('Google',72)"><span class="icon">📊</span>ATS Score</button>
        <a class="action-link roadmap" href="<%= request.getContextPath() %>/roadmap?companyName=Google&companyType=Product&roles=Software+Engineer"><span class="icon">🗺️</span>Road Map</a>
        <a class="action-link website" href="https://careers.google.com" target="_blank"><span class="icon">🔗</span>Website</a>
        <a class="action-link apply" href="https://careers.google.com/jobs" target="_blank"><span class="icon">↗</span>Apply Now</a>
      </div>
    </div>

    <!-- Microsoft -->
    <div class="company-card">
      <div class="company-top">
        <div class="company-logo" style="background:#0078d4;">M</div>
        <div class="company-info">
          <h3>Microsoft</h3>
          <div class="company-loc">📍 Hyderabad, Noida, Bangalore</div>
          <div class="company-desc">Azure cloud giant, hires SDE and Data Scientists with strong CS fundamentals.</div>
        </div>
        <div class="company-badge"><div class="rating">⭐ 4.4</div><span class="industry-tag">Product</span></div>
      </div>
      <div class="company-stats"><span>👥 220,000+</span><span>💼 5 Open Roles</span><span>💰 ₹20–50 LPA</span></div>
      <div class="roles-section">
        <div class="role-row">
          <div class="role-title">Software Development Engineer <span class="emp-badge">Full time</span></div>
          <div class="skill-tags"><span class="skill-tag">C#/.NET</span><span class="skill-tag">Azure</span><span class="skill-tag">DSA</span><span class="skill-tag">System Design</span></div>
        </div>
      </div>
      <div class="company-actions">
        <button class="action-link ats" onclick="showATS('Microsoft',68)"><span class="icon">📊</span>ATS Score</button>
        <a class="action-link roadmap" href="<%= request.getContextPath() %>/roadmap?companyName=Microsoft&companyType=Product&roles=SDE"><span class="icon">🗺️</span>Road Map</a>
        <a class="action-link website" href="https://careers.microsoft.com" target="_blank"><span class="icon">🔗</span>Website</a>
        <a class="action-link apply" href="https://careers.microsoft.com/us/en/search-results" target="_blank"><span class="icon">↗</span>Apply Now</a>
      </div>
    </div>

    <!-- Amazon -->
    <div class="company-card">
      <div class="company-top">
        <div class="company-logo" style="background:#ff9900;">A</div>
        <div class="company-info">
          <h3>Amazon</h3>
          <div class="company-loc">📍 Bangalore, Hyderabad, Chennai</div>
          <div class="company-desc">e-Commerce & AWS cloud leader — heavy focus on Leadership Principles + coding.</div>
        </div>
        <div class="company-badge"><div class="rating">⭐ 4.0</div><span class="industry-tag">Product</span></div>
      </div>
      <div class="company-stats"><span>👥 1,500,000+</span><span>💼 4 Open Roles</span><span>💰 ₹18–45 LPA</span></div>
      <div class="roles-section">
        <div class="role-row">
          <div class="role-title">SDE I / SDE II <span class="emp-badge">Full time</span></div>
          <div class="skill-tags"><span class="skill-tag">Java</span><span class="skill-tag">Data Structures</span><span class="skill-tag">Algorithms</span><span class="skill-tag">Leadership Principles</span></div>
        </div>
      </div>
      <div class="company-actions">
        <button class="action-link ats" onclick="showATS('Amazon',65)"><span class="icon">📊</span>ATS Score</button>
        <a class="action-link roadmap" href="<%= request.getContextPath() %>/roadmap?companyName=Amazon&companyType=Product&roles=SDE"><span class="icon">🗺️</span>Road Map</a>
        <a class="action-link website" href="https://www.amazon.jobs" target="_blank"><span class="icon">🔗</span>Website</a>
        <a class="action-link apply" href="https://www.amazon.jobs/en/teams/software-development" target="_blank"><span class="icon">↗</span>Apply Now</a>
      </div>
    </div>

    <!-- Flipkart -->
    <div class="company-card">
      <div class="company-top">
        <div class="company-logo" style="background:#2874f0;">F</div>
        <div class="company-info">
          <h3>Flipkart</h3>
          <div class="company-loc">📍 Bangalore</div>
          <div class="company-desc">India's largest e-commerce platform — strong DSA rounds and system design.</div>
        </div>
        <div class="company-badge"><div class="rating">⭐ 4.1</div><span class="industry-tag">Product</span></div>
      </div>
      <div class="company-stats"><span>👥 50,000+</span><span>💼 3 Open Roles</span><span>💰 ₹15–40 LPA</span></div>
      <div class="roles-section">
        <div class="role-row">
          <div class="role-title">Backend Engineer <span class="emp-badge">Full time</span></div>
          <div class="skill-tags"><span class="skill-tag">Java</span><span class="skill-tag">Spring Boot</span><span class="skill-tag">Microservices</span><span class="skill-tag">Kafka</span></div>
        </div>
      </div>
      <div class="company-actions">
        <button class="action-link ats" onclick="showATS('Flipkart',70)"><span class="icon">📊</span>ATS Score</button>
        <a class="action-link roadmap" href="<%= request.getContextPath() %>/roadmap?companyName=Flipkart&companyType=Product&roles=Backend+Engineer"><span class="icon">🗺️</span>Road Map</a>
        <a class="action-link website" href="https://www.flipkartcareers.com" target="_blank"><span class="icon">🔗</span>Website</a>
        <a class="action-link apply" href="https://www.flipkartcareers.com/#!/joblist" target="_blank"><span class="icon">↗</span>Apply Now</a>
      </div>
    </div>

    <!-- Meta -->
    <div class="company-card">
      <div class="company-top">
        <div class="company-logo" style="background:#1877f2;">M</div>
        <div class="company-info">
          <h3>Meta (Facebook)</h3>
          <div class="company-loc">📍 Remote India / US</div>
          <div class="company-desc">Social media & VR innovator — values speed coding and product thinking.</div>
        </div>
        <div class="company-badge"><div class="rating">⭐ 4.3</div><span class="industry-tag">Product</span></div>
      </div>
      <div class="company-stats"><span>👥 86,000+</span><span>💼 2 Open Roles</span><span>💰 ₹40–90 LPA</span></div>
      <div class="roles-section">
        <div class="role-row">
          <div class="role-title">Software Engineer E4/E5 <span class="emp-badge">Full time</span></div>
          <div class="skill-tags"><span class="skill-tag">Python</span><span class="skill-tag">React</span><span class="skill-tag">System Design</span><span class="skill-tag">DSA</span></div>
        </div>
      </div>
      <div class="company-actions">
        <button class="action-link ats" onclick="showATS('Meta',60)"><span class="icon">📊</span>ATS Score</button>
        <a class="action-link roadmap" href="<%= request.getContextPath() %>/roadmap?companyName=Meta&companyType=Product&roles=Software+Engineer"><span class="icon">🗺️</span>Road Map</a>
        <a class="action-link website" href="https://www.metacareers.com" target="_blank"><span class="icon">🔗</span>Website</a>
        <a class="action-link apply" href="https://www.metacareers.com/jobs" target="_blank"><span class="icon">↗</span>Apply Now</a>
      </div>
    </div>

    <!-- Adobe -->
    <div class="company-card">
      <div class="company-top">
        <div class="company-logo" style="background:#e03a2f;">A</div>
        <div class="company-info">
          <h3>Adobe</h3>
          <div class="company-loc">📍 Noida, Bangalore</div>
          <div class="company-desc">Creative & document cloud — focuses on data structures, OOP, and product design.</div>
        </div>
        <div class="company-badge"><div class="rating">⭐ 4.2</div><span class="industry-tag">Product</span></div>
      </div>
      <div class="company-stats"><span>👥 29,000+</span><span>💼 2 Open Roles</span><span>💰 ₹18–42 LPA</span></div>
      <div class="roles-section">
        <div class="role-row">
          <div class="role-title">Member of Technical Staff <span class="emp-badge">Full time</span></div>
          <div class="skill-tags"><span class="skill-tag">Java/C++</span><span class="skill-tag">DSA</span><span class="skill-tag">OOP</span><span class="skill-tag">Cloud</span></div>
        </div>
      </div>
      <div class="company-actions">
        <button class="action-link ats" onclick="showATS('Adobe',67)"><span class="icon">📊</span>ATS Score</button>
        <a class="action-link roadmap" href="<%= request.getContextPath() %>/roadmap?companyName=Adobe&companyType=Product&roles=MTS"><span class="icon">🗺️</span>Road Map</a>
        <a class="action-link website" href="https://adobe.wd5.myworkdayjobs.com/external_experienced" target="_blank"><span class="icon">🔗</span>Website</a>
        <a class="action-link apply" href="https://adobe.wd5.myworkdayjobs.com/external_experienced" target="_blank"><span class="icon">↗</span>Apply Now</a>
      </div>
    </div>

    <!-- Atlassian -->
    <div class="company-card">
      <div class="company-top">
        <div class="company-logo" style="background:#0052cc;">A</div>
        <div class="company-info">
          <h3>Atlassian</h3>
          <div class="company-loc">📍 Bangalore (Remote-first)</div>
          <div class="company-desc">Jira & Confluence maker — remote-first culture, values system design and scale.</div>
        </div>
        <div class="company-badge"><div class="rating">⭐ 4.4</div><span class="industry-tag">SaaS</span></div>
      </div>
      <div class="company-stats"><span>👥 11,000+</span><span>💼 2 Open Roles</span><span>💰 ₹22–55 LPA</span></div>
      <div class="roles-section">
        <div class="role-row">
          <div class="role-title">Software Engineer <span class="emp-badge">Full time</span></div>
          <div class="skill-tags"><span class="skill-tag">Java</span><span class="skill-tag">Python</span><span class="skill-tag">React</span><span class="skill-tag">Microservices</span></div>
        </div>
      </div>
      <div class="company-actions">
        <button class="action-link ats" onclick="showATS('Atlassian',74)"><span class="icon">📊</span>ATS Score</button>
        <a class="action-link roadmap" href="<%= request.getContextPath() %>/roadmap?companyName=Atlassian&companyType=SaaS&roles=Software+Engineer"><span class="icon">🗺️</span>Road Map</a>
        <a class="action-link website" href="https://www.atlassian.com/company/careers" target="_blank"><span class="icon">🔗</span>Website</a>
        <a class="action-link apply" href="https://jobs.lever.co/atlassian" target="_blank"><span class="icon">↗</span>Apply Now</a>
      </div>
    </div>

    <!-- Swiggy -->
    <div class="company-card">
      <div class="company-top">
        <div class="company-logo" style="background:#fc8019;">S</div>
        <div class="company-info">
          <h3>Swiggy</h3>
          <div class="company-loc">📍 Bangalore</div>
          <div class="company-desc">Food-tech unicorn — real-time systems, logistics optimization, and ML-driven recommendations.</div>
        </div>
        <div class="company-badge"><div class="rating">⭐ 3.9</div><span class="industry-tag">Startup</span></div>
      </div>
      <div class="company-stats"><span>👥 5,000+</span><span>💼 3 Open Roles</span><span>💰 ₹14–32 LPA</span></div>
      <div class="roles-section">
        <div class="role-row">
          <div class="role-title">Senior Software Engineer <span class="emp-badge">Full time</span></div>
          <div class="skill-tags"><span class="skill-tag">Go/Python</span><span class="skill-tag">Kafka</span><span class="skill-tag">Redis</span><span class="skill-tag">DSA</span></div>
        </div>
      </div>
      <div class="company-actions">
        <button class="action-link ats" onclick="showATS('Swiggy',58)"><span class="icon">📊</span>ATS Score</button>
        <a class="action-link roadmap" href="<%= request.getContextPath() %>/roadmap?companyName=Swiggy&companyType=Startup&roles=Senior+Software+Engineer"><span class="icon">🗺️</span>Road Map</a>
        <a class="action-link website" href="https://careers.swiggy.com" target="_blank"><span class="icon">🔗</span>Website</a>
        <a class="action-link apply" href="https://careers.swiggy.com/#/careers" target="_blank"><span class="icon">↗</span>Apply Now</a>
      </div>
    </div>

    <!-- Infosys -->
    <div class="company-card">
      <div class="company-top">
        <div class="company-logo" style="background:#007cc2;">I</div>
        <div class="company-info">
          <h3>Infosys</h3>
          <div class="company-loc">📍 Pune, Bangalore, Chennai</div>
          <div class="company-desc">IT services giant — campus hiring via InfyTQ + hackathons; strong training programs.</div>
        </div>
        <div class="company-badge"><div class="rating">⭐ 3.8</div><span class="industry-tag">Service</span></div>
      </div>
      <div class="company-stats"><span>👥 350,000+</span><span>💼 10 Open Roles</span><span>💰 ₹3.6–8 LPA</span></div>
      <div class="roles-section">
        <div class="role-row">
          <div class="role-title">Systems Engineer / DSE <span class="emp-badge">Full time</span></div>
          <div class="skill-tags"><span class="skill-tag">Java</span><span class="skill-tag">Python</span><span class="skill-tag">Aptitude</span><span class="skill-tag">Communication</span></div>
        </div>
      </div>
      <div class="company-actions">
        <button class="action-link ats" onclick="showATS('Infosys',80)"><span class="icon">📊</span>ATS Score</button>
        <a class="action-link roadmap" href="<%= request.getContextPath() %>/roadmap?companyName=Infosys&companyType=Service&roles=Systems+Engineer"><span class="icon">🗺️</span>Road Map</a>
        <a class="action-link website" href="https://www.infosys.com/careers" target="_blank"><span class="icon">🔗</span>Website</a>
        <a class="action-link apply" href="https://career.infosys.com/jobs" target="_blank"><span class="icon">↗</span>Apply Now</a>
      </div>
    </div>

    <!-- Razorpay -->
    <div class="company-card">
      <div class="company-top">
        <div class="company-logo" style="background:#072654;">R</div>
        <div class="company-info">
          <h3>Razorpay</h3>
          <div class="company-loc">📍 Bangalore</div>
          <div class="company-desc">India's leading fintech platform — strong backend systems, payments infrastructure.</div>
        </div>
        <div class="company-badge"><div class="rating">⭐ 4.2</div><span class="industry-tag">Fintech</span></div>
      </div>
      <div class="company-stats"><span>👥 3,000+</span><span>💼 4 Open Roles</span><span>💰 ₹16–40 LPA</span></div>
      <div class="roles-section">
        <div class="role-row">
          <div class="role-title">Backend Engineer <span class="emp-badge">Full time</span></div>
          <div class="skill-tags"><span class="skill-tag">Go</span><span class="skill-tag">Java</span><span class="skill-tag">MySQL</span><span class="skill-tag">Microservices</span></div>
        </div>
      </div>
      <div class="company-actions">
        <button class="action-link ats" onclick="showATS('Razorpay',63)"><span class="icon">📊</span>ATS Score</button>
        <a class="action-link roadmap" href="<%= request.getContextPath() %>/roadmap?companyName=Razorpay&companyType=Fintech&roles=Backend+Engineer"><span class="icon">🗺️</span>Road Map</a>
        <a class="action-link website" href="https://razorpay.com/jobs" target="_blank"><span class="icon">🔗</span>Website</a>
        <a class="action-link apply" href="https://razorpay.com/jobs/#open-positions" target="_blank"><span class="icon">↗</span>Apply Now</a>
      </div>
    </div>

  </div>
</div>

<script>
function showATS(company, score) {
  document.getElementById('atsCompanyName').textContent = 'ATS Resume Score — ' + company;
  document.getElementById('atsScoreNum').textContent = score + '%';
  const circumference = 314;
  const offset = circumference - (score / 100) * circumference;
  const arc = document.getElementById('atsArc');
  arc.style.strokeDashoffset = offset;
  arc.style.stroke = score >= 70 ? '#22c55e' : score >= 50 ? '#f97316' : '#ef4444';
  document.getElementById('atsModal').classList.add('active');
}
function closeModal(id) { document.getElementById(id).classList.remove('active'); }
document.querySelector('.modal-overlay').addEventListener('click', function(e){ if(e.target===this) this.classList.remove('active'); });
</script>

<jsp:include page="footer.jsp" />
