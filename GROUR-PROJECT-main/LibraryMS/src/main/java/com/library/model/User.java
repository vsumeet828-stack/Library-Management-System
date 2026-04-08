package com.library.model;

import java.io.Serializable;
import java.time.LocalDateTime;

/**
 * User – represents a row in the `users` table.
 */
public class User implements Serializable {

    public enum Role { SUPER_ADMIN, ADMIN, STUDENT }

    private int           id;
    private String        name;
    private String        email;
    private String        password;       // always BCrypt-hashed
    private Role          role;
    private String        phone;
    private String        address;
    private String        profilePic;
    private String        faceData;
    private boolean       active;
    private LocalDateTime createdAt;
    private LocalDateTime updatedAt;

    // ── constructors ──────────────────────────────────────────
    public User() {}

    public User(String name, String email, String password, Role role) {
        this.name     = name;
        this.email    = email;
        this.password = password;
        this.role     = role;
        this.active   = true;
    }

    // ── getters & setters ─────────────────────────────────────
    public int           getId()         { return id; }
    public void          setId(int id)   { this.id = id; }

    public String        getName()                   { return name; }
    public void          setName(String name)        { this.name = name; }

    public String        getEmail()                  { return email; }
    public void          setEmail(String email)      { this.email = email; }

    public String        getPassword()               { return password; }
    public void          setPassword(String pw)      { this.password = pw; }

    public Role          getRole()                   { return role; }
    public void          setRole(Role role)          { this.role = role; }

    public String        getPhone()                  { return phone; }
    public void          setPhone(String phone)      { this.phone = phone; }

    public String        getAddress()                { return address; }
    public void          setAddress(String addr)     { this.address = addr; }

    public String        getProfilePic()             { return profilePic; }
    public void          setProfilePic(String pic)   { this.profilePic = pic; }

    public String        getFaceData()               { return faceData; }
    public void          setFaceData(String fd)      { this.faceData = fd; }

    public boolean       isActive()                  { return active; }
    public void          setActive(boolean active)   { this.active = active; }

    public LocalDateTime getCreatedAt()              { return createdAt; }
    public void          setCreatedAt(LocalDateTime dt) { this.createdAt = dt; }

    public LocalDateTime getUpdatedAt()              { return updatedAt; }
    public void          setUpdatedAt(LocalDateTime dt) { this.updatedAt = dt; }

    // ── convenience ───────────────────────────────────────────
    public boolean isAdmin()      { return role == Role.ADMIN; }
    public boolean isSuperAdmin() { return role == Role.SUPER_ADMIN; }
    public boolean isStudent()    { return role == Role.STUDENT; }

    @Override
    public String toString() {
        return "User{id=" + id + ", name='" + name + "', role=" + role + "}";
    }
}
