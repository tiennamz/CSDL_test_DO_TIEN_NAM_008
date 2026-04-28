CREATE DATABASE test;
USE test;

-- 1.  Bảng ParkingSlots (Vị trí đỗ xe) 
CREATE TABLE ParkingSlots(
	slot_id VARCHAR(5) PRIMARY KEY,
    floor INT NOT NULL,
    slot_type VARCHAR(20) NOT NULL CHECK(slot_type IN ('Car', 'Motorbike')),
    is_occupied BOOLEAN NOT NULL

);

-- 2. Bảng Vehicles (Thông tin xe) 
CREATE TABLE Vehicles(
	vehicle_id VARCHAR(10) PRIMARY KEY,
    vehicle_type VARCHAR(20) NOT NULL CHECK(vehicle_type IN ('Car', 'Motorbike')),
	owner_name VARCHAR(100),
    color VARCHAR(20) NOT NULL

);

-- 3. Bảng Tickets (Thẻ gửi xe/Vé) 
CREATE TABLE Tickets(
	ticket_id INT PRIMARY KEY AUTO_INCREMENT,
	vehicle_id VARCHAR(10) NOT NULL,
    FOREIGN KEY (vehicle_id) REFERENCES Vehicles(vehicle_id),
    ticket_type VARCHAR(20) NOT NULL CHECK(ticket_type IN ('Daily', 'Monthly')),
    issue_date DATE NOT NULL  	

);

-- 4. Bảng ParkingLogs (Nhật ký vào/ra) 
CREATE TABLE ParkingLogs(
	log_id INT PRIMARY KEY AUTO_INCREMENT,
	ticket_id INT NOT NULL,
    FOREIGN KEY (ticket_id) REFERENCES Tickets(ticket_id),
	slot_id VARCHAR(10) NOT NULL,
    FOREIGN KEY (slot_id) REFERENCES ParkingSlots(slot_id),
	check_in_time DATETIME NOT NULL,
    check_out_time DATETIME DEFAULT NULL,
    fee DECIMAL(10,2) CHECK (fee > 0)
    
);
ALTER TABLE ParkingLogs
DROP CHECK parkinglogs_chk_1;


INSERT INTO parkingslots
VALUES
	('S01', 1, 'Car', 1),
	('S02', 1, 'Car', 0),
	('S03', 2, 'Motorbike', 1),
	('S04', 2, 'Motorbike', 1),
	('S05', 1, 'Car', 0);

INSERT INTO Vehicles
VALUES
	('29A-12345', 'Car', 'Nguyễn Văn An', 'Black'),
	('30H-67890', 'Car', 'Trần Thị Bình', 'White'),
	('29F-11122', 'Motorbike', 'Lê Văn Cường', 'Blue'),
	('29K-55566', 'Motorbike', 'Phạm Minh Dũng', 'Red');
    
INSERT INTO Tickets
VALUES
	(1, '29A-12345', 'Monthly', '2025-01-01'),
	(2, '30H-67890', 'Daily', '2025-11-10'),
	(3, '29F-11122', 'Daily', '2025-11-10'),
	(4, '29K-55566', 'Monthly', '2025-02-15');

INSERT INTO ParkingLogs
VALUES
	(1, 1, 'S01', '2025-11-10 08:00:00', '2025-11-10 12:00:00', 40000.00),
	(2, 2, 'S02', '2025-11-10 09:00:00', NULL, NULL),
	(3, 3, 'S03', '2025-11-10 10:00:00', '2025-11-10 18:00:00', 16000.00),
	(4, 4, 'S04', '2025-11-11 07:00:00', NULL, NULL);

-- Xe tại log_id = 2 đã ra vào lúc '2025-11-10 15:00:00', tính phí 60,000 và cập nhật check_out_time, fee.
UPDATE parkinglogs
SET check_out_time = '2025-11-10 15:00:00', fee = 60000
WHERE log_id = 2;

-- Cập nhật is_occupied = 0 cho vị trí S01 vì xe đã rời bãi.
UPDATE parkingslots
SET is_occupied = 0
WHERE slot_id = 'S01';

-- Xóa tất cả các thông tin xe (Vehicles) không có thẻ gửi xe (Tickets) nào.
DELETE FROM Vehicles
WHERE vehicle_id NOT IN (
	SELECT vehicle_id
    FROM tickets
);

-- Thêm ràng buộc cho cột floor: tầng gửi xe phải >= 1.
ALTER TABLE parkingslots
ADD CONSTRAINT floor_ckt_1 CHECK(floor >= 1);

-- Thiết lập giá trị mặc định cho cột ticket_type là 'Daily'.
ALTER TABLE tickets
MODIFY ticket_type VARCHAR(20) NOT NULL CHECK(ticket_type IN ('Daily', 'Monthly')) DEFAULT 'Daily';

-- Thêm cột last_maintenance (DATE) vào bảng ParkingSlots để ghi nhận ngày bảo trì vị trí đỗ.
ALTER TABLE ParkingSlots
ADD COLUMN last_maintenance DATE;


	-- PHẦN 2: Truy vấn dữ liệu cơ bản (25 điểm)
-- Liệt kê tất cả các vị trí đỗ xe còn trống (is_occupied = 0) ở tầng 1.
SELECT slot_id
FROM parkingslots
WHERE is_occupied = 0 AND floor = 1;


-- Lấy biển số xe và loại xe của tất cả các xe là 'Motorbike'.
SELECT vehicle_id
FROM vehicles
WHERE vehicle_type = 'Motorbike';

