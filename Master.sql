-- DBMS MASTER REFERENCE  |  MySQL 8.0.16+
-- Run once in a fresh session. Search bracketed letters below.
-- Setup groups: A-E | F-G | H-I | J-L | M-O
-- Compare S09 and J09 for two ways to solve one question.
-- Sample data included. Run once with fresh ref_* schemas.

-- A    23   CREATE TABLE, keys, ALTER and INSERT
-- B   129   SELECT, aggregates, GROUP BY and HAVING
-- C   190   UPDATE, DELETE, transactions and ROLLBACK
-- D   228   Subqueries (S01-S27)
-- E   585   Joins (J01-J27)
-- F   841   Triggers BEFORE and AFTER
-- G   960   Exception handling, CONTINUE and EXIT
-- H  1047   Functions and window functions
-- I  1140   Stored procedures and CALL
-- J  1166   Vertical fragmentation
-- K  1245   Horizontal fragmentation
-- L  1305   RANGE partitioning, views and EXPLAIN
-- M  1423   ETL and warehouse reports
-- N  1525   Star schema
-- O  1590   Snowflake schema and comparison

-- [A] CREATE TABLE, keys, ALTER and INSERT
CREATE DATABASE ref_bank_50;
USE ref_bank_50;
SET @old_safe = @@SQL_SAFE_UPDATES;
SET SQL_SAFE_UPDATES = 0;

-- Creating tables
CREATE TABLE branch_50 (
    bname varchar(18) PRIMARY KEY,
    city varchar(18));

CREATE TABLE customer_50 (
    cname varchar(18) PRIMARY KEY,
    city varchar(18));

CREATE TABLE deposit_50 (
    actno VARCHAR(5) PRIMARY KEY,
    cname VARCHAR(18),
    bname VARCHAR(18),
    amount DECIMAL(8,2),
    adate DATE
);

ALTER TABLE deposit_50
ADD CONSTRAINT fk_deposit_customer
    FOREIGN KEY (cname) REFERENCES customer_50 (cname);

ALTER TABLE deposit_50
ADD CONSTRAINT fk_deposit_branch
    FOREIGN KEY (bname) REFERENCES branch_50 (bname);

CREATE TABLE borrow_50 (
    loan_no varchar(5) PRIMARY KEY,
    cname varchar(18),
    bname varchar(18),
    amount decimal(8,2),
    FOREIGN KEY (cname) REFERENCES customer_50 (cname),
    FOREIGN KEY (bname) REFERENCES branch_50 (bname));

-- Extra constraints
CREATE TABLE account_type_50 (
    type_id INT AUTO_INCREMENT PRIMARY KEY,
    type_name VARCHAR(30) NOT NULL UNIQUE,
    min_balance DECIMAL(8,2) DEFAULT 0 CHECK (min_balance >= 0)
);
INSERT INTO account_type_50 (type_name) VALUES ('Savings');
ALTER TABLE account_type_50 ADD COLUMN notes VARCHAR(80);
DESCRIBE account_type_50;

-- Adding records

INSERT INTO branch_50 VALUES
('vrce','nagpur'),
('ajni','nagpur'),
('karolbagh','delhi'),
('chandni','delhi'),
('dharampeth','nagpur'),
('m.g.road','bangalore'),
('andheri','mumbai'),
('virar','mumbai'),
('nehru place','delhi'),
('powai','mumbai');

INSERT INTO customer_50 VALUES
('anil','kolkata'),
('sunil','delhi'),
('mehul','baroda'),
('mandar','patna'),
('madhuri','nagpur'),
('pramod','nagpur'),
('sandip','surat'),
('shivani','mumbai'),
('kranti','mumbai'),
('naren','mumbai');

INSERT INTO deposit_50
(actno, cname, bname, amount, adate)
VALUES
('100', 'anil', 'vrce', 1001, '1995-03-01'),
('101', 'sunil', 'ajni', 5000, '1996-01-04'),
('102', 'mehul', 'karolbagh', 3500, '1995-11-17'),
('104', 'madhuri', 'chandni', 1200, '1995-12-17'),
('105', 'pramod', 'm.g.road', 3000, '1996-03-27'),
('106', 'sandip', 'andheri', 2000, '1996-03-31'),
('107', 'shivani', 'virar', 1001, '1995-09-05'),
('108', 'kranti', 'nehru place', 5000, '1995-07-02'),
('109', 'naren', 'powai', 7000, '1995-08-10');

INSERT INTO borrow_50
(loan_no, cname, bname, amount)
VALUES
('201', 'anil', 'vrce', 1000),
('206', 'mehul', 'ajni', 5000),
('311', 'sunil', 'chandni', 3000),
('321', 'madhuri', 'andheri', 2000),
('375', 'pramod', 'virar', 8000),
('481', 'kranti', 'nehru place', 3000);

SELECT * FROM branch_50;

SELECT * FROM customer_50;

SELECT * FROM deposit_50;

SELECT * FROM borrow_50;

-- [B] SELECT, aggregates, GROUP BY and HAVING

-- Filtering and sorting
SELECT cname, amount FROM deposit_50
WHERE cname LIKE 's%' AND amount BETWEEN 1000 AND 5000
ORDER BY amount DESC LIMIT 3;

-- Group totals
SELECT bname, COUNT(*) AS accounts, AVG(amount) AS average_amount,
       MIN(amount) AS lowest, MAX(amount) AS highest, SUM(amount) AS total
FROM deposit_50
GROUP BY bname
HAVING SUM(amount) >= 3000
ORDER BY total DESC;

-- 1. Deposits
SELECT * FROM deposit_50;

-- 2. Loans
SELECT * FROM borrow_50;

-- 3. Nagpur customers
SELECT cname FROM customer_50 WHERE city = 'nagpur';

-- 4. Loan 206
SELECT cname
FROM borrow_50
WHERE loan_no = '206';

-- 5. Deposits above 4000
SELECT cname
FROM deposit_50
WHERE amount > 4000;

-- 6. Opening date
SELECT cname
FROM deposit_50
WHERE adate >'1995-12-01';

-- 7. Branch city
SELECT city
FROM branch_50
WHERE bname ='karolbagh';

-- 8. Total loan
SELECT SUM(amount) AS total_loan
FROM borrow_50;

