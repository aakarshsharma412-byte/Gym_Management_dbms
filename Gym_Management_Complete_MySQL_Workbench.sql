
CREATE DATABASE IF NOT EXISTS GymManagement;
USE GymManagement;

-- 1. BRANCH
CREATE TABLE IF NOT EXISTS Branch (
    BranchID INT PRIMARY KEY AUTO_INCREMENT,
    BranchName VARCHAR(100) NOT NULL,
    Street VARCHAR(120) NOT NULL,
    City VARCHAR(60) NOT NULL,
    PinCode CHAR(6) NOT NULL,
    ContactNumber CHAR(10),
    OpeningTime TIME NOT NULL,
    ClosingTime TIME NOT NULL
);

-- 2. MEMBER
CREATE TABLE IF NOT EXISTS Member (
    MemberID INT PRIMARY KEY AUTO_INCREMENT,
    BranchID INT NOT NULL,
    FirstName VARCHAR(60) NOT NULL,
    LastName VARCHAR(60) NOT NULL,
    DateOfBirth DATE,
    Gender VARCHAR(20),
    Email VARCHAR(120) NOT NULL UNIQUE,
    JoinDate DATE NOT NULL,
    FOREIGN KEY (BranchID) REFERENCES Branch(BranchID)
);

-- 3. MEMBER CONTACT
CREATE TABLE IF NOT EXISTS MemberContact (
    MemberID INT NOT NULL,
    ContactNumber CHAR(10) NOT NULL,
    PRIMARY KEY (MemberID, ContactNumber),
    FOREIGN KEY (MemberID) REFERENCES Member(MemberID),
    CHECK (ContactNumber REGEXP '^[0-9]{10}$')
);

-- 4. MEMBERSHIP PLAN
CREATE TABLE IF NOT EXISTS MembershipPlan (
    PlanID INT PRIMARY KEY AUTO_INCREMENT,
    PlanName VARCHAR(60) NOT NULL UNIQUE,
    DurationInMonths INT NOT NULL CHECK (DurationInMonths > 0),
    Fee DECIMAL(10,2) NOT NULL CHECK (Fee > 0),
    Description VARCHAR(255)
);

-- 5. SUBSCRIPTION
CREATE TABLE IF NOT EXISTS Subscription (
    SubscriptionID INT PRIMARY KEY AUTO_INCREMENT,
    MemberID INT NOT NULL,
    PlanID INT NOT NULL,
    StartDate DATE NOT NULL,
    EndDate DATE NOT NULL,
    Status ENUM('Active','Expired','Cancelled')
        NOT NULL DEFAULT 'Expired',
    FOREIGN KEY (MemberID) REFERENCES Member(MemberID),
    FOREIGN KEY (PlanID) REFERENCES MembershipPlan(PlanID),
    CHECK (EndDate >= StartDate)
);

-- 6. PAYMENT
CREATE TABLE IF NOT EXISTS Payment (
    PaymentID INT PRIMARY KEY AUTO_INCREMENT,
    SubscriptionID INT NOT NULL,
    PaymentDate DATE NOT NULL,
    Amount DECIMAL(10,2) NOT NULL CHECK (Amount > 0),
    PaymentMode VARCHAR(30) NOT NULL,
    TransactionReference VARCHAR(100) UNIQUE,
    FOREIGN KEY (SubscriptionID)
        REFERENCES Subscription(SubscriptionID)
);

-- 7. TRAINER
CREATE TABLE IF NOT EXISTS Trainer (
    TrainerID INT PRIMARY KEY AUTO_INCREMENT,
    BranchID INT NOT NULL,
    Name VARCHAR(120) NOT NULL,
    ContactNumber CHAR(10) NOT NULL,
    Qualification VARCHAR(120),
    ExperienceInYears INT NOT NULL DEFAULT 0
        CHECK (ExperienceInYears >= 0),
    FOREIGN KEY (BranchID) REFERENCES Branch(BranchID),
    CHECK (ContactNumber REGEXP '^[0-9]{10}$')
);

-- 8. TRAINER SPECIALIZATION
CREATE TABLE IF NOT EXISTS TrainerSpecialization (
    TrainerID INT NOT NULL,
    Specialization VARCHAR(80) NOT NULL,
    PRIMARY KEY (TrainerID, Specialization),
    FOREIGN KEY (TrainerID) REFERENCES Trainer(TrainerID)
);

