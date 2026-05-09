CREATE DATABASE RikkeiClinicDB;
USE RikkeiClinicDB;

CREATE TABLE Patients (
    patient_id INT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    phone VARCHAR(15) UNIQUE NOT NULL,
    date_of_birth DATE
);

CREATE TABLE Employees (
    employee_id INT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    position VARCHAR(50) NOT NULL,
    salary DECIMAL(18,2) NOT NULL
);

CREATE TABLE Departments (
    dept_id INT PRIMARY KEY,
    dept_name VARCHAR(100) NOT NULL
);

CREATE TABLE Beds (
    bed_id INT PRIMARY KEY,
    dept_id INT NOT NULL,
    patient_id INT DEFAULT NULL,
    FOREIGN KEY (dept_id) REFERENCES Departments(dept_id),
    FOREIGN KEY (patient_id) REFERENCES Patients(patient_id)
);

CREATE TABLE Appointments (
    appointment_id INT PRIMARY KEY,
    patient_id INT NOT NULL,
    doctor_id INT NOT NULL,
    appointment_date DATETIME NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'Pending',
    FOREIGN KEY (patient_id) REFERENCES Patients(patient_id),
    FOREIGN KEY (doctor_id) REFERENCES Employees(employee_id)
);

INSERT INTO Patients (patient_id, full_name, phone, date_of_birth) VALUES
(1, 'Nguyen Van An', '0901111222', '1990-05-15'),
(2, 'Tran Thi Binh', '0912222333', '1985-08-20'),
(3, 'Le Hoang Cuong', '0923333444', '2000-12-01');

INSERT INTO Employees (employee_id, full_name, position, salary) VALUES
(101, 'Dr. Hoang Minh', 'Doctor', 20000.00),
(102, 'Dr. Lan Anh', 'Doctor', 25000.00),
(103, 'Nurse Thu Ha', 'Nurse', 12000.00);

INSERT INTO Departments (dept_id, dept_name) VALUES
(1, 'Khoa Ngoai'),
(2, 'Khoa Noi'),
(3, 'Khoa ICU');

INSERT INTO Beds (bed_id, dept_id, patient_id) VALUES
(101, 1, 1),
(201, 2, NULL),
(301, 3, 2);

INSERT INTO Appointments (appointment_id, patient_id, doctor_id, appointment_date, status) VALUES
(104, 1, 101, '2026-06-10 08:30:00', 'Pending'),
(105, 2, 102, '2026-05-01 09:00:00', 'Completed'),
(106, 3, 101, '2026-05-02 10:00:00', 'Cancelled');
-- PHẦN A: PHÂN TÍCH LỖI
-- Trigger sai logic của lập trình viên cũ
DELIMITER //

CREATE TRIGGER PreventPastAppointments
BEFORE UPDATE ON Appointments
FOR EACH ROW
BEGIN
    IF OLD.appointment_date < NOW() THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Khong duoc doi lich ve qua khu';
    END IF;
END//

DELIMITER ;

-- Câu lệnh UPDATE tái hiện lỗi
-- Dời lịch appointment_id = 104 về quá khứ
UPDATE Appointments
SET appointment_date = '2025-01-10 09:00:00'
WHERE appointment_id = 104;

-- Kiểm tra dữ liệu sau khi update
SELECT * FROM Appointments;
-- GIẢI THÍCH LỖI
/*
OLD.appointment_date:
Là ngày giờ khám cũ trước khi cập nhật.

NEW.appointment_date:
Là ngày giờ khám mới sau khi người dùng sửa.

Trigger cũ kiểm tra OLD.appointment_date < NOW()
nên chỉ kiểm tra lịch cũ có ở quá khứ hay không.
Trong khi cần kiểm tra NEW.appointment_date.

Vì vậy người dùng vẫn có thể cập nhật lịch mới về quá khứ
mà trigger không chặn.
*/
-- PHẦN B: SỬA CHỮA MÃ NGUỒN

-- Xóa trigger cũ
DROP TRIGGER IF EXISTS PreventPastAppointments;

-- Tạo lại trigger đúng logic
DELIMITER //

CREATE TRIGGER PreventPastAppointments
BEFORE UPDATE ON Appointments
FOR EACH ROW
BEGIN

    -- Kiểm tra ngày mới có nhỏ hơn thời điểm hiện tại hay không
    IF NEW.appointment_date < NOW() THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Khong duoc doi lich kham ve qua khu';

    END IF;

END//

DELIMITER ;
-- TEST LẠI HỆ THỐNG

-- Test 1: Update về quá khứ -> bị chặn
UPDATE Appointments
SET appointment_date = '2024-01-01 08:00:00'
WHERE appointment_id = 104;

-- Test 2: Update về tương lai -> hợp lệ
UPDATE Appointments
SET appointment_date = '2026-12-20 10:00:00'
WHERE appointment_id = 104;

-- Kiểm tra kết quả cuối cùng
SELECT * FROM Appointments;