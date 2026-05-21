package com.careermind.controller;

import com.careermind.model.User;
import com.careermind.repository.UserRepository;
import com.careermind.service.AIService;
import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import jakarta.servlet.http.HttpSession;
import org.mindrot.jbcrypt.BCrypt;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;

import java.time.LocalDateTime;
import java.util.*;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

@Controller
public class WebController {

    @Autowired
    private UserRepository userRepository;

    @Autowired
    private AIService aiService;

    private final ObjectMapper objectMapper = new ObjectMapper();

    // Helper to get logged-in user
    private User getSessionUser(HttpSession session) {
        Long userId = (Long) session.getAttribute("userId");
        if (userId == null) return null;
        return userRepository.findById(userId).orElse(null);
    }

    @GetMapping("/")
    public String landing(HttpSession session, Model model) {
        User user = getSessionUser(session);
        model.addAttribute("user", user);
        return "landing";
    }

    @GetMapping("/login")
    public String loginPage(HttpSession session, Model model) {
        if (getSessionUser(session) != null) {
            return "redirect:/dashboard";
        }
        return "login";
    }

    @PostMapping("/login")
    public String processLogin(
            @RequestParam("loginType") String loginType,
            @RequestParam(value = "email", required = false) String email,
            @RequestParam(value = "password", required = false) String password,
            @RequestParam(value = "phone", required = false) String phone,
            @RequestParam(value = "otp", required = false) String otp,
            @RequestParam(value = "sessionOtp", required = false) String sessionOtp,
            HttpSession session,
            Model model) {

        try {
            if ("email".equals(loginType)) {
                if (email == null || email.trim().isEmpty() || password == null || password.trim().isEmpty()) {
                    model.addAttribute("error", "Email and Password are required");
                    return "login";
                }

                Optional<User> userOpt = userRepository.findByEmail(email);
                if (userOpt.isEmpty()) {
                    model.addAttribute("error", "Account with this email does not exist");
                    return "login";
                }

                User user = userOpt.get();
                if (!BCrypt.checkpw(password, user.getPassword())) {
                    model.addAttribute("error", "Incorrect password. Please try again.");
                    return "login";
                }

                session.setAttribute("userId", user.getId());
                return "redirect:/dashboard";

            } else { // OTP login
                if (phone == null || phone.trim().isEmpty()) {
                    model.addAttribute("error", "Phone number is required");
                    return "login";
                }

                Optional<User> userOpt = userRepository.findByPhone(phone);
                if (userOpt.isEmpty()) {
                    model.addAttribute("error", "Account with this phone number does not exist. Please register first.");
                    return "login";
                }

                if (otp == null || otp.trim().isEmpty() || !otp.equals(sessionOtp)) {
                    model.addAttribute("error", "Invalid or missing OTP. Please enter the correct OTP.");
                    model.addAttribute("phone", phone);
                    model.addAttribute("otpSent", true);
                    model.addAttribute("simulatedOtp", sessionOtp); // Preserve OTP for easy testing
                    return "login";
                }

                User user = userOpt.get();
                session.setAttribute("userId", user.getId());
                return "redirect:/dashboard";
            }
        } catch (Exception e) {
            model.addAttribute("error", "Login failed: " + e.getMessage());
            return "login";
        }
    }

    @PostMapping("/send-otp")
    public String sendOtp(
            @RequestParam("phone") String phone,
            HttpSession session,
            Model model) {

        if (phone == null || phone.trim().isEmpty()) {
            model.addAttribute("error", "Phone number is required");
            return "login";
        }

        Optional<User> userOpt = userRepository.findByPhone(phone);
        if (userOpt.isEmpty()) {
            model.addAttribute("error", "No user registered with this phone number");
            return "login";
        }

        // Generate 4-digit simulated OTP
        String randomOtp = String.valueOf((int) (Math.random() * 9000) + 1000);
        session.setAttribute("simulatedOtp", randomOtp);

        model.addAttribute("phone", phone);
        model.addAttribute("otpSent", true);
        model.addAttribute("simulatedOtp", randomOtp);
        model.addAttribute("infoMsg", "Simulated OTP successfully generated: " + randomOtp);
        return "login";
    }

    @GetMapping("/register")
    public String registerPage(HttpSession session) {
        if (getSessionUser(session) != null) {
            return "redirect:/dashboard";
        }
        return "register";
    }

