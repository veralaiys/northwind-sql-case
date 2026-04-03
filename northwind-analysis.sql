-- Query 1: customer segmentation by total spend (CTE)
-- Business question: Which are our highest value customers?
WITH customer_spend AS (
    SELECT
        c.CustomerID,
        c.CompanyName,
        c.Country,
        COUNT(o.OrderID) AS total_orders,
        ROUND(SUM(od.UnitPrice * od.Quantity * (1 - od.Discount)), 2) AS total_revenue
    FROM Customers c
    JOIN Orders o ON c.CustomerID = o.CustomerID
    JOIN "Order Details" od ON o.orderID = od.OrderID
    GROUP BY c.CustomerID, c.CompanyName, c.Country
)

SELECT
    CustomerID,
    CompanyName,
    Country,
    total_orders,
    total_revenue,
    CASE
        WHEN total_revenue >= 5000000 THEN "High Value"
        WHEN total_revenue >= 3000000 THEN "Mid Value"
        ELSE "Low Value"
    END AS segment
FROM customer_spend
ORDER BY total_revenue DESC;

-- Query 2: Employee sales ranking over time (window function)
-- Business question: Which employees are our top performers by revenue?
SELECT
    e.EmployeeID,
    e.FirstName || ' ' || e.LastName AS employee_name,
    COUNT(o.OrderID)                  AS total_orders,
    ROUND(SUM(od.UnitPrice * od.Quantity * (1 - od.Discount)), 2) AS total_revenue,
    RANK() OVER (ORDER BY SUM(od.UnitPrice * od.Quantity * (1 - od.Discount)) DESC) AS revenue_rank,
    ROUND(SUM(od.UnitPrice * od.Quantity * (1 - od.Discount)) - 
        LAG(SUM(od.UnitPrice * od.Quantity * (1 - od.Discount))) 
        OVER (ORDER BY SUM(od.UnitPrice * od.Quantity * (1 - od.Discount)) DESC), 2) AS gap_to_next_rank
FROM Employees e
JOIN Orders o           ON e.EmployeeID = o.EmployeeID
JOIN "Order Details" od ON o.OrderID    = od.OrderID
GROUP BY e.EmployeeID, e.FirstName, e.LastName
ORDER BY revenue_rank;

-- Query 3: Customers who spent above the company average (subquery)
-- Business question:  Which customers are outperforming the average spend?
SELECT
    c.CustomerID,
    c.CompanyName,
    c.Country,
    ROUND(SUM(od.UnitPrice * od.Quantity * (1 - od.Discount)), 2) AS total_revenue
FROM Customers c
JOIN Orders o ON c.CustomerID = o.CustomerID
JOIN "Order Details" od ON o.orderID = od.orderID
GROUP BY c.CustomerID, c.CompanyName, c.Country
HAVING SUM(od.UnitPrice * od.Quantity * (1 - od.Discount)) > (
    SELECT AVG(customer_total)
    FROM (
        SELECT SUM(od2.UnitPrice * od2.Quantity * (1 - od2.Discount)) AS customer_total
        FROM Orders o2
        JOIN "Order Details" od2 ON o2.OrderID = od2.OrderID
        GROUP BY o2.CustomerID
    )
)
ORDER BY total_revenue DESC;

-- Query 4: Revenue by product category (aggregation + HAVING)
-- Business question: Which product categories are driving the most revenue?
SELECT
    cat.CategoryName,
    COUNT(DISTINCT o.OrderID) AS total_orders,
    ROUND(SUM(od.UnitPrice * od.Quantity * (1 - od.Discount)), 2) AS total_revenue,
    ROUND(SUM(od.UnitPrice * od.Quantity * (1 - od.Discount))
        / COUNT(DISTINCT o.OrderID), 2) AS avg_order_value
FROM Categories cat
JOIN Products p ON cat.CategoryID = p.CategoryID
JOIN "Order Details" od ON p.ProductID = od.ProductID
JOIN Orders o ON od.OrderID = o.orderID
GROUP BY cat.CategoryID, cat.CategoryName
HAVING SUM(od.UnitPrice * od.Quantity * (1 - od.Discount)) > 10000
ORDER BY total_revenue DESC;

-- Query 5: Revenue by country and product category (multi-table join)
-- Business question: Which markets & categories should we prioritise for growth?
SELECT
    c.Country,
    cat.CategoryName,
    COUNT(DISTINCT o.OrderID) AS total_orders,
    ROUND(SUM(od.UnitPrice * od.Quantity * (1 - od.Discount)), 2) AS total_revenue
FROM Customers c
JOIN Orders o ON c.CustomerID = o.CustomerID
JOIN "Order Details" od ON o.OrderID = od.OrderID
JOIN Products p ON od.ProductID = p.ProductID
JOIN Categories cat ON p.CategoryID = cat.CategoryID
GROUP BY c.Country, cat.CategoryName
ORDER BY total_revenue DESC;

-- Query 6 (BONUS): Month-over-month revenue trend (LAG window function)
-- Business question: Is revenue growing or declining over time?
SELECT
    strftime('%Y-%m', o.OrderDate) AS order_month,
    ROUND(SUM(od.UnitPrice * od.Quantity * (1 - od.Discount)), 2) AS monthly_revenue,
    ROUND(SUM(od.UnitPrice * od.Quantity * (1 - od.Discount)) - 
        LAG(SUM(od.UnitPrice * od.Quantity  * (1 - od.Discount)))
        OVER (ORDER BY strftime('%Y-%m', o.OrderDate)), 2) AS mom_change
FROM Orders o
JOIN "Order Details" od ON o.OrderID = od.OrderID
GROUP BY order_month
ORDER BY order_month;