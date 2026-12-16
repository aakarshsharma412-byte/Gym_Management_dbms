-- Gym & Fitness Club Management System
-- Combined MySQL Workbench script extracted from the four project files.
-- Source content: Phase 2 DDL, Phase 3 verification queries, Phase 4 stored programs.
-- Phase 1 contains project requirements/business rules but no executable SQL.
-- Phase 3 describes sample data in a separate SQL file but does not include INSERT statements.
--
-- IMPORTANT:
-- 1. Run this entire script in MySQL Workbench (MySQL 8.0+ recommended).
-- 2. Phase 4 originally used a few column names that differ from the Phase 2 DDL.
--    They have been aligned below to the actual Phase 2 names:
--    Subscription.Status, Equipment.Status, Trainer.Name, Staff.Name.
-- 3. The CALL examples near the end require existing records. Run only after adding data.

CREATE DATABASE IF NOT EXISTS GymManagement;
USE GymManagement;

CREATE TABLE Branch (
  BranchID INT PRIMARY KEY AUTO_INCREMENT,
  BranchName VARCHAR(100) NOT NULL,
  Street VARCHAR(120) NOT NULL,
  City VARCHAR(60) NOT NULL,
  PinCode CHAR(6) NOT NULL,
  ContactNumber CHAR(10),
  OpeningTime TIME NOT NULL,
  ClosingTime TIME NOT NULL
);
 
CREATE TABLE Member (
  MemberID INT PRIMARY KEY AUTO_INCREMENT,
  BranchID INT NOT NULL,
  FirstName VARCHAR(60) NOT NULL,
  LastName VARCHAR(60) NOT NULL,
  DateOfBirth DATE,
  Gender VARCHAR(20),

 
  Email VARCHAR(120) NOT NULL UNIQUE,
  JoinDate DATE NOT NULL,
  CONSTRAINT fk_member_branch FOREIGN KEY (BranchID)
    REFERENCES Branch(BranchID)
);
 
CREATE TABLE MemberContact (
  MemberID INT NOT NULL,
  ContactNumber CHAR(10) NOT NULL,
  PRIMARY KEY (MemberID, ContactNumber),
  FOREIGN KEY (MemberID) REFERENCES Member(MemberID),
  CHECK (ContactNumber REGEXP '^[0-9]{10}$')
);
 
CREATE TABLE MembershipPlan (
  PlanID INT PRIMARY KEY AUTO_INCREMENT,
  PlanName VARCHAR(60) NOT NULL UNIQUE,
  DurationInMonths INT NOT NULL CHECK (DurationInMonths > 0),
  Fee DECIMAL(10,2) NOT NULL CHECK (Fee > 0),
  Description VARCHAR(255)
);
 
CREATE TABLE Subscription (
  SubscriptionID INT PRIMARY KEY AUTO_INCREMENT,
  MemberID INT NOT NULL,
  PlanID INT NOT NULL,
  StartDate DATE NOT NULL,
  EndDate DATE NOT NULL,
  Status ENUM('Active','Expired','Cancelled') NOT NULL DEFAULT 'Expired',
  FOREIGN KEY (MemberID) REFERENCES Member(MemberID),
  FOREIGN KEY (PlanID) REFERENCES MembershipPlan(PlanID),
  CHECK (EndDate >= StartDate)
);
 
CREATE TABLE Payment (
  PaymentID INT PRIMARY KEY AUTO_INCREMENT,
  SubscriptionID INT NOT NULL,
  PaymentDate DATE NOT NULL,
  Amount DECIMAL(10,2) NOT NULL CHECK (Amount > 0),
  PaymentMode VARCHAR(30) NOT NULL,
  TransactionReference VARCHAR(100) UNIQUE,
  FOREIGN KEY (SubscriptionID) REFERENCES Subscription(SubscriptionID)
);
 