    @PostMapping("/register")
    public String processRegister(
            @RequestParam("fullName") String fullName,
            @RequestParam("email") String email,
            @RequestParam("password") String password,
            @RequestParam("phone") String phone,
            @RequestParam("college") String college,
            @RequestParam("branch") String branch,
            @RequestParam("yearOfStudy") String yearOfStudy,
            @RequestParam("targetRole") String targetRole,
            HttpSession session,
            Model model) {

        try {
            if (email == null || email.trim().isEmpty() || password == null || password.trim().isEmpty()) {
                model.addAttribute("error", "Email and password are required");
                return "register";
            }

            Optional<User> existingUser = userRepository.findByEmail(email);
            if (existingUser.isPresent()) {
                model.addAttribute("error", "An account with this email already exists");
                return "register";
            }

            User user = new User();
            user.setFullName(fullName);
            user.setEmail(email);
            user.setPassword(BCrypt.hashpw(password, BCrypt.gensalt(10)));
            user.setPhone(phone);
            user.setCollege(college);
            user.setBranch(branch);
            user.setYearOfStudy(yearOfStudy);
            user.setTargetRole(targetRole);
            user.setJoinedAt(LocalDateTime.now());
            user.setInterviewAttempts(0);

            userRepository.save(user);
            session.setAttribute("userId", user.getId());
            return "redirect:/dashboard";

        } catch (Exception e) {
            model.addAttribute("error", "Registration failed: " + e.getMessage());
            return "register";
        }
    }

    @GetMapping("/dashboard")
    public String dashboard(HttpSession session, Model model) {
        User user = getSessionUser(session);
        if (user == null) return "redirect:/login";

        model.addAttribute("user", user);
        return "dashboard";
    }

    @GetMapping("/chat")
    public String chatPage(HttpSession session, Model model) {
        User user = getSessionUser(session);
        if (user == null) return "redirect:/login";

        model.addAttribute("user", user);
        return "chat";
    }

    @PostMapping("/chat")
    public String processChat(
            @RequestParam("message") String message,
            @RequestParam(value = "provider", defaultValue = "auto") String provider,
            HttpSession session,
            Model model) {

        User user = getSessionUser(session);
        if (user == null) return "redirect:/login";

        model.addAttribute("user", user);
        model.addAttribute("message", message);

        try {
            // Keep chat history in session
            List<Map<String, String>> history = (List<Map<String, String>>) session.getAttribute("chatHistory");
            if (history == null) {
                history = new ArrayList<>();
            }

            // Append current user query
            history.add(Map.of("role", "user", "content", message));

            Map<String, String> response = aiService.chat(message, history, provider);
            String reply = response.get("reply");
            String source = response.get("source");

            // Append assistant reply
            history.add(Map.of("role", "assistant", "content", reply));
            session.setAttribute("chatHistory", history);

            model.addAttribute("reply", reply);
            model.addAttribute("source", source);
            model.addAttribute("chatHistory", history);
        } catch (Exception e) {
            model.addAttribute("error", "Failed to get AI response: " + e.getMessage());
        }

        return "chat";
    }

    @GetMapping("/chat/clear")
    public String clearChatHistory(HttpSession session) {
        session.removeAttribute("chatHistory");
        return "redirect:/chat";
    }

    @GetMapping("/roadmap")
    public String roadmapPage(HttpSession session, Model model) {
        User user = getSessionUser(session);
        if (user == null) return "redirect:/login";

        model.addAttribute("user", user);
        return "roadmap";
    }

