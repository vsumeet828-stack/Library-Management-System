package com.library.controller.api;
import com.google.gson.Gson;
import com.google.gson.JsonArray;
import com.google.gson.JsonObject;
import com.google.gson.JsonParser;
import com.library.dao.BookDAO;
import com.library.model.Book;
import com.library.model.User;
import com.library.utils.SessionUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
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
import java.util.ArrayList;
import java.util.List;
import java.util.Properties;
import java.util.stream.Collectors;
@WebServlet("/api/recommendations")
public class AIRecommendationServlet extends HttpServlet {
    private static final String GEMINI_URL = "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=";
    private final Gson gson = new Gson();
    private String apiKey;
    private final BookDAO bookDAO = new BookDAO();
    @Override
    public void init() throws ServletException {
        try (InputStream is = getClass().getClassLoader().getResourceAsStream("app.properties")) {
            if (is != null) {
                Properties props = new Properties();
                props.load(is);
                apiKey = props.getProperty("gemini.api.key", "").trim();
            }
        } catch (IOException e) {}
    }
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        resp.setContentType("application/json");
        resp.setCharacterEncoding("UTF-8");
        User user = SessionUtil.getLoggedInUser(req);
        if (user == null) {
            resp.getWriter().write("[]");
            return;
        }
        List<Book> sqlRecs = bookDAO.recommend(user.getId(), 4);
        if (apiKey == null || apiKey.isEmpty()) {
            if (sqlRecs.isEmpty()) sqlRecs = bookDAO.findAll(0, 4);
            resp.getWriter().write(gson.toJson(sqlRecs));
            return;
        }
        List<Book> allBooks = bookDAO.findAll().stream().filter(b -> b.getAvailableQty() > 0).collect(Collectors.toList());
        if(allBooks.isEmpty()) {
            resp.getWriter().write("[]");
            return;
        }
        StringBuilder catalogBuilder = new StringBuilder();
        for (Book b : allBooks) {
            catalogBuilder.append(String.format("ID:%d, Title:'%s', Category:'%s', Author:'%s'; ", b.getId(), b.getTitle(), b.getCategory(), b.getAuthor()));
        }
        String prompt = "You are an AI library assistant. Here is our available catalog: [" + catalogBuilder.toString() + "]. "
                + "A university student is looking for 4 great books to read. Select the 4 most compelling and highly-rated diverse books from this precise list. "
                + "Return ONLY a valid JSON array of the 4 integer IDs you chose. Example: [1, 4, 7, 2]. "
                + "Do not include markdown fences, explanations, or text.";
        try {
            List<Integer> aiIds = callGeminiForIds(prompt);
            List<Book> finalRecs = new ArrayList<>();
            for(Integer id : aiIds) {
                Book b = bookDAO.findById(id);
                if(b != null && b.getAvailableQty() > 0) finalRecs.add(b);
            }
            if(finalRecs.isEmpty()) finalRecs = sqlRecs;
            resp.getWriter().write(gson.toJson(finalRecs));
        } catch (Exception e) {
            if (sqlRecs.isEmpty()) sqlRecs = bookDAO.findAll(0, 4);
            resp.getWriter().write(gson.toJson(sqlRecs));
        }
    }
    private List<Integer> callGeminiForIds(String prompt) throws Exception {
        URL url = new URL(GEMINI_URL + apiKey);
        HttpURLConnection conn = (HttpURLConnection) url.openConnection();
        conn.setRequestMethod("POST");
        conn.setRequestProperty("Content-Type", "application/json");
        conn.setDoOutput(true);
        conn.setConnectTimeout(8000);
        conn.setReadTimeout(15000);
        JsonObject part = new JsonObject(); part.addProperty("text", prompt);
        JsonArray parts = new JsonArray(); parts.add(part);
        JsonObject content = new JsonObject(); content.add("parts", parts);
        JsonArray contents = new JsonArray(); contents.add(content);
        JsonObject body = new JsonObject(); body.add("contents", contents);
        try (OutputStream os = conn.getOutputStream();
             OutputStreamWriter writer = new OutputStreamWriter(os, StandardCharsets.UTF_8)) {
            writer.write(gson.toJson(body));
        }
        int status = conn.getResponseCode();
        InputStream is = (status < 400) ? conn.getInputStream() : conn.getErrorStream();
        String raw = new String(is.readAllBytes(), StandardCharsets.UTF_8);
        conn.disconnect();
        if (status >= 400) throw new IOException("Gemini API Error: " + status);
        JsonObject geminiResp = JsonParser.parseString(raw).getAsJsonObject();
        JsonArray allParts = geminiResp.getAsJsonArray("candidates").get(0).getAsJsonObject()
                .getAsJsonObject("content").getAsJsonArray("parts");
        String text = "";
        for (int i = allParts.size() - 1; i >= 0; i--) {
            JsonObject p = allParts.get(i).getAsJsonObject();
            if (p.has("text") && !p.has("thought")) {
                text = p.get("text").getAsString().trim();
                break;
            }
        }
        if (text.isEmpty() && allParts.size() > 0) {
            JsonObject last = allParts.get(allParts.size() - 1).getAsJsonObject();
            if (last.has("text")) text = last.get("text").getAsString().trim();
        }
        text = text.replaceAll("(?s)```json\\s*", "").replaceAll("(?s)```\\s*", "").trim();
        JsonArray jsonArr = JsonParser.parseString(text).getAsJsonArray();
        List<Integer> ids = new ArrayList<>();
        for (int i = 0; i < jsonArr.size(); i++) {
            ids.add(jsonArr.get(i).getAsInt());
        }
        return ids;
    }
}
