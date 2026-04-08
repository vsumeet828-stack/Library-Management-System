package com.library.controller.api;

import com.google.gson.Gson;
import com.google.gson.JsonArray;
import com.google.gson.JsonObject;
import com.google.gson.JsonParser;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.io.InputStream;
import java.io.OutputStream;
import java.io.OutputStreamWriter;
import java.net.HttpURLConnection;
import java.net.URL;
import java.nio.charset.StandardCharsets;
import java.util.HashMap;
import java.util.Map;
import java.util.Properties;
import java.util.logging.Level;
import java.util.logging.Logger;

/**
 * AutoFillServlet – fetches book metadata from the Google Gemini API.
 * API key must be set in src/main/resources/app.properties as gemini.api.key=YOUR_KEY
 */
public class AutoFillServlet extends HttpServlet {

    private static final Logger LOG = Logger.getLogger(AutoFillServlet.class.getName());
    private static final String GEMINI_URL =
            "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=";

    private final Gson gson = new Gson();
    private String apiKey;

    @Override
    public void init() throws ServletException {
        try (InputStream is = getClass().getClassLoader().getResourceAsStream("app.properties")) {
            if (is != null) {
                Properties props = new Properties();
                props.load(is);
                apiKey = props.getProperty("gemini.api.key", "").trim();
            }
        } catch (IOException e) {
            LOG.warning("Could not load app.properties: " + e.getMessage());
        }
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String isbn  = nullSafe(req.getParameter("isbn"));
        String title = nullSafe(req.getParameter("title"));

        resp.setContentType("application/json");
        resp.setCharacterEncoding("UTF-8");

        // ── Fall back to mock if no API key ───────────────────────────────
        if (apiKey == null || apiKey.isEmpty()) {
            resp.getWriter().write(gson.toJson(mockData(isbn, title)));
            return;
        }

        // ── Build Gemini prompt ───────────────────────────────────────────
        String query = isbn.isEmpty() ? title : "ISBN " + isbn;
        String prompt = "You are a library database assistant. Given the book identifier \"" + query + "\", "
                + "return ONLY a JSON object with these exact keys: "
                + "title, author, category (one of: Technology, Science, Fiction, History, Mathematics, Arts, Literature, Medicine, Law, Engineering, Business, Other), "
                + "publisher, publishedYear (4-digit), description (2-3 sentences). "
                + "Ensure the JSON is valid and contains no markdown or code fences.";

        try {
            Map<String, String> result = callGemini(prompt);
            resp.getWriter().write(gson.toJson(result));
        } catch (Exception e) {
            LOG.log(Level.WARNING, "Gemini API call failed, using mock", e);
            resp.getWriter().write(gson.toJson(mockData(isbn, title)));
        }
    }

    private Map<String, String> callGemini(String prompt) throws IOException {
        URL url = new URL(GEMINI_URL + apiKey);
        HttpURLConnection conn = (HttpURLConnection) url.openConnection();
        conn.setRequestMethod("POST");
        conn.setRequestProperty("Content-Type", "application/json");
        conn.setDoOutput(true);
        conn.setConnectTimeout(8000);
        conn.setReadTimeout(15000);

        // Build request body
        JsonObject part    = new JsonObject(); part.addProperty("text", prompt);
        JsonArray  parts   = new JsonArray();  parts.add(part);
        JsonObject content = new JsonObject(); content.add("parts", parts);
        JsonArray  contents= new JsonArray();  contents.add(content);
        JsonObject body    = new JsonObject(); body.add("contents", contents);

        try (OutputStream os = conn.getOutputStream();
             OutputStreamWriter writer = new OutputStreamWriter(os, StandardCharsets.UTF_8)) {
            writer.write(gson.toJson(body));
        }

        int status = conn.getResponseCode();
        InputStream is = (status < 400) ? conn.getInputStream() : conn.getErrorStream();
        String raw = new String(is.readAllBytes(), StandardCharsets.UTF_8);
        conn.disconnect();

        if (status >= 400) throw new IOException("Gemini API returned " + status + ": " + raw);

        // Parse Gemini response
        JsonObject geminiResp = JsonParser.parseString(raw).getAsJsonObject();
        String text = geminiResp
                .getAsJsonArray("candidates").get(0).getAsJsonObject()
                .getAsJsonObject("content")
                .getAsJsonArray("parts").get(0).getAsJsonObject()
                .get("text").getAsString().trim();

        // Strip potential markdown fences
        text = text.replaceAll("(?s)```json\\s*", "").replaceAll("(?s)```\\s*", "").trim();

        Map<String, String> result = new HashMap<>();
        JsonObject parsed = JsonParser.parseString(text).getAsJsonObject();
        for (String key : new String[]{"title","author","category","publisher","publishedYear","description"}) {
            result.put(key, parsed.has(key) ? parsed.get(key).getAsString() : "");
        }
        return result;
    }

    private Map<String, String> mockData(String isbn, String title) {
        Map<String, String> data = new HashMap<>();
        if (!isbn.isEmpty()) {
            data.put("title",       "Book with ISBN " + isbn);
            data.put("author",      "Unknown Author");
            data.put("category",    "Technology");
            data.put("publisher",   "Standard Publishing");
            data.put("publishedYear","2024");
            data.put("description", "Auto-generated metadata for ISBN " + isbn
                    + ". Add your Gemini API key to app.properties to get real data.");
        } else {
            data.put("title",       title.isEmpty() ? "Library Book" : title);
            data.put("author",      "Unknown Author");
            data.put("category",    "Fiction");
            data.put("publisher",   "Standard Press");
            data.put("publishedYear","2024");
            data.put("description", "Auto-generated metadata for \"" + title
                    + "\". Add your Gemini API key to app.properties to get real data.");
        }
        return data;
    }

    private static String nullSafe(String s) { return s == null ? "" : s.trim(); }
}