    @PostMapping("/roadmap")
    public String processRoadmap(
            @RequestParam("companyName") String companyName,
            @RequestParam(value = "companyType", defaultValue = "Product") String companyType,
            @RequestParam(value = "roles", defaultValue = "") String roles,
            HttpSession session,
            Model model) {

        User user = getSessionUser(session);
        if (user == null) return "redirect:/login";

        model.addAttribute("user", user);
        model.addAttribute("companyName", companyName);
        model.addAttribute("companyType", companyType);
        model.addAttribute("roles", roles);

        try {
            String prompt = String.format(
                    "You are a career advisor. Generate a detailed, structured career preparation roadmap for someone aiming to join \"%s\" (a %s company).\n\n" +
                    "The company typically hires for these roles: %s.\n\n" +
                    "Return the roadmap as valid JSON with this exact structure (no markdown, no code fences, just the raw JSON):\n" +
                    "{\n" +
                    "  \"title\": \"Roadmap to %s\",\n" +
                    "  \"phases\": [\n" +
                    "    {\n" +
                    "      \"name\": \"Phase name\",\n" +
                    "      \"duration\": \"estimated time\",\n" +
                    "      \"steps\": [\"step 1\", \"step 2\", \"step 3\"]\n" +
                    "    }\n" +
                    "  ],\n" +
                    "  \"tips\": [\"tip 1\", \"tip 2\", \"tip 3\"]\n" +
                    "}\n\n" +
                    "Include 4-5 phases covering: Foundations, Core Skills, Projects & Portfolio, Interview Prep, and Application Strategy. Make it specific to %s's hiring process and tech stack.",
                    companyName, companyType, roles, companyName, companyName
            );

            String reply = null;
            String source = "fallback";

            if (aiService.isGroqConfigured()) {
                try {
                    reply = aiService.callGroq(prompt, new ArrayList<>(), "You are a strict JSON-only advisor.");
                    source = "groq";
                } catch (Exception e) {}
            }
            if (reply == null && aiService.isGeminiConfigured()) {
                try {
                    reply = aiService.callGemini(prompt, new ArrayList<>(), "You are a strict JSON-only advisor.");
                    source = "gemini";
                } catch (Exception e) {}
            }

            JsonNode roadmapNode;
            if (reply != null) {
                Pattern pattern = Pattern.compile("\\{[\\s\\S]*\\}");
                Matcher matcher = pattern.matcher(reply);
                String cleanJson = matcher.find() ? matcher.group(0) : reply;
                roadmapNode = objectMapper.readTree(cleanJson);
            } else {
                // Static Fallback
                Map<String, Object> staticRoadmap = getStaticRoadmapData(companyName, companyType);
                roadmapNode = objectMapper.valueToTree(staticRoadmap);
            }

            model.addAttribute("roadmap", roadmapNode);
            model.addAttribute("source", source);

        } catch (Exception e) {
            model.addAttribute("error", "Failed to generate roadmap: " + e.getMessage());
        }

        return "roadmap";
    }

    private Map<String, Object> getStaticRoadmapData(String companyName, String companyType) {
        Map<String, Object> roadmap = new HashMap<>();
        roadmap.put("title", "Roadmap to " + companyName);
        
        List<Map<String, Object>> phases = new ArrayList<>();
        phases.add(Map.of(
                "name", "📚 Phase 1: Foundations",
                "duration", "4-6 weeks",
                "steps", List.of("Master DSA fundamentals", "Learn Git & Command Line basics", "Pick a primary language (Java/C++)")
        ));
        phases.add(Map.of(
                "name", "⚙️ Phase 2: Core Skills",
                "duration", "6-8 weeks",
                "steps", List.of("Study core stack for " + companyName, "Learn system design (load balancers, DBs)", "Build Spring Boot backend services")
        ));
        phases.add(Map.of(
                "name", "🛠️ Phase 3: Portfolio Projects",
                "duration", "4-6 weeks",
                "steps", List.of("Build 2-3 complex projects", "Deploy & document clearly on GitHub")
        ));
        phases.add(Map.of(
                "name", "🎯 Phase 4: Mock & Interview Prep",
                "duration", "4-6 weeks",
                "steps", List.of("Solve 150+ coding problems", "Conduct system design dry runs")
        ));
        roadmap.put("phases", phases);
        roadmap.put("tips", List.of("Clean architectural coding is crucial.", "Explain your algorithms out loud."));
        return roadmap;
    }

    @GetMapping("/skill-gap")
    public String skillGapPage(HttpSession session, Model model) {
        User user = getSessionUser(session);
        if (user == null) return "redirect:/login";

        model.addAttribute("user", user);
        return "skill-gap";
    }