-- 9. STAFF
CREATE TABLE IF NOT EXISTS Staff (
    StaffID INT PRIMARY KEY AUTO_INCREMENT,
    BranchID INT NOT NULL,
    Name VARCHAR(120) NOT NULL,
    ContactNumber CHAR(10) NOT NULL,
    Designation VARCHAR(60) NOT NULL,
    ShiftTiming VARCHAR(50),
    FOREIGN KEY (BranchID) REFERENCES Branch(BranchID),
    CHECK (ContactNumber REGEXP '^[0-9]{10}$')
);

-- 10. FITNESS CLASS
CREATE TABLE IF NOT EXISTS FitnessClass (
    ClassID INT PRIMARY KEY AUTO_INCREMENT,
    ClassName VARCHAR(80) NOT NULL UNIQUE,
    Category VARCHAR(60) NOT NULL,
    DurationInMinutes INT NOT NULL
        CHECK (DurationInMinutes > 0),
    MaxCapacity INT NOT NULL CHECK (MaxCapacity > 0)
);

-- 11. TRAINER CLASS CERTIFICATION
CREATE TABLE IF NOT EXISTS TrainerClassCertification (
    TrainerID INT NOT NULL,
    ClassID INT NOT NULL,
    CertificationLevel VARCHAR(50) NOT NULL,
    CertifiedDate DATE NOT NULL,
    PRIMARY KEY (TrainerID, ClassID),
    FOREIGN KEY (TrainerID) REFERENCES Trainer(TrainerID),
    FOREIGN KEY (ClassID) REFERENCES FitnessClass(ClassID)
);

-- 12. CLASS SESSION
CREATE TABLE IF NOT EXISTS ClassSession (
    ClassID INT NOT NULL,
    SessionNumber INT NOT NULL,
    TrainerID INT NOT NULL,
    SessionDate DATE NOT NULL,
    StartTime TIME NOT NULL,
    RoomNumber VARCHAR(20) NOT NULL,
    SeatsBooked INT NOT NULL DEFAULT 0
        CHECK (SeatsBooked >= 0),
    PRIMARY KEY (ClassID, SessionNumber),
    FOREIGN KEY (ClassID) REFERENCES FitnessClass(ClassID),
    FOREIGN KEY (TrainerID, ClassID)
        REFERENCES TrainerClassCertification(TrainerID, ClassID)
);

-- 13. ATTENDANCE
CREATE TABLE IF NOT EXISTS Attendance (
    MemberID INT NOT NULL,
    ClassID INT NOT NULL,
    SessionNumber INT NOT NULL,
    CheckInTime DATETIME,
    AttendanceStatus ENUM('Present','Absent','Cancelled') NOT NULL,
    PRIMARY KEY (MemberID, ClassID, SessionNumber),
    FOREIGN KEY (MemberID) REFERENCES Member(MemberID),
    FOREIGN KEY (ClassID, SessionNumber)
        REFERENCES ClassSession(ClassID, SessionNumber)
);

-- 14. EQUIPMENT
CREATE TABLE IF NOT EXISTS Equipment (
    EquipmentID INT PRIMARY KEY AUTO_INCREMENT,
    BranchID INT NOT NULL,
    EquipmentName VARCHAR(100) NOT NULL,
    Category VARCHAR(60) NOT NULL,
    PurchaseDate DATE,
    Status ENUM('Working','UnderMaintenance','Decommissioned')
        NOT NULL DEFAULT 'Working',
    FOREIGN KEY (BranchID) REFERENCES Branch(BranchID)
);

-- 15. MAINTENANCE RECORD
CREATE TABLE IF NOT EXISTS MaintenanceRecord (
    RecordID INT PRIMARY KEY AUTO_INCREMENT,
    EquipmentID INT NOT NULL,
    StaffID INT NOT NULL,
    ServiceDate DATE,
    IssueDescription VARCHAR(255) NOT NULL,
    ActionTaken VARCHAR(255),
    Cost DECIMAL(10,2) NOT NULL DEFAULT 0
        CHECK (Cost >= 0),
    FOREIGN KEY (EquipmentID) REFERENCES Equipment(EquipmentID),
    FOREIGN KEY (StaffID) REFERENCES Staff(StaffID)
);

