package com.careermind.service;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.databind.node.ArrayNode;
import com.fasterxml.jackson.databind.node.ObjectNode;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.time.Duration;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;

@Service
public class AIService {

    @Value("${gemini.api.key:}")
    private String geminiKey;

    @Value("${groq.api.key:}")
    private String groqKey;

    @Value("${openai.api.key:}")
    private String openaiKey;

    @Value("${deepseek.api.key:}")
    private String deepseekKey;

    private final HttpClient httpClient = HttpClient.newBuilder()
            .connectTimeout(Duration.ofSeconds(10))
            .build();

    private final ObjectMapper objectMapper = new ObjectMapper();

    private static final String SYSTEM_PROMPT = 
            "You are CareerMind AI, an expert career advisor for engineering students.\n" +
            "You help with:\n" +
            "- Mock technical interviews (DSA, System Design, Web Dev, ML)\n" +
            "- Resume and portfolio review\n" +
            "- Career roadmaps and skill-gap analysis\n" +
            "- Job search strategies and internship tips\n" +
            "- Soft skills and interview confidence\n\n" +
            "Rules:\n" +
            "- Keep responses concise and structured with bullet points or numbered lists when appropriate\n" +
            "- Be encouraging, professional, and specific\n" +
            "- If asked for a mock interview, start directly with a question\n" +
            "- Use emojis sparingly for warmth";

    public boolean isGeminiConfigured() {
        return geminiKey != null && !geminiKey.trim().isEmpty() && !geminiKey.contains("your-");
    }

    public boolean isGroqConfigured() {
        return groqKey != null && !groqKey.trim().isEmpty() && !groqKey.contains("your-");
    }

    public boolean isOpenAIConfigured() {
        return openaiKey != null && !openaiKey.trim().isEmpty() && !openaiKey.contains("your-");
    }

    public boolean isDeepSeekConfigured() {
        return deepseekKey != null && !deepseekKey.trim().isEmpty() && !deepseekKey.contains("your-");
    }

    // ─── Groq API Call ────────────────────────────────────────────────────────
    public String callGroq(String message, List<Map<String, String>> history, String promptSystem) {
        if (!isGroqConfigured()) {
            throw new IllegalStateException("Groq API key not configured");
        }

        try {
            ObjectNode requestBody = objectMapper.createObjectNode();
            requestBody.put("model", "llama-3.3-70b-versatile");
            requestBody.put("temperature", 0.7);
            requestBody.put("max_tokens", 1024);

            ArrayNode messages = objectMapper.createArrayNode();
            messages.add(objectMapper.createObjectNode().put("role", "system").put("content", promptSystem));
            
            if (history != null) {
                for (Map<String, String> entry : history) {
                    String role = entry.get("role");
                    if ("assistant".equals(role)) {
                        role = "assistant";
                    } else if ("model".equals(role)) {
                        role = "assistant";
                    } else {
                        role = "user";
                    }
                    messages.add(objectMapper.createObjectNode()
                            .put("role", role)
                            .put("content", entry.get("content")));
                }
            }
            messages.add(objectMapper.createObjectNode().put("role", "user").put("content", message));
            requestBody.set("messages", messages);

            String requestBodyStr = objectMapper.writeValueAsString(requestBody);

            HttpRequest request = HttpRequest.newBuilder()
                    .uri(URI.create("https://api.groq.com/openai/v1/chat/completions"))
                    .header("Authorization", "Bearer " + groqKey)
                    .header("Content-Type", "application/json")
                    .POST(HttpRequest.BodyPublishers.ofString(requestBodyStr))
                    .timeout(Duration.ofSeconds(20))
                    .build();

            HttpResponse<String> response = httpClient.send(request, HttpResponse.BodyHandlers.ofString());
            if (response.statusCode() == 200) {
                JsonNode root = objectMapper.readTree(response.body());
                return root.path("choices").get(0).path("message").path("content").asText().trim();
            } else {
                throw new RuntimeException("Groq API error: status " + response.statusCode() + " - " + response.body());
            }
        } catch (Exception e) {
            throw new RuntimeException("Groq call failed", e);
        }
    }

