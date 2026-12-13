use hospital_management;
show tables;
select * from department;

/*    Task 1      */
-- CONCAT 
SELECT CONCAT(name, ' (', specialization, ')') AS doctor_display
FROM Doctor;
-- SUBSTR
SELECT name, phone, SUBSTR(phone, 1, 4) AS phone_prefix
FROM Doctor;
-- CUR_DATE
SELECT CURRENT_DATE();
-- NOW()
SELECT NOW();

-- TASK 2 
-- INNER JOIN
SELECT d.name AS doctor_name, dept.dept_name
FROM Doctor d
INNER JOIN Department dept ON d.dept_id = dept.dept_id;

-- 2
SELECT a.appointment_id, p.name AS patient_name, d.name AS doctor_name, a.appt_date, a.status
FROM Appointment a
INNER JOIN Patient p ON a.patient_id = p.patient_id
INNER JOIN Doctor d ON a.doctor_id = d.doctor_id;

-- LEFT JOIN
SELECT p.patient_id, p.name, b.amount, b.payment_status
FROM Patient p
LEFT JOIN Billing b ON p.patient_id = b.patient_id;

-- 2 
SELECT d.name, COUNT(a.appointment_id) AS total_appointments
FROM Doctor d
LEFT JOIN Appointment a ON d.doctor_id = a.doctor_id
GROUP BY d.doctor_id, d.name;


-- RIGHT JOIN
SELECT r.room_id, r.room_type, ad.admission_id, ad.admit_date
FROM Admission ad
RIGHT JOIN Room r ON ad.room_id = r.room_id;

-- 2
SELECT dept.dept_name, d.name AS doctor_name
FROM Doctor d
RIGHT JOIN Department dept ON d.dept_id = dept.dept_id;


-- UNION JOIN
SELECT p.patient_id, p.name, a.appointment_id, a.appt_date
FROM Patient p
LEFT JOIN Appointment a ON p.patient_id = a.patient_id

UNION

SELECT p.patient_id, p.name, a.appointment_id, a.appt_date
FROM Patient p
RIGHT JOIN Appointment a ON p.patient_id = a.patient_id;

-- 2 
SELECT d.doctor_id, d.name, ad.admission_id, ad.admit_date
FROM Doctor d
LEFT JOIN Admission ad ON d.doctor_id = ad.doctor_id

UNION

SELECT d.doctor_id, d.name, ad.admission_id, ad.admit_date
FROM Doctor d
RIGHT JOIN Admission ad ON d.doctor_id = ad.doctor_id;

-- TASK 3
-- GROUPBY WITH JOINS
-- 1
SELECT d.name AS doctor_name, COUNT(a.appointment_id) AS total_appointments
FROM Doctor d
JOIN Appointment a ON d.doctor_id = a.doctor_id
GROUP BY d.doctor_id, d.name
ORDER BY total_appointments DESC;

-- 2
SELECT p.name AS patient_name, COUNT(a.appointment_id) AS appt_count
FROM Patient p
JOIN Appointment a ON p.patient_id = a.patient_id
GROUP BY p.patient_id, p.name
HAVING COUNT(a.appointment_id) > 2
ORDER BY appt_count DESC;

-- 3
SELECT b.payment_status, COUNT(*) AS bill_count, AVG(b.amount) AS avg_amount
FROM Billing b
JOIN Patient p ON b.patient_id = p.patient_id
GROUP BY b.payment_status;

-- TASK 4
-- ALTER
ALTER TABLE Patient ADD COLUMN email VARCHAR(100);

ALTER TABLE Doctor ADD COLUMN years_experience INT DEFAULT 0;

-- 2
ALTER TABLE Doctor MODIFY COLUMN phone VARCHAR(20);

ALTER TABLE Patient MODIFY COLUMN address VARCHAR(255) NOT NULL;

-- 3
ALTER TABLE Room CHANGE COLUMN charge_per_day daily_charge DECIMAL(10,2) NOT NULL;

-- STORED PROCEDURES
-- TASK 1
DELIMITER //
CREATE PROCEDURE GetPatientAppointments(IN pid INT)
BEGIN
    SELECT a.appointment_id, d.name AS doctor_name, a.appt_date, a.status
    FROM Appointment a
    JOIN Doctor d ON a.doctor_id = d.doctor_id
    WHERE a.patient_id = pid;
