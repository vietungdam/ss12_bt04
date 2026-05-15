CREATE DATABASE cntt;
USE cntt;

CREATE TABLE Appointments (
    appointment_id INT PRIMARY KEY AUTO_INCREMENT,
    doctor_id INT NOT NULL,
    appointment_time DATETIME NOT NULL,
    status VARCHAR(20) NOT NULL
);

DELIMITER $$

CREATE TRIGGER trg_prevent_double_booking_insert
BEFORE INSERT ON Appointments
FOR EACH ROW
BEGIN
    IF EXISTS (
        SELECT 1
        FROM Appointments
        WHERE doctor_id = NEW.doctor_id
          AND appointment_time = NEW.appointment_time
          AND status != 'Cancelled'
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Lỗi: Bác sĩ đã có lịch hẹn vào khung giờ này';
    END IF;
END$$

DELIMITER ;

DELIMITER $$

CREATE TRIGGER trg_prevent_double_booking_update
BEFORE UPDATE ON Appointments
FOR EACH ROW
BEGIN
    IF EXISTS (
        SELECT 1
        FROM Appointments
        WHERE doctor_id = NEW.doctor_id
          AND appointment_time = NEW.appointment_time
          AND status != 'Cancelled'
          AND appointment_id != NEW.appointment_id
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Lỗi: Bác sĩ đã có lịch hẹn vào khung giờ này';
    END IF;
END$$

DELIMITER ;
-- khung gio trong
INSERT INTO Appointments (doctor_id, appointment_time, status) 
VALUES (1, '2026-06-01 08:00:00', 'Pending');

-- khung gio ban
INSERT INTO Appointments (doctor_id, appointment_time, status) 
VALUES (1, '2026-06-01 08:00:00', 'Pending');

-- khung gio dang co ca cancell
INSERT INTO Appointments (doctor_id, appointment_time, status) 
VALUES (2, '2026-06-01 09:00:00', 'Cancelled');

INSERT INTO Appointments (doctor_id, appointment_time, status) 
VALUES (2, '2026-06-01 09:00:00', 'Pending');

-- cap nhap pending qua complete
UPDATE Appointments 
SET status = 'Completed' 
WHERE appointment_id = 1;