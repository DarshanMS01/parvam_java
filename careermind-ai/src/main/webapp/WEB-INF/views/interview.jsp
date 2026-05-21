<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<jsp:include page="header.jsp" />

<style>
  .interview-page { padding-top: 32px; }
  /* Fix: use .open class for modal display */

  /* Banner */
  .interview-banner {
    background: linear-gradient(135deg, #14532d 0%, #16a34a 100%);
    border-radius: 20px; padding: 40px 36px; color: #fff; position: relative;
    overflow: hidden; margin-bottom: 40px; box-shadow: 0 8px 32px rgba(20,83,45,.3);
  }
  .interview-banner h1 { font-size: 30px; font-weight: 800; margin-bottom: 12px; }
  .interview-banner p { font-size: 15px; color: rgba(255,255,255,.85); max-width: 520px; margin-bottom: 28px; line-height: 1.6; }
  .btn-launch { display: inline-flex; align-items: center; gap: 8px; background: rgba(255,255,255,.15); border: 2px solid rgba(255,255,255,.4); color: #fff; padding: 12px 28px; border-radius: 999px; font-weight: 700; font-size: 15px; text-decoration: none; backdrop-filter: blur(4px); transition: background .2s; }
  .btn-launch:hover { background: rgba(255,255,255,.25); }
  .banner-deco { position: absolute; right: -30px; top: -40px; width: 280px; height: 280px; border: 40px solid rgba(255,255,255,.07); border-radius: 50%; pointer-events: none; }
  .banner-deco2 { position: absolute; right: 60px; bottom: -60px; width: 160px; height: 160px; border: 30px solid rgba(255,255,255,.05); border-radius: 50%; pointer-events: none; }

  /* Two-column layout */
  .interview-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 28px; }
  @media(max-width:768px){ .interview-grid{ grid-template-columns:1fr; } }

  .section-card { background: #fff; border: 1px solid #e5e7eb; border-radius: 20px; padding: 28px; box-shadow: 0 1px 3px rgba(0,0,0,.06); }
  .section-icon { font-size: 28px; margin-bottom: 12px; }
  .section-title { font-size: 22px; font-weight: 800; color: #1f2937; margin-bottom: 6px; }
  .section-desc { font-size: 14px; color: #6b7280; margin-bottom: 24px; line-height: 1.5; }

  /* Company pills */
  .company-pills { display: flex; flex-wrap: wrap; gap: 10px; }
  .company-pill { background: #f3f4f6; color: #374151; border: 1px solid #e5e7eb; padding: 8px 16px; border-radius: 999px; font-size: 13px; font-weight: 600; cursor: pointer; transition: all .2s; }
  .company-pill:hover, .company-pill.active { background: #14532d; color: #fff; border-color: #14532d; }

  /* STAR questions */
  .star-list { display: flex; flex-direction: column; gap: 12px; }
  .star-item { display: flex; gap: 12px; align-items: flex-start; background: #f9fafb; border-radius: 12px; padding: 14px 16px; border: 1px solid #f3f4f6; font-size: 14px; color: #374151; }
  .star-dot { width: 8px; height: 8px; border-radius: 50%; background: #14532d; margin-top: 5px; flex-shrink: 0; }

  /* Interview Q modal */
  .modal-overlay { display: none; position: fixed; inset: 0; background: rgba(0,0,0,.55); z-index: 9999; align-items: center; justify-content: center; padding: 20px; }
  .modal-overlay.open { display: flex; }
  .modal-box { background: #fff; border-radius: 20px; padding: 32px; max-width: 620px; width: 100%; max-height: 85vh; overflow-y: auto; position: relative; box-shadow: 0 20px 60px rgba(0,0,0,.3); animation: slideUp .25s ease; }
  @keyframes slideUp { from{transform:translateY(30px);opacity:0}to{transform:translateY(0);opacity:1} }
  .modal-close { position: absolute; top: 16px; right: 20px; background: none; border: none; font-size: 24px; cursor: pointer; color: #9ca3af; }
  .modal-close:hover { color: #374151; }
  .modal-company { font-size: 12px; font-weight: 700; color: #16a34a; text-transform: uppercase; letter-spacing: .5px; margin-bottom: 4px; }
  .modal-title { font-size: 22px; font-weight: 800; color: #14532d; margin-bottom: 20px; }

  .q-category { font-size: 12px; font-weight: 700; color: #6b7280; text-transform: uppercase; letter-spacing: .5px; margin: 20px 0 10px; }
  .q-list { display: flex; flex-direction: column; gap: 10px; }
  .q-item { background: #f9fafb; border: 1px solid #e5e7eb; border-radius: 12px; padding: 14px 16px; font-size: 14px; color: #374151; line-height: 1.5; display: flex; gap: 12px; align-items: flex-start; }
  .q-num { font-weight: 800; color: #14532d; flex-shrink: 0; }
  .difficulty-badge { display: inline-block; font-size: 10px; font-weight: 700; padding: 2px 8px; border-radius: 999px; margin-top: 6px; }
  .diff-easy { background: #dcfce7; color: #16a34a; }
  .diff-medium { background: #fef3c7; color: #d97706; }
  .diff-hard { background: #fee2e2; color: #dc2626; }
</style>

<!-- Questions Modal -->
<div class="modal-overlay" id="questionsModal">
  <div class="modal-box">
    <button class="modal-close" onclick="closeIModal()">✕</button>
    <div class="modal-company" id="modalCompanyName">COMPANY</div>
    <div class="modal-title" id="modalTitle">Interview Questions</div>
    <div id="questionsContent"></div>
  </div>
</div>

<div class="app-container interview-page">
  <!-- Banner -->
  <div class="interview-banner">
    <div class="banner-deco"></div>
    <div class="banner-deco2"></div>
    <h1>🎯 Mock Interview Simulator</h1>
    <p>Take a comprehensive mock interview covering HR, Technical, or System Design. Receive an immediate score and actionable feedback from our AI.</p>
    <a href="<%= request.getContextPath() %>/chat" class="btn-launch">
      <svg xmlns="http://www.w3.org/2000/svg" width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="12" cy="12" r="10"></circle><polygon points="10 8 16 12 10 16 10 8"></polygon></svg>
      Launch Simulator
    </a>
  </div>

  <div class="interview-grid">
    <!-- Left: Company-wise Questions -->
    <div class="section-card">
      <div class="section-icon">🏢</div>
      <div class="section-title">Company-wise Questions</div>
      <div class="section-desc">Click a company below to view frequently asked technical and behavioral questions.</div>
      <div class="company-pills">
        <button class="company-pill" onclick="showQuestions('Google', this)">Google</button>
        <button class="company-pill" onclick="showQuestions('Amazon', this)">Amazon</button>
        <button class="company-pill" onclick="showQuestions('Microsoft', this)">Microsoft</button>
        <button class="company-pill" onclick="showQuestions('Meta', this)">Meta</button>
        <button class="company-pill" onclick="showQuestions('Apple', this)">Apple</button>
        <button class="company-pill" onclick="showQuestions('Netflix', this)">Netflix</button>
        <button class="company-pill" onclick="showQuestions('Oracle', this)">Oracle</button>
        <button class="company-pill" onclick="showQuestions('IBM', this)">IBM</button>
        <button class="company-pill" onclick="showQuestions('Cisco', this)">Cisco</button>
        <button class="company-pill" onclick="showQuestions('Salesforce', this)">Salesforce</button>
        <button class="company-pill" onclick="showQuestions('Adobe', this)">Adobe</button>
        <button class="company-pill" onclick="showQuestions('Flipkart', this)">Flipkart</button>
        <button class="company-pill" onclick="showQuestions('Razorpay', this)">Razorpay</button>
        <button class="company-pill" onclick="showQuestions('Swiggy', this)">Swiggy</button>
        <button class="company-pill" onclick="showQuestions('Atlassian', this)">Atlassian</button>
      </div>
    </div>

    <!-- Right: Behavioral & HR -->
    <div class="section-card">
      <div class="section-icon">🧠</div>
      <div class="section-title">Behavioral & HR (STAR)</div>
      <div class="section-desc">Master the STAR method. Top curated HR questions with model answers and tips.</div>
      <div class="star-list">
        <div class="star-item"><div class="star-dot"></div><div>"Tell me about yourself." — Structure: Present → Past → Future</div></div>
        <div class="star-item"><div class="star-dot"></div><div>"Why should we hire you?" — Lead with your unique value proposition</div></div>
        <div class="star-item"><div class="star-dot"></div><div>"Describe a time you failed." — Own it, show the lesson learned</div></div>
        <div class="star-item"><div class="star-dot"></div><div>"Where do you see yourself in 5 years?" — Align with company growth</div></div>
        <div class="star-item"><div class="star-dot"></div><div>"Tell me about a challenging project." — Use STAR: Situation, Task, Action, Result</div></div>
        <div class="star-item"><div class="star-dot"></div><div>"How do you handle conflict in a team?" — Focus on communication</div></div>
        <div class="star-item"><div class="star-dot"></div><div>"What is your greatest strength?" — Back it with a concrete example</div></div>
      </div>
    </div>
  </div>
</div>

<script>
const companyQuestions = {
  "Google": {
    technical: [
      {q: "Given an array of integers, find two numbers that add up to a target sum. (Two Sum)", d: "easy"},
      {q: "Design a URL shortening service like bit.ly. Discuss schema, API design, and scaling.", d: "hard"},
      {q: "Implement an LRU (Least Recently Used) Cache with O(1) get and put operations.", d: "medium"},
      {q: "Given a binary tree, return all root-to-leaf paths.", d: "medium"},
      {q: "Design Google Search autocomplete (prefix matching at scale).", d: "hard"}
    ],
    behavioral: [
      {q: "Tell me about a time you had to work on an ambiguous problem with little guidance."},
      {q: "Describe a situation where you had to collaborate across teams to deliver a project."},
      {q: "How do you approach learning a new technology under a tight deadline?"}
    ]
  },
  "Amazon": {
    technical: [
      {q: "Design Amazon's product recommendation system.", d: "hard"},
      {q: "Find the kth largest element in an unsorted array.", d: "medium"},
      {q: "Design a distributed rate limiter for Amazon's API Gateway.", d: "hard"},
      {q: "Serialize and deserialize a binary tree.", d: "medium"},
      {q: "Find longest consecutive sequence in an array.", d: "medium"}
    ],
    behavioral: [
      {q: "Give an example of when you used Customer Obsession to resolve a problem. (Amazon LP)"},
      {q: "Describe a time you had to Deliver Results under extreme pressure."},
      {q: "Tell me about a time you Dived Deep into data to solve a problem."}
    ]
  },
  "Microsoft": {
    technical: [
      {q: "Design Microsoft Teams — focus on real-time messaging and presence.", d: "hard"},
      {q: "Find the median of a data stream in real time.", d: "hard"},
      {q: "Implement a trie (prefix tree) and use it to implement autocomplete.", d: "medium"},
      {q: "Given a linked list, detect and remove the cycle.", d: "medium"},
      {q: "Design an elevator system for a building with N floors.", d: "medium"}
    ],
    behavioral: [
      {q: "Tell me about a time you disagreed with your manager and how you handled it."},
      {q: "How have you driven impact in a previous project you led or contributed to?"},
      {q: "What does Growth Mindset mean to you? Give an example."}
    ]
  },
  "Meta": {
    technical: [
      {q: "Design Facebook's News Feed ranking system.", d: "hard"},
      {q: "Find all permutations of a string.", d: "medium"},
      {q: "Design Instagram's photo storage and retrieval at scale.", d: "hard"},
      {q: "Flatten a nested array to a given depth.", d: "easy"},
      {q: "Implement debounce and throttle functions in JavaScript.", d: "medium"}
    ],
    behavioral: [
      {q: "Describe a time you took a calculated risk. What was the outcome?"},
      {q: "How do you move fast while still ensuring code quality?"},
      {q: "Tell me about your most impactful product decision."}
    ]
  },
  "Apple": {
    technical: [
      {q: "Design Apple's iCloud sync mechanism for cross-device data consistency.", d: "hard"},
      {q: "How would you optimize battery usage in a mobile app?", d: "medium"},
      {q: "Reverse a linked list — iteratively and recursively.", d: "easy"},
      {q: "Design a parking lot system with payment.", d: "medium"},
      {q: "What is the difference between process and thread? How does iOS handle concurrency?", d: "medium"}
    ],
    behavioral: [
      {q: "Tell me about a time you pushed back on a product requirement. What happened?"},
      {q: "How do you prioritize quality vs. speed when shipping features?"},
      {q: "Describe a project where you had to say 'no' to certain features."}
    ]
  },
  "Netflix": {
    technical: [
      {q: "Design Netflix's video streaming architecture (CDN, adaptive bitrate).", d: "hard"},
      {q: "How would you build a recommendation engine for Netflix?", d: "hard"},
      {q: "Given n movies rated by m users, implement collaborative filtering.", d: "hard"},
      {q: "Design a microservices architecture with fault tolerance (Circuit Breaker).", d: "hard"},
      {q: "How do you ensure zero-downtime deployments at Netflix scale?", d: "medium"}
    ],
    behavioral: [
      {q: "Tell me about a time you made a high-judgment call with incomplete data."},
      {q: "How do you handle a situation where a top performer is violating team norms?"},
      {q: "Describe your experience working in a culture of candor and radical transparency."}
    ]
  },
  "Oracle": {
    technical: [
      {q: "Explain ACID properties in databases. How does Oracle implement them?", d: "medium"},
      {q: "Write a SQL query to find duplicate records in a table.", d: "easy"},
      {q: "Design a multi-tenant SaaS database architecture.", d: "hard"},
      {q: "Explain the difference between clustered and non-clustered indexes.", d: "medium"},
      {q: "Design Oracle's Autonomous Database — how does AI manage tuning?", d: "hard"}
    ],
    behavioral: [
      {q: "Tell me about a time you worked on a database optimization that had significant business impact."},
      {q: "How do you handle disagreements about technical architecture?"},
      {q: "Describe a time you onboarded quickly into a complex legacy codebase."}
    ]
  },
  "IBM": {
    technical: [
      {q: "What is Quantum Computing and how does IBM Quantum differ from classical?", d: "medium"},
      {q: "Design an AI pipeline for document classification using NLP.", d: "hard"},
      {q: "Explain the CAP theorem and when to choose CP vs. AP systems.", d: "medium"},
      {q: "Write a Dockerfile and explain every instruction.", d: "easy"},
      {q: "How would you migrate a monolith to microservices with zero downtime?", d: "hard"}
    ],
    behavioral: [
      {q: "Tell me about a time you led a team through a significant technical change."},
      {q: "How do you balance innovation with stability in enterprise environments?"},
      {q: "Describe a time you had to explain a complex technical concept to a non-technical stakeholder."}
    ]
  },
  "Cisco": {
    technical: [
      {q: "Explain how TCP handshake works and what happens during connection teardown.", d: "medium"},
      {q: "Design a network monitoring system that scales to 1 million devices.", d: "hard"},
      {q: "What is BGP routing? How do you handle routing loops?", d: "hard"},
      {q: "Implement Dijkstra's shortest path algorithm.", d: "medium"},
      {q: "How does VLAN tagging work? What problem does it solve?", d: "medium"}
    ],
    behavioral: [
      {q: "Tell me about a time you resolved a critical network outage under pressure."},
      {q: "How do you stay updated with the latest networking technologies and standards?"},
      {q: "Describe a situation where you had to balance security with performance."}
    ]
  },
  "Salesforce": {
    technical: [
      {q: "Design Salesforce's CRM data model — Accounts, Contacts, Opportunities.", d: "medium"},
      {q: "Explain how multi-tenancy works in Salesforce's architecture.", d: "hard"},
      {q: "Write an Apex trigger to prevent duplicate Leads.", d: "medium"},
      {q: "Design a real-time notification system for Salesforce events.", d: "hard"},
      {q: "How does Salesforce handle governor limits? Why do they exist?", d: "medium"}
    ],
    behavioral: [
      {q: "Tell me about a time you improved a customer's business process significantly."},
      {q: "How do you approach delivering a demo when you don't know all the answers?"},
      {q: "Describe how you've built trust with a skeptical client."}
    ]
  },
  "Adobe": {
    technical: [
      {q: "Design Adobe Photoshop's undo/redo system using a command pattern.", d: "medium"},
      {q: "How would you implement real-time collaborative document editing (like Google Docs)?", d: "hard"},
      {q: "Given an image, implement a flood fill algorithm.", d: "medium"},
      {q: "Design Adobe Sign's e-signature workflow and storage.", d: "hard"},
      {q: "Explain how PDF rendering works at a high level.", d: "medium"}
    ],
    behavioral: [
      {q: "Tell me about a time you influenced a product decision through data."},
      {q: "How do you balance technical excellence with shipping velocity?"},
      {q: "Describe a time you collaborated with a designer to improve a user experience."}
    ]
  },
  "Flipkart": {
    technical: [
      {q: "Design Flipkart's flash sale system that handles 1M concurrent users.", d: "hard"},
      {q: "How would you implement Flipkart's product search with fuzzy matching?", d: "hard"},
      {q: "Design a distributed shopping cart with session consistency.", d: "hard"},
      {q: "Find the top K frequently bought items using a heap.", d: "medium"},
      {q: "How does Flipkart optimize delivery routes using graph algorithms?", d: "medium"}
    ],
    behavioral: [
      {q: "Tell me about a time you solved a scalability issue under production pressure."},
      {q: "How do you handle technical debt while still delivering new features?"},
      {q: "Describe your most complex debugging experience."}
    ]
  },
  "Razorpay": {
    technical: [
      {q: "Design Razorpay's payment gateway — from checkout to bank settlement.", d: "hard"},
      {q: "How do you ensure idempotency in payment APIs?", d: "hard"},
      {q: "Design a fraud detection system for real-time transactions.", d: "hard"},
      {q: "Explain PCI-DSS compliance — what data can you store about cards?", d: "medium"},
      {q: "How would you design a webhook delivery system with retry logic?", d: "medium"}
    ],
    behavioral: [
      {q: "Tell me about a time you handled a production incident that impacted payments."},
      {q: "How do you think about trust and security in a fintech context?"},
      {q: "Describe a time you had to move quickly but without compromising on safety."}
    ]
  },
  "Swiggy": {
    technical: [
      {q: "Design Swiggy's real-time order tracking system.", d: "hard"},
      {q: "How would you assign delivery partners to orders optimally? (Assignment Problem)", d: "hard"},
      {q: "Design Swiggy Instamart's inventory management at warehouse level.", d: "hard"},
      {q: "How does Swiggy's ETA prediction work? What ML features matter?", d: "medium"},
      {q: "Design a geofencing system to detect when a delivery partner enters a restaurant zone.", d: "medium"}
    ],
    behavioral: [
      {q: "Tell me about a time you improved user experience by reducing latency."},
      {q: "How do you handle ambiguity in product requirements when building at speed?"},
      {q: "Describe a time you used data to change a team decision."}
    ]
  },
  "Atlassian": {
    technical: [
      {q: "Design Jira's issue tracking system — data model, search, workflows.", d: "hard"},
      {q: "How would you implement Confluence's page version control?", d: "medium"},
      {q: "Design a distributed task queue like Celery.", d: "hard"},
      {q: "How does Atlassian handle multi-region deployments with consistency?", d: "hard"},
      {q: "Implement a rate limiter using the token bucket algorithm.", d: "medium"}
    ],
    behavioral: [
      {q: "Tell me about a time you drove a cross-team initiative to completion."},
      {q: "How do you work effectively in a fully distributed remote team?"},
      {q: "Describe a time you shipped something you were proud of and what made it successful."}
    ]
  }
};

function showQuestions(company, btn) {
  document.querySelectorAll('.company-pill').forEach(function(p){ p.classList.remove('active'); });
  if (btn) btn.classList.add('active');

  var data = companyQuestions[company];
  if (!data) return;

  document.getElementById('modalCompanyName').textContent = company.toUpperCase();
  document.getElementById('modalTitle').textContent = company + ' Interview Questions';

  var html = '<div class="q-category">\uD83D\uDDA5\uFE0F Technical Questions</div><div class="q-list">';
  data.technical.forEach(function(q, i) {
    var diffClass = q.d === 'easy' ? 'diff-easy' : q.d === 'medium' ? 'diff-medium' : 'diff-hard';
    html += '<div class="q-item"><div class="q-num">Q'+(i+1)+'</div><div>'+q.q+'<br><span class="difficulty-badge '+diffClass+'">'+q.d.charAt(0).toUpperCase()+q.d.slice(1)+'</span></div></div>';
  });
  html += '</div>';

  html += '<div class="q-category" style="margin-top:20px;">\uD83E\uDD1D Behavioral Questions</div><div class="q-list">';
  data.behavioral.forEach(function(q, i) {
    html += '<div class="q-item"><div class="q-num">B'+(i+1)+'</div><div>'+q.q+'</div></div>';
  });
  html += '</div>';

  document.getElementById('questionsContent').innerHTML = html;
  document.getElementById('questionsModal').classList.add('open');
}

function closeIModal() { document.getElementById('questionsModal').classList.remove('open'); }
document.getElementById('questionsModal').addEventListener('click', function(e){ if(e.target===this) closeIModal(); });
</script>

<jsp:include page="footer.jsp" />
