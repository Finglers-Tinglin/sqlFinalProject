/* Northwind Traders SQLite Analysis
   Database: northwind-data.db
   Dbeaver using SQLite */

/* sectionOne: Net Revenue and Units Sold by Product Category
   Concept: SELECT, INNER JOIN, GROUP BY, ORDER BY, SUM, COUNT, ROUND
   Purpose: Identify which product categories generate the most revenue
   		    accounting for line-item discounts and order volume.*/

SELECT 
	Categories.categoryName,
	COUNT(DISTINCT Products.ProductID) AS activeProducts,
	COUNT("Order Details".OrderID) AS orderLineItems,
	SUM("Order Details".Quantity) AS totalUnitsSold,
	ROUND(SUM("Order Details".UnitPrice * "Order Details".Quantity * (1 - "Order Details".Discount)), 2) AS netRevenue
FROM Categories
JOIN Products
	ON Categories.CategoryID = Products.CategoryID
JOIN "Order Details"
	ON Products.ProductID = "Order Details".ProductID
GROUP BY Categories.CategoryName 
ORDER BY netRevenue DESC;

/* sectionTwo: Customer Order Activity and Inactive Account Detection
   Concept: LEFT JOIN, GROUP BY, ORDER BY, COUNT, SUM, COALESCE
   Purpose: Evaluate total spend across all registered customers and use LEFT JOIN
   			to uncover accounts that have never placed an order. */

SELECT 
	Customers.CustomerID,
	Customers.CompanyName,
	Customers.Country,
	Customers.Region,
	COUNT(DISTINCT Orders.OrderID) AS totalOrders,
	ROUND(COALESCE(SUM("Order Details".UnitPrice * "Order Details".Quantity * (1 - "Order Details".Discount)), 0), 2) AS totalSpent
FROM Customers
LEFT JOIN Orders
	ON Customers.CustomerID  = Orders.CustomerID 
LEFT JOIN "Order Details"
	ON Orders.OrderID = "Order Details".OrderID 
GROUP BY Customers.CustomerID, Customers.CompanyName, Customers.Country, Customers.Region
ORDER BY totalSpent DESC;

/* sectionThree: Products with prices exceeding the catalog average
   Concept: WHERE, Subqueries, INNER JOIN, ORDER BY, AVG
   Purpose: Filter active products whose unit price exceeds the overall
			catalog average to see our most expensive items. */

SELECT 
	Products.ProductID,
	Products.ProductName,
	Categories.CategoryName,
	Products.UnitPrice,
	ROUND((SELECT AVG(UnitPrice) FROM Products), 2) AS catalogAvgPrice,
	Products.UnitsInStock
FROM Products
INNER JOIN Categories
	ON Products.CategoryID = Categories.CategoryID
WHERE Products.Discontinued = '0'
	AND Products.UnitPrice > (SELECT AVG(UnitPrice) FROM Products)
ORDER BY Products.UnitPrice DESC;

/* sectionFour: Monthly sales trend and average order value between 2016 and 2018
   Concept: Common table expressions (CTE), CASE, LIKE, GROUP BY, ORDER BY, AVG
   Purpose: Aggregate order totals first in a CTE and then track annual order
   			volume, net revenue, and average order value across years. */

WITH OrderTotals AS (
	SELECT 
		Orders.OrderID,
		CASE 
			WHEN Orders.OrderDate LIKE '2016-%' THEN '2016'
			WHEN Orders.OrderDate LIKE '2017-%' THEN '2017'
			WHEN Orders.OrderDate LIKE '2018-%' THEN '2018'
		END AS orderYear,
		SUM("Order Details".UnitPrice * "Order Details".Quantity * (1 - "Order Details".Discount)) AS Order_Revenue
	FROM Orders
	INNER JOIN "Order Details"
		ON Orders.OrderID = "Order Details".OrderID
	WHERE Orders.OrderDate IS NOT NULL
	GROUP BY Orders.OrderID, orderYear
)
SELECT 
	orderYear,
	COUNT(OrderID) AS totalOrders,
	ROUND(SUM(Order_Revenue), 2) AS annualRevenue,
	ROUND(AVG(Order_Revenue), 2) AS avgOrderValue
FROM OrderTotals
GROUP BY orderYear
ORDER BY orderYear ASC;

/* sectionFive: Employee sales performance vs. company average
   Concept: CTE, INNER JOIN, GROUP BY, ORDER BY, COUNT, SUM, AVG
   Purpose: Rank sales reps by total net revenue generated and compare
   			each employee's output against the team-wide average. */

WITH EmployeeSales AS (
	SELECT
		Employees.EmployeeID,
		Employees.FirstName || ' ' || Employees.LastName AS employeeName,
		Employees.Title,
		COUNT(DISTINCT Orders.OrderID) AS ordersHandled,
		SUM("Order Details".UnitPrice * "Order Details".Quantity * (1 - "Order Details".Discount)) AS totalRevenue
	FROM Employees
	INNER JOIN Orders
		ON Employees.EmployeeID = Orders.EmployeeID
	INNER JOIN "Order Details"
		ON Orders.OrderID = "Order Details".OrderID 
	GROUP BY Employees.EmployeeID, employeeName, Employees.Title 
)
SELECT
	employeeName,
	Title,
	ordersHandled,
	ROUND(totalRevenue, 2) AS totalRevenue,
	ROUND(totalRevenue / ordersHandled, 2) AS revenuePerOrder,
	ROUND(totalRevenue - (SELECT AVG(totalRevenue) FROM EmployeeSales), 2) AS fromTeamAverage
FROM EmployeeSales 
ORDER BY totalRevenue DESC;

/* sectionSix: Shipping carrier efficiency and late delivery analysis
   Concept: INNER JOIN, WHERE, GROUP BY, JULIANDAY, CASE, AVG, SUM
   Purpose: Compare freight costs, transit times, and late shipments across
			shipping carriers for all fulfilled orders. */

SELECT 
	Shippers.CompanyName AS shipperName,
	COUNT(Orders.OrderID) AS shippedOrders,
	ROUND(AVG(Orders.Freight), 2) AS avgFreightCost,
	ROUND(AVG(JULIANDAY(Orders.ShippedDate) - JULIANDAY(Orders.orderDate)), 1) AS avgDaysToShip,
	SUM(CASE WHEN Orders.ShippedDate > Orders.RequiredDate THEN 1 ELSE 0 END) AS lateDeliveries,
	ROUND(100.0 * SUM(CASE WHEN Orders.ShippedDate > Orders.RequiredDate THEN 1 ELSE 0 END) / COUNT(Orders.OrderID), 1) AS lateDeliveryPct
FROM Shippers
INNER JOIN Orders
	ON Shippers.ShipperID = Orders.ShipVia
WHERE Orders.shippedDate IS NOT NULL
GROUP BY Shippers.CompanyName 
ORDER BY shippedOrders DESC;