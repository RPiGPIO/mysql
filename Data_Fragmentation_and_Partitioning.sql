CREATE DATABASE parent_db;

CREATE DATABASE user1_db;

CREATE DATABASE user2_db;

USE parent_db;

-- Vertical fragmentation
CREATE TABLE parent_db.employee_50 (
   empid INT PRIMARY KEY,
   ename VARCHAR(50) NOT NULL,
   address VARCHAR(100),
   salary DECIMAL(10,2),
   department VARCHAR(50)
);

CREATE TABLE user1_db.employee_v1_50 (
  empid INT PRIMARY KEY,
     ename VARCHAR(50) NOT NULL,
     department VARCHAR(50)
);

CREATE TABLE user2_db.employee_v2_50 (
   empid INT PRIMARY KEY,
   address VARCHAR(100),
   salary DECIMAL(10,2)
);

DELIMITER //
CREATE TRIGGER parent_db.trg_employee_vertical_50
AFTER INSERT ON parent_db.employee_50
FOR EACH ROW
BEGIN
     INSERT INTO user1_db.employee_v1_50
     (empid, ename, department)
     VALUES
     (NEW.empid, NEW.ename, NEW.department);
     INSERT INTO user2_db.employee_v2_50
     (empid, address, salary)
     VALUES
     (NEW.empid, NEW.address, NEW.salary);

END //
DELIMITER ;

INSERT INTO parent_db.employee_50
(empid, ename, address, salary, department)
VALUES
(101, 'Amit', 'Mumbai', 30000, 'IT'),
(102, 'Priya', 'Pune', 20000, 'HR'),
(103, 'Rahul', 'Delhi', 45000, 'Finance'),
(104, 'Sneha', 'Bengaluru', 22000, 'IT'),
(105, 'Vikram', 'Chennai', 28000, 'Marketing');

SELECT * FROM parent_db.employee_50;

SELECT * FROM user1_db.employee_v1_50;

SELECT * FROM user2_db.employee_v2_50;

SELECT COUNT(*) FROM parent_db.employee_50;

SELECT COUNT(*) FROM user1_db.employee_v1_50;

SELECT COUNT(*) FROM user2_db.employee_v2_50;

SELECT
  v1.empid,
  v1.ename,
  v2.address,
  v2.salary,
  v1.department
FROM user1_db.employee_v1_50 AS v1
INNER JOIN user2_db.employee_v2_50 AS v2
ON v1.empid = v2.empid
ORDER BY v1.empid;

-- Horizontal fragmentation
CREATE TABLE parent_db.movietab_50 (
   movie_id INT PRIMARY KEY,
   movie_title VARCHAR(60) NOT NULL,
   language VARCHAR(30),
   length_in_min INT NOT NULL,
   lead_actor VARCHAR(60),
   lead_actress VARCHAR(60)
);

CREATE TABLE user1_db.movie_short_50
LIKE parent_db.movietab_50;

CREATE TABLE user2_db.movie_long_50
LIKE parent_db.movietab_50;

DELIMITER //
CREATE TRIGGER parent_db.trg_movie_horizontal_50
AFTER INSERT ON parent_db.movietab_50
FOR EACH ROW
BEGIN
  IF NEW.length_in_min < 120 THEN
    INSERT INTO user1_db.movie_short_50
    (movie_id, movie_title, language,
     length_in_min, lead_actor, lead_actress)
    VALUES
    (NEW.movie_id, NEW.movie_title, NEW.language,
     NEW.length_in_min, NEW.lead_actor, NEW.lead_actress);
  ELSE
     INSERT INTO user2_db.movie_long_50
     (movie_id, movie_title, language,
      length_in_min, lead_actor, lead_actress)
     VALUES
     (NEW.movie_id, NEW.movie_title, NEW.language,
      NEW.length_in_min, NEW.lead_actor, NEW.lead_actress);
  END IF;

END //
DELIMITER ;

INSERT INTO parent_db.movietab_50
VALUES
(1, 'Short Film', 'English', 90, 'Tom', 'Emma'),
(2, 'Long Saga', 'Hindi', 150, 'SRK', 'Deepika'),
(3, 'Boundary Film', 'English', 120, 'Alex', 'Sam'),
(4, 'Mini Movie', 'Marathi', 60, 'Raj', 'Maya'),
(5, 'Epic Story', 'Hindi', 180, 'Arun', 'Neha');

SELECT * FROM parent_db.movietab_50 ORDER BY movie_id;

SELECT * FROM user1_db.movie_short_50 ORDER BY movie_id;

SELECT * FROM user2_db.movie_long_50 ORDER BY movie_id;

SELECT * FROM user1_db.movie_short_50
UNION ALL
SELECT * FROM user2_db.movie_long_50
ORDER BY movie_id;

-- Range partitioning
CREATE TABLE parent_db.movietab_partitioned_50 (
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

INSERT INTO parent_db.movietab_partitioned_50
(movie_id, movie_title, language, length_in_min,
 lead_actor, lead_actress)
SELECT
  movie_id,
  movie_title,
  language,
  length_in_min,
  lead_actor,
  lead_actress
FROM parent_db.movietab_50;

SELECT
  PARTITION_NAME,
  PARTITION_METHOD,
  PARTITION_EXPRESSION,
  PARTITION_DESCRIPTION
FROM INFORMATION_SCHEMA.PARTITIONS
WHERE TABLE_SCHEMA = 'parent_db'
AND TABLE_NAME = 'movietab_partitioned_50'
ORDER BY PARTITION_ORDINAL_POSITION;

-- Creating view
CREATE VIEW parent_db.v_employee_reconstructed_50 AS
SELECT
  v1.empid,
  v1.ename,
  v2.address,
  v2.salary,
  v1.department
FROM user1_db.employee_v1_50 AS v1
INNER JOIN user2_db.employee_v2_50 AS v2
ON v1.empid = v2.empid;

SELECT *
FROM parent_db.movietab_partitioned_50
PARTITION (p_short)
ORDER BY movie_id;

SELECT *
FROM parent_db.movietab_partitioned_50
PARTITION (p_long)
ORDER BY movie_id;

SELECT COUNT(*) AS short_count
FROM parent_db.movietab_partitioned_50
PARTITION (p_short);

SELECT COUNT(*) AS long_count
FROM parent_db.movietab_partitioned_50
PARTITION (p_long);

SELECT *
FROM parent_db.movietab_partitioned_50
ORDER BY movie_id;

SELECT COUNT(*) AS all_movies
FROM parent_db.movietab_partitioned_50;

SELECT COUNT(*) AS wrong_short
FROM parent_db.movietab_partitioned_50
PARTITION (p_short)
WHERE length_in_min >= 120;

SELECT COUNT(*) AS wrong_long
FROM parent_db.movietab_partitioned_50
PARTITION (p_long)
WHERE length_in_min < 120;

SELECT COUNT(*) AS missing_or_changed
FROM parent_db.movietab_50 AS s
LEFT JOIN parent_db.movietab_partitioned_50 AS p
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
FROM parent_db.movietab_partitioned_50
WHERE length_in_min < 120;

-- Replacing view
CREATE OR REPLACE VIEW parent_db.v_employee_reconstructed_50 AS
SELECT
v1.empid,
v1.ename,
v2.address,
v2.salary,
v1.department
FROM user1_db.employee_v1_50 AS v1
INNER JOIN user2_db.employee_v2_50 AS v2
ON v1.empid = v2.empid;

SELECT *
FROM parent_db.v_employee_reconstructed_50;
