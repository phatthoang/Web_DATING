-- Tạo Database và sử dụng charset hỗ trợ tiếng Việt có dấu (Emoji)
SET NAMES utf8mb4;
CREATE DATABASE IF NOT EXISTS dating_social_app CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE dating_social_app;

-- ==========================================
-- 1. BẢNG USERS (Lõi hệ thống)
-- ==========================================
DROP TABLE IF EXISTS user_reports;
DROP TABLE IF EXISTS matches;
DROP TABLE IF EXISTS swipes;
DROP TABLE IF EXISTS friendships;
DROP TABLE IF EXISTS dating_profiles;
DROP TABLE IF EXISTS social_profiles;
DROP TABLE IF EXISTS advertisements;
DROP TABLE IF EXISTS users;

CREATE TABLE users (
    id CHAR(36) PRIMARY KEY,
    email VARCHAR(255) UNIQUE NOT NULL,
    phone_number VARCHAR(20) UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    role ENUM('user', 'admin') DEFAULT 'user',
    trust_score DECIMAL(5,2) DEFAULT 100.00 COMMENT 'Điểm tin cậy (AI đánh giá từ ViHSD/ViCTSD)',
    status ENUM('active', 'restricted', 'banned') DEFAULT 'active',
    is_deleted BOOLEAN DEFAULT FALSE,
    last_login DATETIME,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- ==========================================
-- 2. BẢNG SOCIAL_PROFILES (Mạng xã hội)
-- ==========================================
CREATE TABLE social_profiles (
    user_id CHAR(36) PRIMARY KEY,
    full_name VARCHAR(255) NOT NULL,
    avatar_url VARCHAR(500),
    cover_url VARCHAR(500),
    bio TEXT,
    job_title VARCHAR(100),
    education VARCHAR(255),
    privacy_setting ENUM('public', 'friends_only', 'private') DEFAULT 'public',
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- ==========================================
-- 3. BẢNG DATING_PROFILES (Hồ sơ Hẹn hò)
-- ==========================================
CREATE TABLE dating_profiles (
    user_id CHAR(36) PRIMARY KEY,
    gender ENUM('male', 'female', 'other') NOT NULL,
    looking_for ENUM('male', 'female', 'both') NOT NULL,
    dob DATE NOT NULL COMMENT 'Ngày sinh để tính tuổi thực tế',
    height_cm INT,
    zodiac_sign VARCHAR(50),
    drinking_habit ENUM('yes', 'no', 'sometimes') DEFAULT 'sometimes',
    smoking_habit ENUM('yes', 'no', 'sometimes') DEFAULT 'no',
    location_lat DECIMAL(10, 7) COMMENT 'Vĩ độ GPS hiện tại',
    location_lng DECIMAL(10, 7) COMMENT 'Kinh độ GPS hiện tại',
    dating_bio TEXT,
    ai_matching_vector JSON COMMENT 'Lưu vector đặc trưng người dùng để AI tính Cosine Similarity',
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- ==========================================
-- 4. BẢNG FRIENDSHIPS (Bạn bè Mạng xã hội)
-- ==========================================
CREATE TABLE friendships (
    user_id_1 CHAR(36),
    user_id_2 CHAR(36),
    status ENUM('pending', 'accepted', 'blocked') DEFAULT 'pending',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (user_id_1, user_id_2),
    FOREIGN KEY (user_id_1) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (user_id_2) REFERENCES users(id) ON DELETE CASCADE
);

-- ==========================================
-- 5. BẢNG SWIPES (Hành động Quẹt - Hẹn hò)
-- ==========================================
CREATE TABLE swipes (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    swiper_id CHAR(36) NOT NULL,
    swipee_id CHAR(36) NOT NULL,
    action ENUM('like', 'pass', 'super_like') NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY unique_swipe (swiper_id, swipee_id),
    FOREIGN KEY (swiper_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (swipee_id) REFERENCES users(id) ON DELETE CASCADE
);

-- ==========================================
-- 6. BẢNG MATCHES (Kết đôi)
-- ==========================================
CREATE TABLE matches (
    id CHAR(36) PRIMARY KEY,
    user_1_id CHAR(36) NOT NULL COMMENT 'Luôn lưu ID có giá trị nhỏ hơn',
    user_2_id CHAR(36) NOT NULL COMMENT 'Luôn lưu ID có giá trị lớn hơn',
    status ENUM('active', 'unmatched') DEFAULT 'active',
    matched_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_1_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (user_2_id) REFERENCES users(id) ON DELETE CASCADE,
    UNIQUE KEY unique_match (user_1_id, user_2_id)
);

-- ==========================================
-- 7. BẢNG USER_REPORTS (Báo cáo vi phạm)
-- ==========================================
CREATE TABLE user_reports (
    id CHAR(36) PRIMARY KEY,
    reporter_id CHAR(36) NOT NULL,
    reported_id CHAR(36) NOT NULL,
    reason VARCHAR(255) NOT NULL COMMENT 'Phân loại hành vi nguy hiểm',
    description TEXT,
    status ENUM('pending', 'reviewed', 'resolved', 'dismissed') DEFAULT 'pending',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (reporter_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (reported_id) REFERENCES users(id) ON DELETE CASCADE
);

-- ==========================================
-- 8. BẢNG ADVERTISEMENTS (Quảng cáo)
-- ==========================================
CREATE TABLE advertisements (
    id CHAR(36) PRIMARY KEY,
    title VARCHAR(255),
    image_url VARCHAR(500) NOT NULL,
    target_url VARCHAR(500) NOT NULL,
    display_position ENUM('home_feed', 'dating_swipe', 'messages') NOT NULL,
    clicks INT DEFAULT 0,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);


-- ========================================================================
-- INSERT DỮ LIỆU MẪU (20 BẢN GHI MỖI BẢNG)
-- Sử dụng chuẩn UUID cố định từ 10000000...01 đến 10000000...20
-- ========================================================================

-- 1. Thêm 20 Users
INSERT INTO users (id, email, phone_number, password_hash, role, trust_score, status) VALUES
('10000000-0000-0000-0000-000000000001', 'admin@app.com', '0901000001', '$2b$10$DUMMYHASH1', 'admin', 100.0, 'active'),
('10000000-0000-0000-0000-000000000002', 'user2@gmail.com', '0901000002', '$2b$10$DUMMYHASH2', 'user', 95.5, 'active'),
('10000000-0000-0000-0000-000000000003', 'user3@gmail.com', '0901000003', '$2b$10$DUMMYHASH3', 'user', 80.0, 'active'),
('10000000-0000-0000-0000-000000000004', 'user4@gmail.com', '0901000004', '$2b$10$DUMMYHASH4', 'user', 99.0, 'active'),
('10000000-0000-0000-0000-000000000005', 'user5@gmail.com', '0901000005', '$2b$10$DUMMYHASH5', 'user', 40.5, 'restricted'),
('10000000-0000-0000-0000-000000000006', 'user6@gmail.com', '0901000006', '$2b$10$DUMMYHASH6', 'user', 20.0, 'banned'),
('10000000-0000-0000-0000-000000000007', 'user7@gmail.com', '0901000007', '$2b$10$DUMMYHASH7', 'user', 88.0, 'active'),
('10000000-0000-0000-0000-000000000008', 'user8@gmail.com', '0901000008', '$2b$10$DUMMYHASH8', 'user', 91.0, 'active'),
('10000000-0000-0000-0000-000000000009', 'user9@gmail.com', '0901000009', '$2b$10$DUMMYHASH9', 'user', 92.5, 'active'),
('10000000-0000-0000-0000-000000000010', 'user10@gmail.com', '0901000010', '$2b$10$DUMMYHASH10', 'user', 98.0, 'active'),
('10000000-0000-0000-0000-000000000011', 'user11@gmail.com', '0901000011', '$2b$10$DUMMYHASH11', 'user', 85.0, 'active'),
('10000000-0000-0000-0000-000000000012', 'user12@gmail.com', '0901000012', '$2b$10$DUMMYHASH12', 'user', 87.5, 'active'),
('10000000-0000-0000-0000-000000000013', 'user13@gmail.com', '0901000013', '$2b$10$DUMMYHASH13', 'user', 90.0, 'active'),
('10000000-0000-0000-0000-000000000014', 'user14@gmail.com', '0901000014', '$2b$10$DUMMYHASH14', 'user', 94.0, 'active'),
('10000000-0000-0000-0000-000000000015', 'user15@gmail.com', '0901000015', '$2b$10$DUMMYHASH15', 'user', 96.0, 'active'),
('10000000-0000-0000-0000-000000000016', 'user16@gmail.com', '0901000016', '$2b$10$DUMMYHASH16', 'user', 75.0, 'active'),
('10000000-0000-0000-0000-000000000017', 'user17@gmail.com', '0901000017', '$2b$10$DUMMYHASH17', 'user', 82.0, 'active'),
('10000000-0000-0000-0000-000000000018', 'user18@gmail.com', '0901000018', '$2b$10$DUMMYHASH18', 'user', 89.0, 'active'),
('10000000-0000-0000-0000-000000000019', 'user19@gmail.com', '0901000019', '$2b$10$DUMMYHASH19', 'user', 93.0, 'active'),
('10000000-0000-0000-0000-000000000020', 'user20@gmail.com', '0901000020', '$2b$10$DUMMYHASH20', 'user', 97.0, 'active');

-- 2. Thêm 20 Social Profiles
INSERT INTO social_profiles (user_id, full_name, avatar_url, bio, job_title, education) VALUES
('10000000-0000-0000-0000-000000000001', 'Hệ Thống Admin', 's3://avt/admin.jpg', 'Quản trị viên', 'System Admin', 'ĐH Bách Khoa'),
('10000000-0000-0000-0000-000000000002', 'Nguyễn Văn Nam', 's3://avt/nam.jpg', 'Yêu công nghệ và code', 'Software Engineer', 'ĐH Công Nghệ'),
('10000000-0000-0000-0000-000000000003', 'Trần Thị Hoa', 's3://avt/hoa.jpg', 'Thích đi du lịch', 'Marketing', 'ĐH Kinh Tế Quốc Dân'),
('10000000-0000-0000-0000-000000000004', 'Lê Hoàng Long', 's3://avt/long.jpg', 'Chụp ảnh dạo', 'Photographer', 'FPT Poly'),
('10000000-0000-0000-0000-000000000005', 'Phạm Minh spammer', 's3://avt/spam.jpg', 'Follow me pls', 'Freelancer', NULL),
('10000000-0000-0000-0000-000000000006', 'Kẻ độc hại', 's3://avt/toxic.jpg', 'Ghét tất cả', 'Thất nghiệp', NULL),
('10000000-0000-0000-0000-000000000007', 'Vũ Đức Đam', 's3://avt/7.jpg', 'Yêu sách', 'Giáo viên', 'ĐH Sư Phạm'),
('10000000-0000-0000-0000-000000000008', 'Đặng Thùy Trâm', 's3://avt/8.jpg', 'Bác sĩ thực tập', 'Doctor', 'ĐH Y Hà Nội'),
('10000000-0000-0000-0000-000000000009', 'Bùi Xuân Huấn', 's3://avt/9.jpg', 'Kinh doanh tự do', 'CEO', NULL),
('10000000-0000-0000-0000-000000000010', 'Đoàn Văn Hậu', 's3://avt/10.jpg', 'Đá bóng', 'Cầu thủ', 'TTĐT Bóng Đá'),
('10000000-0000-0000-0000-000000000011', 'Ngô Kiến Huy', 's3://avt/11.jpg', 'Ca sĩ, MC', 'Entertainer', NULL),
('10000000-0000-0000-0000-000000000012', 'Lý Hải', 's3://avt/12.jpg', 'Đạo diễn', 'Director', NULL),
('10000000-0000-0000-0000-000000000013', 'Hồ Ngọc Hà', 's3://avt/13.jpg', 'Người mẫu', 'Model', NULL),
('10000000-0000-0000-0000-000000000014', 'Sơn Tùng MTP', 's3://avt/14.jpg', 'Âm nhạc là cuộc sống', 'Singer', 'Nhạc Viện'),
('10000000-0000-0000-0000-000000000015', 'Chi Pu', 's3://avt/15.jpg', 'Dance & Sing', 'Artist', NULL),
('10000000-0000-0000-0000-000000000016', 'Đen Vâu', 's3://avt/16.jpg', 'Mang tiền về cho mẹ', 'Rapper', NULL),
('10000000-0000-0000-0000-000000000017', 'Binz', 's3://avt/17.jpg', 'Bigcityboy', 'Rapper', NULL),
('10000000-0000-0000-0000-000000000018', 'Karik', 's3://avt/18.jpg', 'Người lạ ơi', 'Rapper', NULL),
('10000000-0000-0000-0000-000000000019', 'Suboi', 's3://avt/19.jpg', 'Nữ hoàng Rap', 'Rapper', NULL),
('10000000-0000-0000-0000-000000000020', 'JustaTee', 's3://avt/20.jpg', 'Giai điệu mượt mà', 'Producer', NULL);

-- 3. Thêm 20 Dating Profiles (Giả định tất cả đều bật hẹn hò)
-- Tọa độ được mô phỏng xoay quanh Hà Nội (Vĩ độ ~21.0, Kinh độ ~105.8)
INSERT INTO dating_profiles (user_id, gender, looking_for, dob, height_cm, drinking_habit, smoking_habit, location_lat, location_lng, dating_bio) VALUES
('10000000-0000-0000-0000-000000000001', 'male', 'female', '1990-01-01', 175, 'sometimes', 'no', 21.0285, 105.8542, 'Tìm người nghiêm túc'),
('10000000-0000-0000-0000-000000000002', 'male', 'female', '1995-05-15', 180, 'sometimes', 'no', 21.0290, 105.8550, 'Thích uống cafe cuối tuần'),
('10000000-0000-0000-0000-000000000003', 'female', 'male', '1998-08-20', 160, 'no', 'no', 21.0300, 105.8500, 'Tìm người dạo phố cổ'),
('10000000-0000-0000-0000-000000000004', 'male', 'female', '1996-12-10', 172, 'yes', 'sometimes', 21.0250, 105.8600, 'Let chill'),
('10000000-0000-0000-0000-000000000005', 'male', 'female', '1992-03-03', 168, 'yes', 'yes', 21.0400, 105.8400, 'Tìm FWB'),
('10000000-0000-0000-0000-000000000006', 'male', 'both', '1990-11-11', 170, 'yes', 'yes', 21.0100, 105.8200, 'Không thích nói nhiều'),
('10000000-0000-0000-0000-000000000007', 'male', 'female', '1985-09-09', 165, 'no', 'no', 21.0500, 105.8000, 'Độc thân vui tính'),
('10000000-0000-0000-0000-000000000008', 'female', 'male', '1997-07-07', 162, 'sometimes', 'no', 21.0000, 105.8800, 'Bận rộn cần người chia sẻ'),
('10000000-0000-0000-0000-000000000009', 'male', 'female', '1988-08-08', 178, 'yes', 'sometimes', 21.0200, 105.8300, 'Nói đạo lý'),
('10000000-0000-0000-0000-000000000010', 'male', 'female', '1999-04-19', 185, 'sometimes', 'no', 21.0350, 105.8450, 'Yêu thể thao'),
('10000000-0000-0000-0000-000000000011', 'male', 'female', '1988-06-29', 175, 'sometimes', 'no', 21.0280, 105.8520, 'Vui vẻ hòa đồng'),
('10000000-0000-0000-0000-000000000012', 'male', 'female', '1970-09-28', 168, 'sometimes', 'no', 21.0270, 105.8530, 'Tìm người trưởng thành'),
('10000000-0000-0000-0000-000000000013', 'female', 'male', '1984-11-25', 173, 'sometimes', 'no', 21.0260, 105.8510, 'Yêu âm nhạc'),
('10000000-0000-0000-0000-000000000014', 'male', 'female', '1994-07-05', 170, 'sometimes', 'no', 21.0295, 105.8555, 'Hãy trao cho anh'),
('10000000-0000-0000-0000-000000000015', 'female', 'male', '1993-06-14', 163, 'sometimes', 'no', 21.0310, 105.8490, 'Đóa hoa hồng'),
('10000000-0000-0000-0000-000000000016', 'male', 'female', '1989-05-13', 180, 'sometimes', 'no', 21.0320, 105.8480, 'Đi về nhà'),
('10000000-0000-0000-0000-000000000017', 'male', 'female', '1988-05-24', 174, 'yes', 'sometimes', 21.0330, 105.8470, 'Bad boy ain\'t good'),
('10000000-0000-0000-0000-000000000018', 'male', 'female', '1989-04-12', 176, 'sometimes', 'no', 21.0340, 105.8460, 'Anh không đòi quà'),
('10000000-0000-0000-0000-000000000019', 'female', 'male', '1990-01-14', 160, 'sometimes', 'no', 21.0360, 105.8440, 'N-Sao'),
('10000000-0000-0000-0000-000000000020', 'male', 'female', '1991-11-01', 172, 'sometimes', 'no', 21.0370, 105.8430, 'Crying over you');

-- 4. Thêm 20 Friendships (Luôn xếp user_id_1 < user_id_2)
INSERT INTO friendships (user_id_1, user_id_2, status) VALUES
('10000000-0000-0000-0000-000000000002', '10000000-0000-0000-0000-000000000003', 'accepted'),
('10000000-0000-0000-0000-000000000002', '10000000-0000-0000-0000-000000000004', 'accepted'),
('10000000-0000-0000-0000-000000000003', '10000000-0000-0000-0000-000000000004', 'pending'),
('10000000-0000-0000-0000-000000000004', '10000000-0000-0000-0000-000000000007', 'accepted'),
('10000000-0000-0000-0000-000000000007', '10000000-0000-0000-0000-000000000008', 'accepted'),
('10000000-0000-0000-0000-000000000008', '10000000-0000-0000-0000-000000000009', 'blocked'),
('10000000-0000-0000-0000-000000000009', '10000000-0000-0000-0000-000000000010', 'accepted'),
('10000000-0000-0000-0000-000000000010', '10000000-0000-0000-0000-000000000011', 'accepted'),
('10000000-0000-0000-0000-000000000011', '10000000-0000-0000-0000-000000000012', 'pending'),
('10000000-0000-0000-0000-000000000012', '10000000-0000-0000-0000-000000000013', 'accepted'),
('10000000-0000-0000-0000-000000000013', '10000000-0000-0000-0000-000000000014', 'accepted'),
('10000000-0000-0000-0000-000000000014', '10000000-0000-0000-0000-000000000015', 'accepted'),
('10000000-0000-0000-0000-000000000015', '10000000-0000-0000-0000-000000000016', 'accepted'),
('10000000-0000-0000-0000-000000000016', '10000000-0000-0000-0000-000000000017', 'accepted'),
('10000000-0000-0000-0000-000000000017', '10000000-0000-0000-0000-000000000018', 'accepted'),
('10000000-0000-0000-0000-000000000018', '10000000-0000-0000-0000-000000000019', 'accepted'),
('10000000-0000-0000-0000-000000000019', '10000000-0000-0000-0000-000000000020', 'accepted'),
('10000000-0000-0000-0000-000000000002', '10000000-0000-0000-0000-000000000020', 'pending'),
('10000000-0000-0000-0000-000000000003', '10000000-0000-0000-0000-000000000019', 'accepted'),
('10000000-0000-0000-0000-000000000004', '10000000-0000-0000-0000-000000000018', 'blocked');

-- 5. Thêm 20 Swipes (Lịch sử quẹt thẻ hẹn hò)
INSERT INTO swipes (swiper_id, swipee_id, action) VALUES
('10000000-0000-0000-0000-000000000002', '10000000-0000-0000-0000-000000000003', 'like'),
('10000000-0000-0000-0000-000000000003', '10000000-0000-0000-0000-000000000002', 'like'), -- Dẫn đến match
('10000000-0000-0000-0000-000000000002', '10000000-0000-0000-0000-000000000008', 'super_like'),
('10000000-0000-0000-0000-000000000008', '10000000-0000-0000-0000-000000000002', 'like'), -- Dẫn đến match
('10000000-0000-0000-0000-000000000004', '10000000-0000-0000-0000-000000000003', 'like'),
('10000000-0000-0000-0000-000000000003', '10000000-0000-0000-0000-000000000004', 'pass'),
('10000000-0000-0000-0000-000000000014', '10000000-0000-0000-0000-000000000015', 'like'),
('10000000-0000-0000-0000-000000000015', '10000000-0000-0000-0000-000000000014', 'like'), -- Dẫn đến match
('10000000-0000-0000-0000-000000000016', '10000000-0000-0000-0000-000000000019', 'like'),
('10000000-0000-0000-0000-000000000019', '10000000-0000-0000-0000-000000000016', 'like'), -- Dẫn đến match
('10000000-0000-0000-0000-000000000017', '10000000-0000-0000-0000-000000000013', 'super_like'),
('10000000-0000-0000-0000-000000000013', '10000000-0000-0000-0000-000000000017', 'pass'),
('10000000-0000-0000-0000-000000000010', '10000000-0000-0000-0000-000000000008', 'like'),
('10000000-0000-0000-0000-000000000008', '10000000-0000-0000-0000-000000000010', 'like'), -- Dẫn đến match
('10000000-0000-0000-0000-000000000005', '10000000-0000-0000-0000-000000000003', 'like'),
('10000000-0000-0000-0000-000000000006', '10000000-0000-0000-0000-000000000003', 'like'),
('10000000-0000-0000-0000-000000000007', '10000000-0000-0000-0000-000000000013', 'pass'),
('10000000-0000-0000-0000-000000000009', '10000000-0000-0000-0000-000000000015', 'like'),
('10000000-0000-0000-0000-000000000011', '10000000-0000-0000-0000-000000000019', 'pass'),
('10000000-0000-0000-0000-000000000012', '10000000-0000-0000-0000-000000000008', 'like');

-- 6. Thêm 20 Matches (Được sinh ra khi 2 người cùng like nhau ở bảng Swipes)
-- Có thể thêm trực tiếp 20 bản ghi test, nhớ nguyên tắc user_1_id < user_2_id
INSERT INTO matches (id, user_1_id, user_2_id, status) VALUES
(UUID(), '10000000-0000-0000-0000-000000000002', '10000000-0000-0000-0000-000000000003', 'active'),
(UUID(), '10000000-0000-0000-0000-000000000002', '10000000-0000-0000-0000-000000000008', 'active'),
(UUID(), '10000000-0000-0000-0000-000000000014', '10000000-0000-0000-0000-000000000015', 'active'),
(UUID(), '10000000-0000-0000-0000-000000000016', '10000000-0000-0000-0000-000000000019', 'active'),
(UUID(), '10000000-0000-0000-0000-000000000008', '10000000-0000-0000-0000-000000000010', 'unmatched'),
(UUID(), '10000000-0000-0000-0000-000000000004', '10000000-0000-0000-0000-000000000008', 'active'),
(UUID(), '10000000-0000-0000-0000-000000000007', '10000000-0000-0000-0000-000000000015', 'active'),
(UUID(), '10000000-0000-0000-0000-000000000009', '10000000-0000-0000-0000-000000000013', 'active'),
(UUID(), '10000000-0000-0000-0000-000000000011', '10000000-0000-0000-0000-000000000015', 'active'),
(UUID(), '10000000-0000-0000-0000-000000000012', '10000000-0000-0000-0000-000000000019', 'unmatched'),
(UUID(), '10000000-0000-0000-0000-000000000001', '10000000-0000-0000-0000-000000000003', 'active'),
(UUID(), '10000000-0000-0000-0000-000000000002', '10000000-0000-0000-0000-000000000013', 'active'),
(UUID(), '10000000-0000-0000-0000-000000000003', '10000000-0000-0000-0000-000000000010', 'active'),
(UUID(), '10000000-0000-0000-0000-000000000004', '10000000-0000-0000-0000-000000000015', 'active'),
(UUID(), '10000000-0000-0000-0000-000000000005', '10000000-0000-0000-0000-000000000008', 'active'),
(UUID(), '10000000-0000-0000-0000-000000000006', '10000000-0000-0000-0000-000000000019', 'unmatched'),
(UUID(), '10000000-0000-0000-0000-000000000007', '10000000-0000-0000-0000-000000000013', 'active'),
(UUID(), '10000000-0000-0000-0000-000000000009', '10000000-0000-0000-0000-000000000015', 'active'),
(UUID(), '10000000-0000-0000-0000-000000000011', '10000000-0000-0000-0000-000000000019', 'active'),
(UUID(), '10000000-0000-0000-0000-000000000012', '10000000-0000-0000-0000-000000000013', 'active');

-- 7. Thêm 20 User Reports (Báo cáo hành vi nguy hiểm/tin nhắn thù địch)
-- Lưu ý: Các lý do báo cáo này tương đồng với các nhãn mà các bộ dữ liệu phát hiện hành vi nguy hiểm (như ViHSD, ViCTSD) hướng tới.
INSERT INTO user_reports (id, reporter_id, reported_id, reason, description, status) VALUES
(UUID(), '10000000-0000-0000-0000-000000000002', '10000000-0000-0000-0000-000000000006', 'Ngôn từ thù địch', 'Dùng từ ngữ lăng mạ trong tin nhắn', 'resolved'),
(UUID(), '10000000-0000-0000-0000-000000000003', '10000000-0000-0000-0000-000000000005', 'Spam/Lừa đảo', 'Gửi link lạ đòi nạp tiền', 'reviewed'),
(UUID(), '10000000-0000-0000-0000-000000000008', '10000000-0000-0000-0000-000000000006', 'Quấy rối/Bắt nạt', 'Gửi quá nhiều tin nhắn làm phiền', 'pending'),
(UUID(), '10000000-0000-0000-0000-000000000013', '10000000-0000-0000-0000-000000000006', 'Phân biệt vùng miền', 'Chửi thề và phân biệt vùng miền nặng', 'resolved'),
(UUID(), '10000000-0000-0000-0000-000000000015', '10000000-0000-0000-0000-000000000005', 'Tài khoản giả mạo', 'Dùng ảnh người nổi tiếng', 'pending'),
(UUID(), '10000000-0000-0000-0000-000000000019', '10000000-0000-0000-0000-000000000006', 'Ngôn từ thù địch', 'Xúc phạm giới tính', 'resolved'),
(UUID(), '10000000-0000-0000-0000-000000000004', '10000000-0000-0000-0000-000000000009', 'Nội dung phản cảm', 'Đăng ảnh nhạy cảm lên bio', 'reviewed'),
(UUID(), '10000000-0000-0000-0000-000000000007', '10000000-0000-0000-0000-000000000010', 'Spam', 'Gửi link mua bán', 'dismissed'),
(UUID(), '10000000-0000-0000-0000-000000000011', '10000000-0000-0000-0000-000000000012', 'Quấy rối', 'Làm phiền liên tục', 'pending'),
(UUID(), '10000000-0000-0000-0000-000000000014', '10000000-0000-0000-0000-000000000005', 'Lừa đảo', 'Kêu gọi từ thiện ảo', 'reviewed'),
(UUID(), '10000000-0000-0000-0000-000000000002', '10000000-0000-0000-0000-000000000018', 'Ngôn từ thù địch', 'Chửi bậy', 'pending'),
(UUID(), '10000000-0000-0000-0000-000000000003', '10000000-0000-0000-0000-000000000017', 'Tài khoản giả mạo', 'Nghi ngờ nick ảo', 'dismissed'),
(UUID(), '10000000-0000-0000-0000-000000000010', '10000000-0000-0000-0000-000000000016', 'Quấy rối', 'Ép xin số điện thoại', 'pending'),
(UUID(), '10000000-0000-0000-0000-000000000015', '10000000-0000-0000-0000-000000000020', 'Spam', 'Nhắn tin quá nhiều', 'reviewed'),
(UUID(), '10000000-0000-0000-0000-000000000019', '10000000-0000-0000-0000-000000000008', 'Ngôn từ thù địch', 'Nói xấu người khác', 'pending'),
(UUID(), '10000000-0000-0000-0000-000000000012', '10000000-0000-0000-0000-000000000004', 'Lừa đảo', 'Mời tải app cá cược', 'resolved'),
(UUID(), '10000000-0000-0000-0000-000000000013', '10000000-0000-0000-0000-000000000007', 'Quấy rối', 'Nhắn tin lúc nửa đêm', 'dismissed'),
(UUID(), '10000000-0000-0000-0000-000000000014', '10000000-0000-0000-0000-000000000009', 'Nội dung phản cảm', 'Gửi ảnh nhạy cảm', 'resolved'),
(UUID(), '10000000-0000-0000-0000-000000000017', '10000000-0000-0000-0000-000000000011', 'Tài khoản giả mạo', 'Giả danh ca sĩ', 'reviewed'),
(UUID(), '10000000-0000-0000-0000-000000000018', '10000000-0000-0000-0000-000000000010', 'Ngôn từ thù địch', 'Công kích cá nhân', 'pending');

-- 8. Thêm 20 Advertisements (Quảng cáo của Admin)
INSERT INTO advertisements (id, title, image_url, target_url, display_position, clicks) VALUES
(UUID(), 'Giày thể thao Nike', 's3://ads/nike.jpg', 'https://nike.com', 'home_feed', 120),
(UUID(), 'Khóa học Node.js', 's3://ads/nodejs.jpg', 'https://course.com', 'home_feed', 340),
(UUID(), 'Trà sữa Tocotoco', 's3://ads/toco.jpg', 'https://tocotoco.com', 'dating_swipe', 56),
(UUID(), 'Nước hoa Charme', 's3://ads/charme.jpg', 'https://charme.com', 'messages', 89),
(UUID(), 'Vé xem phim CGV', 's3://ads/cgv.jpg', 'https://cgv.vn', 'dating_swipe', 400),
(UUID(), 'Điện thoại iPhone 16', 's3://ads/ip16.jpg', 'https://apple.com', 'home_feed', 1020),
(UUID(), 'Laptop Dell XPS', 's3://ads/dell.jpg', 'https://dell.com', 'home_feed', 230),
(UUID(), 'Mỹ phẩm Innisfree', 's3://ads/innis.jpg', 'https://innisfree.vn', 'dating_swipe', 450),
(UUID(), 'Tinder Plus', 's3://ads/tinder.jpg', 'https://tinder.com', 'messages', 12),
(UUID(), 'Shopee Sale 4.4', 's3://ads/shopee.jpg', 'https://shopee.vn', 'home_feed', 890),
(UUID(), 'Tour du lịch Đà Nẵng', 's3://ads/tour.jpg', 'https://travel.com', 'dating_swipe', 67),
(UUID(), 'Nhà hàng GoGi', 's3://ads/gogi.jpg', 'https://gogi.vn', 'messages', 140),
(UUID(), 'Tai nghe Sony', 's3://ads/sony.jpg', 'https://sony.com', 'home_feed', 205),
(UUID(), 'Khóa học Tiếng Anh', 's3://ads/english.jpg', 'https://english.com', 'dating_swipe', 300),
(UUID(), 'Sách kỹ năng sống', 's3://ads/book.jpg', 'https://tiki.vn', 'home_feed', 150),
(UUID(), 'Gym Cali', 's3://ads/gym.jpg', 'https://cali.vn', 'dating_swipe', 220),
(UUID(), 'Cà phê Highland', 's3://ads/highland.jpg', 'https://highlandscoffee.com.vn', 'messages', 310),
(UUID(), 'Grab Food', 's3://ads/grab.jpg', 'https://grab.com', 'home_feed', 480),
(UUID(), 'Spotify Premium', 's3://ads/spotify.jpg', 'https://spotify.com', 'dating_swipe', 500),
(UUID(), 'Netflix 4K', 's3://ads/netflix.jpg', 'https://netflix.com', 'home_feed', 600);