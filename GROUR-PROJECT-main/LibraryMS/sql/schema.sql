-- ============================================================
-- Library Management System - Database Schema
-- ============================================================

CREATE DATABASE IF NOT EXISTS library_ms CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE library_ms;

-- ============================================================
-- USERS TABLE
-- ============================================================
CREATE TABLE IF NOT EXISTS users (
    id          INT AUTO_INCREMENT PRIMARY KEY,
    name        VARCHAR(100)  NOT NULL,
    email       VARCHAR(150)  NOT NULL UNIQUE,
    password    VARCHAR(255)  NOT NULL,          -- BCrypt hashed
    role        ENUM('SUPER_ADMIN','ADMIN','STUDENT') NOT NULL DEFAULT 'STUDENT',
    phone       VARCHAR(20),
    address     TEXT,
    profile_pic VARCHAR(255)  DEFAULT 'default.png',
    is_active   TINYINT(1)   NOT NULL DEFAULT 1,
    created_at  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- ============================================================
-- BOOKS TABLE
-- ============================================================
CREATE TABLE IF NOT EXISTS books (
    id            INT AUTO_INCREMENT PRIMARY KEY,
    title         VARCHAR(200)  NOT NULL,
    author        VARCHAR(150)  NOT NULL,
    isbn          VARCHAR(20)   UNIQUE,
    category      VARCHAR(100)  NOT NULL,
    publisher     VARCHAR(150),
    published_year YEAR,
    description   TEXT,
    cover_image   VARCHAR(255)  DEFAULT 'book_default.png',
    total_qty     INT           NOT NULL DEFAULT 1,
    available_qty INT           NOT NULL DEFAULT 1,
    created_at    DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at    DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- ============================================================
-- BOOK REQUESTS TABLE
-- ============================================================
CREATE TABLE IF NOT EXISTS requests (
    id          INT AUTO_INCREMENT PRIMARY KEY,
    user_id     INT          NOT NULL,
    book_id     INT          NOT NULL,
    status      ENUM('PENDING','APPROVED','REJECTED','CANCELLED') NOT NULL DEFAULT 'PENDING',
    request_date DATETIME   NOT NULL DEFAULT CURRENT_TIMESTAMP,
    remarks     TEXT,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (book_id) REFERENCES books(id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- ============================================================
-- ISSUED BOOKS TABLE
-- ============================================================
CREATE TABLE IF NOT EXISTS issued_books (
    id          INT AUTO_INCREMENT PRIMARY KEY,
    user_id     INT          NOT NULL,
    book_id     INT          NOT NULL,
    request_id  INT,
    issue_date  DATE         NOT NULL,
    due_date    DATE         NOT NULL,
    return_date DATE,
    fine_amount DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    fine_paid   TINYINT(1)   NOT NULL DEFAULT 0,
    status      ENUM('ISSUED','RETURNED','OVERDUE') NOT NULL DEFAULT 'ISSUED',
    issued_by   INT,                               -- Admin who issued
    FOREIGN KEY (user_id)    REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (book_id)    REFERENCES books(id) ON DELETE CASCADE,
    FOREIGN KEY (issued_by)  REFERENCES users(id) ON DELETE SET NULL
) ENGINE=InnoDB;

-- ============================================================
-- NOTIFICATIONS TABLE
-- ============================================================
CREATE TABLE IF NOT EXISTS notifications (
    id          INT AUTO_INCREMENT PRIMARY KEY,
    user_id     INT          NOT NULL,
    title       VARCHAR(200) NOT NULL,
    message     TEXT         NOT NULL,
    type        ENUM('INFO','SUCCESS','WARNING','DANGER') NOT NULL DEFAULT 'INFO',
    is_read     TINYINT(1)   NOT NULL DEFAULT 0,
    created_at  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- ============================================================
-- SYSTEM LOGS TABLE
-- ============================================================
CREATE TABLE IF NOT EXISTS system_logs (
    id          INT AUTO_INCREMENT PRIMARY KEY,
    user_id     INT,
    action      VARCHAR(200) NOT NULL,
    description TEXT,
    ip_address  VARCHAR(45),
    created_at  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE SET NULL
) ENGINE=InnoDB;

-- ============================================================
-- BOOK REVIEWS TABLE
-- ============================================================
CREATE TABLE IF NOT EXISTS reviews (
    id          INT AUTO_INCREMENT PRIMARY KEY,
    book_id     INT NOT NULL,
    user_id     INT NOT NULL,
    rating      INT NOT NULL CHECK (rating >= 1 AND rating <= 5),
    comment     TEXT,
    created_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (book_id) REFERENCES books(id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- ============================================================
-- SEED DATA
-- ============================================================
-- Passwords: 
--   superadmin@library.com / SuperAdmin@123
--   admin@library.com      / Admin@123
-- BCrypt hashes (cost=12):

INSERT INTO users (name, email, password, role) VALUES
('Super Administrator', 'superadmin@library.com',
 '$2a$12$K5s0mcO6ZBdJBFbS4gWX6.e7R3GfY9XJJy1EQnR2mP7s.Y4N0YXsK', 'SUPER_ADMIN'),
('Library Admin',       'admin@library.com',
 '$2a$12$1HBkZi8vAKDI.7JEr.iXBehPLUfCpYa7Oq6GzCv4GqjGkwE2Y.oZe', 'ADMIN');

-- Sample Books
INSERT INTO books (title, author, isbn, category, publisher, published_year, description, total_qty, available_qty) VALUES
('Clean Code', 'Robert C. Martin', '978-0132350884', 'Technology', 'Prentice Hall', 2008,
 'A handbook of agile software craftsmanship.', 5, 5),
('The Pragmatic Programmer', 'David Thomas & Andrew Hunt', '978-0135957059', 'Technology', 'Addison-Wesley', 2019,
 'Your journey to mastery.', 3, 3),
('Design Patterns', 'Gang of Four', '978-0201633610', 'Technology', 'Addison-Wesley', 1994,
 'Elements of Reusable Object-Oriented Software.', 4, 4),
('To Kill a Mockingbird', 'Harper Lee', '978-0061935466', 'Fiction', 'Harper Perennial', 2002,
 'A Pulitzer Prize-winning masterwork of honor and injustice.', 6, 6),
('1984', 'George Orwell', '978-0451524935', 'Fiction', 'Signet Classic', 1950,
 'A dystopian social science fiction novel.', 4, 4),
('Sapiens', 'Yuval Noah Harari', '978-0062316097', 'Non-Fiction', 'Harper', 2015,
 'A brief history of humankind.', 5, 5),
('The Great Gatsby', 'F. Scott Fitzgerald', '978-0743273565', 'Fiction', 'Scribner', 1925,
 'A story of the fabulously wealthy Jay Gatsby.', 3, 3),
('Atomic Habits', 'James Clear', '978-0735211292', 'Self-Help', 'Avery', 2018,
 'An easy and proven way to build good habits.', 7, 7),
('Introduction to Algorithms', 'CLRS', '978-0262033848', 'Technology', 'MIT Press', 2009,
 'The definitive reference for algorithms.', 3, 3),
('The Alchemist', 'Paulo Coelho', '978-0062315007', 'Fiction', 'HarperOne', 1988,
 'A magical story about following your dreams.', 6, 6);
