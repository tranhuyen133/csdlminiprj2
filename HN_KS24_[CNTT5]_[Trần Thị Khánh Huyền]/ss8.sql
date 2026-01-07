CREATE DATABASE IF NOT EXISTS mini_project_ss08;
USE mini_project_ss08;

-- Xóa bảng nếu đã tồn tại (để chạy lại nhiều lần)
DROP TABLE IF EXISTS bookings;
DROP TABLE IF EXISTS rooms;
DROP TABLE IF EXISTS guests;

-- Bảng khách hàng
CREATE TABLE guests (
    guest_id INT PRIMARY KEY AUTO_INCREMENT,
    guest_name VARCHAR(100),
    phone VARCHAR(20)
);

-- Bảng phòng
CREATE TABLE rooms (
    room_id INT PRIMARY KEY AUTO_INCREMENT,
    room_type VARCHAR(50),
    price_per_day DECIMAL(10,0)
);

-- Bảng đặt phòng
CREATE TABLE bookings (
    booking_id INT PRIMARY KEY AUTO_INCREMENT,
    guest_id INT,
    room_id INT,
    check_in DATE,
    check_out DATE,
    FOREIGN KEY (guest_id) REFERENCES guests(guest_id),
    FOREIGN KEY (room_id) REFERENCES rooms(room_id)
);

INSERT INTO guests (guest_name, phone) VALUES
('Nguyễn Văn An', '0901111111'),
('Trần Thị Bình', '0902222222'),
('Lê Văn Cường', '0903333333'),
('Phạm Thị Dung', '0904444444'),
('Hoàng Văn Em', '0905555555');

INSERT INTO rooms (room_type, price_per_day) VALUES
('Standard', 500000),
('Standard', 500000),
('Deluxe', 800000),
('Deluxe', 800000),
('VIP', 1500000),
('VIP', 2000000);

INSERT INTO bookings (guest_id, room_id, check_in, check_out) VALUES
(1, 1, '2024-01-10', '2024-01-12'), -- 2 ngày
(1, 3, '2024-03-05', '2024-03-10'), -- 5 ngày
(2, 2, '2024-02-01', '2024-02-03'), -- 2 ngày
(2, 5, '2024-04-15', '2024-04-18'), -- 3 ngày
(3, 4, '2023-12-20', '2023-12-25'), -- 5 ngày
(3, 6, '2024-05-01', '2024-05-06'), -- 5 ngày
(4, 1, '2024-06-10', '2024-06-11'); -- 1 ngày

-- PHẦN I – TRUY VẤN DỮ LIỆU CƠ BẢN

-- liệt kê tên khách và số điện thoại của tất cả khách hàng
select guest_name, phone
from guests;

-- liệt kê các loại phòng khác nhau trong khách sạn (không trùng)
select distinct room_type
from rooms;

-- hiển thị loại phòng và giá thuê theo ngày, sắp xếp theo giá tăng dần
select room_type, price_per_day
from rooms
order by price_per_day asc;

-- hiển thị các phòng có giá thuê lớn hơn 1.000.000
select room_id, room_type, price_per_day
from rooms
where price_per_day > 1000000;

-- liệt kê các lần đặt phòng diễn ra trong năm 2024 
select booking_id, guest_id, room_id, check_in, check_out
from bookings
where check_in >= '2024-01-01' and check_in < '2025-01-01';

-- cho biết số lượng phòng của từng loại phòng
select room_type, count(*) room_count
from rooms
group by room_type;

-- PHẦN II – TRUY VẤN NÂNG CAO

-- danh sách đặt phòng: Tên khách, loại phòng, ngày nhận phòng
select g.guest_name, r.room_type, b.check_in
from bookings b
join guests g on g.guest_id = b.guest_id
join rooms r on r.room_id = b.room_id;

-- mỗi khách đã đặt phòng bao nhiêu lần
select g.guest_id, g.guest_name, count(b.booking_id) booking_count
from guests g
left join bookings b on b.guest_id = g.guest_id
group by g.guest_id, g.guest_name;

--  doanh thu của mỗi phòng
select r.room_id, r.room_type,
       sum((b.check_out - b.check_in) * r.price_per_day) revenue
from rooms r
left join bookings b on b.room_id = r.room_id
group by r.room_id, r.room_type;

--  tổng doanh thu của từng loại phòng 
select r.room_type,
       sum((to_days(b.check_out) - to_days(b.check_in)) * r.price_per_day) total_revenue
from rooms r
left join bookings b on b.room_id = r.room_id
group by r.room_type;

-- khách đặt từ 2 lần trở lên
select g.guest_id, g.guest_name, count(b.booking_id) booking_count
from guests g
join bookings b on b.guest_id = g.guest_id
group by g.guest_id, g.guest_name
having count(b.booking_id) >= 2;

-- loại phòng có số lượt đặt nhiều nhất

select r.room_type, count(*)  booking_count
from bookings b
join rooms r on r.room_id = b.room_id
group by r.room_type
order by booking_count desc
limit 1;

-- PHẦN III – TRUY VẤN LỒNG

-- phòng có giá cao hơn giá trung bình của tất cả phòng
select room_id, room_type, price_per_day
from rooms
where price_per_day > (select avg (price_per_day) from rooms);

-- khách chưa từng đặt phòng
select g.guest_id, g.guest_name, g.phone
from guests g
left join bookings b on b.guest_id = g.guest_id
where b.booking_id is null;

-- phòng được đặt nhiều lần nhất (theo room_id)
select r.room_id, r.room_type, COUNT(b.booking_id) booking_count
from rooms r
join bookings b on b.room_id = r.room_id
group by r.room_id, r.room_type
order by booking_count desc
limit 1;





