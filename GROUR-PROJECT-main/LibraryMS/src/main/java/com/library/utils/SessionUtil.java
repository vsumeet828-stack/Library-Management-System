package com.library.utils;

import com.library.model.User;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpSession;

/**
 * SessionUtil – helpers for reading / writing session attributes.
 */
public final class SessionUtil {

    public static final String ATTR_USER     = "loggedInUser";
    public static final String ATTR_ROLE     = "userRole";
    public static final String ATTR_SUCCESS  = "successMessage";
    public static final String ATTR_ERROR    = "errorMessage";

    private SessionUtil() { /* utility class */ }

    public static User getLoggedInUser(HttpServletRequest request) {
        HttpSession session = request.getSession(false);
        if (session == null) return null;
        return (User) session.getAttribute(ATTR_USER);
    }

    public static void setLoggedInUser(HttpServletRequest request, User user) {
        HttpSession session = request.getSession(true);
        session.setAttribute(ATTR_USER, user);
        session.setAttribute(ATTR_ROLE, user.getRole().name());
    }

    public static void invalidate(HttpServletRequest request) {
        HttpSession session = request.getSession(false);
        if (session != null) session.invalidate();
    }

    public static void setSuccess(HttpServletRequest request, String msg) {
        request.getSession().setAttribute(ATTR_SUCCESS, msg);
    }

    public static void setError(HttpServletRequest request, String msg) {
        request.getSession().setAttribute(ATTR_ERROR, msg);
    }

    public static void clearMessages(HttpServletRequest request) {
        HttpSession session = request.getSession(false);
        if (session != null) {
            session.removeAttribute(ATTR_SUCCESS);
            session.removeAttribute(ATTR_ERROR);
        }
    }
}