    // ─── Gemini API Call ────────────────────────────────────────────────────────
    public String callGemini(String message, List<Map<String, String>> history, String promptSystem) {
        if (!isGeminiConfigured()) {
            throw new IllegalStateException("Gemini API key not configured");
        }

        try {
            ObjectNode requestBody = objectMapper.createObjectNode();
            ArrayNode contents = objectMapper.createArrayNode();

            // Set up prompt system and first user message
            String firstText = promptSystem + "\n\nUser: ";
            if (history != null && !history.isEmpty()) {
                firstText += history.get(0).get("content");
            } else {
                firstText += message;
            }

            ObjectNode firstUserNode = objectMapper.createObjectNode();
            firstUserNode.put("role", "user");
            ArrayNode firstUserParts = objectMapper.createArrayNode();
            firstUserParts.add(objectMapper.createObjectNode().put("text", firstText));
            firstUserNode.set("parts", firstUserParts);
            contents.add(firstUserNode);

            ObjectNode firstModelNode = objectMapper.createObjectNode();
            firstModelNode.put("role", "model");
            ArrayNode firstModelParts = objectMapper.createArrayNode();
            firstModelParts.add(objectMapper.createObjectNode().put("text", "Understood! I am CareerMind AI, ready to help."));
            firstModelNode.set("parts", firstModelParts);
            contents.add(firstModelNode);

            if (history != null && history.size() > 1) {
                for (int i = 1; i < history.size(); i++) {
                    Map<String, String> entry = history.get(i);
                    String role = entry.get("role");
                    if ("assistant".equals(role) || "model".equals(role)) {
                        role = "model";
                    } else {
                        role = "user";
                    }
                    ObjectNode node = objectMapper.createObjectNode();
                    node.put("role", role);
                    ArrayNode parts = objectMapper.createArrayNode();
                    parts.add(objectMapper.createObjectNode().put("text", entry.get("content")));
                    node.set("parts", parts);
                    contents.add(node);
                }
            }

            // If history was not empty, append current user message
            if (history != null && !history.isEmpty()) {
                ObjectNode node = objectMapper.createObjectNode();
                node.put("role", "user");
                ArrayNode parts = objectMapper.createArrayNode();
                parts.add(objectMapper.createObjectNode().put("text", message));
                node.set("parts", parts);
                contents.add(node);
            }

            requestBody.set("contents", contents);
            String requestBodyStr = objectMapper.writeValueAsString(requestBody);

            HttpRequest request = HttpRequest.newBuilder()
                    .uri(URI.create("https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent?key=" + geminiKey))
                    .header("Content-Type", "application/json")
                    .POST(HttpRequest.BodyPublishers.ofString(requestBodyStr))
                    .timeout(Duration.ofSeconds(15))
                    .build();

            HttpResponse<String> response = httpClient.send(request, HttpResponse.BodyHandlers.ofString());
            if (response.statusCode() == 200) {
                JsonNode root = objectMapper.readTree(response.body());
                return root.path("candidates").get(0).path("content").path("parts").get(0).path("text").asText().trim();
            } else {
                throw new RuntimeException("Gemini API error: status " + response.statusCode() + " - " + response.body());
            }
        } catch (Exception e) {
            throw new RuntimeException("Gemini call failed", e);
        }
    }

