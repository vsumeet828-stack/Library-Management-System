package com.library.model;

import java.io.Serializable;
import java.time.LocalDateTime;

/**
 * BookRequest – represents a row in the `requests` table.
 */
public class BookRequest implements Serializable {

    public enum Status { PENDING, APPROVED, REJECTED, CANCELLED }

    private int           id;
    private int           userId;
    private int           bookId;
    private Status        status;
    private LocalDateTime requestDate;
    private String        remarks;

    // Joined fields (populated by DAO queries)
    private String        userName;
    private String        userEmail;
    private String        bookTitle;
    private String        bookAuthor;

    public BookRequest() {}

    // ── getters & setters ─────────────────────────────────────
    public int           getId()                       { return id; }
    public void          setId(int id)                 { this.id = id; }

    public int           getUserId()                   { return userId; }
    public void          setUserId(int uid)            { this.userId = uid; }

    public int           getBookId()                   { return bookId; }
    public void          setBookId(int bid)            { this.bookId = bid; }

    public Status        getStatus()                   { return status; }
    public void          setStatus(Status s)           { this.status = s; }

    public LocalDateTime getRequestDate()              { return requestDate; }
    public void          setRequestDate(LocalDateTime dt) { this.requestDate = dt; }

    public String        getRemarks()                  { return remarks; }
    public void          setRemarks(String r)          { this.remarks = r; }

    public String        getUserName()                 { return userName; }
    public void          setUserName(String n)         { this.userName = n; }

    public String        getUserEmail()                { return userEmail; }
    public void          setUserEmail(String e)        { this.userEmail = e; }

    public String        getBookTitle()                { return bookTitle; }
    public void          setBookTitle(String t)        { this.bookTitle = t; }

    public String        getBookAuthor()               { return bookAuthor; }
    public void          setBookAuthor(String a)       { this.bookAuthor = a; }
}
