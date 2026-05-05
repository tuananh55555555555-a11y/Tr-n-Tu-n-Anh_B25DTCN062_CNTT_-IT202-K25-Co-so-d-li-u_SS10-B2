DROP DATABASE IF EXISTS hospital_db;
CREATE DATABASE hospital_db;
USE hospital_db;

CREATE TABLE Patients (
    PatientID INT AUTO_INCREMENT PRIMARY KEY,
    Full_Name VARCHAR(100) NOT NULL,
    Phone VARCHAR(15) NOT NULL,
    Age INT NOT NULL,
    Address VARCHAR(255) NOT NULL
);

DELIMITER //
CREATE PROCEDURE SeedPatients()
BEGIN
    DECLARE i INT DEFAULT 1;
    WHILE i <= 500000 DO
        INSERT INTO Patients (Full_Name, Phone, Age, Address)
        VALUES (
            CONCAT('Patient_', i),
            CONCAT('09', LPAD(i, 8, '0')),
            FLOOR(RAND()*100),
            'Ho Chi Minh City'
        );
        SET i = i + 1;
    END WHILE;
END //
DELIMITER ;

CALL SeedPatients();

SET profiling = 1;

SELECT * FROM Patients WHERE Phone = '0900000123';
EXPLAIN SELECT * FROM Patients WHERE Phone = '0900000123';

CREATE INDEX idx_phone ON Patients(Phone);

SELECT * FROM Patients WHERE Phone = '0900000123';
EXPLAIN SELECT * FROM Patients WHERE Phone = '0900000123';

SHOW PROFILES;

DROP INDEX idx_phone ON Patients;

SET @start_no_idx = NOW(6);

INSERT INTO Patients (Full_Name, Phone, Age, Address)
SELECT 
    CONCAT('New_', x),
    CONCAT('081', x),
    30,
    'Ha Noi'
FROM (
    SELECT @row := @row + 1 AS x
    FROM information_schema.tables, (SELECT @row := 0) r
    LIMIT 1000
) t;

SELECT TIMESTAMPDIFF(MICROSECOND, @start_no_idx, NOW(6)) AS time_insert_no_index;

CREATE INDEX idx_phone ON Patients(Phone);

SET @start_with_idx = NOW(6);

INSERT INTO Patients (Full_Name, Phone, Age, Address)
SELECT 
    CONCAT('New_', x),
    CONCAT('082', x),
    30,
    'Ha Noi'
FROM (
    SELECT @row := @row + 1 AS x
    FROM information_schema.tables, (SELECT @row := 0) r
    LIMIT 1000
) t;

SELECT TIMESTAMPDIFF(MICROSECOND, @start_with_idx, NOW(6)) AS time_insert_with_index;