    // ─── OpenAI API Call ────────────────────────────────────────────────────────
    public String callOpenAI(String message, List<Map<String, String>> history, String promptSystem) {
        if (!isOpenAIConfigured()) {
            throw new IllegalStateException("OpenAI API key not configured");
        }

        try {
            ObjectNode requestBody = objectMapper.createObjectNode();
            requestBody.put("model", "gpt-3.5-turbo");
            requestBody.put("temperature", 0.75);
            requestBody.put("max_tokens", 600);

            ArrayNode messages = objectMapper.createArrayNode();
            messages.add(objectMapper.createObjectNode().put("role", "system").put("content", promptSystem));

            if (history != null) {
                for (Map<String, String> entry : history) {
                    String role = entry.get("role");
                    if ("assistant".equals(role) || "model".equals(role)) {
                        role = "assistant";
                    } else {
                        role = "user";
                    }
                    messages.add(objectMapper.createObjectNode()
                            .put("role", role)
                            .put("content", entry.get("content")));
                }
            }
            messages.add(objectMapper.createObjectNode().put("role", "user").put("content", message));
            requestBody.set("messages", messages);

            String requestBodyStr = objectMapper.writeValueAsString(requestBody);

            HttpRequest request = HttpRequest.newBuilder()
                    .uri(URI.create("https://api.openai.com/v1/chat/completions"))
                    .header("Authorization", "Bearer " + openaiKey)
                    .header("Content-Type", "application/json")
                    .POST(HttpRequest.BodyPublishers.ofString(requestBodyStr))
                    .timeout(Duration.ofSeconds(20))
                    .build();

            HttpResponse<String> response = httpClient.send(request, HttpResponse.BodyHandlers.ofString());
            if (response.statusCode() == 200) {
                JsonNode root = objectMapper.readTree(response.body());
                return root.path("choices").get(0).path("message").path("content").asText().trim();
            } else {
                throw new RuntimeException("OpenAI API error: status " + response.statusCode() + " - " + response.body());
            }
        } catch (Exception e) {
            throw new RuntimeException("OpenAI call failed", e);
        }
    }

    // ─── DeepSeek API Call ────────────────────────────────────────────────────────
    public String callDeepSeek(String message, List<Map<String, String>> history, String promptSystem) {
        if (!isDeepSeekConfigured()) {
            throw new IllegalStateException("DeepSeek API key not configured");
        }

        try {
            ObjectNode requestBody = objectMapper.createObjectNode();
            requestBody.put("model", "deepseek-chat");
            requestBody.put("temperature", 0.75);
            requestBody.put("max_tokens", 600);

            ArrayNode messages = objectMapper.createArrayNode();
            messages.add(objectMapper.createObjectNode().put("role", "system").put("content", promptSystem));

            if (history != null) {
                for (Map<String, String> entry : history) {
                    String role = entry.get("role");
                    if ("assistant".equals(role) || "model".equals(role)) {
                        role = "assistant";
                    } else {
                        role = "user";
                    }
                    messages.add(objectMapper.createObjectNode()
                            .put("role", role)
                            .put("content", entry.get("content")));
                }
            }
            messages.add(objectMapper.createObjectNode().put("role", "user").put("content", message));
            requestBody.set("messages", messages);

            String requestBodyStr = objectMapper.writeValueAsString(requestBody);

            HttpRequest request = HttpRequest.newBuilder()
                    .uri(URI.create("https://api.deepseek.com/chat/completions"))
                    .header("Authorization", "Bearer " + deepseekKey)
                    .header("Content-Type", "application/json")
                    .POST(HttpRequest.BodyPublishers.ofString(requestBodyStr))
                    .timeout(Duration.ofSeconds(20))
                    .build();

            HttpResponse<String> response = httpClient.send(request, HttpResponse.BodyHandlers.ofString());
            if (response.statusCode() == 200) {
                JsonNode root = objectMapper.readTree(response.body());
                return root.path("choices").get(0).path("message").path("content").asText().trim();
            } else {
                throw new RuntimeException("DeepSeek API error: status " + response.statusCode() + " - " + response.body());
            }
        } catch (Exception e) {
            throw new RuntimeException("DeepSeek call failed", e);
        }
    }

