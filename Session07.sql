CREATE DATABASE BTTH;
USE BTTH;

CREATE TABLE courses (
    cou_id int primary key auto_increment,
    cou_name varchar(100) not null,
    cou_duration varchar(50),
    cou_status enum('active', 'inactive') default 'active'
);

CREATE TABLE subjects (
    sub_id char(5) primary key,
    sub_name varchar(100) not null,
    sub_credits int not null check (sub_credits > 0),
    sub_status enum('active', 'inactive') default 'active',
    cou_id int,

    foreign key (cou_id) references courses(cou_id)
);

CREATE TABLE students (
    stu_id char(5) primary key,
    stu_name varchar(100) not null,
    stu_birth int not null,
    gender enum('male', 'female', 'other'),
    phone varchar(15),
    address varchar(255),
    stu_status enum('studying', 'paused', 'suspended', 'graduated') default 'studying'
);

CREATE TABLE enrollments (
    enrollment_id int primary key auto_increment,
    stu_id char(5) not null,
    sub_id char(5) not null,
    score decimal(4,2),
    enrollment_date date default (current_date()),

    foreign key (stu_id) references students(stu_id),
    foreign key (sub_id) references subjects(sub_id)
);

CREATE TABLE cards (
    card_id int primary key auto_increment,
    stu_id char(5) not null unique,
    citizen_id varchar(20) not null unique,
    issue_date date,
    issue_place varchar(100),
    foreign key (stu_id) references students(stu_id)
);



-- 2A

INSERT INTO courses (cou_name, cou_duration, cou_status) VALUES
('Web Development', '6 months', 'active'),
('Data Science', '8 months', 'active'),
('Mobile App', '5 months', 'inactive'),
('AI Basic', '7 months', 'active'),
('Cyber Security', '6 months', 'inactive');

INSERT INTO subjects (sub_id, sub_name, sub_credits, sub_status, cou_id) VALUES
('MH01', 'HTML CSS', 3, 'active', 1),
('MH02', 'JavaScript', 4, 'active', 1),
('MH03', 'Python', 3, 'active', 2),
('MH04', 'Machine Learning', 4, 'inactive', 4),
('MH05', 'Network Security', 3, 'active', 5);

INSERT INTO students (stu_id, stu_name, stu_birth, gender, phone, address, stu_status) VALUES
('SV001', 'Nguyen Van A', 2002, 'male', '0123456789', 'Ha Noi', 'studying'),
('SV002', 'Tran Thi B', 2001, 'female', '0987654321', 'Hai Phong', 'studying'),
('SV003', 'Le Van C', 2000, 'male', '0911222333', 'Da Nang', 'paused'),
('SV004', 'Pham Thi D', 2002, 'female', '0933444555', 'HCM', 'studying'),
('SV005', 'Hoang Van E', 1999, 'male', '0966777888', 'Ha Noi', 'graduated');

INSERT INTO enrollments (stu_id, sub_id, score, enrollment_date) VALUES
('SV001', 'MH01', 6.5, '2024-01-10'),
('SV001', 'MH01', 8.0, '2024-03-15'),
('SV002', 'MH02', 7.0, '2024-02-20'),
('SV003', 'MH03', 5.5, '2024-01-25'),
('SV004', 'MH04', 9.0, '2024-02-28');

INSERT INTO cards (stu_id, citizen_id, issue_date, issue_place) VALUES
('SV001', '001234567890', '2020-01-01', 'Ha Noi'),
('SV002', '001234567891', '2019-05-10', 'Hai Phong'),
('SV003', '001234567892', '2018-07-15', 'Da Nang'),
('SV004', '001234567893', '2021-03-20', 'HCM'),
('SV005', '001234567894', '2017-11-11', 'Ha Noi');

-- 2B

UPDATE subjects
SET sub_name = 'Toán cao cấp',
    sub_credits = 3
WHERE sub_id = 'MH01';


-- 2C
-- DELETE FROM subjects
-- WHERE sub_status = 'inactive';

-- không xóa được khi môn học đó đang được tham chiếu trong bảng enrollments
-- xóa được khi môn học chưa từng được đăng ký,xóa các enrollment liên quan trc

-- 3

/*
Lấy thông tin các sinh viên gồm: mã sinh viên, tên sinh viên, số điện thoại,địa chỉ
 
Bảng sử dụng: students vì cần lấy thông tin sinh viên
*/
SELECT stu_id, stu_name, phone, address
FROM students;


/*
Lấy thông tin các môn học chưa thuộc khóa học gồm: mã khóa học, tên
khóa học, số tín chỉ

Bảng sử dụng: subjects vì cần lấy thông tin môn học
*/
SELECT sub_id, sub_name, sub_credits
FROM subjects
WHERE cou_id is null;


/*
Lấy các mã khóa học đã có môn học

Bảng sử dụng: subjects vì chứa cou_id
cần loại bỏ trùng nên dùng distinct
*/
SELECT DISTINCT cou_id
FROM subjects
WHERE cou_id is not null;

