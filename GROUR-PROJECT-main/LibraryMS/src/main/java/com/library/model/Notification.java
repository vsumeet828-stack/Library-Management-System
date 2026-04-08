package com.library.model;

import java.io.Serializable;
import java.time.LocalDateTime;

/**
 * Notification – represents a row in the `notifications` table.
 */
public class Notification implements Serializable {

    public enum Type {
        INFO, SUCCESS, WARNING, DANGER
    }

    private int id;
    private int userId;
    private String title;
    private String message;
    private Type type;
    private boolean read;
    private LocalDateTime createdAt;

    public Notification() {
    }

    public Notification(int userId, String title, String message, Type type) {
        this.userId = userId;
        this.title = title;
        this.message = message;
        this.type = type;
        this.read = false;
    }

    // ── getters & setters ─────────────────────────────────────
    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
    }

    public int getUserId() {
        return userId;
    }

    public void setUserId(int uid) {
        this.userId = uid;
    }

    public String getTitle() {
        return title;
    }

    public void setTitle(String t) {
        this.title = t;
    }

    public String getMessage() {
        return message;
    }

    public void setMessage(String m) {
        this.message = m;
    }

    public Type getType() {
        return type;
    }

    public void setType(Type t) {
        this.type = t;
    }

    public boolean isRead() {
        return read;
    }

    public void setRead(boolean r) {
        this.read = r;
    }

    public LocalDateTime getCreatedAt() {
        return createdAt;
    }

    public void setCreatedAt(LocalDateTime dt) {
        this.createdAt = dt;
    }
}
