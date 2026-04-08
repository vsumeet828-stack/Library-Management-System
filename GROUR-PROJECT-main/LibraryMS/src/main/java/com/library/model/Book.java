package com.library.model;

import java.io.Serializable;
import java.time.LocalDateTime;

/**
 * Book – represents a row in the `books` table.
 */
public class Book implements Serializable {

    private int           id;
    private String        title;
    private String        author;
    private String        isbn;
    private String        category;
    private String        publisher;
    private int           publishedYear;
    private String        description;
    private String        coverImage;
    private int           totalQty;
    private int           availableQty;
    private LocalDateTime createdAt;
    private LocalDateTime updatedAt;

    // ── constructors ──────────────────────────────────────────
    public Book() {}

    // ── getters & setters ─────────────────────────────────────
    public int           getId()                          { return id; }
    public void          setId(int id)                   { this.id = id; }

    public String        getTitle()                      { return title; }
    public void          setTitle(String title)          { this.title = title; }

    public String        getAuthor()                     { return author; }
    public void          setAuthor(String author)        { this.author = author; }

    public String        getIsbn()                       { return isbn; }
    public void          setIsbn(String isbn)            { this.isbn = isbn; }

    public String        getCategory()                   { return category; }
    public void          setCategory(String cat)         { this.category = cat; }

    public String        getPublisher()                  { return publisher; }
    public void          setPublisher(String pub)        { this.publisher = pub; }

    public int           getPublishedYear()              { return publishedYear; }
    public void          setPublishedYear(int y)         { this.publishedYear = y; }

    public String        getDescription()                { return description; }
    public void          setDescription(String desc)     { this.description = desc; }

    public String        getCoverImage()                 { return coverImage; }
    public void          setCoverImage(String img)       { this.coverImage = img; }

    public int           getTotalQty()                   { return totalQty; }
    public void          setTotalQty(int qty)            { this.totalQty = qty; }

    public int           getAvailableQty()               { return availableQty; }
    public void          setAvailableQty(int qty)        { this.availableQty = qty; }

    public LocalDateTime getCreatedAt()                  { return createdAt; }
    public void          setCreatedAt(LocalDateTime dt)  { this.createdAt = dt; }

    public LocalDateTime getUpdatedAt()                  { return updatedAt; }
    public void          setUpdatedAt(LocalDateTime dt)  { this.updatedAt = dt; }

    // ── convenience ───────────────────────────────────────────
    public boolean isAvailable() { return availableQty > 0; }

    @Override
    public String toString() {
        return "Book{id=" + id + ", title='" + title + "', available=" + availableQty + "}";
    }
}
