-- DATABASE
CREATE DATABASE storybookdb;
GO
USE Storybookdb;
GO

-- USERS
CREATE TABLE users (
    user_id INT IDENTITY PRIMARY KEY,
    first_name VARCHAR(100),
    last_name VARCHAR(100),
    email VARCHAR(150) NOT NULL,
    password VARCHAR(255) NOT NULL,
    role VARCHAR(20) CHECK (role IN ('reader','author','admin')) NOT NULL,
    status VARCHAR(20) CHECK (status IN ('active','suspended','banned')) DEFAULT 'active',
    created_at DATETIME DEFAULT GETDATE(),
    updated_at DATETIME DEFAULT GETDATE()
);

-- CATEGORIES & TAGS
CREATE TABLE categories (
    category_id INT IDENTITY PRIMARY KEY,
    category_name VARCHAR(100) UNIQUE NOT NULL
);

CREATE TABLE tags (
    tag_id INT IDENTITY PRIMARY KEY,
    tag_name VARCHAR(100) UNIQUE NOT NULL
);

-- STORIES
CREATE TABLE stories (
    story_id INT IDENTITY PRIMARY KEY,
    author_id INT NOT NULL,
    category_id INT NULL,
    title VARCHAR(255) NOT NULL,
    description VARCHAR(MAX),
    status VARCHAR(30) CHECK (status IN ('draft','published','scheduled','inaccessible')) DEFAULT 'draft',
    scheduled_release DATETIME NULL,
    rating_avg FLOAT DEFAULT 0,
    is_early_access BIT DEFAULT 0,
    created_at DATETIME DEFAULT GETDATE(),
    updated_at DATETIME DEFAULT GETDATE(),
    FOREIGN KEY (author_id) REFERENCES users(user_id),
    FOREIGN KEY (category_id) REFERENCES categories(category_id)
);

-- STORY TAGS (MANY-TO-MANY)
CREATE TABLE story_tags (
    story_id INT NOT NULL,
    tag_id INT NOT NULL,
    PRIMARY KEY (story_id, tag_id),
    FOREIGN KEY (story_id) REFERENCES stories(story_id) ON DELETE CASCADE,
    FOREIGN KEY (tag_id) REFERENCES tags(tag_id) ON DELETE CASCADE
);

-- CHAPTERS
CREATE TABLE chapters (
    chapter_id INT IDENTITY PRIMARY KEY,
    story_id INT NOT NULL,
    title NVARCHAR(255),
    content NVARCHAR(MAX) NOT NULL,
    audio_url NVARCHAR(500),
    sequence_number INT NOT NULL,
    is_published BIT DEFAULT 0,
    created_at DATETIME DEFAULT GETDATE(),
    updated_at DATETIME DEFAULT GETDATE(),
    FOREIGN KEY (story_id) REFERENCES stories(story_id) ON DELETE CASCADE
);

-- REVIEWS
CREATE TABLE reviews (
    review_id INT IDENTITY PRIMARY KEY,
    story_id INT NOT NULL,
    user_id INT NOT NULL,
    score INT CHECK (score BETWEEN 1 AND 5),
    feedback VARCHAR(MAX),
    created_at DATETIME DEFAULT GETDATE(),
    updated_at DATETIME DEFAULT GETDATE(),
    FOREIGN KEY (story_id) REFERENCES stories(story_id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
);

-- AI SCORES
CREATE TABLE ai_scores (
    score_id INT IDENTITY PRIMARY KEY,
    story_id INT NOT NULL,
    grammar_score FLOAT,
    engagement_score FLOAT,
    consistency_score FLOAT,
    originality_score FLOAT,
    overall_score FLOAT,
    ai_feedback VARCHAR(MAX),
    created_at DATETIME DEFAULT GETDATE(),
    FOREIGN KEY (story_id) REFERENCES stories(story_id) ON DELETE CASCADE
);

-- TEXT-TO-SPEECH JOBS
CREATE TABLE tts_jobs (
    tts_job_id INT IDENTITY PRIMARY KEY,
    chapter_id INT NOT NULL,
    status VARCHAR(20) CHECK (status IN ('pending','processing','completed','failed')) DEFAULT 'pending',
    audio_url VARCHAR(500),
    created_at DATETIME DEFAULT GETDATE(),
    updated_at DATETIME DEFAULT GETDATE(),
    FOREIGN KEY (chapter_id) REFERENCES chapters(chapter_id) ON DELETE CASCADE
);

-- EARLY ACCESS / TICKETS
CREATE TABLE tickets (
    ticket_id INT IDENTITY PRIMARY KEY,
    story_id INT NOT NULL,
    user_id INT NOT NULL,
    ticket_type NVARCHAR(50),
    purchase_date DATETIME DEFAULT GETDATE(),
    expiry_date DATETIME,
    status NVARCHAR(20) CHECK (status IN ('active','expired','cancelled')) DEFAULT 'active',
    FOREIGN KEY (story_id) REFERENCES stories(story_id),
    FOREIGN KEY (user_id) REFERENCES users(user_id)
);

-- ADMIN LOGS
CREATE TABLE admin_logs (
    admin_log_id INT IDENTITY PRIMARY KEY,
    admin_id INT NOT NULL,
    story_id INT NULL,
    author_id INT NULL,
    action VARCHAR(50),
    reason VARCHAR(MAX),
    created_at DATETIME DEFAULT GETDATE(),
    FOREIGN KEY (admin_id) REFERENCES users(user_id),
    FOREIGN KEY (story_id) REFERENCES stories(story_id),
    FOREIGN KEY (author_id) REFERENCES users(user_id)
);

-- NOTIFICATIONS
CREATE TABLE notifications (
    notification_id INT IDENTITY PRIMARY KEY,
    user_id INT NOT NULL,
    type VARCHAR(50),
    content VARCHAR(MAX),
    is_read BIT DEFAULT 0,
    created_at DATETIME DEFAULT GETDATE(),
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
);

--seed data
INSERT INTO users (first_name, last_name, email, password, role)
VALUES
('Joy', 'Kimani', 'joy@author.com', 'hashed_password_1', 'author'),
('Alice', 'Reader', 'alice@reader.com', 'hashed_password_2', 'reader'),
('Admin', 'User', 'admin@storybook.com', 'hashed_password_3', 'admin');

INSERT INTO categories (category_name)
VALUES
('Fantasy'),
('Sci-Fi'),
('Romance'),
('Thriller');

INSERT INTO tags (tag_name)
VALUES
('magic'),
('adventure'),
('future'),
('love');

INSERT INTO stories (author_id, category_id, title, description, status)
VALUES
(1, 1, 'The Last Mage', 'A world where magic is fading.', 'published');

INSERT INTO story_tags (story_id, tag_id)
VALUES
(1, 1),
(1, 2);

INSERT INTO chapters (story_id, title, content, sequence_number, is_published)
VALUES
(1, 'Chapter One', 'Once upon a time, magic ruled the land...', 1, 1),
(1, 'Chapter Two', 'The mage felt the power slipping away...', 2, 1);

INSERT INTO reviews (story_id, user_id, score, feedback)
VALUES
(1, 2, 5, 'Amazing story, very engaging!');

INSERT INTO tickets (story_id, user_id, ticket_type)
VALUES
(1, 2, 'early_access');

-- ALTER TABLE users RENAME COLUMN password_hash TO password;
EXEC sp_rename 'users.password_hash', 'password', 'COLUMN';
