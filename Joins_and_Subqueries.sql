CREATE DATABASE bank_queries_50;
USE bank_queries_50;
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

-- Subqueries

-- 1. Sunil's branch
SELECT cname
FROM deposit_50
WHERE bname IN (
   SELECT bname
   FROM deposit_50
   WHERE cname = 'sunil'
);

-- 2. Loans at Sunil's branch
SELECT loan_no, amount
FROM borrow_50
WHERE bname IN (
   SELECT bname
   FROM deposit_50
   WHERE cname = 'sunil'
);

-- 3. Nagpur depositors
SELECT cname
FROM deposit_50
WHERE cname IN (
   SELECT cname
   FROM customer_50
   WHERE city = 'nagpur'
);

-- 4. All of Sunil's branches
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

-- 5. Largest deposit
SELECT cname
FROM deposit_50
WHERE amount = (
   SELECT MAX(amount)
   FROM deposit_50
);

-- 6. Nagpur maximum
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

-- 7. Most depositors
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

-- 8. Sunil's branch city maximum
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

-- 9. Above branch average
SELECT cname, bname, amount
FROM deposit_50 d
WHERE amount > (
   SELECT AVG(amount)
   FROM deposit_50
   WHERE bname = d.bname
);

-- 10. Under two depositors
SELECT bname FROM branch_50 b
WHERE (SELECT COUNT(DISTINCT d.cname) FROM deposit_50 d
       WHERE d.bname = b.bname) < 2;

-- 11. Customers by city
SELECT bname, city,
   (
      SELECT COUNT(*)
      FROM customer_50 c
      WHERE c.city = b.city
   ) AS customer_count
FROM branch_50 b;

-- 12. Updating VRCE borrowers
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

-- 13. Updating Anil
START TRANSACTION;
UPDATE deposit_50 SET amount = (
    SELECT MAX(x.amount) FROM (SELECT DISTINCT actno, cname, amount FROM deposit_50) x
    WHERE x.cname IN (SELECT cname FROM customer_50 WHERE city = 'nagpur')
) WHERE cname = 'anil';
SELECT * FROM deposit_50;
ROLLBACK;

-- 14. Same-branch transfer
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

-- 15. Branch maximum bonus
START TRANSACTION;
UPDATE deposit_50 d SET amount = amount + 100
WHERE amount = (
    SELECT x.target FROM (
        SELECT bname, MAX(amount) AS target FROM deposit_50 GROUP BY bname
    ) x WHERE x.bname = d.bname
);
SELECT * FROM deposit_50;
ROLLBACK;

-- 16. Removing Nagpur-linked branches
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

-- 17. Same-city deletion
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

-- 18. Fewest borrowers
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

-- 19. Depositors and borrowers
SELECT DISTINCT cname
FROM deposit_50
WHERE cname IN (
   SELECT cname
   FROM borrow_50
);

-- 20. Depositors only
SELECT DISTINCT cname
FROM deposit_50 d
WHERE NOT EXISTS (
   SELECT 1
   FROM borrow_50 b
   WHERE b.cname = d.cname
);

-- 21. Matching both cities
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

-- 22. Shivani's city below 5000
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

-- 23. Mumbai and Sandip's branch city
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

-- 24. Branch totals
SELECT bname, SUM(amount) AS total_deposit
FROM deposit_50
GROUP BY bname;

-- 25. Above-average bonus
START TRANSACTION;
UPDATE deposit_50 d SET amount = amount + 100
WHERE amount > (
    SELECT x.target FROM (
        SELECT bname, AVG(amount) AS target FROM deposit_50 GROUP BY bname
    ) x WHERE x.bname = d.bname
);
SELECT * FROM deposit_50;
ROLLBACK;

-- 26. Third highest deposit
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

-- 27. Sorting customers
SELECT *
FROM deposit_50
ORDER BY cname ASC;

-- Joins

-- 1. Sunil's branch
SELECT DISTINCT d1.cname
FROM deposit_50 d1
JOIN deposit_50 d2 ON d1.bname = d2.bname
WHERE d2.cname = 'sunil';

-- 2. Loans at Sunil's branch
SELECT b.loan_no, b.amount
FROM borrow_50 b
JOIN deposit_50 d ON d.bname = b.bname
WHERE d.cname = 'sunil';

-- 3. Nagpur depositors
SELECT DISTINCT d.cname
FROM deposit_50 d
JOIN customer_50 c ON c.cname = d.cname
WHERE c.city = 'nagpur';

-- 4. All of Sunil's branches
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

-- 5. Largest deposit
SELECT d.cname
FROM deposit_50 d
JOIN (SELECT MAX(amount) AS max_amt FROM deposit_50) m
 ON d.amount = m.max_amt;

-- 6. Nagpur maximum
SELECT d.cname
FROM deposit_50 d
JOIN customer_50 c ON c.cname = d.cname
JOIN (SELECT MAX(d2.amount) AS max_amt
   FROM deposit_50 d2
   JOIN customer_50 c2 ON c2.cname = d2.cname
   WHERE c2.city = 'nagpur') m
 ON d.amount = m.max_amt