END //
DELIMITER ;

call GetpatientAppointments(5);

-- 2
DELIMITER //
CREATE PROCEDURE GetTotalRevenue(OUT total DECIMAL(10,2))
BEGIN
    SELECT SUM(amount) INTO total FROM Billing WHERE payment_status = 'Paid';
END //
DELIMITER ;

call GetTotalRevenue(@rev);
select @rev;

-- 3
DELIMITER //
CREATE PROCEDURE AdmitPatient(
    IN p_patient_id INT, IN p_doctor_id INT, IN p_room_id INT, IN p_admit_date DATE
)
BEGIN
    INSERT INTO Admission (patient_id, doctor_id, room_id, admit_date)
    VALUES (p_patient_id, p_doctor_id, p_room_id, p_admit_date);

    UPDATE Room SET status = 'Occupied' WHERE room_id = p_room_id;
END //
DELIMITER ;
CALL AdmitPatient(12, 9, 6, '2026-07-01');

-- TRIGGERS
DELIMITER //
CREATE TRIGGER trg_room_occupied
AFTER INSERT ON Admission
FOR EACH ROW
BEGIN
    UPDATE Room SET status = 'Occupied' WHERE room_id = NEW.room_id;
END //
DELIMITER ;

-- 2
DELIMITER //
CREATE TRIGGER trg_room_available
AFTER UPDATE ON Admission
FOR EACH ROW
BEGIN
    IF NEW.discharge_date IS NOT NULL AND OLD.discharge_date IS NULL THEN
        UPDATE Room SET status = 'Available' WHERE room_id = NEW.room_id;
    END IF;
END //
DELIMITER ;

-- VIEW

CREATE VIEW vw_active_admissions AS
SELECT ad.admission_id, p.name AS patient_name, d.name AS doctor_name,
       r.room_type, r.charge_per_day, ad.admit_date
FROM Admission ad
JOIN Patient p ON ad.patient_id = p.patient_id
JOIN Doctor d ON ad.doctor_id = d.doctor_id
JOIN Room r ON ad.room_id = r.room_id
WHERE ad.discharge_date IS NULL;

SELECT * FROM vw_active_admissions;

-- 2
CREATE VIEW vw_doctor_workload AS
SELECT d.doctor_id, d.name, dept.dept_name, COUNT(a.appointment_id) AS total_appointments
FROM Doctor d
JOIN Department dept ON d.dept_id = dept.dept_id
LEFT JOIN Appointment a ON d.doctor_id = a.doctor_id
GROUP BY d.doctor_id, d.name, dept.dept_name;

-- TEMPORARY TABLES
CREATE TEMPORARY TABLE temp_pending_bills AS
SELECT p.patient_id, p.name, b.amount, b.payment_status
FROM Billing b
JOIN Patient p ON b.patient_id = p.patient_id
WHERE b.payment_status = 'Pending';

SELECT * FROM temp_pending_bills;

-- EVENT SCHEDULER
DELIMITER //
CREATE EVENT ev_cancel_stale_appointments
ON SCHEDULE EVERY 1 DAY
STARTS CURRENT_TIMESTAMP
DO
BEGIN
    UPDATE Appointment
    SET status = 'Cancelled'
    WHERE status = 'Scheduled' AND appt_date < CURRENT_DATE();
END //
DELIMITER ;


-- 2
CREATE EVENT ev_archive_old_bills
ON SCHEDULE AT '2026-12-31 23:59:00'
DO
    UPDATE Billing SET payment_status = 'Pending' WHERE payment_status = 'Partially Paid';
    
    SHOW events;
    
    -- TCL
START TRANSACTION;

UPDATE Billing SET payment_status = 'Paid' WHERE bill_id = 8;
UPDATE Room SET status = 'Available' WHERE room_id = 26;


-- 2
START TRANSACTION;

UPDATE Patient SET phone = '9000000000' WHERE patient_id = 1;
SAVEPOINT sp1;

UPDATE Patient SET phone = '9111111111' WHERE patient_id = 2;

    







