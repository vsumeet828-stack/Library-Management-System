package com.library.controller.student;

import com.google.gson.Gson;
import com.google.gson.JsonArray;
import com.google.gson.JsonObject;
import com.google.gson.JsonParser;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.io.InputStream;
import java.io.OutputStream;
import java.io.OutputStreamWriter;
import java.net.HttpURLConnection;
import java.net.URL;
import java.nio.charset.StandardCharsets;
import java.util.Properties;
import java.util.logging.Level;
import java.util.logging.Logger;

@WebServlet("/student/ai-chat")
public class AIChatbotServlet extends HttpServlet {

    private static final Logger LOG = Logger.getLogger(AIChatbotServlet.class.getName());
    private static final String GEMINI_URL = "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=";
    private static final String GROQ_URL = "https://api.groq.com/openai/v1/chat/completions";

    private final Gson gson = new Gson();
    private String geminiKey;
    private String groqKey;

    @Override
    public void init() throws ServletException {
        try (InputStream is = getClass().getClassLoader().getResourceAsStream("app.properties")) {
            if (is != null) {
                Properties props = new Properties();
                props.load(is);
                geminiKey = props.getProperty("gemini.api.key", "").trim();
                groqKey = props.getProperty("groq.api.key", "").trim();
                LOG.info("AI Chatbot init — Gemini key present: " + !geminiKey.isEmpty() + ", Groq key present: " + !groqKey.isEmpty());
            } else {
                LOG.warning("app.properties not found on classpath!");
            }
        } catch (IOException e) {
            LOG.warning("Could not load app.properties: " + e.getMessage());
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("loggedInUser") == null) {
            resp.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
            resp.getWriter().write("Unauthorized");
            return;
        }

        String userMessage = req.getParameter("message");
        if (userMessage == null || userMessage.trim().isEmpty()) {
            resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            return;
        }

        resp.setContentType("text/plain");
        resp.setCharacterEncoding("UTF-8");

        boolean hasGemini = geminiKey != null && !geminiKey.isEmpty();
        boolean hasGroq = groqKey != null && !groqKey.isEmpty();

        if (!hasGemini && !hasGroq) {
            resp.getWriter().write("AI integration is not configured. Please add your API key to <b>app.properties</b>.<br/><br/>" +
                    "Option 1: Get a free <b>Gemini</b> key at <a href='https://aistudio.google.com/app/apikey' target='_blank'>aistudio.google.com</a> and set <code>gemini.api.key</code><br/>" +
                    "Option 2: Get a free <b>Groq</b> key at <a href='https://console.groq.com/keys' target='_blank'>console.groq.com</a> and set <code>groq.api.key</code>");
            return;
        }

        String systemPrompt = "You are a helpful and very concise AI Librarian for a University Library. " +
                "A student says: '" + userMessage + "'. " +
                "Please respond in 2-3 short sentences. Recommend genres or general book ideas if asked. " +
                "Keep formatting simple (no markdown lists, just plain text with optional **bolding**).";

        try {
            String aiResponse;
            // Use Groq as primary (30 req/min free tier vs Gemini's 20 req/day)
            if (hasGroq) {
                aiResponse = callGroq(systemPrompt);
            } else {
                aiResponse = callGemini(systemPrompt);
            }
            resp.getWriter().write(aiResponse.replace("\n", "<br/>"));

        } catch (Exception e) {
            LOG.log(Level.WARNING, "Primary AI call failed: " + e.getMessage(), e);

            // Try fallback to the other API
            if (hasGroq && hasGemini) {
                try {
                    String fallback = callGemini(systemPrompt);
                    resp.getWriter().write(fallback.replace("\n", "<br/>"));
                    return;
                } catch (Exception e2) {
                    LOG.log(Level.WARNING, "Fallback Gemini also failed: " + e2.getMessage(), e2);
                    resp.getWriter().write("Both AI services failed. Primary: " + e.getMessage() + " | Fallback: " + e2.getMessage());
                    return;
                }
            } else if (!hasGroq && hasGemini) {
                // Already tried Gemini only, no fallback
            }

            resp.getWriter().write("AI Error: " + e.getMessage());
        }
    }

