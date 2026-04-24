-- Tạo Database
CREATE DATABASE IT202_SS9_Hackathon;
USE IT202_SS9_Hackathon;

-- Tạo bảng 
CREATE TABLE Creators (
	creator_id VARCHAR(5) PRIMARY KEY,
    creator_name VARCHAR(100) NOT NULL,
    creator_email VARCHAR(100) NOT NULL UNIQUE,
    creator_phone VARCHAR(15) NOT NULL UNIQUE,
    creator_platform VARCHAR(50) NOT NULL
);

CREATE TABLE Studios (
	studio_id VARCHAR(5) PRIMARY KEY,
    studio_name VARCHAR(100) NOT NULL,
    studio_location VARCHAR(100) NOT NULL,
    hourly_price DECIMAL(10,2) NOT NULL,
    studio_status VARCHAR(20) NOT NULL
);

CREATE TABLE Live_Sessions(
	session_id INT PRIMARY KEY AUTO_INCREMENT,
    creator_id VARCHAR(5) NOT NULL,
    studio_id VARCHAR(5) NOT NULL,
    session_date DATE NOT NULL,
    duration_hour INT NOT NULL,
    FOREIGN KEY (creator_id) REFERENCES Creators(creator_id),
    FOREIGN KEY (studio_id) REFERENCES Studios(studio_id)
);

CREATE TABLE Payments(
	payment_id INT PRIMARY KEY AUTO_INCREMENT,
    session_id INT NOT NULL,
    payment_method VARCHAR(50) NOT NULL,
    payment_amount DECIMAL(10,2) NOT NULL,
    payment_date DATE NOT NULL,
    FOREIGN KEY (session_id) REFERENCES Live_Sessions(session_id)
);

-- Chèn dữ liệu
INSERT INTO Creators 
VALUES
	('CR01', 'Nguyen Van A', 'a@live.com', '0901111111', 'Tiktok'),
    ('CR02', 'Tran Thi B', 'b@live.com', '0902222222', 'Youtube'),
    ('CR03', 'Le Minh C', 'c@live.com', '0903333333', 'Facebook'),
    ('CR04', 'Pham Thi D', 'd@live.com', '0904444444', 'Tiktok'),
    ('CR05', 'Vu Hoang E', 'e@live.com', '0905555555', 'Shopee live');
    
INSERT INTO Studios 
VALUES
	('ST01', 'Studio A', 'Ha Noi', 20, 'Available'),
    ('ST02', 'Studio B', 'HCM', 25, 'Available'),
    ('ST03', 'Studio C', 'Danang', 30, 'Booked'),
    ('ST04', 'Studio D', 'Ha Noi', 22, 'Available'),
    ('ST05', 'Studio E', 'Can Tho', 18, 'Maintenance');
    
INSERT INTO Live_Sessions 
VALUES
	(1, 'CR01', 'ST01', '2025-05-01', 3),
    (2, 'CR02', 'ST02', '2025-05-02', 4),
    (3, 'CR03', 'ST03', '2025-05-03', 2),
    (4, 'CR01', 'ST04', '2025-05-04', 5),
    (5, 'CR05', 'ST02', '2025-05-05', 1);
    
INSERT INTO Payments 
VALUES
	(1, 1, 'Cash', 60, '2025-05-01'),
    (2, 2, 'Credit Card', 100, '2025-05-02'),
    (3, 3, 'Bank Transfer', 60, '2025-05-03'),
    (4, 4, 'Credit Card', 110, '2025-05-04'),
    (5, 5, 'Cash', 25, '2025-05-05');

-- Cập nhật creator_platform của creator CR03 thành "YouTube"
UPDATE Creators
SET creator_platform = 'Youtube'
WHERE creator_id = 'CR03';

-- Do studio ST05 hoạt động trở lại, cập nhật studio_status = 'Available' và giảm hourly_price 10%
UPDATE Studios
SET studio_status = 'Available', hourly_price = hourly_price * 0.9
WHERE studio_id = 'ST05';

