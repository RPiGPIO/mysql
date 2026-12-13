CREATE DATABASE employee_triggers_50;
USE employee_triggers_50;
SET @old_safe = @@SQL_SAFE_UPDATES;
SET SQL_SAFE_UPDATES = 0;

-- Employee records
CREATE TABLE emp_50 (
   Emp_name VARCHAR(50),
   Occupation VARCHAR(50),
   Working_Date DATE,
   Working_hours INT
);
INSERT INTO emp_50 VALUES
('Harsh', 'Scientist', '2020-10-21', 12),
('Raj', 'Engineer', '2020-08-11', 10),
('Ravi', 'Actor', '2020-10-22', 10),
('Rahul', 'Doctor', '2020-10-04', 11);
SELECT * FROM emp_50;

CREATE TABLE emp_50_audit (
    Emp_Name VARCHAR(50),
    audit_description VARCHAR(255)
);

CREATE TABLE empchanges_50 (
    Emp_Name VARCHAR(50),
    New_Occupation VARCHAR(50),
    Old_Occupation VARCHAR(50),
    UpdatedAt DATETIME
);

CREATE TABLE emp_archieve_50 LIKE emp_50;
ALTER TABLE emp_archieve_50 ADD DeletedAt DATETIME;

CREATE TABLE total_working_hours_50 (total INT);
INSERT INTO total_working_hours_50 SELECT SUM(Working_hours) FROM emp_50;
SELECT * FROM total_working_hours_50;

DELIMITER //

-- Before insert
CREATE TRIGGER emp_before_insert_50
BEFORE INSERT ON emp_50 FOR EACH ROW
BEGIN
    IF NEW.Working_hours < 0 THEN
        SET NEW.Working_hours = 0;
    END IF;
END //

-- After insert
CREATE TRIGGER emp_after_insert_50
AFTER INSERT ON emp_50 FOR EACH ROW
BEGIN
    INSERT INTO emp_50_audit VALUES
        (NEW.Emp_name, CONCAT('Inserted at ', NOW()));
    UPDATE total_working_hours_50 SET total = total + NEW.Working_hours;
END //

-- Before update
CREATE TRIGGER emp_before_update_50
BEFORE UPDATE ON emp_50 FOR EACH ROW
BEGIN
    IF NEW.Working_Date > CURDATE() THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Working date cannot be in the future';
    END IF;
END //

-- After update
CREATE TRIGGER emp_after_update_50
AFTER UPDATE ON emp_50 FOR EACH ROW
BEGIN
    IF NOT (NEW.Occupation <=> OLD.Occupation) THEN
        INSERT INTO empchanges_50 VALUES
            (NEW.Emp_name, NEW.Occupation, OLD.Occupation, NOW());
    END IF;
    UPDATE total_working_hours_50
    SET total = total + NEW.Working_hours - OLD.Working_hours;
END //

-- Before delete
CREATE TRIGGER emp_before_delete_50
BEFORE DELETE ON emp_50 FOR EACH ROW
BEGIN
    INSERT INTO emp_archieve_50 VALUES
        (OLD.Emp_name, OLD.Occupation, OLD.Working_Date, OLD.Working_hours, NOW());
END //

-- After delete
CREATE TRIGGER emp_after_delete_50
AFTER DELETE ON emp_50 FOR EACH ROW
BEGIN
    UPDATE total_working_hours_50 SET total = total - OLD.Working_hours;
END //

-- Testing future date
CREATE PROCEDURE check_date_50()
BEGIN
    DECLARE CONTINUE HANDLER FOR SQLSTATE '45000'
        SELECT 'Future date rejected' AS message;
    UPDATE emp_50 SET Working_Date = CURDATE() + INTERVAL 1 DAY
    WHERE Emp_name = 'Harsh';
END //
DELIMITER ;

-- Testing triggers
INSERT INTO emp_50 VALUES ('Neha','Analyst','2020-01-24',-4);
INSERT INTO emp_50 VALUES ('Arti','Teacher','2020-01-25',11);
SELECT * FROM emp_50;
SELECT * FROM emp_50_audit;
CALL check_date_50();
UPDATE emp_50 SET Occupation = 'Manager' WHERE Emp_name = 'Raj';
SELECT * FROM empchanges_50;
SELECT * FROM total_working_hours_50;
DELETE FROM emp_50 WHERE Emp_name = 'Arti';
SELECT * FROM emp_archieve_50;
SELECT * FROM total_working_hours_50;

-- Exception handling
CREATE TABLE student_50 (id INT PRIMARY KEY, name VARCHAR(50));
INSERT INTO student_50 VALUES (1,'Amit'), (2,'Priya');
CREATE TABLE supplierproducts_50 (
    supplierid INT,
    productid INT,
    PRIMARY KEY (supplierid, productid)
);

-- Continue on missing table
DELIMITER //
CREATE PROCEDURE proc_continue_handler_50()
BEGIN
  DECLARE CONTINUE HANDLER FOR 1146
    SELECT 'ERROR: table test_50 does not exist (handled, continuing...)' AS message;
  SELECT * FROM test_50;
  SELECT * FROM student_50;
END //
DELIMITER ;

SELECT * FROM student_50;
CALL proc_continue_handler_50();

-- Exit on missing table
DELIMITER //
CREATE PROCEDURE proc_exit_handler_50()
BEGIN
  DECLARE EXIT HANDLER FOR 1146
    SELECT 'ERROR: table test_50 does not exist (handled, exiting...)' AS message;
  SELECT * FROM test_50;
  SELECT * FROM student_50;
END //
DELIMITER ;

CALL proc_exit_handler_50();

-- Continue on duplicate
DELIMITER //
CREATE PROCEDURE insert_supplierproduct_continue_50(
  IN p_supplierid INT,
  IN p_productid INT
)
BEGIN
  DECLARE CONTINUE HANDLER FOR 1062
    SELECT CONCAT(
       'ERROR: duplicate value (',
       p_supplierid, ', ', p_productid,
       ') - not inserted'
    ) AS message;
  INSERT INTO supplierproducts_50 (supplierid, productid)
  VALUES (p_supplierid, p_productid);
  SELECT COUNT(*) AS total_rows
  FROM supplierproducts_50;
END //
DELIMITER ;

CALL insert_supplierproduct_continue_50(1, 101);
CALL insert_supplierproduct_continue_50(1, 102);
CALL insert_supplierproduct_continue_50(1, 101);
SELECT * FROM supplierproducts_50;

-- Exit on duplicate
DELIMITER //
CREATE PROCEDURE insert_supplierproduct_exit_50(
  IN p_supplierid INT,
  IN p_productid INT
)
BEGIN
  DECLARE EXIT HANDLER FOR 1062
   SELECT CONCAT(
      'ERROR: duplicate value (',
      p_supplierid, ', ', p_productid,
      ') - not inserted'
   ) AS message;
  INSERT INTO supplierproducts_50 (supplierid, productid)
  VALUES (p_supplierid, p_productid);
  SELECT 'Row inserted successfully' AS message;
END //
DELIMITER ;

CALL insert_supplierproduct_exit_50(2, 201);
CALL insert_supplierproduct_exit_50(2, 201);
SELECT * FROM supplierproducts_50;

SET SQL_SAFE_UPDATES = @old_safe;