-- 9. Distinct cities
SELECT COUNT(DISTINCT city) AS total_customer_cities
FROM customer_50;

-- 10. Customer count
SELECT COUNT(*) AS total_customers
FROM customer_50;

-- 11. Largest VRCE loan
SELECT MAX(amount) AS maximum_loan
FROM borrow_50
WHERE bname = 'vrce';

-- [C] UPDATE, DELETE, transactions and ROLLBACK
START TRANSACTION;

-- 12. Adding interest
UPDATE deposit_50
SET amount = amount * 1.10;
SELECT * FROM deposit_50;

-- 13. VRCE interest
UPDATE deposit_50
SET amount = amount * 1.10
WHERE bname = 'vrce';
SELECT * FROM deposit_50
WHERE bname = 'vrce';

-- 14. Removing Shivani deposit
DELETE FROM deposit_50
WHERE bname = 'virar'
AND cname = 'shivani';
SELECT * FROM deposit_50;

-- 15. Deleting Mumbai customers
SAVEPOINT before_mumbai;
SELECT * FROM customer_50 WHERE city = 'mumbai';
DELETE FROM deposit_50 WHERE cname IN (SELECT cname FROM customer_50 WHERE city = 'mumbai');
DELETE FROM borrow_50 WHERE cname IN (SELECT cname FROM customer_50 WHERE city = 'mumbai');
DELETE FROM customer_50 WHERE city = 'mumbai';
SELECT * FROM customer_50;
ROLLBACK TO SAVEPOINT before_mumbai;

-- 16. Removing small deposits
DELETE FROM deposit_50
WHERE amount < 5000;
SELECT * FROM deposit_50;

-- Restoring original data
ROLLBACK;

-- [D] Subqueries (S01-S27)
USE ref_bank_50;

-- S01  Sunil's branch
SELECT cname
FROM deposit_50
WHERE bname IN (
   SELECT bname
   FROM deposit_50
   WHERE cname = 'sunil'
);

-- S02  Loans at Sunil's branch
SELECT loan_no, amount
FROM borrow_50
WHERE bname IN (
   SELECT bname
   FROM deposit_50
   WHERE cname = 'sunil'
);

-- S03  Nagpur depositors
SELECT cname
FROM deposit_50
WHERE cname IN (
   SELECT cname
   FROM customer_50
   WHERE city = 'nagpur'
);

-- S04  All of Sunil's branches
SELECT DISTINCT d1.cname
FROM deposit_50 d1
WHERE NOT EXISTS (
  SELECT 1
  FROM deposit_50 s
  WHERE s.cname = 'sunil'
   AND NOT EXISTS (
     SELECT 1
     FROM deposit_50 d2
     WHERE d2.cname = d1.cname
      AND d2.bname = s.bname
   )
);

-- S05  Largest deposit
SELECT cname
FROM deposit_50
WHERE amount = (
   SELECT MAX(amount)
   FROM deposit_50
);

-- S06  Nagpur maximum
SELECT cname
FROM deposit_50
WHERE cname IN (
   SELECT cname
   FROM customer_50
   WHERE city = 'nagpur'
)
AND amount = (
   SELECT MAX(amount)
   FROM deposit_50
   WHERE cname IN (
     SELECT cname
     FROM customer_50
         WHERE city = 'nagpur'
     )
);

-- S07  Most depositors
SELECT bname
FROM deposit_50
GROUP BY bname
HAVING COUNT(DISTINCT cname) = (
   SELECT MAX(cnt)
   FROM (
      SELECT COUNT(DISTINCT cname) AS cnt
      FROM deposit_50
      GROUP BY bname
   ) AS branch_counts
);

-- S08  Sunil's branch city maximum
SELECT MAX(amount) AS highest_deposit
FROM deposit_50
WHERE bname IN (
  SELECT bname
  FROM branch_50
  WHERE city IN (
    SELECT city
    FROM branch_50
    WHERE bname IN (
      SELECT bname
      FROM deposit_50
             WHERE cname = 'sunil'
         )
     )
);

-- S09  Correlated subquery | Above branch average
SELECT cname, bname, amount
FROM deposit_50 d
WHERE amount > (
   SELECT AVG(amount)
   FROM deposit_50
   WHERE bname = d.bname
);

-- S10  Under two depositors
SELECT bname FROM branch_50 b
WHERE (SELECT COUNT(DISTINCT d.cname) FROM deposit_50 d
       WHERE d.bname = b.bname) < 2;

-- S11  Customers by city
SELECT bname, city,
   (
      SELECT COUNT(*)
      FROM customer_50 c
      WHERE c.city = b.city
   ) AS customer_count
FROM branch_50 b;

-- S12  Updating VRCE borrowers
START TRANSACTION;
UPDATE customer_50
SET city = 'nagpur'
WHERE cname IN (
   SELECT cname
   FROM borrow_50
   WHERE bname = 'vrce'
);
SELECT * FROM customer_50;
ROLLBACK;

-- S13  Updating Anil
START TRANSACTION;
UPDATE deposit_50 SET amount = (
    SELECT MAX(x.amount) FROM (SELECT DISTINCT actno, cname, amount FROM deposit_50) x
    WHERE x.cname IN (SELECT cname FROM customer_50 WHERE city = 'nagpur')
) WHERE cname = 'anil';
SELECT * FROM deposit_50;
ROLLBACK;

-- S14  Same-branch transfer
START TRANSACTION;
UPDATE deposit_50
SET amount = amount + CASE WHEN cname = 'anil' THEN -100 ELSE 100 END
WHERE cname IN ('anil','sunil') AND bname IN (
    SELECT bname FROM (
        SELECT bname FROM deposit_50 WHERE cname IN ('anil','sunil')
        GROUP BY bname HAVING COUNT(DISTINCT cname) = 2
    ) AS common_branches
);
SELECT * FROM deposit_50;
ROLLBACK;

-- S15  Branch maximum bonus
START TRANSACTION;
UPDATE deposit_50 d SET amount = amount + 100
WHERE amount = (
    SELECT x.target FROM (
        SELECT bname, MAX(amount) AS target FROM deposit_50 GROUP BY bname
    ) x WHERE x.bname = d.bname
);
SELECT * FROM deposit_50;
ROLLBACK;