    // ─── Main Chat Wrapper ────────────────────────────────────────────────────────
    public Map<String, String> chat(String message, List<Map<String, String>> history, String provider) {
        List<String> providerOrder = new ArrayList<>();
        if ("auto".equalsIgnoreCase(provider) || provider == null) {
            providerOrder.addAll(List.of("groq", "gemini", "openai", "deepseek"));
        } else {
            providerOrder.add(provider.toLowerCase());
            for (String p : List.of("groq", "gemini", "openai", "deepseek")) {
                if (!p.equalsIgnoreCase(provider)) {
                    providerOrder.add(p);
                }
            }
        }

        for (String p : providerOrder) {
            try {
                String reply = null;
                if ("groq".equals(p) && isGroqConfigured()) {
                    reply = callGroq(message, history, SYSTEM_PROMPT);
                } else if ("gemini".equals(p) && isGeminiConfigured()) {
                    reply = callGemini(message, history, SYSTEM_PROMPT);
                } else if ("openai".equals(p) && isOpenAIConfigured()) {
                    reply = callOpenAI(message, history, SYSTEM_PROMPT);
                } else if ("deepseek".equals(p) && isDeepSeekConfigured()) {
                    reply = callDeepSeek(message, history, SYSTEM_PROMPT);
                }

                if (reply != null) {
                    return Map.of("reply", reply, "source", p);
                }
            } catch (Exception e) {
                System.err.println("[" + p + "] failed: " + e.getMessage());
            }
        }

        // All configured APIs failed or none are configured -> Fallback to Smart Advisor
        return Map.of("reply", getFallbackResponse(message), "source", "fallback");
    }

    // ─── Fallback Helper ─────────────────────────────────────────────────────────
    public String getFallbackResponse(String message) {
        String msg = message.toLowerCase();
        if (msg.contains("interview") || msg.contains("mock")) {
            return "🎯 Let's do a mock interview! Here's your first question:\n\n" +
                    "**Q: Explain the difference between a stack and a queue. When would you use each?**\n\n" +
                    "Take your time and walk me through your answer!";
        }
        if (msg.contains("resume") || msg.contains("cv")) {
            return "📄 Great question! Key resume tips:\n\n" +
                    "1. **Lead with impact** — use action verbs + numbers (e.g., 'Reduced load time by 40%')\n" +
                    "2. **Tailor for ATS** — include keywords from the job description\n" +
                    "3. **Keep it 1 page** for students/freshers\n" +
                    "4. **Top sections**: Skills → Projects → Experience → Education\n\n" +
                    "Would you like me to review a specific section?";
        }
        if (msg.contains("roadmap") || msg.contains("learn") || msg.contains("skill")) {
            return "🗺️ Recommended roadmap for software engineers:\n\n" +
                    "**Phase 1 (Foundations):** DSA, Git, Linux basics\n" +
                    "**Phase 2 (Core):** Choose a stack (Web/ML/Cloud)\n" +
                    "**Phase 3 (Projects):** Build 2-3 strong portfolio projects\n" +
                    "**Phase 4 (Job Prep):** LeetCode + Mock interviews + Networking\n\n" +
                    "Which phase are you currently at?";
        }
        if (msg.contains("internship") || msg.contains("job")) {
            return "💼 Internship hunting tips:\n\n" +
                    "1. Apply **early** — most top companies open 4-6 months in advance\n" +
                    "2. Use **LinkedIn, Internshala, Unstop, AngelList**\n" +
                    "3. Cold email — 30% of opportunities come from direct outreach\n" +
                    "4. Build a strong **GitHub profile** with pinned projects\n" +
                    "5. Get referrals — they 10x your chances!\n\n" +
                    "What type of role are you targeting?";
        }
        if (msg.contains("hello") || msg.contains("hi") || msg.contains("hey")) {
            return "👋 Hello! I'm CareerMind AI, your personal career advisor.\n\n" +
                    "I can help you with:\n" +
                    "• 🎯 Mock technical interviews\n" +
                    "• 📄 Resume review and tips\n" +
                    "• 🗺️ Career roadmaps\n" +
                    "• 💼 Internship & job search strategy\n\n" +
                    "What would you like to work on today?";
        }
        return "I'm here to help with your career journey! Ask me about:\n\n" +
                "• Mock interviews (DSA, System Design)\n" +
                "• Resume tips\n" +
                "• Career roadmaps\n" +
                "• Internship strategies\n\n" +
                "What's on your mind?";
    }
}
