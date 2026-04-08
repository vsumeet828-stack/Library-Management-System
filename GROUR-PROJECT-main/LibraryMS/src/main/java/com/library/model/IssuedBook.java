package com.library.model;

import java.io.Serializable;
import java.math.BigDecimal;
import java.time.LocalDate;

/**
 * IssuedBook – represents a row in `issued_books`.
 */
public class IssuedBook implements Serializable {

    public enum Status { ISSUED, RETURNED, OVERDUE }

    private int        id;
    private int        userId;
    private int        bookId;
    private Integer    requestId;
    private LocalDate  issueDate;
    private LocalDate  dueDate;
    private LocalDate  returnDate;
    private BigDecimal fineAmount;
    private boolean    finePaid;
    private Status     status;
    private int        issuedBy;

    // Joined fields
    private String     userName;
    private String     userEmail;
    private String     bookTitle;
    private String     bookAuthor;
    private String     bookCover;
    private String     issuedByName;

    public IssuedBook() { this.fineAmount = BigDecimal.ZERO; }

    // ── getters & setters ─────────────────────────────────────
    public int        getId()                       { return id; }
    public void       setId(int id)                 { this.id = id; }

    public int        getUserId()                   { return userId; }
    public void       setUserId(int uid)            { this.userId = uid; }

    public int        getBookId()                   { return bookId; }
    public void       setBookId(int bid)            { this.bookId = bid; }

    public Integer    getRequestId()                { return requestId; }
    public void       setRequestId(Integer rid)     { this.requestId = rid; }

    public LocalDate  getIssueDate()                { return issueDate; }
    public void       setIssueDate(LocalDate d)     { this.issueDate = d; }

    public LocalDate  getDueDate()                  { return dueDate; }
    public void       setDueDate(LocalDate d)       { this.dueDate = d; }

    public LocalDate  getReturnDate()               { return returnDate; }
    public void       setReturnDate(LocalDate d)    { this.returnDate = d; }

    public BigDecimal getFineAmount()               { return fineAmount; }
    public void       setFineAmount(BigDecimal f)   { this.fineAmount = f; }

    public boolean    isFinePaid()                  { return finePaid; }
    public void       setFinePaid(boolean fp)       { this.finePaid = fp; }

    public Status     getStatus()                   { return status; }
    public void       setStatus(Status s)           { this.status = s; }

    public int        getIssuedBy()                 { return issuedBy; }
    public void       setIssuedBy(int ib)           { this.issuedBy = ib; }

    public String     getUserName()                 { return userName; }
    public void       setUserName(String n)         { this.userName = n; }

    public String     getUserEmail()                { return userEmail; }
    public void       setUserEmail(String e)        { this.userEmail = e; }

    public String     getBookTitle()                { return bookTitle; }
    public void       setBookTitle(String t)        { this.bookTitle = t; }

    public String     getBookAuthor()               { return bookAuthor; }
    public void       setBookAuthor(String a)       { this.bookAuthor = a; }

    public String     getBookCover()                { return bookCover; }
    public void       setBookCover(String c)        { this.bookCover = c; }

    public String     getIssuedByName()             { return issuedByName; }
    public void       setIssuedByName(String n)     { this.issuedByName = n; }

    /** Returns true when book is overdue (not yet returned, past due date). */
    public boolean isOverdue() {
        return returnDate == null
            && dueDate != null
            && LocalDate.now().isAfter(dueDate);
    }

    /** Calculate fine: ₹5 per overdue day. */
    public BigDecimal calculateFine() {
        if (returnDate == null && dueDate != null) {
            long days = LocalDate.now().toEpochDay() - dueDate.toEpochDay();
            if (days > 0) return BigDecimal.valueOf(days * 5L);
        }
        return BigDecimal.ZERO;
    }
}