-- 16. LOCKER
CREATE TABLE IF NOT EXISTS Locker (
    BranchID INT NOT NULL,
    LockerNumber INT NOT NULL,
    LockerSize VARCHAR(20) NOT NULL,
    Status ENUM('Occupied','Vacant') NOT NULL DEFAULT 'Vacant',
    MemberID INT UNIQUE NULL,
    PRIMARY KEY (BranchID, LockerNumber),
    FOREIGN KEY (BranchID) REFERENCES Branch(BranchID),
    FOREIGN KEY (MemberID) REFERENCES Member(MemberID)
);

-- VERIFY TABLES
SHOW TABLES;

-- =====================================
-- SAMPLE DATA
-- =====================================

INSERT IGNORE INTO Branch
(BranchID, BranchName, Street, City, PinCode, ContactNumber,
 OpeningTime, ClosingTime)
VALUES
(1, 'Fitness First Branch', 'Main Road', 'Rajpura',
 '140401', '9876543210', '06:00:00', '22:00:00');

INSERT IGNORE INTO Member
(MemberID, BranchID, FirstName, LastName, DateOfBirth,
 Gender, Email, JoinDate)
VALUES
(1, 1, 'Aarav', 'Sharma', '2005-05-10',
 'Male', 'aarav@example.com', '2026-01-01'),
(2, 1, 'Riya', 'Verma', '2004-08-15',
 'Female', 'riya@example.com', '2026-02-01');

INSERT IGNORE INTO MemberContact
(MemberID, ContactNumber)
VALUES
(1, '9876543210'),
(2, '9876543211');

INSERT IGNORE INTO MembershipPlan
(PlanID, PlanName, DurationInMonths, Fee, Description)
VALUES
(1, 'Monthly', 1, 1500.00, 'Monthly gym membership'),
(2, 'Quarterly', 3, 4000.00, 'Three month membership');

INSERT IGNORE INTO Subscription
(SubscriptionID, MemberID, PlanID, StartDate, EndDate, Status)
VALUES
(1, 1, 1, '2026-12-01', '2027-01-01', 'Active'),
(2, 2, 2, '2026-02-01', '2026-05-01', 'Expired');

INSERT IGNORE INTO Payment
(PaymentID, SubscriptionID, PaymentDate, Amount,
 PaymentMode, TransactionReference)
VALUES
(1, 1, '2026-12-01', 1500.00, 'UPI', 'GYM-PAY-001'),
(2, 2, '2026-02-01', 4000.00, 'Cash', 'GYM-PAY-002');

INSERT IGNORE INTO Trainer
(TrainerID, BranchID, Name, ContactNumber, Qualification,
 ExperienceInYears)
VALUES
(1, 1, 'Rahul Singh', '9876543212', 'Certified Fitness Trainer', 5);

INSERT IGNORE INTO TrainerSpecialization
(TrainerID, Specialization)
VALUES
(1, 'Strength Training'),
(1, 'Weight Loss');

INSERT IGNORE INTO Staff
(StaffID, BranchID, Name, ContactNumber, Designation, ShiftTiming)
VALUES
(1, 1, 'Amit Kumar', '9876543213', 'Technician', 'Morning');

INSERT IGNORE INTO FitnessClass
(ClassID, ClassName, Category, DurationInMinutes, MaxCapacity)
VALUES
(1, 'Yoga', 'Flexibility', 60, 20),
(2, 'Zumba', 'Cardio', 45, 25);

INSERT IGNORE INTO TrainerClassCertification
(TrainerID, ClassID, CertificationLevel, CertifiedDate)
VALUES
(1, 1, 'Advanced', '2025-01-01'),
(1, 2, 'Intermediate', '2025-02-01');

INSERT IGNORE INTO ClassSession
(ClassID, SessionNumber, TrainerID, SessionDate,
 StartTime, RoomNumber, SeatsBooked)
VALUES
(1, 1, 1, '2026-12-20', '08:00:00', 'A101', 1),
(2, 1, 1, '2026-12-21', '09:00:00', 'A102', 0);