-- Xóa các payment có payment_method = 'Cash' và payment_date trước ngày 2025-05-03
DELETE FROM Payments
WHERE payment_method = 'Cash' AND payment_date < '2025-05-03';

-- 2. Truy vấn cơ bản
-- Liệt kê studio có studio_status = 'Available' và hourly_price > 20
SELECT *
FROM Studios
WHERE studio_status = 'Available' AND hourly_price > 20;

-- Lấy thông tin creator (creator_name, creator_phone) có nền tảng là TikTok
SELECT creator_name, creator_phone
FROM Creators
WHERE creator_platform = 'Tiktok';

-- Hiển thị danh sách studio gồm studio_id, studio_name, hourly_price sắp xếp theo giá thuê giảm dần
SELECT studio_id, studio_name, hourly_price
FROM Studios
ORDER BY hourly_price DESC;

-- Lấy 3 payment đầu tiên có payment_method = 'Credit Card'
SELECT *
FROM Payments
WHERE payment_method = 'Credit Card'
LIMIT 3;

-- Hiển thị danh sách creator gồm creator_id, creator_name bỏ qua 2 bản ghi đầu và lấy 2 bản ghi tiếp theo
SELECT creator_id, creator_name
FROM Creators
LIMIT 2 OFFSET 2;


-- 3. Truy vấn nâng cao
-- Hiển thị danh sách livestream gồm: session_id, creator_name, studio_id, duration_hours, payment_amount
SELECT creators_live_sessions.session_id, 
	   creators_live_sessions.creator_name, 
       creators_live_sessions.studio_id, 
       creators_live_sessions.duration_hour, 
       p.payment_amount
FROM (SELECT c.creator_name, l.studio_id, l.duration_hour, l.session_id
	  FROM Creators c 
      JOIN Live_Sessions l
      ON c.creator_id = l.creator_id) AS creators_live_sessions 
JOIN Payments p
ON p.session_id = creators_live_sessions.session_id;


-- Liệt kê tất cả studio và số lần được sử dụng
SELECT s.studio_name, COUNT(s.studio_id)
FROM Studios s
JOIN Live_Sessions l
ON s.studio_id = l.studio_id
GROUP BY s.studio_name;

-- Tính tổng doanh thu theo từng payment_method
SELECT payment_method, SUM(payment_amount) AS total_amount
FROM Payments
GROUP BY payment_method;

-- Thống kê số session của mỗi creator chỉ hiển thị creator có từ 2 session trở lên  
SELECT c.creator_id, COUNT(l.session_id)
FROM Creators c
JOIN Live_Sessions l
ON c.creator_id = l.creator_id
GROUP BY c.creator_id
HAVING COUNT(l.session_id) >= 2;

-- Lấy studio có hourly_price cao hơn mức trung bình của tất cả studio
SELECT * 
FROM Studios
WHERE hourly_price > (SELECT AVG(hourly_price) FROM Studios);

-- Hiển thị creator_name, creator_email của những creator đã từng livestream tại Studio B
SELECT creator_name, creator_email
FROM Creators
WHERE creator_id IN (SELECT creator_id 
					 FROM Live_Sessions l
                     JOIN Studios s
                     ON l.studio_id = s.studio_id
                     WHERE s.studio_name = 'Studio B');

-- Hiển thị báo cáo tổng hợp gồm: session_id, creator_name, studio_id, payment_method, payment_amount
SELECT creators_live_sessions.session_id, 
	   creators_live_sessions.creator_name, 
       creators_live_sessions.studio_id, 
       p.payment_method, 
       p.payment_amount
FROM (SELECT c.creator_name, l.studio_id, l.duration_hour, l.session_id
	  FROM Creators c 
      JOIN Live_Sessions l
      ON c.creator_id = l.creator_id)  AS creators_live_sessions 
JOIN Payments p
ON p.session_id = creators_live_sessions.session_id;