/*
Lấy thông tin các đăng ký gồm: mã sinh viên, tên sinh viên, ngày đăng ký,
tên môn học đăng ký, điểm môn học, số căn cước công dân sắp xếp theo
năm sinh giảm dần

Bảng sử dụng: students vì chứa mã sinh viên, tên sinh viên, năm sinh
				enrollments vì chứa ngày đăng ký, điểm 
				subjects vì chứa tên môn học
                cards vì chứa số cccd
Cần join các bảng theo stu_id và sub_id

*/
SELECT s.stu_id, s.stu_name, e.enrollment_date, sub.sub_name, e.score, c.citizen_id
FROM students s JOIN enrollments e ON s.stu_id = e.stu_id
				JOIN subjects sub ON e.sub_id = sub.sub_id
				JOIN cards c ON s.stu_id = c.stu_id
ORDER BY s.stu_birth DESC;

-- 4
/*
Tính tổng số lần đăng ký của từng môn học

Bảng sử dụng: enrollments vì chứa các lần đăng ký
				subjects để lấy thông tin môn học
sử dụng count() để đếm số lần đăng ký
Nhóm theo sub_id vì cần tính cho từng môn học
*/
SELECT sub.sub_id, sub.sub_name, COUNT(e.enrollment_id) as total_enrollments
FROM subjects sub
JOIN enrollments e ON sub.sub_id = e.sub_id
GROUP BY sub.sub_id, sub.sub_name;


/*
Thống kê số môn học của từng khóa học

Bảng sử dụng: courses vì cần thống kê theo khóa học
				subjects vì chứa các môn học thuộc khóa
Hàm sử dụng: count() để đếm số môn
Nhóm: theo cou_id và cou_name vì cần thống kê cho từng khóa học

*/
SELECT c.cou_id, c.cou_name, COUNT(s.sub_id) AS total_subjects
FROM courses c
LEFT JOIN subjects s ON c.cou_id = s.cou_id
GROUP BY c.cou_id, c.cou_name;


/*
 Tính điểm trung bình của sinh viên (điểm trung bình của tất cả các đăng ký)
 
 Bảng sử dụng: enrollments vì chứa điểm
				students để lấy thông tin sinh viên
Hàm sử dụng: avg() để tính điểm trung bình
Nhóm: theo stu_id và stu_name
*/
SELECT s.stu_id, s.stu_name, avg(e.score) AS avg_score
FROM students s
JOIN enrollments e ON s.stu_id = e.stu_id
GROUP BY s.stu_id, s.stu_name;




/*
Lấy thông tin các môn học có điểm trung bình lớn hơn 5 gồm: mã môn học,
tên môn học, tên khóa học

Bảng sử dụng: subjects vì chứa mã và tên môn học
				enrollments vì chứa điểm để tính trung bình
                courses để lấy tên khóa học
Hàm sử dụng: avg() để tính điểm trung bình
Nhóm: theo sub_id, sub_name, cou_name vì cần tính trung bình cho từng môn
Điều kiện nhóm: avg(score) > 5 nên dùng having
*/
SELECT sub.sub_id, sub.sub_name, c.cou_name
FROM subjects sub JOIN enrollments e ON sub.sub_id = e.sub_id
					LEFT JOIN courses c ON sub.cou_id = c.cou_id
GROUP BY sub.sub_id, sub.sub_name, c.cou_name
HAVING AVG(e.score) > 5;


/*
Lấy thông tin các đăng ký có điểm lớn nhất gồm: mã sinh viên, tên sinh
viên, tên môn học, điểm môn học

Bảng sử dụng: enrollments vì chứa điểm
				students để lấy mã và tên sinh viên
                subjects để lấy tên môn học
max() để tìm điểm lớn nhất
Subquery: cần lấy điểm lớn nhất toàn bảng rồi so sánh
*/
SELECT s.stu_id, s.stu_name, sub.sub_name, e.score
FROM enrollments e JOIN students s ON e.stu_id = s.stu_id
					JOIN subjects sub ON e.sub_id = sub.sub_id
WHERE e.score = 
    (SELECT MAX(score)
    FROM enrollments
);


/*
Lấy thông tin sinh viên đã đăng ký môn học có điểm trung bình lớn nhất
gồm: mã sinh viên, tên sinh viên, tuổi, tên môn học, tên khóa học

Bảng sử dụng: enrollments để tính avg; subjects để lấy môn; students để lấy sinh viên; courses để lấy khóa học
Hàm sử dụng: avg()
Nhóm: theo sub_id
Subquery:
lấy điểm TB từng môn
lấy giá trị max của avg
lọc tất cả môn có avg = max
*/
SELECT s.stu_id, s.stu_name, (YEAR(CURDATE()) - s.stu_birth) AS age, sub.sub_name, c.cou_name
FROM enrollments e
JOIN students s ON e.stu_id = s.stu_id
JOIN subjects sub ON e.sub_id = sub.sub_id
LEFT JOIN courses c ON sub.cou_id = c.cou_id
WHERE e.sub_id IN (
    SELECT sub_id
    FROM (
        SELECT sub_id, AVG(score) AS avg_score
        FROM enrollments
        GROUP BY sub_id
    ) t
    WHERE avg_score in (
        SELECT MAX(avg_score)
        FROM (
            SELECT AVG(score) AS avg_score
            FROM enrollments
            GROUP BY sub_id
        ) x
    )
);