    @PostMapping("/skill-gap")
    public String processSkillGap(
            @RequestParam("targetRole") String targetRole,
            @RequestParam("currentSkills") String currentSkills,
            HttpSession session,
            Model model) {

        User user = getSessionUser(session);
        if (user == null) return "redirect:/login";

        model.addAttribute("user", user);
        model.addAttribute("targetRole", targetRole);
        model.addAttribute("currentSkills", currentSkills);

        try {
            String prompt = String.format(
                    "You are a career advisor. Analyze the skill gap for someone aiming for the role of \"%s\" with these current skills: \"%s\".\n\n" +
                    "Return the analysis as valid JSON exactly matching this structure:\n" +
                    "{\n" +
                    "  \"matchPercentage\": 65,\n" +
                    "  \"requiredSkills\": [\"skill 1\", \"skill 2\", \"skill 3\", \"skill 4\", \"skill 5\"],\n" +
                    "  \"currentStrengths\": [\"strength 1\", \"strength 2\", \"strength 3\"],\n" +
                    "  \"missingSkills\": [\"missing skill 1\", \"missing skill 2\", \"missing skill 3\"],\n" +
                    "  \"learningPath\": [\"step 1\", \"step 2\", \"step 3\"]\n" +
                    "}",
                    targetRole, currentSkills
            );

            String reply = null;
            String source = "fallback";

            if (aiService.isGroqConfigured()) {
                try {
                    reply = aiService.callGroq(prompt, new ArrayList<>(), "You are a strict JSON-only advisor.");
                    source = "groq";
                } catch (Exception e) {}
            }
            if (reply == null && aiService.isGeminiConfigured()) {
                try {
                    reply = aiService.callGemini(prompt, new ArrayList<>(), "You are a strict JSON-only advisor.");
                    source = "gemini";
                } catch (Exception e) {}
            }

            JsonNode analysisNode;
            if (reply != null) {
                Pattern pattern = Pattern.compile("\\{[\\s\\S]*\\}");
                Matcher matcher = pattern.matcher(reply);
                String cleanJson = matcher.find() ? matcher.group(0) : reply;
                analysisNode = objectMapper.readTree(cleanJson);
            } else {
                Map<String, Object> mockAnalysis = new HashMap<>();
                mockAnalysis.put("matchPercentage", 55);
                mockAnalysis.put("requiredSkills", List.of("System Design", "Cloud Infrastructure", "Advanced Java", "REST APIs", "CI/CD"));
                mockAnalysis.put("currentStrengths", List.of("Foundational coding skills", "Willingness to learn"));
                mockAnalysis.put("missingSkills", List.of("Advanced backend frameworks", "Database optimizations"));
                mockAnalysis.put("learningPath", List.of("Build an end-to-end project", "Practice mock interviews"));
                analysisNode = objectMapper.valueToTree(mockAnalysis);
            }

            model.addAttribute("analysis", analysisNode);
            model.addAttribute("source", source);

        } catch (Exception e) {
            model.addAttribute("error", "Failed to analyze skill gap: " + e.getMessage());
        }

        return "skill-gap";
    }

    @GetMapping("/job-match")
    public String jobMatchPage(HttpSession session, Model model) {
        User user = getSessionUser(session);
        if (user == null) return "redirect:/login";

        model.addAttribute("user", user);
        return "job-match";
    }

    @PostMapping("/job-match")
    public String processJobMatch(
            @RequestParam("skills") String skills,
            HttpSession session,
            Model model) {

        User user = getSessionUser(session);
        if (user == null) return "redirect:/login";

        model.addAttribute("user", user);
        model.addAttribute("skills", skills);

        try {
            String prompt = String.format(
                    "You are a career advisor. Based on these skills: \"%s\", suggest 3 top job roles.\n\n" +
                    "Return valid JSON array exactly matching this structure:\n" +
                    "[\n" +
                    "  {\n" +
                    "    \"roleName\": \"Java Developer\",\n" +
                    "    \"matchPercentage\": 95,\n" +
                    "    \"reason\": \"Direct application of Java skills\",\n" +
                    "    \"keySkills\": [\"Java\", \"OOP\"]\n" +
                    "  }\n" +
                    "]",
                    skills
            );

            String reply = null;
            if (aiService.isGroqConfigured()) {
                try {
                    reply = aiService.callGroq(prompt, new ArrayList<>(), "You are a strict JSON-only advisor.");
                } catch (Exception e) {}
            }
            if (reply == null && aiService.isGeminiConfigured()) {
                try {
                    reply = aiService.callGemini(prompt, new ArrayList<>(), "You are a strict JSON-only advisor.");
                } catch (Exception e) {}
            }

            if (reply != null) {
                Pattern pattern = Pattern.compile("\\[[\\s\\S]*\\]");
                Matcher matcher = pattern.matcher(reply);
                String cleanJson = matcher.find() ? matcher.group(0) : reply;
                JsonNode resultNode = objectMapper.readTree(cleanJson);
                model.addAttribute("result", resultNode);
            }
            // If reply is null, job-match.jsp falls back to static content

        } catch (Exception e) {
            model.addAttribute("error", "Failed to analyze skills: " + e.getMessage());
        }

        return "job-match";
    }

    @GetMapping("/resume")
    public String resumePage(HttpSession session, Model model) {
        User user = getSessionUser(session);
        if (user == null) return "redirect:/login";

        model.addAttribute("user", user);
        return "resume";
    }

