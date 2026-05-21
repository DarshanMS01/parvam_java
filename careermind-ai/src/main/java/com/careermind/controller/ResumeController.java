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
@RequestMapping("/api/resume")
public class ResumeController {

    @Autowired
    private AIService aiService;

    private final ObjectMapper objectMapper = new ObjectMapper();

    private String extractJson(String text) {
        Pattern pattern = Pattern.compile("\\{[\\s\\S]*\\}");
        Matcher matcher = pattern.matcher(text);
        if (matcher.find()) {
            return matcher.group(0);
        }
        return text;
    }

    @PostMapping("/enhance")
    public ResponseEntity<?> enhanceText(@RequestBody Map<String, Object> request) {
        try {
            String type = (String) request.get("type");
            String text = (String) request.get("text");
            Map<String, String> additionalData = (Map<String, String>) request.get("additionalData");

            if (type == null || text == null || text.trim().isEmpty()) {
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Map.of("error", "type and text are required"));
            }

            String prompt = "";
            if ("summary".equals(type)) {
                String role = additionalData != null ? additionalData.getOrDefault("role", "Software Engineer") : "Software Engineer";
                prompt = String.format("Write a professional resume summary based on this data: %s. Role: %s. Keep it concise, professional, and impactful (max 3 sentences).", text, role);
            } else if ("project".equals(type)) {
                prompt = String.format("Improve this project description into 3 professional, impact-driven resume bullet points: %s. Use strong action verbs. Format as a bulleted list.", text);
            } else if ("skills".equals(type)) {
                prompt = String.format("Based on the role \"%s\", suggest 10 relevant technical and soft skills as a comma-separated list.", text);
            } else {
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Map.of("msg", "Invalid enhancement type"));
            }

            String enhancedText = null;
            if (aiService.isGroqConfigured()) {
                try {
                    String systemPrompt = "You are an expert resume writer and career coach. Return ONLY the enhanced text. Do not include introductory or concluding remarks. Format cleanly. For summaries, keep it under 3 sentences. For projects, return 3 punchy bullet points.";
                    enhancedText = aiService.callGroq(prompt, new ArrayList<>(), systemPrompt);
                } catch (Exception e) {
                    System.err.println("[enhance][groq] failed: " + e.getMessage());
                }
            }

            // Fallback if AI fails or key is unconfigured
            if (enhancedText == null || enhancedText.trim().isEmpty()) {
                if ("summary".equals(type)) {
                    enhancedText = "Results-driven engineering student with hands-on experience in full-stack software development. Proven ability to build scalable backend systems, design relational databases, and integrate complex AI services. Quick learner eager to deliver high-impact technical solutions in collaborative teams.";
                } else if ("project".equals(type)) {
                    enhancedText = "• Designed and engineered a high-performance web platform featuring secure user authentication and interactive career dashboards.\n" +
                            "• Integrated advanced artificial intelligence microservices with fallback mechanisms, optimizing response times and availability.\n" +
                            "• Implemented relational schemas with proper Foreign Key constraints, maintaining high data integrity and consistency across all operations.";
                } else if ("skills".equals(type)) {
                    enhancedText = "Java, Spring Boot, Relational Databases, SQL, REST APIs, Git, Problem Solving, DSA, Team Collaboration, Agile Methodologies";
                }
            }

