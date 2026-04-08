package com.library.controller.api;

import com.library.dao.NotificationDAO;
import com.library.model.Notification;
import com.library.model.User;
import com.library.utils.SessionUtil;
import com.google.gson.Gson;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * NotifyServlet – returns unread notification count + recent notifications as JSON.
 * Used for real-time badge polling from the frontend.
 */
public class NotifyServlet extends HttpServlet {

    private final NotificationDAO notifyDAO = new NotificationDAO();
    private final Gson gson = new Gson();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        resp.setContentType("application/json;charset=UTF-8");
        resp.setHeader("Cache-Control", "no-cache");

        User user = SessionUtil.getLoggedInUser(req);
        if (user == null) {
            resp.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
            resp.getWriter().write("{\"error\":\"not authenticated\"}");
            return;
        }

        int unread = notifyDAO.countUnread(user.getId());
        List<Notification> recent = notifyDAO.findByUser(user.getId());

        Map<String, Object> result = new HashMap<>();
        result.put("unread", unread);
        result.put("notifications", recent.stream().limit(5).toArray());

        resp.getWriter().write(gson.toJson(result));
    }
}
