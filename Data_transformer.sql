-- Project: Data Transformer (MySQL 8.0+)

DROP DATABASE IF EXISTS DataTransformer;
CREATE DATABASE DataTransformer;
USE DataTransformer;

CREATE TABLE Customers (
    CustomerID       INT PRIMARY KEY,
    FirstName        VARCHAR(50),
    LastName         VARCHAR(50),
    Email            VARCHAR(100),
    RegistrationDate DATE
);

CREATE TABLE Orders (
    OrderID     INT PRIMARY KEY,
    CustomerID  INT,
    OrderDate   DATE,
    TotalAmount DECIMAL(10,2),
    FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID)
);

CREATE TABLE Employees (
    EmployeeID INT PRIMARY KEY,
    FirstName  VARCHAR(50),
    LastName   VARCHAR(50),
    Department VARCHAR(50),
    HireDate   DATE,
    Salary     DECIMAL(10,2)
);

-- Sample data from the project brief
INSERT INTO Customers VALUES
(1, 'John', 'Doe',   'john.doe@email.com',   '2022-03-15'),
(2, 'Jane', 'Smith', 'jane.smith@email.com', '2021-11-02');

INSERT INTO Orders VALUES
(101, 1, '2023-07-01', 150.50),
(102, 2, '2023-07-03', 200.75);

INSERT INTO Employees VALUES
(1, 'Mark',  'Johnson', 'Sales', '2020-01-15', 50000.00),
(2, 'Susan', 'Lee',     'HR',    '2021-03-20', 55000.00);

-- Extra test rows (not in the brief), so every query has something to show
INSERT INTO Customers VALUES
(3, 'Amit', 'Shah', '  amit.shah@email.com  ', '2023-01-10');

INSERT INTO Orders VALUES
(103, 1,    '2023-08-10', 750.00),
(104, 2,    '2023-09-05', 1200.00),
(105, NULL, '2023-09-12', 90.00);   -- order with no customer

INSERT INTO Employees VALUES
(3, 'Priya', 'Patel', 'IT', '2019-06-01', 72000.00),
(4, 'Ravi',  'Mehta', 'IT', '2022-08-16', 38000.00);

-- 1. INNER JOIN: orders with customer details
SELECT o.OrderID, o.OrderDate, o.TotalAmount,
       c.CustomerID, c.FirstName, c.LastName, c.Email
FROM Orders o
INNER JOIN Customers c ON o.CustomerID = c.CustomerID;

-- 2. LEFT JOIN: all customers and their orders, if any
SELECT c.CustomerID, c.FirstName, c.LastName,
       o.OrderID, o.OrderDate, o.TotalAmount
FROM Customers c
LEFT JOIN Orders o ON c.CustomerID = o.CustomerID;

-- 3. RIGHT JOIN: all orders and their customers, if any
SELECT o.OrderID, o.OrderDate, o.TotalAmount,
       c.CustomerID, c.FirstName, c.LastName
FROM Customers c
RIGHT JOIN Orders o ON c.CustomerID = o.CustomerID;

-- 4. FULL OUTER JOIN: all customers and all orders
SELECT c.CustomerID, c.FirstName, c.LastName, o.OrderID, o.TotalAmount
FROM Customers c
LEFT JOIN Orders o ON c.CustomerID = o.CustomerID
UNION ALL
SELECT c.CustomerID, c.FirstName, c.LastName, o.OrderID, o.TotalAmount
FROM Customers c
RIGHT JOIN Orders o ON c.CustomerID = o.CustomerID
WHERE c.CustomerID IS NULL;

-- 5. Customers with an order above the average amount
SELECT CustomerID, FirstName, LastName
FROM Customers
WHERE CustomerID IN (
    SELECT CustomerID
    FROM Orders
    WHERE TotalAmount > (SELECT AVG(TotalAmount) FROM Orders)
);

-- 6. Employees earning above the average salary
SELECT EmployeeID, FirstName, LastName, Salary
FROM Employees
WHERE Salary > (SELECT AVG(Salary) FROM Employees);

-- 7. Year and month of each order
SELECT OrderID, YEAR(OrderDate) AS OrderYear, MONTH(OrderDate) AS OrderMonth
FROM Orders;

-- 8. Days between the order date and today
SELECT OrderID, OrderDate, DATEDIFF(CURDATE(), OrderDate) AS DaysSinceOrder
FROM Orders;

-- 9. Order date as DD-MMM-YYYY
SELECT OrderID, DATE_FORMAT(OrderDate, '%d-%b-%Y') AS FormattedDate
FROM Orders;

-- 10. Full name
SELECT CustomerID, CONCAT(FirstName, ' ', LastName) AS FullName
FROM Customers;

-- 11. Replace 'John' with 'Jonathan'
SELECT CustomerID, REPLACE(FirstName, 'John', 'Jonathan') AS UpdatedName
FROM Customers;

-- 12. FirstName in uppercase, LastName in lowercase
SELECT UPPER(FirstName) AS FirstName, LOWER(LastName) AS LastName
FROM Customers;

-- 13. Trim extra spaces from Email
SELECT CustomerID, TRIM(Email) AS CleanEmail
FROM Customers;

-- 14. Running total of order amounts
SELECT OrderID, OrderDate, TotalAmount,
       SUM(TotalAmount) OVER (ORDER BY OrderDate, OrderID) AS RunningTotal
FROM Orders;

-- 15. Rank orders by amount
SELECT OrderID, TotalAmount,
       RANK() OVER (ORDER BY TotalAmount DESC) AS AmountRank
FROM Orders;

-- 16. Discount by order amount
SELECT OrderID, TotalAmount,
       CASE
           WHEN TotalAmount > 1000 THEN '10%'
           WHEN TotalAmount > 500  THEN '5%'
           ELSE '0%'
       END AS Discount,
       ROUND(CASE
           WHEN TotalAmount > 1000 THEN TotalAmount * 0.90
           WHEN TotalAmount > 500  THEN TotalAmount * 0.95
           ELSE TotalAmount
       END, 2) AS FinalAmount
FROM Orders;

-- 17. Salary category
SELECT EmployeeID, FirstName, LastName, Salary,
       CASE
           WHEN Salary >= 60000 THEN 'High'
           WHEN Salary >= 50000 THEN 'Medium'
           ELSE 'Low'
       END AS SalaryCategory
FROM Employees;