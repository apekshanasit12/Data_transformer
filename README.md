
# Data Transformer📊

A SQL project that simulates a Corporate Data Analysis System. It practises joins, subqueries, date and string functions, window functions and the `CASE` expression.

## Core Functionalities

1. Customer Information Management
2. Sales Transaction Processing
3. Employee Performance Data

## Requirements

- MySQL 8.0 or later (needed for window functions)
- Any MySQL client, such as MySQL Workbench or the `mysql` command line

## Database Schema

| Table | Fields |
|---|---|
| `Customers` | CustomerID, FirstName, LastName, Email, RegistrationDate |
| `Orders` | OrderID, CustomerID, OrderDate, TotalAmount |
| `Employees` | EmployeeID, FirstName, LastName, Department, HireDate, Salary |

`Orders.CustomerID` references `Customers.CustomerID`.

## Setup

Run this script first.

```sql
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
```

## Queries

### Joins

**1. INNER JOIN: orders with customer details**

```sql
SELECT o.OrderID, o.OrderDate, o.TotalAmount,
       c.CustomerID, c.FirstName, c.LastName, c.Email
FROM Orders o
INNER JOIN Customers c ON o.CustomerID = c.CustomerID;
```

**2. LEFT JOIN: all customers and their orders, if any**

```sql
SELECT c.CustomerID, c.FirstName, c.LastName,
       o.OrderID, o.OrderDate, o.TotalAmount
FROM Customers c
LEFT JOIN Orders o ON c.CustomerID = o.CustomerID;
```

**3. RIGHT JOIN: all orders and their customers, if any**

```sql
SELECT o.OrderID, o.OrderDate, o.TotalAmount,
       c.CustomerID, c.FirstName, c.LastName
FROM Customers c
RIGHT JOIN Orders o ON c.CustomerID = o.CustomerID;
```

**4. FULL OUTER JOIN: all customers and all orders**

MySQL has no `FULL OUTER JOIN`, so this combines a left join with the unmatched rows from a right join.

```sql
SELECT c.CustomerID, c.FirstName, c.LastName, o.OrderID, o.TotalAmount
FROM Customers c
LEFT JOIN Orders o ON c.CustomerID = o.CustomerID
UNION ALL
SELECT c.CustomerID, c.FirstName, c.LastName, o.OrderID, o.TotalAmount
FROM Customers c
RIGHT JOIN Orders o ON c.CustomerID = o.CustomerID
WHERE c.CustomerID IS NULL;
```

### Subqueries

**5. Customers with an order above the average amount**

```sql
SELECT CustomerID, FirstName, LastName
FROM Customers
WHERE CustomerID IN (
    SELECT CustomerID
    FROM Orders
    WHERE TotalAmount > (SELECT AVG(TotalAmount) FROM Orders)
);
```

**6. Employees earning above the average salary**

```sql
SELECT EmployeeID, FirstName, LastName, Salary
FROM Employees
WHERE Salary > (SELECT AVG(Salary) FROM Employees);
```

### Date Functions

**7. Year and month of each order**

```sql
SELECT OrderID, YEAR(OrderDate) AS OrderYear, MONTH(OrderDate) AS OrderMonth
FROM Orders;
```

**8. Days between the order date and today**

```sql
SELECT OrderID, OrderDate, DATEDIFF(CURDATE(), OrderDate) AS DaysSinceOrder
FROM Orders;
```

**9. Order date as DD-MMM-YYYY**

```sql
SELECT OrderID, DATE_FORMAT(OrderDate, '%d-%b-%Y') AS FormattedDate
FROM Orders;
```

### String Functions

**10. Full name**

```sql
SELECT CustomerID, CONCAT(FirstName, ' ', LastName) AS FullName
FROM Customers;
```

**11. Replace 'John' with 'Jonathan'**

This changes only the query output, not the stored data.

```sql
SELECT CustomerID, REPLACE(FirstName, 'John', 'Jonathan') AS UpdatedName
FROM Customers;
```

**12. FirstName in uppercase, LastName in lowercase**

```sql
SELECT UPPER(FirstName) AS FirstName, LOWER(LastName) AS LastName
FROM Customers;
```

**13. Trim extra spaces from Email**

```sql
SELECT CustomerID, TRIM(Email) AS CleanEmail
FROM Customers;
```

### Window Functions

**14. Running total of order amounts**

```sql
SELECT OrderID, OrderDate, TotalAmount,
       SUM(TotalAmount) OVER (ORDER BY OrderDate, OrderID) AS RunningTotal
FROM Orders;
```

**15. Rank orders by amount**

```sql
SELECT OrderID, TotalAmount,
       RANK() OVER (ORDER BY TotalAmount DESC) AS AmountRank
FROM Orders;
```

### CASE Expressions

**16. Discount by order amount**

Over 1000 gets 10% off, over 500 gets 5% off, and the rest get none.

```sql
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
```

**17. Salary category**

The brief gives no limits, so this project uses: High is 60,000 or more, Medium is 50,000 to 59,999.99, and Low is under 50,000.

```sql
SELECT EmployeeID, FirstName, LastName, Salary,
       CASE
           WHEN Salary >= 60000 THEN 'High'
           WHEN Salary >= 50000 THEN 'Medium'
           ELSE 'Low'
       END AS SalaryCategory
FROM Employees;
```

## Skills Covered

- Inner, left, right and full outer joins
- Subqueries
- Date and string manipulation
- Window functions
- Conditional logic with `CASE`