-- S16  Removing Nagpur-linked branches
START TRANSACTION;
CREATE TEMPORARY TABLE targets AS
SELECT DISTINCT d.bname FROM deposit_50 d
JOIN customer_50 c ON c.cname = d.cname WHERE c.city = 'nagpur';
DELETE FROM borrow_50 WHERE bname IN (SELECT bname FROM targets);
DELETE FROM deposit_50 WHERE bname IN (SELECT bname FROM targets);
DELETE FROM branch_50 WHERE bname IN (SELECT bname FROM targets);
DROP TEMPORARY TABLE targets;
SELECT * FROM branch_50;
ROLLBACK;

-- S17  Same-city deletion
START TRANSACTION;
DELETE FROM deposit_50
WHERE cname IN ('anil', 'sunil')
AND (
   SELECT COUNT(DISTINCT city)
   FROM customer_50
   WHERE cname IN ('anil', 'sunil')
)=1
AND (
   SELECT COUNT(DISTINCT cname)
   FROM customer_50
   WHERE cname IN ('anil', 'sunil')
) = 2;
SELECT * FROM deposit_50;
ROLLBACK;

-- S18  Fewest borrowers
START TRANSACTION;
DELETE FROM borrow_50
WHERE bname IN (
 SELECT bname
 FROM (
   SELECT bname
   FROM borrow_50
   GROUP BY bname
   HAVING COUNT(DISTINCT cname) = (
     SELECT MIN(cnt)
         FROM (
            SELECT COUNT(DISTINCT cname) AS cnt
            FROM borrow_50
            GROUP BY bname
         ) AS branch_counts
        )
     ) AS branches_to_delete
);
SELECT * FROM borrow_50;
ROLLBACK;

-- S19  Depositors and borrowers
SELECT DISTINCT cname
FROM deposit_50
WHERE cname IN (
   SELECT cname
   FROM borrow_50
);

-- S20  Depositors only
SELECT DISTINCT cname
FROM deposit_50 d
WHERE NOT EXISTS (
   SELECT 1
   FROM borrow_50 b
   WHERE b.cname = d.cname
);

-- S21  Matching both cities
SELECT DISTINCT cname
FROM deposit_50 d
WHERE cname IN (
   SELECT cname
   FROM customer_50
   WHERE city = (
     SELECT city
     FROM customer_50
     WHERE cname = 'sunil'
   )
)
AND bname IN (
   SELECT bname
   FROM branch_50
   WHERE city IN (
     SELECT city
     FROM branch_50
     WHERE bname IN (
       SELECT bname
       FROM deposit_50
       WHERE cname = 'anil'
     )
   )
);

-- S22  Shivani's city below 5000
SELECT cname
FROM deposit_50
WHERE amount < 5000
AND cname IN (
   SELECT cname
   FROM customer_50
   WHERE city IN (
     SELECT city
     FROM customer_50
     WHERE cname = 'shivani'
   )
);

-- S23  Mumbai and Sandip's branch city
SELECT cname
FROM deposit_50
WHERE cname IN (
  SELECT cname
  FROM customer_50
  WHERE city = 'mumbai'
)
AND bname IN (
  SELECT bname
  FROM branch_50
  WHERE city IN (
    SELECT city
    FROM branch_50
    WHERE bname IN (
      SELECT bname
      FROM deposit_50
      WHERE cname = 'sandip'
    )
  )
)
UNION
SELECT cname
FROM borrow_50
WHERE cname IN (
  SELECT cname
  FROM customer_50
  WHERE city = 'mumbai'
)
AND bname IN (
   SELECT bname
   FROM branch_50
   WHERE city IN (
     SELECT city
     FROM branch_50
     WHERE bname IN (
       SELECT bname
       FROM deposit_50
       WHERE cname = 'sandip'
     )
   )
);

-- S24  Branch totals
SELECT bname, SUM(amount) AS total_deposit
FROM deposit_50
GROUP BY bname;

-- S25  Above-average bonus
START TRANSACTION;
UPDATE deposit_50 d SET amount = amount + 100
WHERE amount > (
    SELECT x.target FROM (
        SELECT bname, AVG(amount) AS target FROM deposit_50 GROUP BY bname
    ) x WHERE x.bname = d.bname
);
SELECT * FROM deposit_50;
ROLLBACK;

-- S26  Third highest deposit
SELECT cname, amount
FROM deposit_50
WHERE amount = (
   SELECT MAX(amount)
   FROM deposit_50
   WHERE amount < (
     SELECT MAX(amount)
     FROM deposit_50
     WHERE amount < (
       SELECT MAX(amount)
       FROM deposit_50
     )
   )
);

-- S27  Sorting customers
SELECT *
FROM deposit_50
ORDER BY cname ASC;

-- [E] Joins (J01-J27)
USE ref_bank_50;

-- J01  Self join | Sunil's branch
SELECT DISTINCT d1.cname
FROM deposit_50 d1
JOIN deposit_50 d2 ON d1.bname = d2.bname
WHERE d2.cname = 'sunil';

-- J02  Loans at Sunil's branch
SELECT b.loan_no, b.amount
FROM borrow_50 b
JOIN deposit_50 d ON d.bname = b.bname
WHERE d.cname = 'sunil';

-- J03  Inner join | Nagpur depositors
SELECT DISTINCT d.cname
FROM deposit_50 d
JOIN customer_50 c ON c.cname = d.cname
WHERE c.city = 'nagpur';

-- J04  All of Sunil's branches
SELECT
  d.cname
FROM
  deposit_50 d
     JOIN
  deposit_50 s ON s.bname = d.bname AND s.cname = 'sunil'
GROUP BY d.cname
HAVING COUNT(DISTINCT d.bname) = (SELECT
    COUNT(DISTINCT bname)
  FROM
    deposit_50
  WHERE
    cname = 'sunil');

-- J05  Largest deposit
SELECT d.cname
FROM deposit_50 d
JOIN (SELECT MAX(amount) AS max_amt FROM deposit_50) m
 ON d.amount = m.max_amt;

-- J06  Nagpur maximum
SELECT d.cname
FROM deposit_50 d
JOIN customer_50 c ON c.cname = d.cname
JOIN (SELECT MAX(d2.amount) AS max_amt
   FROM deposit_50 d2
   JOIN customer_50 c2 ON c2.cname = d2.cname
   WHERE c2.city = 'nagpur') m
 ON d.amount = m.max_amt