-- Hiển thị danh sách nhật ký vào/ra gồm log_id, check_in_time, sắp xếp theo check_in_time mới nhất.
SELECT 
	log_id,
	check_in_time
FROM parkinglogs
ORDER BY check_in_time DESC;

-- Lấy ra 3 vị trí đỗ xe có số tầng (floor) cao nhất.
SELECT slot_id
FROM parkingslots
ORDER BY floor DESC
LIMIT 3;

-- Hiển thị thông tin xe (biển số, màu sắc), bỏ qua xe đầu tiên và lấy 2 xe tiếp theo.
SELECT 
vehicle_id,
color
FROM vehicles
LIMIT 2
OFFSET 2;

-- Cập nhật fee bằng 0 cho tất cả các xe có ticket_type là 'Monthly' (xe tháng không thu phí lượt).
UPDATE parkinglogs
SET fee = 0
WHERE ticket_id IN (
	SELECT ticket_id
	FROM tickets
	WHERE ticket_type = 'Monthly'
);

-- Chuyển đổi toàn bộ owner_name của khách hàng thành chữ in hoa.
UPDATE vehicles
SET owner_name = UPPER(owner_name);

-- Xóa các vị trí đỗ xe loại 'Motorbike' ở tầng 1 (nếu có) và xử lý ràng buộc khóa ngoại.
SHOW CREATE TABLE parkinglogs;
ALTER TABLE parkinglogs
DROP CONSTRAINT parkinglogs_ibfk_1,
DROP CONSTRAINT parkinglogs_ibfk_2,
ADD CONSTRAINT FOREIGN KEY (ticket_id) REFERENCES Tickets(ticket_id) ON DELETE CASCADE,
ADD CONSTRAINT FOREIGN KEY (slot_id) REFERENCES ParkingSlots(slot_id) ON DELETE CASCADE;

DELETE FROM parkingslots
WHERE slot_type ='Motorbike' AND floor = 1;

	-- PHẦN 3: Truy vấn dữ liệu nâng cao (30 điểm)
-- Hiển thị log_id, vehicle_id, slot_id, check_in_time của những xe đang ở trong bãi (check_out_time IS NULL).
SELECT 
	log_id,
	vehicle_id,
	check_in_time
FROM parkinglogs p
INNER JOIN tickets t
ON t.ticket_id = p.ticket_id
WHERE check_out_time IS NULL;

-- Liệt kê toàn bộ vị trí đỗ (slot_id) và số lần vị trí đó đã được sử dụng để đỗ xe. Hiển thị cả những vị trí chưa từng được sử dụng.
SELECT 
	ps.slot_id,
	COUNT(pl.slot_id) AS num_of_use
FROM parkingslots ps
LEFT JOIN parkinglogs pl
ON ps.slot_id = pl.slot_id
GROUP BY slot_id;

-- Tính tổng doanh thu (fee) thu được theo từng loại xe ('Car' vs 'Motorbike').
SELECT 
	ps.slot_type,
	SUM(pl.fee) AS total_money
FROM parkingslots ps
INNER JOIN parkinglogs pl
ON ps.slot_id = pl.slot_id
GROUP BY ps.slot_type;

-- Thống kê số lượng lượt gửi xe của từng thẻ (ticket_id). Chỉ hiển thị những thẻ đã gửi từ 2 lần trở lên.
SELECT 
	ticket_id,
	COUNT(ticket_id) AS num_of_parking
FROM parkinglogs
GROUP BY ticket_id
HAVING COUNT(*) > 2;

-- Tìm các lượt gửi xe có phí (fee) cao hơn mức phí trung bình của tất cả các lượt gửi đã thanh toán.Tìm các lượt gửi xe có phí (fee) cao hơn mức phí trung bình của tất cả các lượt gửi đã thanh toán.
SELECT ticket_id
FROM parkinglogs
WHERE fee > (
	SELECT AVG(fee)
	FROM parkinglogs
);

-- Hiển thị biển số xe (vehicle_id) và tên chủ xe đã từng đỗ tại vị trí "S03".
SELECT vehicle_id,owner_name
FROM vehicles
WHERE vehicle_id IN (
	-- id xe do tai S03
	SELECT vehicle_id
	FROM tickets
	WHERE ticket_id IN (
	-- id ve do tai S03 
		SELECT ticket_id
		FROM parkinglogs
		WHERE slot_id = 'S03'
	)
);

-- Liệt kê các xe đã gửi trong bãi quá 8 tiếng (Dựa trên check_out_time và check_in_time).
SELECT vehicle_id
FROM tickets	
WHERE ticket_id IN (
	-- id ve 
	SELECT ticket_id
	FROM parkinglogs
	WHERE TIMESTAMPDIFF(HOUR, check_in_time, IFNULL(check_out_time, CURRENT_TIMESTAMP())) > 8

);

--  Tính tổng phí gửi xe dựa trên quy tắc: Nếu là xe 'Car' thì 10,000/giờ, xe 'Motorbike' thì 2,000/giờ. (Tiền = Số giờ * Đơn giá).
SELECT 
log_id,
CASE 
	WHEN vehicle_type = 'Car' THEN TIMESTAMPDIFF(HOUR, check_in_time, IFNULL(check_out_time, CURRENT_TIMESTAMP())) * 10000
    WHEN vehicle_type = 'Motorbike' THEN TIMESTAMPDIFF(HOUR, check_in_time, IFNULL(check_out_time, CURRENT_TIMESTAMP())) * 2000
END AS total_money
FROM parkinglogs pl
INNER JOIN tickets t 
ON pl.ticket_id = t.ticket_id
INNER JOIN vehicles v
ON t.vehicle_id = v.vehicle_id

