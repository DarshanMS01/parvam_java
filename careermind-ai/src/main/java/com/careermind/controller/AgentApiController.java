package com.careermind.controller;

import com.careermind.service.AIService;
import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.*;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

@RestController
@RequestMapping("/api/agent")
public class AgentApiController {

    @Autowired
    private AIService aiService;

    private final ObjectMapper objectMapper = new ObjectMapper();

    // Regex to extract JSON block from markdown/text response
    private String extractJson(String text) {
        Pattern pattern = Pattern.compile("\\{[\\s\\S]*\\}");
        Matcher matcher = pattern.matcher(text);
        if (matcher.find()) {
            return matcher.group(0);
        }
        return text;
    }

    @PostMapping("/chat")
    public ResponseEntity<?> chat(@RequestBody Map<String, Object> request) {
        try {
            String message = (String) request.get("message");
            List<Map<String, String>> history = (List<Map<String, String>>) request.get("history");
            String provider = (String) request.get("provider");

            if (message == null || message.trim().isEmpty()) {
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Map.of("error", "Message is required"));
            }

            if (history == null) {
                history = new ArrayList<>();
            }
            if (provider == null) {
                provider = "auto";
            }

            Map<String, String> response = aiService.chat(message, history, provider);
            return ResponseEntity.ok(response);

        } catch (Exception e) {
            e.printStackTrace();
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Map.of("error", "Agent failed to respond"));
        }
    }

    @PostMapping("/roadmap")
    public ResponseEntity<?> generateRoadmap(@RequestBody Map<String, String> request) {
        try {
            String companyName = request.get("companyName");
            String companyType = request.getOrDefault("companyType", "Product");
            String roles = request.getOrDefault("roles", "");

            if (companyName == null || companyName.trim().isEmpty()) {
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Map.of("error", "companyName is required"));
            }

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

            // Try providers in order: Groq -> Gemini -> OpenAI -> DeepSeek
            List<Map.Entry<String, java.util.function.Function<String, String>>> providers = List.of(
                    Map.entry("groq", (p) -> aiService.callGroq(p, new ArrayList<>(), "You are a strict JSON-only advisor.")),
                    Map.entry("gemini", (p) -> aiService.callGemini(p, new ArrayList<>(), "You are a strict JSON-only advisor.")),
                    Map.entry("openai", (p) -> aiService.callOpenAI(p, new ArrayList<>(), "You are a strict JSON-only advisor.")),
                    Map.entry("deepseek", (p) -> aiService.callDeepSeek(p, new ArrayList<>(), "You are a strict JSON-only advisor."))
            );

            for (Map.Entry<String, java.util.function.Function<String, String>> provider : providers) {
                String pName = provider.getKey();
                boolean isConfigured = false;
                if ("groq".equals(pName)) isConfigured = aiService.isGroqConfigured();
                else if ("gemini".equals(pName)) isConfigured = aiService.isGeminiConfigured();
                else if ("openai".equals(pName)) isConfigured = aiService.isOpenAIConfigured();
                else if ("deepseek".equals(pName)) isConfigured = aiService.isDeepSeekConfigured();

                if (isConfigured) {
                    try {
                        String raw = provider.getValue().apply(prompt);
                        String cleanJson = extractJson(raw);
                        JsonNode jsonNode = objectMapper.readTree(cleanJson);
                        
                        Map<String, Object> response = new HashMap<>();
                        response.put("roadmap", jsonNode);
                        response.put("source", pName);
                        return ResponseEntity.ok(response);
                    } catch (Exception err) {
                        System.err.println("[roadmap][" + pName + "] failed: " + err.getMessage());
                    }
                }
            }

            // Fallback to static roadmap
            Map<String, Object> response = new HashMap<>();
            response.put("roadmap", getStaticRoadmap(companyName, companyType));
            response.put("source", "fallback");
            return ResponseEntity.ok(response);

        } catch (Exception e) {
            e.printStackTrace();
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Map.of("error", "Failed to generate roadmap"));
        }
    }

    @GetMapping("/providers")
    public ResponseEntity<?> getProviders() {
        Map<String, Boolean> providers = new HashMap<>();
        providers.put("gemini", aiService.isGeminiConfigured());
        providers.put("openai", aiService.isOpenAIConfigured());
        providers.put("deepseek", aiService.isDeepSeekConfigured());
        providers.put("groq", aiService.isGroqConfigured());
        return ResponseEntity.ok(providers);
    }

    @PostMapping("/analyze-skill-gap")
    public ResponseEntity<?> analyzeSkillGap(@RequestBody Map<String, String> request) {
        try {
            String targetRole = request.get("targetRole");
            String currentSkills = request.get("currentSkills");

            if (targetRole == null || currentSkills == null) {
                return ResponseEntity.status(HttpStatus.BAD_REQUEST)
                        .body(Map.of("error", "targetRole and currentSkills are required"));
            }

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

            // Prefer Groq, fallback to Gemini
            List<Map.Entry<String, java.util.function.Function<String, String>>> providers = List.of(
                    Map.entry("groq", (p) -> aiService.callGroq(p, new ArrayList<>(), "You are a strict JSON-only advisor.")),
                    Map.entry("gemini", (p) -> aiService.callGemini(p, new ArrayList<>(), "You are a strict JSON-only advisor."))
            );

            for (Map.Entry<String, java.util.function.Function<String, String>> provider : providers) {
                String pName = provider.getKey();
                boolean isConfigured = false;
                if ("groq".equals(pName)) isConfigured = aiService.isGroqConfigured();
                else if ("gemini".equals(pName)) isConfigured = aiService.isGeminiConfigured();

                if (isConfigured) {
                    try {
                        String raw = provider.getValue().apply(prompt);
                        String cleanJson = extractJson(raw);
                        JsonNode jsonNode = objectMapper.readTree(cleanJson);
                        
                        Map<String, Object> response = new HashMap<>();
                        response.put("analysis", jsonNode);
                        response.put("source", pName);
                        return ResponseEntity.ok(response);
                    } catch (Exception err) {
                        System.err.println("[analyzeSkillGap][" + pName + "] failed: " + err.getMessage());
                    }
                }
            }

            // Static fallback
            Map<String, Object> response = new HashMap<>();
            Map<String, Object> analysis = new HashMap<>();
            analysis.put("matchPercentage", 40);
            analysis.put("requiredSkills", List.of("System Design", "Cloud Architecture", "Advanced React", "Node.js", "CI/CD"));
            analysis.put("currentStrengths", List.of("Foundational knowledge", "Enthusiasm to learn"));
            analysis.put("missingSkills", List.of("Advanced system design", "Cloud deployment specific to role"));
            analysis.put("learningPath", List.of("Complete a specialized course", "Build a capstone project", "Mock interviews"));
            
            response.put("analysis", analysis);
            response.put("source", "fallback");
            return ResponseEntity.ok(response);

        } catch (Exception e) {
            e.printStackTrace();
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Map.of("error", "Failed to analyze skill gap"));
        }
    }

    @PostMapping("/match-jobs")
    public ResponseEntity<?> matchJobs(@RequestBody Map<String, String> request) {
        try {
            String skills = request.get("skills");
            if (skills == null) {
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Map.of("error", "skills are required"));
            }

            String prompt = String.format(
                    "You are an expert career advisor. Based on the user's skills: \"%s\", suggest the top 3 best-fitting job roles for them.\n\n" +
                    "Return the analysis as valid JSON exactly matching this structure:\n" +
                    "{\n" +
                    "  \"suggestedRoles\": [\n" +
                    "    {\n" +
                    "      \"roleTitle\": \"role name\",\n" +
                    "      \"matchPercentage\": 90,\n" +
                    "      \"reason\": \"short explanation of why this fits\",\n" +
                    "      \"keySkillsUtilized\": [\"skill 1\", \"skill 2\"]\n" +
                    "    }\n" +
                    "  ]\n" +
                    "}",
                    skills
            );

            // Prefer Groq, fallback to Gemini
            List<Map.Entry<String, java.util.function.Function<String, String>>> providers = List.of(
                    Map.entry("groq", (p) -> aiService.callGroq(p, new ArrayList<>(), "You are a strict JSON-only advisor.")),
                    Map.entry("gemini", (p) -> aiService.callGemini(p, new ArrayList<>(), "You are a strict JSON-only advisor."))
            );

            for (Map.Entry<String, java.util.function.Function<String, String>> provider : providers) {
                String pName = provider.getKey();
                boolean isConfigured = false;
                if ("groq".equals(pName)) isConfigured = aiService.isGroqConfigured();
                else if ("gemini".equals(pName)) isConfigured = aiService.isGeminiConfigured();

                if (isConfigured) {
                    try {
                        String raw = provider.getValue().apply(prompt);
                        String cleanJson = extractJson(raw);
                        JsonNode jsonNode = objectMapper.readTree(cleanJson);
                        
                        Map<String, Object> response = new HashMap<>();
                        response.put("matchResult", jsonNode);
                        response.put("source", pName);
                        return ResponseEntity.ok(response);
                    } catch (Exception err) {
                        System.err.println("[matchJobs][" + pName + "] failed: " + err.getMessage());
                    }
                }
            }

            // Static fallback
            Map<String, Object> response = new HashMap<>();
            Map<String, Object> matchResult = new HashMap<>();
            List<Map<String, Object>> suggestedRoles = new ArrayList<>();
            
            Map<String, Object> role1 = new HashMap<>();
            role1.put("roleTitle", "Full Stack Developer");
            role1.put("matchPercentage", 85);
            role1.put("reason", "Matches your understanding of both frontend and backend concepts.");
            role1.put("keySkillsUtilized", List.of("JavaScript", "React", "Node.js"));
            suggestedRoles.add(role1);

            Map<String, Object> role2 = new HashMap<>();
            role2.put("roleTitle", "Frontend Engineer");
            role2.put("matchPercentage", 75);
            role2.put("reason", "Great fit for your UI development skills.");
            role2.put("keySkillsUtilized", List.of("HTML", "CSS", "React"));
            suggestedRoles.add(role2);

            matchResult.put("suggestedRoles", suggestedRoles);
            response.put("matchResult", matchResult);
            response.put("source", "fallback");
            return ResponseEntity.ok(response);

        } catch (Exception e) {
            e.printStackTrace();
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Map.of("error", "Failed to suggest jobs"));
        }
    }

    private Map<String, Object> getStaticRoadmap(String companyName, String companyType) {
        Map<String, Object> roadmap = new HashMap<>();
        roadmap.put("title", "Roadmap to " + companyName);
        
        List<Map<String, Object>> phases = new ArrayList<>();
        
        phases.add(Map.of(
                "name", "📚 Phase 1: Foundations",
                "duration", "4-6 weeks",
                "steps", List.of(
                        "Master DSA fundamentals — arrays, strings, linked lists, trees, graphs",
                        "Learn Git, Linux basics, and command-line proficiency",
                        "Pick a primary language (Java/Python/C++) and master it"
                )
        ));

        phases.add(Map.of(
                "name", "⚙️ Phase 2: Core Skills",
                "duration", "6-8 weeks",
                "steps", List.of(
                        "Study the core tech stack used at " + companyName,
                        "Learn System Design basics — load balancing, caching, databases",
                        "Build proficiency in frameworks relevant to the role (React, Spring Boot, etc.)"
                )
        ));

        phases.add(Map.of(
                "name", "🛠️ Phase 3: Projects & Portfolio",
                "duration", "4-6 weeks",
                "steps", List.of(
                        "Build 2-3 real-world projects showcasing your skills",
                        "Deploy projects and create a polished GitHub profile",
                        "Write clear README files and document your work"
                )
        ));

        phases.add(Map.of(
                "name", "🎯 Phase 4: Interview Prep",
                "duration", "4-6 weeks",
                "steps", List.of(
                        "Solve 150+ LeetCode problems (Easy → Medium → Hard)",
                        "Practice system design interviews with mock sessions",
                        "Research " + companyName + "'s interview format and past questions"
                )
        ));

        phases.add(Map.of(
                "name", "🚀 Phase 5: Apply & Network",
                "duration", "2-4 weeks",
                "steps", List.of(
                        "Apply through " + companyName + "'s careers portal and LinkedIn",
                        "Seek employee referrals — they 10x your chances",
                        "Tailor your resume to match " + companyType + " company keywords"
                )
        ));

        roadmap.put("phases", phases);
        roadmap.put("tips", List.of(
                companyName + " values problem-solving and clean code — practice explaining your thought process",
                "Consistency beats intensity — study daily rather than cramming",
                "Join tech communities and attend hackathons for visibility"
        ));

        return roadmap;
    }
}