WHERE c.city = 'nagpur';

-- J07  Most depositors
SELECT bc.bname
FROM (SELECT bname, COUNT(DISTINCT cname) AS cnt
   FROM deposit_50
   GROUP BY bname) bc
JOIN (SELECT MAX(cnt) AS max_cnt
   FROM (SELECT COUNT(DISTINCT cname) AS cnt
      FROM deposit_50
      GROUP BY bname) t) m
 ON bc.cnt = m.max_cnt;

-- J08  Sunil's branch city maximum
SELECT
  MAX(d.amount) AS highest_deposit
FROM
  deposit_50 d
    JOIN
  branch_50 b ON b.bname = d.bname
    JOIN
  branch_50 sb ON sb.city = b.city
    JOIN
  deposit_50 s ON s.bname = sb.bname AND s.cname = 'sunil';

-- J09  Above branch average
SELECT d.cname, d.bname, d.amount
FROM deposit_50 d
JOIN (SELECT bname, AVG(amount) AS avg_amt
   FROM deposit_50
   GROUP BY bname) a
 ON a.bname = d.bname
WHERE d.amount > a.avg_amt;

-- J10  Under two depositors
SELECT b.bname
FROM branch_50 b
LEFT JOIN deposit_50 d ON d.bname = b.bname
GROUP BY b.bname
HAVING COUNT(DISTINCT d.cname) < 2;

-- J11  Customers by city
SELECT b.bname, b.city, COUNT(c.cname) AS customer_count
FROM branch_50 b
LEFT JOIN customer_50 c ON c.city = b.city
GROUP BY b.bname, b.city;

-- J12  Updating VRCE borrowers
START TRANSACTION;
UPDATE customer_50 c
JOIN borrow_50 b ON b.cname = c.cname
SET c.city = 'nagpur'
WHERE b.bname = 'vrce';
SELECT * FROM customer_50;
ROLLBACK;

-- J13  Updating Anil
START TRANSACTION;
UPDATE deposit_50 d
JOIN (SELECT MAX(d2.amount) AS max_amt
   FROM deposit_50 d2
   JOIN customer_50 c ON c.cname = d2.cname
   WHERE c.city = 'nagpur') m
SET d.amount = m.max_amt
WHERE d.cname = 'anil';
SELECT * FROM deposit_50;
ROLLBACK;

-- J14  Same-branch transfer
START TRANSACTION;
UPDATE deposit_50 d
JOIN deposit_50 o ON o.bname = d.bname
         AND o.cname <> d.cname
         AND o.cname IN ('anil','sunil')
SET d.amount = d.amount + CASE WHEN d.cname = 'anil' THEN -100 ELSE 100 END
WHERE d.cname IN ('anil','sunil');
SELECT * FROM deposit_50;
ROLLBACK;

-- J15  Branch maximum bonus
START TRANSACTION;
UPDATE deposit_50 d
JOIN (SELECT bname, MAX(amount) AS max_amt
   FROM deposit_50
   GROUP BY bname) m
 ON m.bname = d.bname AND d.amount = m.max_amt
SET d.amount = d.amount + 100;
SELECT * FROM deposit_50;
ROLLBACK;

-- J16  Removing Nagpur-linked branches
START TRANSACTION;
CREATE TEMPORARY TABLE targets AS
SELECT DISTINCT d.bname FROM deposit_50 d
JOIN customer_50 c ON c.cname = d.cname WHERE c.city = 'nagpur';
DELETE FROM borrow_50 WHERE bname IN (SELECT bname FROM targets);
DELETE FROM deposit_50 WHERE bname IN (SELECT bname FROM targets);
DELETE b FROM branch_50 b JOIN targets t ON b.bname = t.bname;
DROP TEMPORARY TABLE targets;
SELECT * FROM branch_50;
ROLLBACK;

-- J17  Same-city deletion
START TRANSACTION;
DELETE d
FROM deposit_50 d
JOIN customer_50 a ON a.cname = 'anil'
JOIN customer_50 s ON s.cname = 'sunil' AND s.city = a.city
WHERE d.cname IN ('anil','sunil');
SELECT * FROM deposit_50;
ROLLBACK;

-- J18  Fewest borrowers
START TRANSACTION;
DELETE b
FROM borrow_50 b
JOIN (SELECT bname, COUNT(DISTINCT cname) AS cnt
   FROM borrow_50
   GROUP BY bname) bc ON bc.bname = b.bname
JOIN (SELECT MIN(cnt) AS min_cnt
   FROM (SELECT COUNT(DISTINCT cname) AS cnt
      FROM borrow_50
      GROUP BY bname) t) m ON bc.cnt = m.min_cnt;
SELECT * FROM borrow_50;
ROLLBACK;

-- J19  Depositors and borrowers
SELECT DISTINCT d.cname
FROM deposit_50 d
JOIN borrow_50 b ON b.cname = d.cname;

-- J20  Left join | Depositors only
SELECT DISTINCT d.cname
FROM deposit_50 d
LEFT JOIN borrow_50 b ON b.cname = d.cname
WHERE b.cname IS NULL;

-- J21  Matching both cities
SELECT DISTINCT d.cname
FROM deposit_50 d
JOIN customer_50 c ON c.cname = d.cname
JOIN customer_50 sc ON sc.cname = 'sunil' AND sc.city = c.city
JOIN branch_50 b ON b.bname = d.bname
JOIN branch_50 ab ON ab.city = b.city
JOIN deposit_50 ad ON ad.bname = ab.bname AND ad.cname = 'anil';

-- J22  Shivani's city below 5000
SELECT d.cname
FROM deposit_50 d
JOIN customer_50 c ON c.cname = d.cname
JOIN customer_50 sh ON sh.cname = 'shivani' AND sh.city = c.city
WHERE d.amount < 5000;

-- J23  Mumbai and Sandip's branch city
SELECT d.cname
FROM deposit_50 d
JOIN customer_50 c ON c.cname = d.cname AND c.city = 'mumbai'
JOIN branch_50 b ON b.bname = d.bname
JOIN (SELECT DISTINCT b2.city
   FROM branch_50 b2
   JOIN deposit_50 d2 ON d2.bname = b2.bname
   WHERE d2.cname = 'sandip') sc ON sc.city = b.city