    @PostMapping("/resume/enhance")
    public String processResumeEnhance(
            @RequestParam("type") String type,
            @RequestParam("text") String text,
            HttpSession session,
            Model model) {

        User user = getSessionUser(session);
        if (user == null) return "redirect:/login";

        model.addAttribute("user", user);
        model.addAttribute("text", text);
        model.addAttribute("type", type);

        try {
            String prompt = "";
            if ("summary".equals(type)) {
                prompt = String.format("Write a professional resume summary based on this data: %s. Role: %s. Keep it concise, professional, and impactful (max 3 sentences).", text, user.getTargetRole());
            } else if ("project".equals(type)) {
                prompt = String.format("Improve this project description into 3 professional, impact-driven resume bullet points: %s. Use strong action verbs. Format as a bulleted list.", text);
            } else if ("skills".equals(type)) {
                prompt = String.format("Based on the role \"%s\", suggest 10 relevant technical and soft skills as a comma-separated list.", text);
            }

            String enhanced = null;
            if (aiService.isGroqConfigured()) {
                try {
                    enhanced = aiService.callGroq(prompt, new ArrayList<>(), "You are an expert resume advisor.");
                } catch (Exception e) {}
            }
            if (enhanced == null && aiService.isGeminiConfigured()) {
                try {
                    enhanced = aiService.callGemini(prompt, new ArrayList<>(), "You are an expert resume advisor.");
                } catch (Exception e) {}
            }

            if (enhanced == null) {
                if ("summary".equals(type)) {
                    enhanced = "Highly enthusiastic student developer skilled in Java, Spring Boot, and SQL backend engineering. Passionate about solving complex DSA puzzles and developing sleek, responsive web tools.";
                } else if ("project".equals(type)) {
                    enhanced = "• Architected robust backend APIs using Spring Boot, ensuring modularity and clean abstractions.\n" +
                            "• Managed SQLite relational storage utilizing Foreign Key relationships to secure transactional reliability.\n" +
                            "• Implemented interactive PDF compiler utilities to automate student DSA notes packages.";
                } else {
                    enhanced = "Java, Spring Boot, SQLite, Relational Schemas, Git, Problem Solving, DSA, RESTful Integrations";
                }
            }

            model.addAttribute("enhancedText", enhanced);

        } catch (Exception e) {
            model.addAttribute("error", "Enhancement failed: " + e.getMessage());
        }

        return "resume";
    }

    @GetMapping("/companies")
    public String companiesPage(HttpSession session, Model model) {
        User user = getSessionUser(session);
        if (user == null) return "redirect:/login";

        model.addAttribute("user", user);
        return "companies";
    }

    @GetMapping("/courses")
    public String coursesPage(HttpSession session, Model model) {
        User user = getSessionUser(session);
        model.addAttribute("user", user);
        return "courses";
    }

    @GetMapping("/profile")
    public String profilePage(HttpSession session, Model model) {
        User user = getSessionUser(session);
        if (user == null) return "redirect:/login";

        model.addAttribute("user", user);
        return "profile";
    }

    @PostMapping("/profile")
    public String updateProfile(
            @RequestParam("fullName") String fullName,
            @RequestParam("college") String college,
            @RequestParam("branch") String branch,
            @RequestParam("yearOfStudy") String yearOfStudy,
            @RequestParam("targetRole") String targetRole,
            HttpSession session,
            Model model) {

        User user = getSessionUser(session);
        if (user == null) return "redirect:/login";

        try {
            user.setFullName(fullName);
            user.setCollege(college);
            user.setBranch(branch);
            user.setYearOfStudy(yearOfStudy);
            user.setTargetRole(targetRole);

            userRepository.save(user);

            model.addAttribute("user", user);
            model.addAttribute("success", "Profile updated successfully!");

        } catch (Exception e) {
            model.addAttribute("error", "Failed to update profile: " + e.getMessage());
            model.addAttribute("user", user);
        }

        return "profile";
    }

    @GetMapping("/interview")
    public String interviewPage(HttpSession session, Model model) {
        User user = getSessionUser(session);
        if (user == null) return "redirect:/login";
        model.addAttribute("user", user);
        return "interview";
    }

    @GetMapping("/progress")
    public String progressPage(HttpSession session, Model model) {
        User user = getSessionUser(session);
        if (user == null) return "redirect:/login";
        model.addAttribute("user", user);
        return "progress";
    }

    @GetMapping("/logout")
    public String logout(HttpSession session) {
        session.invalidate();
        return "redirect:/login";
    }
}
