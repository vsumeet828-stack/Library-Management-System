package com.library.controller;

import com.google.gson.Gson;
import com.library.dao.SystemLogDAO;
import com.library.dao.UserDAO;
import com.library.model.User;
import com.library.utils.SessionUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.BufferedReader;
import java.io.IOException;

public class FaceAuthServlet extends HttpServlet {

    private final UserDAO userDAO = new UserDAO();
    private final SystemLogDAO logDAO = new SystemLogDAO();
    private final Gson gson = new Gson();

    private static class FaceRequest {
        String action;
        String email;
        String faceData;
        String role;
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        resp.setContentType("application/json");

        StringBuilder sb = new StringBuilder();
        try (BufferedReader reader = req.getReader()) {
            String line;
            while ((line = reader.readLine()) != null) {
                sb.append(line);
            }
        }

        FaceRequest faceReq = gson.fromJson(sb.toString(), FaceRequest.class);
        if (faceReq == null || faceReq.action == null) {
            resp.setStatus(400);
            resp.getWriter().write("{\"success\":false,\"message\":\"Invalid JSON payload\"}");
            return;
        }

        if ("register".equals(faceReq.action)) {
            User loggedIn = SessionUtil.getLoggedInUser(req);
            if (loggedIn == null) {
                resp.setStatus(401);
                resp.getWriter().write("{\"success\":false,\"message\":\"Must be logged in to register face\"}");
                return;
            }
            boolean updated = userDAO.updateFaceData(loggedIn.getId(), faceReq.faceData);
            if (updated) {
                // Update session object
                loggedIn.setFaceData(faceReq.faceData);
                SessionUtil.setLoggedInUser(req, loggedIn);
                resp.getWriter().write("{\"success\":true}");
            } else {
                resp.getWriter().write("{\"success\":false,\"message\":\"Database update failed\"}");
            }

        } else if ("login".equals(faceReq.action)) {
            if (faceReq.faceData == null) {
                resp.getWriter().write("{\"success\":false,\"message\":\"Missing face scan data\"}");
                return;
            }

            try {
                double[] current = gson.fromJson(faceReq.faceData, double[].class);
                if (current.length != 128) {
                    resp.getWriter().write("{\"success\":false,\"message\":\"Invalid descriptor data structure\"}");
                    return;
                }

                User matchedUser = null;
                double bestDistance = 0.5; // threshold

                // If email is not provided, do an exhaustive search
                if (faceReq.email == null || faceReq.email.trim().isEmpty()) {
                    java.util.List<User> candidates = userDAO.findAllUsersWithFaceData(faceReq.role);
                    for (User candidate : candidates) {
                        try {
                            double[] stored = gson.fromJson(candidate.getFaceData(), double[].class);
                            if (stored != null && stored.length == 128) {
                                double sum = 0;
                                for (int i = 0; i < 128; i++) {
                                    sum += Math.pow(stored[i] - current[i], 2);
                                }
                                double distance = Math.sqrt(sum);
                                if (distance < bestDistance) {
                                    bestDistance = distance;
                                    matchedUser = candidate;
                                }
                            }
                        } catch (Exception e) {
                            // skip invalid face data
                        }
                    }
                } else {
                    // Specific email lookup (fallback)
                    User u = userDAO.findByEmail(faceReq.email.trim());
                    if (u != null && u.getFaceData() != null && !u.getFaceData().isEmpty()) {
                        double[] stored = gson.fromJson(u.getFaceData(), double[].class);
                        if (stored.length == 128) {
                            double sum = 0;
                            for (int i = 0; i < 128; i++) {
                                sum += Math.pow(stored[i] - current[i], 2);
                            }
                            double distance = Math.sqrt(sum);
                            if (distance < 0.5) {
                                matchedUser = u;
                                bestDistance = distance;
                            }
                        }
                    }
                }

                if (matchedUser != null) {
                    // Valid Login!
                    if (req.getSession(false) != null) {
                        req.getSession(false).invalidate();
                    }
                    SessionUtil.setLoggedInUser(req, matchedUser);
                    logDAO.log(req, matchedUser.getId(), "LOGIN_SUCCESS_FACE", matchedUser.getName() + " logged in via Face Auth!");
                    
                    String redirectUrl = req.getContextPath() + "/" + matchedUser.getRole().name().toLowerCase().replace("_", "") + "/dashboard";
                    resp.getWriter().write("{\"success\":true,\"redirectUrl\":\"" + redirectUrl + "\"}");
                } else {
                    resp.getWriter().write("{\"success\":false,\"message\":\"Face does not match any registered user\"}");
                    logDAO.log(req, null, "FACE_LOGIN_FAILED", "No matching face found in DB");
                }

            } catch (Exception e) {
                resp.getWriter().write("{\"success\":false,\"message\":\"Error comparing faces\"}");
            }
        }
    }
}
