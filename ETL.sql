-- Creating source tables
CREATE DATABASE ETL_Retail_Practice;

USE ETL_Retail_Practice;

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