CREATE TABLE Trainer (
  TrainerID INT PRIMARY KEY AUTO_INCREMENT,
  BranchID INT NOT NULL,
  Name VARCHAR(120) NOT NULL,
  ContactNumber CHAR(10) NOT NULL,
  Qualification VARCHAR(120),
  ExperienceInYears INT NOT NULL DEFAULT 0 CHECK (ExperienceInYears >= 0),
  FOREIGN KEY (BranchID) REFERENCES Branch(BranchID),
  CHECK (ContactNumber REGEXP '^[0-9]{10}$')
);
 
CREATE TABLE TrainerSpecialization (
  TrainerID INT NOT NULL,
  Specialization VARCHAR(80) NOT NULL,
  PRIMARY KEY (TrainerID, Specialization),
  FOREIGN KEY (TrainerID) REFERENCES Trainer(TrainerID)
);
 
CREATE TABLE Staff (
  StaffID INT PRIMARY KEY AUTO_INCREMENT,
  BranchID INT NOT NULL,
  Name VARCHAR(120) NOT NULL,
  ContactNumber CHAR(10) NOT NULL,
  Designation VARCHAR(60) NOT NULL,
  ShiftTiming VARCHAR(50),
  FOREIGN KEY (BranchID) REFERENCES Branch(BranchID),
  CHECK (ContactNumber REGEXP '^[0-9]{10}$')
);

 
 
CREATE TABLE FitnessClass (
  ClassID INT PRIMARY KEY AUTO_INCREMENT,
  ClassName VARCHAR(80) NOT NULL UNIQUE,
  Category VARCHAR(60) NOT NULL,
  DurationInMinutes INT NOT NULL CHECK (DurationInMinutes > 0),
  MaxCapacity INT NOT NULL CHECK (MaxCapacity > 0)
);
 
CREATE TABLE TrainerClassCertification (
  TrainerID INT NOT NULL,
  ClassID INT NOT NULL,
  CertificationLevel VARCHAR(50) NOT NULL,
  CertifiedDate DATE NOT NULL,
  PRIMARY KEY (TrainerID, ClassID),
  FOREIGN KEY (TrainerID) REFERENCES Trainer(TrainerID),
  FOREIGN KEY (ClassID) REFERENCES FitnessClass(ClassID)
);
 
CREATE TABLE ClassSession (
  ClassID INT NOT NULL,
  SessionNumber INT NOT NULL,
  TrainerID INT NOT NULL,
  SessionDate DATE NOT NULL,
  StartTime TIME NOT NULL,
  RoomNumber VARCHAR(20) NOT NULL,
  SeatsBooked INT NOT NULL DEFAULT 0 CHECK (SeatsBooked >= 0),
  PRIMARY KEY (ClassID, SessionNumber),
  FOREIGN KEY (ClassID) REFERENCES FitnessClass(ClassID),
  FOREIGN KEY (TrainerID, ClassID)
    REFERENCES TrainerClassCertification(TrainerID, ClassID)
);
 