UNION
SELECT br.cname
FROM borrow_50 br
JOIN customer_50 c ON c.cname = br.cname AND c.city = 'mumbai'
JOIN branch_50 b ON b.bname = br.bname
JOIN (SELECT DISTINCT b2.city
   FROM branch_50 b2
   JOIN deposit_50 d2 ON d2.bname = b2.bname
   WHERE d2.cname = 'sandip') sc ON sc.city = b.city;

-- J24  Branch totals
SELECT b.bname, SUM(d.amount) AS total_deposit
FROM branch_50 b
JOIN deposit_50 d ON d.bname = b.bname
GROUP BY b.bname;

-- J25  Above-average bonus
START TRANSACTION;
UPDATE deposit_50 d
JOIN (SELECT bname, AVG(amount) AS avg_amt
   FROM deposit_50
   GROUP BY bname) a
 ON a.bname = d.bname
SET d.amount = d.amount + 100
WHERE d.amount > a.avg_amt;
SELECT * FROM deposit_50;
ROLLBACK;

-- J26  Third highest deposit
SELECT d.cname, d.amount
FROM deposit_50 d
JOIN deposit_50 h ON h.amount > d.amount
GROUP BY d.actno, d.cname, d.amount
HAVING COUNT(DISTINCT h.amount) = 2;

-- J27  Sorting customers
SELECT d.*, c.city AS customer_city
FROM deposit_50 d
JOIN customer_50 c ON c.cname = d.cname
ORDER BY d.cname ASC;

SET SQL_SAFE_UPDATES = @old_safe;

-- [F] Triggers BEFORE and AFTER
CREATE DATABASE ref_triggers_50;
USE ref_triggers_50;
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

-- [G] Exception handling, CONTINUE and EXIT
USE ref_triggers_50;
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

-- [H] Functions and window functions
-- Mini ClassicModels sample
CREATE DATABASE ref_models_50;
USE ref_models_50;

CREATE TABLE offices (
    officeCode INT PRIMARY KEY, city VARCHAR(50) NOT NULL
);
CREATE TABLE productlines (productLine VARCHAR(50) PRIMARY KEY);
CREATE TABLE products (
    productCode INT PRIMARY KEY,
    productLine VARCHAR(50),
    MSRP DECIMAL(10,2),
    FOREIGN KEY (productLine) REFERENCES productlines(productLine)
);
CREATE TABLE customers (
    customerNumber INT PRIMARY KEY,
    customerName VARCHAR(100), creditLimit DECIMAL(12,2)
);
CREATE TABLE orders (
    orderNumber INT PRIMARY KEY, orderDate DATE, status VARCHAR(20)
);

INSERT INTO offices VALUES (1,'San Francisco'), (2,'Boston');
INSERT INTO productlines VALUES ('Classic Cars'), ('Motorcycles');
INSERT INTO products VALUES
(1,'Classic Cars',90), (2,'Classic Cars',160),
(3,'Motorcycles',75), (4,'Motorcycles',110);
INSERT INTO customers VALUES
(1,'City Toys',40000), (2,'Euro+ Shopping Channel',227600);
INSERT INTO orders VALUES
(1,'2003-01-02','Shipped'), (2,'2003-01-05','Shipped'),
(3,'2004-04-10','Shipped'), (4,'2004-06-05','Resolved'),
(5,'2005-02-02','Cancelled'), (6,'2005-03-11','Shipped');

-- Window maximum
SELECT productCode, productLine, MSRP,
       MAX(MSRP) OVER (PARTITION BY productLine) AS line_max
FROM products;

DELIMITER //

-- Cube
CREATE FUNCTION FindCube(n INT)
RETURNS BIGINT
DETERMINISTIC
BEGIN
  RETURN n * n * n;
END //

-- Office city
CREATE FUNCTION GetOfficeCity(code INT)
RETURNS VARCHAR(50)
READS SQL DATA
BEGIN
  DECLARE city_name VARCHAR(50);
  SELECT city INTO city_name
  FROM offices
  WHERE officeCode = code;
  RETURN city_name;
END //

-- Highest MSRP
CREATE FUNCTION GetHighestMSRP(p_line VARCHAR(50))
RETURNS DECIMAL(10,2)
READS SQL DATA
BEGIN
  DECLARE highest_price DECIMAL(10,2);
  SELECT MAX(max_price) INTO highest_price
  FROM (
     SELECT productLine, MSRP,
         MAX(MSRP) OVER (PARTITION BY productLine) AS max_price
     FROM products
  ) AS ranked_products
  WHERE productLine = p_line;
  RETURN highest_price;
END //

-- Highest credit limit
CREATE FUNCTION GetHighestCreditCustomer()
RETURNS VARCHAR(100)
READS SQL DATA
BEGIN
  DECLARE customer_name VARCHAR(100);
  SELECT customerName INTO customer_name
  FROM customers
  ORDER BY creditLimit DESC, customerNumber
  LIMIT 1;
  RETURN customer_name;
END //

DELIMITER ;

-- [I] Stored procedures and CALL
USE ref_models_50;
DELIMITER //
-- Counting orders by year
CREATE PROCEDURE Get_Orders_Status(IN p_status VARCHAR(20))
BEGIN
    SELECT YEAR(orderDate) AS `Year`, COUNT(*) AS Total_Orders
    FROM orders
    WHERE status = p_status
    GROUP BY YEAR(orderDate)
    ORDER BY YEAR(orderDate);
END //
DELIMITER ;

-- Testing functions
SELECT FindCube(5) AS cube_value;
SELECT GetOfficeCity(1) AS office_city;
SELECT productLine, GetHighestMSRP(productLine) AS highest_msrp
FROM productlines ORDER BY productLine;
SELECT GetHighestCreditCustomer() AS CustomerName;

-- Calling procedure
CALL Get_Orders_Status('Shipped');
CALL Get_Orders_Status('Cancelled');
CALL Get_Orders_Status('Resolved');

-- [J] Vertical fragmentation
CREATE DATABASE ref_parent_db_50;

CREATE DATABASE ref_user1_db_50;

CREATE DATABASE ref_user2_db_50;

