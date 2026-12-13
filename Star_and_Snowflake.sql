-- Checking warehouse
USE ETL_Retail_Practice;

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

-- Making snowflake schema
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