INSERT IGNORE INTO Attendance
(MemberID, ClassID, SessionNumber, CheckInTime, AttendanceStatus)
VALUES
(1, 1, 1, '2026-12-20 08:00:00', 'Present');

INSERT IGNORE INTO Equipment
(EquipmentID, BranchID, EquipmentName, Category, PurchaseDate, Status)
VALUES
(1, 1, 'Treadmill', 'Cardio', '2025-01-01', 'UnderMaintenance'),
(2, 1, 'Dumbbells', 'Strength', '2025-02-01', 'Working');

INSERT IGNORE INTO MaintenanceRecord
(RecordID, EquipmentID, StaffID, ServiceDate,
 IssueDescription, ActionTaken, Cost)
VALUES
(1, 1, 1, NULL, 'Motor issue', NULL, 500.00);

INSERT IGNORE INTO Locker
(BranchID, LockerNumber, LockerSize, Status, MemberID)
VALUES
(1, 101, 'Large', 'Occupied', 1),
(1, 102, 'Medium', 'Vacant', NULL);

-- CHECK SAMPLE DATA
SELECT * FROM Branch;
SELECT * FROM Member;
SELECT * FROM MembershipPlan;
SELECT * FROM Subscription;
SELECT * FROM Payment;
SELECT * FROM Trainer;
SELECT * FROM Staff;
SELECT * FROM FitnessClass;
SELECT * FROM Equipment;


USE GymManagement;

-- =====================================
-- REMOVE OLD STORED PROGRAMS IF PRESENT
-- =====================================

DROP PROCEDURE IF EXISTS sp_active_member_report;
DROP PROCEDURE IF EXISTS sp_equipment_maintenance_report;
DROP PROCEDURE IF EXISTS sp_register_payment;
DROP PROCEDURE IF EXISTS sp_record_attendance;

DROP FUNCTION IF EXISTS fn_remaining_membership_days;
DROP FUNCTION IF EXISTS fn_total_subscription_payment;

DROP TRIGGER IF EXISTS trg_validate_payment;
DROP TRIGGER IF EXISTS trg_validate_subscription_dates;

-- =====================================
-- CURSOR 1: ACTIVE MEMBER REPORT
-- =====================================

DELIMITER $$

CREATE PROCEDURE sp_active_member_report()
BEGIN
    DECLARE v_done INT DEFAULT 0;
    DECLARE v_member_id INT;
    DECLARE v_first_name VARCHAR(60);
    DECLARE v_last_name VARCHAR(60);
    DECLARE v_end_date DATE;

    DECLARE cur_members CURSOR FOR
        SELECT m.MemberID, m.FirstName, m.LastName, s.EndDate
        FROM Member m
        JOIN Subscription s
            ON m.MemberID = s.MemberID
        WHERE s.Status = 'Active';

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;

    OPEN cur_members;

    member_loop: LOOP
        FETCH cur_members
        INTO v_member_id, v_first_name, v_last_name, v_end_date;

        IF v_done = 1 THEN
            LEAVE member_loop;
        END IF;

        SELECT
            v_member_id AS MemberID,
            CONCAT(v_first_name, ' ', v_last_name) AS MemberName,
            v_end_date AS SubscriptionEndDate;
    END LOOP;

    CLOSE cur_members;
END$$

-- =====================================
-- CURSOR 2: EQUIPMENT MAINTENANCE REPORT
-- =====================================

CREATE PROCEDURE sp_equipment_maintenance_report()
BEGIN
    DECLARE v_done INT DEFAULT 0;
    DECLARE v_equipment_id INT;
    DECLARE v_equipment_name VARCHAR(100);
    DECLARE v_status VARCHAR(50);

    DECLARE cur_equipment CURSOR FOR
        SELECT EquipmentID, EquipmentName, Status
        FROM Equipment
        WHERE Status = 'UnderMaintenance';

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;

    OPEN cur_equipment;

    equipment_loop: LOOP
        FETCH cur_equipment
        INTO v_equipment_id, v_equipment_name, v_status;

        IF v_done = 1 THEN
            LEAVE equipment_loop;
        END IF;

        SELECT
            v_equipment_id AS EquipmentID,
            v_equipment_name AS EquipmentName,
            v_status AS EquipmentStatus;
    END LOOP;

    CLOSE cur_equipment;