USE ref_parent_db_50;

-- Vertical fragmentation
CREATE TABLE ref_parent_db_50.employee_50 (
   empid INT PRIMARY KEY,
   ename VARCHAR(50) NOT NULL,
   address VARCHAR(100),
   salary DECIMAL(10,2),
   department VARCHAR(50)
);

CREATE TABLE ref_user1_db_50.employee_v1_50 (
  empid INT PRIMARY KEY,
     ename VARCHAR(50) NOT NULL,
     department VARCHAR(50)
);

CREATE TABLE ref_user2_db_50.employee_v2_50 (
   empid INT PRIMARY KEY,
   address VARCHAR(100),
   salary DECIMAL(10,2)
);

DELIMITER //
CREATE TRIGGER ref_parent_db_50.trg_employee_vertical_50
AFTER INSERT ON ref_parent_db_50.employee_50
FOR EACH ROW
BEGIN
     INSERT INTO ref_user1_db_50.employee_v1_50
     (empid, ename, department)
     VALUES
     (NEW.empid, NEW.ename, NEW.department);
     INSERT INTO ref_user2_db_50.employee_v2_50
     (empid, address, salary)
     VALUES
     (NEW.empid, NEW.address, NEW.salary);

END //
DELIMITER ;

INSERT INTO ref_parent_db_50.employee_50
(empid, ename, address, salary, department)
VALUES
(101, 'Amit', 'Mumbai', 30000, 'IT'),
(102, 'Priya', 'Pune', 20000, 'HR'),
(103, 'Rahul', 'Delhi', 45000, 'Finance'),
(104, 'Sneha', 'Bengaluru', 22000, 'IT'),
(105, 'Vikram', 'Chennai', 28000, 'Marketing');

SELECT * FROM ref_parent_db_50.employee_50;

SELECT * FROM ref_user1_db_50.employee_v1_50;

SELECT * FROM ref_user2_db_50.employee_v2_50;

SELECT COUNT(*) FROM ref_parent_db_50.employee_50;

SELECT COUNT(*) FROM ref_user1_db_50.employee_v1_50;

SELECT COUNT(*) FROM ref_user2_db_50.employee_v2_50;

SELECT
  v1.empid,
  v1.ename,
  v2.address,
  v2.salary,
  v1.department
FROM ref_user1_db_50.employee_v1_50 AS v1
INNER JOIN ref_user2_db_50.employee_v2_50 AS v2
ON v1.empid = v2.empid
ORDER BY v1.empid;

-- [K] Horizontal fragmentation
USE ref_parent_db_50;
CREATE TABLE ref_parent_db_50.movietab_50 (
   movie_id INT PRIMARY KEY,
   movie_title VARCHAR(60) NOT NULL,
   language VARCHAR(30),
   length_in_min INT NOT NULL,
   lead_actor VARCHAR(60),
   lead_actress VARCHAR(60)
);

CREATE TABLE ref_user1_db_50.movie_short_50
LIKE ref_parent_db_50.movietab_50;

CREATE TABLE ref_user2_db_50.movie_long_50
LIKE ref_parent_db_50.movietab_50;

DELIMITER //
CREATE TRIGGER ref_parent_db_50.trg_movie_horizontal_50
AFTER INSERT ON ref_parent_db_50.movietab_50
FOR EACH ROW
BEGIN
  IF NEW.length_in_min < 120 THEN
    INSERT INTO ref_user1_db_50.movie_short_50
    (movie_id, movie_title, language,
     length_in_min, lead_actor, lead_actress)
    VALUES
    (NEW.movie_id, NEW.movie_title, NEW.language,
     NEW.length_in_min, NEW.lead_actor, NEW.lead_actress);
  ELSE
     INSERT INTO ref_user2_db_50.movie_long_50
     (movie_id, movie_title, language,
      length_in_min, lead_actor, lead_actress)
     VALUES
     (NEW.movie_id, NEW.movie_title, NEW.language,
      NEW.length_in_min, NEW.lead_actor, NEW.lead_actress);
  END IF;

END //
DELIMITER ;

INSERT INTO ref_parent_db_50.movietab_50
VALUES
(1, 'Short Film', 'English', 90, 'Tom', 'Emma'),
(2, 'Long Saga', 'Hindi', 150, 'SRK', 'Deepika'),
(3, 'Boundary Film', 'English', 120, 'Alex', 'Sam'),
(4, 'Mini Movie', 'Marathi', 60, 'Raj', 'Maya'),
(5, 'Epic Story', 'Hindi', 180, 'Arun', 'Neha');

SELECT * FROM ref_parent_db_50.movietab_50 ORDER BY movie_id;

SELECT * FROM ref_user1_db_50.movie_short_50 ORDER BY movie_id;

SELECT * FROM ref_user2_db_50.movie_long_50 ORDER BY movie_id;

SELECT * FROM ref_user1_db_50.movie_short_50
UNION ALL
SELECT * FROM ref_user2_db_50.movie_long_50
ORDER BY movie_id;

-- [L] RANGE partitioning, views and EXPLAIN
USE ref_parent_db_50;
CREATE TABLE ref_parent_db_50.movietab_partitioned_50 (
  movie_id INT NOT NULL,
  movie_title VARCHAR(60) NOT NULL,
  language VARCHAR(30),
  length_in_min INT NOT NULL,
  lead_actor VARCHAR(60),
  lead_actress VARCHAR(60),
  PRIMARY KEY (movie_id, length_in_min)
)
ENGINE = InnoDB
PARTITION BY RANGE (length_in_min) (
     PARTITION p_short VALUES LESS THAN (120),
     PARTITION p_long VALUES LESS THAN MAXVALUE
);

INSERT INTO ref_parent_db_50.movietab_partitioned_50
(movie_id, movie_title, language, length_in_min,
 lead_actor, lead_actress)
SELECT
  movie_id,
  movie_title,
  language,
  length_in_min,
  lead_actor,
  lead_actress
FROM ref_parent_db_50.movietab_50;

SELECT
  PARTITION_NAME,
  PARTITION_METHOD,
  PARTITION_EXPRESSION,
  PARTITION_DESCRIPTION
FROM INFORMATION_SCHEMA.PARTITIONS
WHERE TABLE_SCHEMA = 'ref_parent_db_50'
AND TABLE_NAME = 'movietab_partitioned_50'
ORDER BY PARTITION_ORDINAL_POSITION;