    /** Call Google Gemini API (free tier) */
    private String callGemini(String prompt) throws IOException {
        URL url = new URL(GEMINI_URL + geminiKey);
        HttpURLConnection conn = (HttpURLConnection) url.openConnection();
        conn.setRequestMethod("POST");
        conn.setRequestProperty("Content-Type", "application/json");
        conn.setDoOutput(true);
        conn.setConnectTimeout(10000);
        conn.setReadTimeout(20000);

        JsonObject part = new JsonObject();
        part.addProperty("text", prompt);
        JsonArray parts = new JsonArray();
        parts.add(part);
        JsonObject content = new JsonObject();
        content.add("parts", parts);
        JsonArray contents = new JsonArray();
        contents.add(content);
        JsonObject body = new JsonObject();
        body.add("contents", contents);

        try (OutputStream os = conn.getOutputStream();
             OutputStreamWriter writer = new OutputStreamWriter(os, StandardCharsets.UTF_8)) {
            writer.write(gson.toJson(body));
        }

        int status = conn.getResponseCode();
        InputStream is = (status < 400) ? conn.getInputStream() : conn.getErrorStream();
        String raw = new String(is.readAllBytes(), StandardCharsets.UTF_8);
        conn.disconnect();

        if (status >= 400) {
            throw new IOException("Gemini API returned " + status + ": " + raw);
        }

        JsonObject geminiResp = JsonParser.parseString(raw).getAsJsonObject();
        JsonArray parts2 = geminiResp
                .getAsJsonArray("candidates").get(0).getAsJsonObject()
                .getAsJsonObject("content")
                .getAsJsonArray("parts");

        // gemini-2.5-flash is a thinking model — it may return a "thought" part first,
        // then the actual text part. We need to find the part that has a "text" field.
        String result = "";
        for (int i = parts2.size() - 1; i >= 0; i--) {
            JsonObject p = parts2.get(i).getAsJsonObject();
            if (p.has("text") && !p.has("thought")) {
                result = p.get("text").getAsString().trim();
                break;
            }
        }
        if (result.isEmpty() && parts2.size() > 0) {
            // Fallback: just grab the last part's text
            JsonObject last = parts2.get(parts2.size() - 1).getAsJsonObject();
            if (last.has("text")) {
                result = last.get("text").getAsString().trim();
            }
        }
        return result;
    }

    /** Call Groq API (free tier, OpenAI-compatible) */
    private String callGroq(String prompt) throws IOException {
        URL url = new URL(GROQ_URL);
        HttpURLConnection conn = (HttpURLConnection) url.openConnection();
        conn.setRequestMethod("POST");
        conn.setRequestProperty("Content-Type", "application/json");
        conn.setRequestProperty("Authorization", "Bearer " + groqKey);
        conn.setDoOutput(true);
        conn.setConnectTimeout(10000);
        conn.setReadTimeout(20000);

        JsonObject userMsg = new JsonObject();
        userMsg.addProperty("role", "user");
        userMsg.addProperty("content", prompt);

        JsonArray messages = new JsonArray();
        messages.add(userMsg);

        JsonObject body = new JsonObject();
        body.addProperty("model", "llama-3.3-70b-versatile");
        body.add("messages", messages);

        try (OutputStream os = conn.getOutputStream();
             OutputStreamWriter writer = new OutputStreamWriter(os, StandardCharsets.UTF_8)) {
            writer.write(gson.toJson(body));
        }

        int status = conn.getResponseCode();
        InputStream is = (status < 400) ? conn.getInputStream() : conn.getErrorStream();
        String raw = new String(is.readAllBytes(), StandardCharsets.UTF_8);
        conn.disconnect();

        if (status >= 400) {
            throw new IOException("Groq API returned " + status + ": " + raw);
        }

        JsonObject gptResp = JsonParser.parseString(raw).getAsJsonObject();
        return gptResp
                .getAsJsonArray("choices").get(0).getAsJsonObject()
                .getAsJsonObject("message")
                .get("content").getAsString().trim();
    }

    private String escapeHtml(String s) {
        if (s == null) return "";
        return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;");
    }
}
