CREATE DATABASE IF NOT EXISTS StudentManagement;
USE StudentManagement;

-- Xóa các bảng cũ nếu đã tồn tại theo đúng thứ tự ràng buộc khóa ngoại
DROP TABLE IF EXISTS grade_log;
DROP TABLE IF EXISTS grades;
DROP TABLE IF EXISTS subjects;
DROP TABLE IF EXISTS students;

-- Bảng Sinh viên (students)
CREATE TABLE students (
    student_id VARCHAR(5) PRIMARY KEY,
    full_name VARCHAR(50) NOT NULL,
    total_debt DECIMAL(10,2) DEFAULT 0.00
);

-- Bảng Môn học (subjects)
CREATE TABLE subjects (
    subject_id VARCHAR(5) PRIMARY KEY,
    subject_name VARCHAR(50) NOT NULL,
    credits INT,
    CONSTRAINT chk_credits CHECK (credits > 0)
);

-- Bảng Điểm số (grades)
CREATE TABLE grades (
    student_id VARCHAR(5),
    subject_id VARCHAR(5),
    score DECIMAL(4,2),
    PRIMARY KEY (student_id, subject_id),
    FOREIGN KEY (student_id) REFERENCES students(student_id),
    FOREIGN KEY (subject_id) REFERENCES subjects(subject_id)
    -- Ghi chú: Bỏ check constraint cũ của score để trigger Câu 1 tự xử lý ép khoảng điểm
);

-- Bảng Lịch sử sửa điểm (grade_log)
CREATE TABLE grade_log (
    log_id INT PRIMARY KEY AUTO_INCREMENT,
    student_id VARCHAR(5),
    old_score DECIMAL(4,2),
    new_score DECIMAL(4,2),
    change_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (student_id) REFERENCES students(student_id)
);

DELIMITER $$

CREATE TRIGGER tg_check_score
BEFORE INSERT ON grades
FOR EACH ROW
BEGIN
    IF NEW.score < 0 THEN
        SET NEW.score = 0;
    ELSEIF NEW.score > 10 THEN
        SET NEW.score = 10;
    END IF;
END $$

DELIMITER ;

DELIMITER $$

CREATE TRIGGER tg_log_grade_update
AFTER UPDATE ON grades
FOR EACH ROW
BEGIN
    -- Chỉ ghi log khi điểm số thực sự có sự thay đổi
    IF OLD.score <> NEW.score THEN
        INSERT INTO grade_log (student_id, old_score, new_score)
        VALUES (OLD.student_id, OLD.score, NEW.score);
    END IF;
END $$

DELIMITER ;

-- Chèn dữ liệu mẫu cho bảng Sinh viên (students)
INSERT INTO students (student_id, full_name, total_debt) VALUES 
('SV01', 'Le Hoang Nam', 3500000.00),
('SV03', 'Tran Quoc Anh', 0.00),      
('SV04', 'Vu Phuong Thao', 1500000.00);

-- Chèn dữ liệu mẫu cho bảng Môn học (subjects)
INSERT INTO subjects (subject_id, subject_name, credits) VALUES 
('SUB01', 'Database Systems', 3),
('SUB02', 'Java Programming', 4),
('SUB03', 'Web Development', 3);

-- Chèn dữ liệu mẫu cho bảng Điểm số (grades)
INSERT INTO grades (student_id, subject_id, score) VALUES 
('SV01', 'SUB01', 3.50),  
('SV01', 'SUB02', 7.50),  
('SV04', 'SUB01', 5.00);


START TRANSACTION;

-- Bước 1: Thêm sinh viên mới
INSERT INTO students (student_id, full_name) 
VALUES ('SV02', 'Ha Bich Ngoc');

-- Bước 2: Cập nhật nợ học phí cho sinh viên vừa thêm
UPDATE students 
SET total_debt = 5000000.00 
WHERE student_id = 'SV02';

-- Bước 3: Hoàn tất giao dịch
COMMIT;

-- Test Câu 1: Nhập điểm -5 (kỳ vọng tự động ép về 0) và điểm 12 (ép về 10)
INSERT INTO grades (student_id, subject_id, score) VALUES ('SV03', 'SUB01', -5.00);
INSERT INTO grades (student_id, subject_id, score) VALUES ('SV03', 'SUB02', 12.00);

-- Test Câu 3: Cập nhật sửa điểm từ 3.5 thành 6.0 để kích hoạt Log Trigger
UPDATE grades SET score = 6.00 WHERE student_id = 'SV01' AND subject_id = 'SUB01';

-- Xem danh sách sinh viên (Kiểm tra xem SV02 đã có dữ liệu nợ 5tr chưa)
SELECT * FROM students;

-- Xem bảng điểm (Kiểm tra xem SV03 có điểm 0 và 10 do Trigger xử lý không)
SELECT * FROM grades;

-- Xem bảng log lịch sử sửa điểm (Kiểm tra xem việc đổi điểm SV01 đã lưu lại chưa)
SELECT * FROM grade_log;