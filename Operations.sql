CREATE DATABASE bank_operations_50;
USE bank_operations_50;
SET @old_safe = @@SQL_SAFE_UPDATES;
SET SQL_SAFE_UPDATES = 0;

-- Creating tables
CREATE TABLE branch_50 (
bname varchar(18) PRIMARY KEY,
city varchar(18));

CREATE TABLE customer_50(
cname varchar(18) PRIMARY KEY,
city varchar(18));

CREATE TABLE deposit_50 (
actno VARCHAR(5) PRIMARY KEY,
cname VARCHAR(18),
bname VARCHAR(18),
amount DECIMAL(8 , 2 ),
adate DATE
);

ALTER TABLE deposit_50
ADD CONSTRAINT fk_deposit_customer
FOREIGN KEY (cname) REFERENCES customer_50(cname);

ALTER TABLE deposit_50
ADD CONSTRAINT fk_deposit_branch
FOREIGN KEY (bname) REFERENCES branch_50(bname);

CREATE TABLE borrow_50(
loan_no varchar(5) PRIMARY KEY,
cname varchar(18),
bname varchar(18),
amount decimal(8,2),
FOREIGN KEY (cname) REFERENCES customer_50(cname),
FOREIGN KEY (bname) REFERENCES branch_50(bname));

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
START TRANSACTION;
SELECT * FROM customer_50 WHERE city = 'mumbai';
DELETE FROM deposit_50 WHERE cname IN (SELECT cname FROM customer_50 WHERE city = 'mumbai');
DELETE FROM borrow_50 WHERE cname IN (SELECT cname FROM customer_50 WHERE city = 'mumbai');
DELETE FROM customer_50 WHERE city = 'mumbai';
SELECT * FROM customer_50;
ROLLBACK;

-- 16. Removing small deposits
DELETE FROM deposit_50
WHERE amount < 5000;
SELECT * FROM deposit_50;

SET SQL_SAFE_UPDATES = @old_safe;