END$$

-- =====================================
-- PROCEDURE 1: REGISTER PAYMENT
-- =====================================

CREATE PROCEDURE sp_register_payment(
    IN p_subscription_id INT,
    IN p_amount DECIMAL(10,2),
    IN p_payment_mode VARCHAR(40),
    IN p_transaction_reference VARCHAR(100),
    OUT p_new_payment_id INT
)
BEGIN
    DECLARE v_subscription_count INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    IF p_amount IS NULL OR p_amount <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Payment amount must be greater than zero';
    END IF;

    SELECT COUNT(*) INTO v_subscription_count
    FROM Subscription
    WHERE SubscriptionID = p_subscription_id;

    IF v_subscription_count = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Subscription does not exist';
    END IF;

    INSERT INTO Payment
    (SubscriptionID, PaymentDate, Amount, PaymentMode, TransactionReference)
    VALUES
    (p_subscription_id, CURDATE(), p_amount,
     p_payment_mode, p_transaction_reference);

    SET p_new_payment_id = LAST_INSERT_ID();

    COMMIT;
END$$

-- =====================================
-- PROCEDURE 2: RECORD ATTENDANCE
-- =====================================

CREATE PROCEDURE sp_record_attendance(
    IN p_member_id INT,
    IN p_class_id INT,
    IN p_session_number INT,
    IN p_checkin_time DATETIME,
    IN p_attendance_status VARCHAR(30),
    OUT p_result VARCHAR(100)
)
BEGIN
    DECLARE v_member_count INT DEFAULT 0;
    DECLARE v_session_count INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        SET p_result = 'Attendance was not recorded due to an error';
        RESIGNAL;
    END;

    SELECT COUNT(*) INTO v_member_count
    FROM Member
    WHERE MemberID = p_member_id;

    SELECT COUNT(*) INTO v_session_count
    FROM ClassSession
    WHERE ClassID = p_class_id
      AND SessionNumber = p_session_number;

    IF v_member_count = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Member does not exist';

    ELSEIF v_session_count = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Class session does not exist';

    ELSE
        INSERT INTO Attendance
        (MemberID, ClassID, SessionNumber, CheckInTime, AttendanceStatus)
        VALUES
        (p_member_id, p_class_id, p_session_number,
         p_checkin_time, p_attendance_status);

        SET p_result = 'Attendance recorded successfully';
    END IF;
END$$

-- =====================================
-- FUNCTION 1: REMAINING MEMBERSHIP DAYS
-- =====================================

CREATE FUNCTION fn_remaining_membership_days(
    p_subscription_id INT
)
RETURNS INT
READS SQL DATA
BEGIN
    DECLARE v_end_date DATE;
    DECLARE v_days INT;

    SELECT EndDate INTO v_end_date
    FROM Subscription
    WHERE SubscriptionID = p_subscription_id;

    IF v_end_date IS NULL THEN
        RETURN NULL;
    END IF;

    SET v_days = DATEDIFF(v_end_date, CURDATE());

    RETURN GREATEST(v_days, 0);
END$$

-- =====================================
-- FUNCTION 2: TOTAL SUBSCRIPTION PAYMENT
-- =====================================

CREATE FUNCTION fn_total_subscription_payment(
    p_subscription_id INT
)
RETURNS DECIMAL(10,2)
READS SQL DATA
BEGIN
    DECLARE v_total DECIMAL(10,2) DEFAULT 0.00;

    SELECT COALESCE(SUM(Amount), 0.00)
    INTO v_total
    FROM Payment
    WHERE SubscriptionID = p_subscription_id;

    RETURN v_total;
END$$

-- =====================================
-- TRIGGER 1: VALIDATE PAYMENT
-- =====================================

CREATE TRIGGER trg_validate_payment
BEFORE INSERT ON Payment
FOR EACH ROW
BEGIN
    IF NEW.Amount IS NULL OR NEW.Amount <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Payment amount must be greater than zero';
    END IF;
END$$

-- =====================================
-- TRIGGER 2: VALIDATE SUBSCRIPTION DATES
-- =====================================