            return ResponseEntity.ok(Map.of("enhancedText", enhancedText));

        } catch (Exception e) {
            e.printStackTrace();
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Map.of("error", "Failed to enhance text using AI."));
        }
    }

    @PostMapping("/parse")
    public ResponseEntity<?> parseText(@RequestBody Map<String, String> request) {
        try {
            String rawText = request.get("rawText");
            String targetCompany = request.getOrDefault("targetCompany", "general");

            if (rawText == null || rawText.trim().isEmpty()) {
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Map.of("error", "rawText is required"));
            }

            String prompt = String.format(
                    "You are an expert AI Resume Builder. Parse the following user details and output a JSON object representing a resume tailored for a %s company.\n\n" +
                    "The JSON MUST EXACTLY match this structure:\n" +
                    "{\n" +
                    "  \"personal\": { \"fullName\": \"\", \"email\": \"\", \"phone\": \"\", \"location\": \"\", \"linkedin\": \"\", \"github\": \"\" },\n" +
                    "  \"summary\": \"Write a strong 3-sentence summary tailored for %s\",\n" +
                    "  \"education\": [{ \"id\": 1, \"degree\": \"\", \"college\": \"\", \"year\": \"\", \"cgpa\": \"\" }],\n" +
                    "  \"skills\": { \"technical\": \"\", \"soft\": \"\" },\n" +
                    "  \"experience\": [{ \"id\": 1, \"company\": \"\", \"role\": \"\", \"duration\": \"\", \"responsibilities\": \"3 punchy bullet points\" }],\n" +
                    "  \"projects\": [{ \"id\": 1, \"title\": \"\", \"description\": \"3 punchy bullet points\", \"technologies\": \"\", \"link\": \"\" }]\n" +
                    "}\n\n" +
                    "Raw User Details:\n" +
                    "%s\n\n" +
                    "Return ONLY valid JSON. No markdown, no intro/outro text. Make sure to generate strong summary and descriptions based on the input.",
                    targetCompany, targetCompany, rawText
            );

            JsonNode parsedData = null;
            if (aiService.isGroqConfigured()) {
                try {
                    String systemPrompt = "You are a strict JSON-only API. You must return only valid JSON matching the requested structure. Ensure the tone is highly professional and ATS-friendly.";
                    String raw = aiService.callGroq(prompt, new ArrayList<>(), systemPrompt);
                    String cleanJson = extractJson(raw);
                    parsedData = objectMapper.readTree(cleanJson);
                } catch (Exception e) {
                    System.err.println("[parse][groq] failed: " + e.getMessage());
                }
            }

            // Fallback if AI fails or key is unconfigured
            if (parsedData == null) {
                Map<String, Object> fallbackData = new HashMap<>();
                
                fallbackData.put("personal", Map.of(
                        "fullName", "Harsha Vardhan",
                        "email", "harsha@example.com",
                        "phone", "+91 9876543210",
                        "location", "Bangalore, India",
                        "linkedin", "linkedin.com/in/harsha",
                        "github", "github.com/harsha"
                ));

                fallbackData.put("summary", "Highly motivated software engineering candidate aiming to excel in product development roles at " + targetCompany + ". Experienced in core Java, database optimizations, and design patterns. Possesses strong problem-solving skills and a passion for technology.");

                List<Map<String, Object>> education = new ArrayList<>();
                education.add(Map.of(
                        "id", 1,
                        "degree", "Bachelor of Engineering in Computer Science",
                        "college", "VTU University",
                        "year", "2026",
                        "cgpa", "8.5/10"
                ));
                fallbackData.put("education", education);

                fallbackData.put("skills", Map.of(
                        "technical", "Java, SQL, HTML, CSS, Spring Boot, Git",
                        "soft", "Critical Thinking, Team Collaboration, Communication"
                ));

                List<Map<String, Object>> experience = new ArrayList<>();
                experience.add(Map.of(
                        "id", 1,
                        "company", "CareerMind Academy",
                        "role", "Software Development Intern",
                        "duration", "3 Months",
                        "responsibilities", "• Designed structured course roadmaps and career advisor microservices.\n" +
                                "• Handled schema migrations and foreign key configurations for sqlite datastores.\n" +
                                "• Authored technical guides and documentation on advanced algorithms and system architectures."
                ));
                fallbackData.put("experience", experience);

                List<Map<String, Object>> projects = new ArrayList<>();
                projects.add(Map.of(
                        "id", 1,
                        "title", "CareerMind AI Advisor Platform",
                        "description", "• Engineered a modern career roadmap planning and skill-gap assessment application.\n" +
                                "• Configured standard JWT credentials, security scopes, and local SQLite data layers.\n" +
                                "• Authored dynamic PDF generation modules to compile DSA study notes.",
                        "technologies", "Java, Spring Boot, SQLite",
                        "link", "github.com/harsha/careermind-ai"
                ));
                fallbackData.put("projects", projects);

                parsedData = objectMapper.valueToTree(fallbackData);
            }

            return ResponseEntity.ok(Map.of("parsedData", parsedData));

        } catch (Exception e) {
            e.printStackTrace();
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Map.of("error", "Failed to parse text using AI."));
        }
    }
}