-- Creating view
CREATE VIEW ref_parent_db_50.v_employee_reconstructed_50 AS
SELECT
  v1.empid,
  v1.ename,
  v2.address,
  v2.salary,
  v1.department
FROM ref_user1_db_50.employee_v1_50 AS v1
INNER JOIN ref_user2_db_50.employee_v2_50 AS v2
ON v1.empid = v2.empid;

SELECT *
FROM ref_parent_db_50.movietab_partitioned_50
PARTITION (p_short)
ORDER BY movie_id;

SELECT *
FROM ref_parent_db_50.movietab_partitioned_50
PARTITION (p_long)
ORDER BY movie_id;

SELECT COUNT(*) AS short_count
FROM ref_parent_db_50.movietab_partitioned_50
PARTITION (p_short);

SELECT COUNT(*) AS long_count
FROM ref_parent_db_50.movietab_partitioned_50
PARTITION (p_long);

SELECT *
FROM ref_parent_db_50.movietab_partitioned_50
ORDER BY movie_id;

SELECT COUNT(*) AS all_movies
FROM ref_parent_db_50.movietab_partitioned_50;

SELECT COUNT(*) AS wrong_short
FROM ref_parent_db_50.movietab_partitioned_50
PARTITION (p_short)
WHERE length_in_min >= 120;

SELECT COUNT(*) AS wrong_long
FROM ref_parent_db_50.movietab_partitioned_50
PARTITION (p_long)
WHERE length_in_min < 120;

SELECT COUNT(*) AS missing_or_changed
FROM ref_parent_db_50.movietab_50 AS s
LEFT JOIN ref_parent_db_50.movietab_partitioned_50 AS p
ON s.movie_id = p.movie_id
WHERE p.movie_id IS NULL
OR NOT (s.movie_title <=> p.movie_title)
OR NOT (s.language <=> p.language)
OR NOT (s.length_in_min <=> p.length_in_min)
OR NOT (s.lead_actor <=> p.lead_actor)
OR NOT (s.lead_actress <=> p.lead_actress);

-- Checking partition pruning
EXPLAIN
SELECT movie_id, movie_title
FROM ref_parent_db_50.movietab_partitioned_50
WHERE length_in_min < 120;

-- Replacing view
CREATE OR REPLACE VIEW ref_parent_db_50.v_employee_reconstructed_50 AS
SELECT
v1.empid,
v1.ename,
v2.address,
v2.salary,
v1.department
FROM ref_user1_db_50.employee_v1_50 AS v1
INNER JOIN ref_user2_db_50.employee_v2_50 AS v2
ON v1.empid = v2.empid;

SELECT *
FROM ref_parent_db_50.v_employee_reconstructed_50;

-- [M] ETL and warehouse reports
-- Creating source tables
CREATE DATABASE ref_retail_50;

USE ref_retail_50;

CREATE TABLE Pune_Sales (
     Sale_ID INT,
     Product VARCHAR(30),
     Quantity INT,
     Unit_Price DECIMAL(10,2)
);

CREATE TABLE Mumbai_Sales LIKE Pune_Sales;

-- Adding sales
INSERT INTO Pune_Sales VALUES
(101, 'Laptop', 2, 50000),
(102, 'Mobile', 3, 20000),
(103, 'Chair', 4, 1500),
(104, 'Table', 1, 8000),
(105, 'Mobile', 1, 20000);

INSERT INTO Mumbai_Sales VALUES
(101, ' laptop ', 1, 50000),
(102, 'MOBILE', 2, 20000),
(103, 'Chair', NULL, 1500),
(104, 'table', 2, 8000),
(104, 'table', 2, 8000);

SELECT * FROM Pune_Sales;

SELECT * FROM Mumbai_Sales;

-- Extracting data
CREATE TABLE Staging_Sales AS
SELECT 'Pune' AS City, Sale_ID, Product, Quantity, Unit_Price FROM Pune_Sales
UNION ALL
SELECT 'Mumbai' AS City, Sale_ID, Product, Quantity, Unit_Price FROM Mumbai_Sales;

SELECT * FROM Staging_Sales ORDER BY City DESC, Sale_ID;

SELECT COUNT(*) AS Extracted_Rows FROM Staging_Sales;

-- Checking errors
SELECT * FROM Staging_Sales WHERE Quantity IS NULL;

SELECT City, Sale_ID, COUNT(*) AS Copies
FROM Staging_Sales
GROUP BY City, Sale_ID
HAVING COUNT(*) > 1;

-- Cleaning data
CREATE TABLE Cleaned_Sales AS
SELECT DISTINCT City, Sale_ID,
   CONCAT(UPPER(LEFT(TRIM(Product), 1)),
       LOWER(SUBSTRING(TRIM(Product), 2))) AS Product,
   Quantity, Unit_Price,
   Quantity * Unit_Price AS Amount
FROM Staging_Sales
WHERE Quantity IS NOT NULL AND Quantity > 0;

SELECT * FROM Cleaned_Sales ORDER BY City DESC, Sale_ID;

SELECT COUNT(*) AS Cleaned_Rows FROM Cleaned_Sales;

-- Loading warehouse
CREATE TABLE Warehouse_Sales (
     City VARCHAR(20),
     Sale_ID INT,
     Product VARCHAR(30),
     Quantity INT,
     Unit_Price DECIMAL(10,2),
     Amount DECIMAL(15,2),
     PRIMARY KEY (City, Sale_ID)
);

INSERT INTO Warehouse_Sales (City, Sale_ID, Product, Quantity, Unit_Price, Amount)
SELECT City, Sale_ID, Product, Quantity, Unit_Price, Amount
FROM Cleaned_Sales;

SELECT * FROM Warehouse_Sales ORDER BY City DESC, Sale_ID;

SELECT COUNT(*) AS Loaded_Rows, SUM(Amount) AS Total_Sales FROM Warehouse_Sales;

-- Sales reports
SELECT City, SUM(Amount) AS Total_Sales
FROM Warehouse_Sales
GROUP BY City
ORDER BY Total_Sales DESC;

SELECT Product, SUM(Quantity) AS Units_Sold
FROM Warehouse_Sales
GROUP BY Product
ORDER BY Units_Sold DESC, Product;