WHERE c.city = 'nagpur';

-- 7. Most depositors
SELECT bc.bname
FROM (SELECT bname, COUNT(DISTINCT cname) AS cnt
   FROM deposit_50
   GROUP BY bname) bc
JOIN (SELECT MAX(cnt) AS max_cnt
   FROM (SELECT COUNT(DISTINCT cname) AS cnt
      FROM deposit_50
      GROUP BY bname) t) m
 ON bc.cnt = m.max_cnt;

-- 8. Sunil's branch city maximum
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

-- 9. Above branch average
SELECT d.cname, d.bname, d.amount
FROM deposit_50 d
JOIN (SELECT bname, AVG(amount) AS avg_amt
   FROM deposit_50
   GROUP BY bname) a
 ON a.bname = d.bname
WHERE d.amount > a.avg_amt;

-- 10. Under two depositors
SELECT b.bname
FROM branch_50 b
LEFT JOIN deposit_50 d ON d.bname = b.bname
GROUP BY b.bname
HAVING COUNT(DISTINCT d.cname) < 2;

-- 11. Customers by city
SELECT b.bname, b.city, COUNT(c.cname) AS customer_count
FROM branch_50 b
LEFT JOIN customer_50 c ON c.city = b.city
GROUP BY b.bname, b.city;

-- 12. Updating VRCE borrowers
START TRANSACTION;
UPDATE customer_50 c
JOIN borrow_50 b ON b.cname = c.cname
SET c.city = 'nagpur'
WHERE b.bname = 'vrce';
SELECT * FROM customer_50;
ROLLBACK;

-- 13. Updating Anil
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

-- 14. Same-branch transfer
START TRANSACTION;
UPDATE deposit_50 d
JOIN deposit_50 o ON o.bname = d.bname
         AND o.cname <> d.cname
         AND o.cname IN ('anil','sunil')
SET d.amount = d.amount + CASE WHEN d.cname = 'anil' THEN -100 ELSE 100 END
WHERE d.cname IN ('anil','sunil');
SELECT * FROM deposit_50;
ROLLBACK;

-- 15. Branch maximum bonus
START TRANSACTION;
UPDATE deposit_50 d
JOIN (SELECT bname, MAX(amount) AS max_amt
   FROM deposit_50
   GROUP BY bname) m
 ON m.bname = d.bname AND d.amount = m.max_amt
SET d.amount = d.amount + 100;
SELECT * FROM deposit_50;
ROLLBACK;

-- 16. Removing Nagpur-linked branches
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

-- 17. Same-city deletion
START TRANSACTION;
DELETE d
FROM deposit_50 d
JOIN customer_50 a ON a.cname = 'anil'
JOIN customer_50 s ON s.cname = 'sunil' AND s.city = a.city
WHERE d.cname IN ('anil','sunil');
SELECT * FROM deposit_50;
ROLLBACK;

-- 18. Fewest borrowers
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

-- 19. Depositors and borrowers
SELECT DISTINCT d.cname
FROM deposit_50 d
JOIN borrow_50 b ON b.cname = d.cname;

-- 20. Depositors only
SELECT DISTINCT d.cname
FROM deposit_50 d
LEFT JOIN borrow_50 b ON b.cname = d.cname
WHERE b.cname IS NULL;

-- 21. Matching both cities
SELECT DISTINCT d.cname
FROM deposit_50 d
JOIN customer_50 c ON c.cname = d.cname
JOIN customer_50 sc ON sc.cname = 'sunil' AND sc.city = c.city
JOIN branch_50 b ON b.bname = d.bname
JOIN branch_50 ab ON ab.city = b.city
JOIN deposit_50 ad ON ad.bname = ab.bname AND ad.cname = 'anil';

-- 22. Shivani's city below 5000
SELECT d.cname
FROM deposit_50 d
JOIN customer_50 c ON c.cname = d.cname
JOIN customer_50 sh ON sh.cname = 'shivani' AND sh.city = c.city
WHERE d.amount < 5000;

-- 23. Mumbai and Sandip's branch city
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

-- 24. Branch totals
SELECT b.bname, SUM(d.amount) AS total_deposit
FROM branch_50 b
JOIN deposit_50 d ON d.bname = b.bname
GROUP BY b.bname;

-- 25. Above-average bonus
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

-- 26. Third highest deposit
SELECT d.cname, d.amount
FROM deposit_50 d
JOIN deposit_50 h ON h.amount > d.amount
GROUP BY d.actno, d.cname, d.amount
HAVING COUNT(DISTINCT h.amount) = 2;

-- 27. Sorting customers
SELECT d.*, c.city AS customer_city
FROM deposit_50 d
JOIN customer_50 c ON c.cname = d.cname
ORDER BY d.cname ASC;

SET SQL_SAFE_UPDATES = @old_safe;
