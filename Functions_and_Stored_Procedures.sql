USE classicmodels;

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