SELECT 'Source' AS Stage,
   (SELECT COUNT(*) FROM Pune_Sales) + (SELECT COUNT(*) FROM Mumbai_Sales) AS Row_Count
UNION ALL SELECT 'Staging', COUNT(*) FROM Staging_Sales
UNION ALL SELECT 'Cleaned', COUNT(*) FROM Cleaned_Sales
UNION ALL SELECT 'Warehouse', COUNT(*) FROM Warehouse_Sales;

-- [N] Star schema
-- Checking warehouse
USE ref_retail_50;

SELECT * FROM Warehouse_Sales;

SELECT COUNT(*) AS Records, SUM(Amount) AS Total FROM Warehouse_Sales;

-- Making star schema
CREATE TABLE Dim_Product (
 Product_ID INT PRIMARY KEY,
 Product VARCHAR(30) NOT NULL UNIQUE,
 Category VARCHAR(30) NOT NULL
);

CREATE TABLE Dim_Location (
 Location_ID INT PRIMARY KEY,
 City VARCHAR(20) NOT NULL UNIQUE,
 State VARCHAR(30) NOT NULL
);

INSERT INTO Dim_Product VALUES
(1,'Laptop','Electronics'), (2,'Mobile','Electronics'),
(3,'Chair','Furniture'), (4,'Table','Furniture');

INSERT INTO Dim_Location VALUES
(1,'Pune','Maharashtra'), (2,'Mumbai','Maharashtra');

SELECT * FROM Dim_Product;

SELECT * FROM Dim_Location;

-- Loading fact table
CREATE TABLE Fact_Sales (
 Location_ID INT NOT NULL,
 Sale_ID INT NOT NULL,
 Product_ID INT NOT NULL,
 Quantity INT NOT NULL,
 Unit_Price DECIMAL(10,2) NOT NULL,
 Amount DECIMAL(15,2) NOT NULL,
 PRIMARY KEY (Location_ID, Sale_ID),
 FOREIGN KEY (Location_ID) REFERENCES Dim_Location(Location_ID),
 FOREIGN KEY (Product_ID) REFERENCES Dim_Product(Product_ID)
);

INSERT INTO Fact_Sales
SELECT L.Location_ID, W.Sale_ID, P.Product_ID,
     W.Quantity, W.Unit_Price, W.Amount
FROM Warehouse_Sales W
JOIN Dim_Product P ON W.Product = P.Product
JOIN Dim_Location L ON W.City = L.City;

SELECT * FROM Fact_Sales ORDER BY Location_ID, Sale_ID;

-- Star reports
SELECT P.Category, SUM(F.Amount) AS Total_Sales
FROM Fact_Sales F JOIN Dim_Product P
ON F.Product_ID = P.Product_ID
GROUP BY P.Category ORDER BY P.Category;

SELECT L.City, SUM(F.Amount) AS Total_Sales
FROM Fact_Sales F JOIN Dim_Location L
ON F.Location_ID = L.Location_ID
GROUP BY L.City ORDER BY L.City;

-- [O] Snowflake schema and comparison
USE ref_retail_50;
CREATE TABLE SF_Category (
 Category_ID INT PRIMARY KEY,
 Category VARCHAR(30) NOT NULL UNIQUE
);

CREATE TABLE SF_State (
 State_ID INT PRIMARY KEY,
 State VARCHAR(30) NOT NULL UNIQUE
);

INSERT INTO SF_Category VALUES (1,'Electronics'),(2,'Furniture');

INSERT INTO SF_State VALUES (1,'Maharashtra');

CREATE TABLE SF_Product (
 Product_ID INT PRIMARY KEY,
 Product VARCHAR(30) NOT NULL UNIQUE,
 Category_ID INT NOT NULL,
 FOREIGN KEY (Category_ID) REFERENCES SF_Category(Category_ID)
);

CREATE TABLE SF_Location (
 Location_ID INT PRIMARY KEY,
 City VARCHAR(20) NOT NULL UNIQUE,
 State_ID INT NOT NULL,
 FOREIGN KEY (State_ID) REFERENCES SF_State(State_ID)
);

INSERT INTO SF_Product
SELECT P.Product_ID, P.Product, C.Category_ID
FROM Dim_Product P JOIN SF_Category C ON P.Category = C.Category;

INSERT INTO SF_Location
SELECT L.Location_ID, L.City, S.State_ID
FROM Dim_Location L JOIN SF_State S ON L.State = S.State;

SELECT * FROM SF_Category;

SELECT * FROM SF_State;

SELECT * FROM SF_Product;

SELECT * FROM SF_Location;

-- Loading snowflake facts
CREATE TABLE SF_Fact_Sales (
 Location_ID INT NOT NULL, Sale_ID INT NOT NULL,
 Product_ID INT NOT NULL, Quantity INT NOT NULL,
 Unit_Price DECIMAL(10,2) NOT NULL,
 Amount DECIMAL(15,2) NOT NULL,
 PRIMARY KEY (Location_ID, Sale_ID),
 FOREIGN KEY (Location_ID) REFERENCES SF_Location(Location_ID),
 FOREIGN KEY (Product_ID) REFERENCES SF_Product(Product_ID)
);

INSERT INTO SF_Fact_Sales SELECT * FROM Fact_Sales;

SELECT * FROM SF_Fact_Sales ORDER BY Location_ID, Sale_ID;

-- Snowflake reports
SELECT C.Category, SUM(F.Amount) AS Total_Sales
FROM SF_Fact_Sales F
JOIN SF_Product P ON F.Product_ID = P.Product_ID
JOIN SF_Category C ON P.Category_ID = C.Category_ID
GROUP BY C.Category ORDER BY C.Category;

SELECT S.State, SUM(F.Amount) AS Total_Sales
FROM SF_Fact_Sales F
JOIN SF_Location L ON F.Location_ID = L.Location_ID
JOIN SF_State S ON L.State_ID = S.State_ID
GROUP BY S.State;

SELECT 'Star' AS Model, COUNT(*) AS Records, SUM(Amount) AS Total
FROM Fact_Sales
UNION ALL
SELECT 'Snowflake', COUNT(*), SUM(Amount) FROM SF_Fact_Sales;