CREATE TABLE Attendance (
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
 
CREATE TABLE Equipment (
  EquipmentID INT PRIMARY KEY AUTO_INCREMENT,
  BranchID INT NOT NULL,
  EquipmentName VARCHAR(100) NOT NULL,
  Category VARCHAR(60) NOT NULL,
  PurchaseDate DATE,
  Status ENUM('Working','UnderMaintenance','Decommissioned') NOT NULL DEFAULT 'Working',
  FOREIGN KEY (BranchID) REFERENCES Branch(BranchID)
);
 
CREATE TABLE MaintenanceRecord (
  RecordID INT PRIMARY KEY AUTO_INCREMENT,
  EquipmentID INT NOT NULL,
  StaffID INT NOT NULL,
  ServiceDate DATE,
  IssueDescription VARCHAR(255) NOT NULL,
  ActionTaken VARCHAR(255),
  Cost DECIMAL(10,2) NOT NULL DEFAULT 0 CHECK (Cost >= 0),
  FOREIGN KEY (EquipmentID) REFERENCES Equipment(EquipmentID),
  FOREIGN KEY (StaffID) REFERENCES Staff(StaffID)
);
 
CREATE TABLE Locker (
  BranchID INT NOT NULL,
  LockerNumber INT NOT NULL,
  LockerSize VARCHAR(20) NOT NULL,
  Status ENUM('Occupied','Vacant') NOT NULL DEFAULT 'Vacant',

 
  MemberID INT UNIQUE NULL,
  PRIMARY KEY (BranchID, LockerNumber),
  FOREIGN KEY (BranchID) REFERENCES Branch(BranchID),
  FOREIGN KEY (MemberID) REFERENCES Member(MemberID)
);

 
-- =========================================================
-- PHASE 4: CURSOR PROCEDURES
-- =========================================================
DELIMITER $$

CREATE PROCEDURE sp_active_member_report()
BEGIN
    DECLARE v_done INT DEFAULT 0;
    DECLARE v_member_id INT;
    DECLARE v_first_name VARCHAR(100);
    DECLARE v_last_name VARCHAR(100);
    DECLARE v_end_date DATE;

    DECLARE cur_members CURSOR FOR
        SELECT m.MemberID, m.FirstName, m.LastName, s.EndDate
        FROM Member m
        JOIN Subscription s ON m.MemberID = s.MemberID
        WHERE s.Status = 'Active';

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        CLOSE cur_members;
        RESIGNAL;
    END;

    OPEN cur_members;
    member_loop: LOOP
        FETCH cur_members INTO v_member_id, v_first_name, v_last_name, v_end_date;
        IF v_done = 1 THEN
            LEAVE member_loop;
        END IF;
        SELECT v_member_id AS MemberID,
               CONCAT(v_first_name, ' ', v_last_name) AS MemberName,
               v_end_date AS SubscriptionEndDate;
    END LOOP;
    CLOSE cur_members;
END$$

CREATE PROCEDURE sp_equipment_maintenance_report()
BEGIN
    DECLARE v_done INT DEFAULT 0;
    DECLARE v_equipment_id INT;
    DECLARE v_equipment_name VARCHAR(150);
    DECLARE v_status VARCHAR(50);

    DECLARE cur_equipment CURSOR FOR
        SELECT EquipmentID, EquipmentName, Status
        FROM Equipment
        WHERE LOWER(Status) IN ('UnderMaintenance', 'maintenance', 'under maintenance', 'needs maintenance');

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        CLOSE cur_equipment;
        RESIGNAL;
    END;

    OPEN cur_equipment;
    equipment_loop: LOOP
        FETCH cur_equipment INTO v_equipment_id, v_equipment_name, v_status;
        IF v_done = 1 THEN
            LEAVE equipment_loop;
        END IF;
        SELECT v_equipment_id AS EquipmentID,
               v_equipment_name AS EquipmentName,
               v_status AS Status;
    END LOOP;
    CLOSE cur_equipment;
END$$

DELIMITER ;

-- =========================================================
-- PHASE 4: STORED PROCEDURES
-- =========================================================
DELIMITER $$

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
        (p_subscription_id, CURDATE(), p_amount, p_payment_mode, p_transaction_reference);

    SET p_new_payment_id = LAST_INSERT_ID();
    COMMIT;
END$$

CREATE PROCEDURE sp_record_attendance(
    IN p_member_id INT,
    IN p_class_id INT,
    IN p_session_number INT,
    IN p_checkin_time TIME,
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
    FROM Member WHERE MemberID = p_member_id;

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
            (p_member_id, p_class_id, p_session_number, p_checkin_time, p_attendance_status);

        SET p_result = 'Attendance recorded successfully';
    END IF;
END$$

DELIMITER ;

-- =========================================================
-- PHASE 4: USER-DEFINED FUNCTIONS
-- =========================================================
DELIMITER $$

CREATE FUNCTION fn_remaining_membership_days(p_subscription_id INT)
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

CREATE FUNCTION fn_total_subscription_payment(p_subscription_id INT)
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

DELIMITER ;

-- =========================================================
-- PHASE 4: TRIGGERS
-- =========================================================
DELIMITER $$

CREATE TRIGGER trg_validate_payment
BEFORE INSERT ON Payment
FOR EACH ROW
BEGIN
    IF NEW.Amount IS NULL OR NEW.Amount <= 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Payment amount must be greater than zero';
    END IF;
END$$

CREATE TRIGGER trg_validate_subscription_dates
BEFORE INSERT ON Subscription
FOR EACH ROW
BEGIN
    IF NEW.StartDate IS NULL OR NEW.EndDate IS NULL
       OR NEW.EndDate <= NEW.StartDate THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Subscription end date must be after start date';
    END IF;
END$$

DELIMITER ;

-- =========================================================
-- PHASE 3: VERIFICATION / REPORT QUERIES
-- =========================================================
SHOW TABLES;

SELECT * FROM Branch;
SELECT * FROM Member;

SELECT m.MemberID, m.FirstName, m.LastName,
       s.SubscriptionID, p.PlanName
FROM Member m
JOIN Subscription s ON m.MemberID = s.MemberID
JOIN MembershipPlan p ON s.PlanID = p.PlanID;

SELECT fc.ClassName, cs.SessionNumber, cs.SessionDate,
       t.Name AS TrainerName
FROM ClassSession cs
JOIN FitnessClass fc ON cs.ClassID = fc.ClassID
JOIN TrainerClassCertification tcc
  ON cs.TrainerID = tcc.TrainerID AND cs.ClassID = tcc.ClassID
JOIN Trainer t ON t.TrainerID = cs.TrainerID;

SELECT e.EquipmentName, mr.ServiceDate, mr.IssueDescription,
       st.Name AS StaffName
FROM Equipment e
JOIN MaintenanceRecord mr ON e.EquipmentID = mr.EquipmentID
JOIN Staff st ON mr.StaffID = st.StaffID;

SELECT l.BranchID, l.LockerNumber, l.Status, l.MemberID
FROM Locker l;

-- =========================================================
-- PHASE 4: OPTIONAL EXECUTION EXAMPLES
-- These calls/inserts require matching records to exist.
-- Uncomment and edit IDs/references before running.
-- =========================================================

-- CALL sp_active_member_report();
-- CALL sp_equipment_maintenance_report();

-- SET @new_payment_id = 0;
-- CALL sp_register_payment(1, 1500.00, 'UPI', 'TXN-PH4-001', @new_payment_id);
-- SELECT @new_payment_id AS NewPaymentID;

-- SET @attendance_result = '';
-- CALL sp_record_attendance(1, 1, 1, CURTIME(), 'Present', @attendance_result);
-- SELECT @attendance_result AS Result;

-- SELECT SubscriptionID,
--        fn_remaining_membership_days(SubscriptionID) AS RemainingDays
-- FROM Subscription;

-- SELECT SubscriptionID,
--        fn_total_subscription_payment(SubscriptionID) AS TotalPaid
-- FROM Subscription;

-- Valid trigger test (requires SubscriptionID 1 to exist):
-- INSERT INTO Payment
--   (SubscriptionID, PaymentDate, Amount, PaymentMode, TransactionReference)
-- VALUES (1, CURDATE(), 100.00, 'Cash', 'TRG-VALID-001');

-- Invalid payment test (run separately; expected to fail):
-- INSERT INTO Payment
--   (SubscriptionID, PaymentDate, Amount, PaymentMode, TransactionReference)
-- VALUES (1, CURDATE(), -50.00, 'Cash', 'TRG-INVALID-001');

-- Invalid subscription date test (run separately; expected to fail):
-- INSERT INTO Subscription
--   (MemberID, PlanID, StartDate, EndDate, Status)
-- VALUES (1, 1, '2026-12-09', '2026-12-01', 'Active');