CREATE TRIGGER trg_validate_subscription_dates
BEFORE INSERT ON Subscription
FOR EACH ROW
BEGIN
    IF NEW.StartDate IS NULL
       OR NEW.EndDate IS NULL
       OR NEW.EndDate <= NEW.StartDate THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Subscription end date must be after start date';
    END IF;
END$$

DELIMITER ;

-- =====================================
-- TEST CURSORS
-- =====================================

CALL sp_active_member_report();

CALL sp_equipment_maintenance_report();

-- =====================================
-- TEST PROCEDURE 1
-- =====================================

SET @new_payment_id = 0;

CALL sp_register_payment(
    1,
    500.00,
    'UPI',
    'GYM-PAY-TEST-003',
    @new_payment_id
);

SELECT @new_payment_id AS NewPaymentID;

-- =====================================
-- TEST PROCEDURE 2
-- =====================================

SET @attendance_result = '';

CALL sp_record_attendance(
    2,
    1,
    1,
    NOW(),
    'Present',
    @attendance_result
);

SELECT @attendance_result AS Result;

-- =====================================
-- TEST FUNCTIONS
-- =====================================

SELECT
    SubscriptionID,
    fn_remaining_membership_days(SubscriptionID) AS RemainingDays
FROM Subscription;

SELECT
    SubscriptionID,
    fn_total_subscription_payment(SubscriptionID) AS TotalPaid
FROM Subscription;

-- =====================================
-- VERIFY PROCEDURES, FUNCTIONS, TRIGGERS
-- =====================================

SHOW PROCEDURE STATUS WHERE Db = 'GymManagement';

SHOW FUNCTION STATUS WHERE Db = 'GymManagement';

SHOW TRIGGERS FROM GymManagement;

USE GymManagement;

-- 1. Display all members
SELECT * FROM Member;

-- 2. Display member with branch
SELECT
    m.MemberID,
    CONCAT(m.FirstName, ' ', m.LastName) AS MemberName,
    b.BranchName
FROM Member m
JOIN Branch b ON m.BranchID = b.BranchID;

-- 3. Display membership details
SELECT
    m.FirstName,
    m.LastName,
    mp.PlanName,
    s.StartDate,
    s.EndDate,
    s.Status
FROM Member m
JOIN Subscription s ON m.MemberID = s.MemberID
JOIN MembershipPlan mp ON s.PlanID = mp.PlanID;

-- 4. Display payment details
SELECT
    p.PaymentID,
    p.SubscriptionID,
    p.Amount,
    p.PaymentMode,
    p.PaymentDate
FROM Payment p;

-- 5. Total revenue
SELECT SUM(Amount) AS TotalRevenue
FROM Payment;

-- 6. Trainer and specialization
SELECT
    t.Name AS TrainerName,
    ts.Specialization
FROM Trainer t
JOIN TrainerSpecialization ts
ON t.TrainerID = ts.TrainerID;

-- 7. Fitness class and trainer
SELECT
    fc.ClassName,
    t.Name AS TrainerName,
    tcc.CertificationLevel
FROM FitnessClass fc
JOIN TrainerClassCertification tcc
ON fc.ClassID = tcc.ClassID
JOIN Trainer t
ON tcc.TrainerID = t.TrainerID;

-- 8. Class attendance
SELECT
    m.FirstName,
    m.LastName,
    fc.ClassName,
    a.AttendanceStatus,
    a.CheckInTime
FROM Attendance a
JOIN Member m ON a.MemberID = m.MemberID
JOIN FitnessClass fc ON a.ClassID = fc.ClassID;

-- 9. Equipment maintenance details
SELECT
    e.EquipmentName,
    e.Status,
    mr.IssueDescription,
    mr.ActionTaken,
    mr.Cost,
    st.Name AS StaffName
FROM Equipment e
JOIN MaintenanceRecord mr
ON e.EquipmentID = mr.EquipmentID
JOIN Staff st
ON mr.StaffID = st.StaffID;

-- 10. Locker details
SELECT
    l.LockerNumber,
    l.LockerSize,
    l.Status,
    m.FirstName,
    m.LastName
FROM Locker l
LEFT JOIN Member m
ON l.MemberID = m.MemberID;
