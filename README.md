# Northwind Traders SQL Analysis

**Motivating Question:** *How can SQL be used to extract practical business insights from a relational dataset?*

This project uses SQLite and DBeaver to query the Northwind Traders database (`northwind-data.db`). By joining order history with product catalogs, customer directories, employee rosters, and shipping logs, these queries pull clear answers on revenue drivers, customer activity, sales performance, and shipping delays straight from the raw tables.

---

## Database Structure

The `northwind-data.db` database models a specialty food import/export wholesaler across eight core tables:

| Table(s) | Scope & Contents | Key Columns |
| :--- | :--- | :--- |
| **Orders & "Order Details"** | 830 customer orders (July 2016 to May 2018) and 2,155 line-item transactions | `OrderID` |
| **Products, Categories, & Suppliers** | 77 products across 8 food/beverage categories and 29 suppliers | `ProductID`, `CategoryID`, `SupplierID` |
| **Customers** | 93 client accounts across Europe and the Americas (91 active, 2 with zero orders) | `CustomerID` |
| **Employees** | 9 staff members handling customer orders | `EmployeeID` |
| **Shippers** | 3 logistics carriers (`ShipVia` on orders) | `ShipperID` |

---

## Data Analysis & Key Insights

### 1. Trends and Patterns Observed

* **Top Revenue Categories:** **Beverages** (`$267,868.18`) and **Dairy Products** (`$234,507.29`) lead all categories, making up nearly 40% of Northwind's ~$1.27M total net revenue. **Confections** (`$167,357.23`) and **Meat/Poultry** (`$163,022.36`) sit in a strong second tier, while **Grains/Cereals** (`$95,744.59`) ranks last.
* **Heavy Reliance on Top Accounts:** A handful of wholesale buyers carry a large share of total sales. Three accounts alone clear `$100,000` in net spend and make up over a quarter of all company revenue:
  * **QUICK-Stop** (Germany): `$110,277.30` across 28 orders
  * **Ernst Handel** (Austria): `$104,874.98` across 30 orders
  * **Save-a-lot Markets** (USA): `$104,361.95` across 31 orders
* **Steady Year-over-Year Growth:** Annual totals climb from `$208,083.97` (152 orders) in the partial 2016 launch year to `$617,085.20` (408 orders) in 2017. Through early May 2018, sales already stand at `$440,623.87` (270 orders), outpacing 2017's monthly average while average order value rose from `$1,368.97` to `$1,631.94`.
* **Sales Team Standouts:** **Margaret Peacock** (`$232,890.85` across 156 orders), **Janet Leverling** (`$202,812.84` across 127 orders), and **Nancy Davolio** (`$192,107.60` across 123 orders) lead the 9-person team, beating the team average (`~$140,644`) mainly through higher order volume rather than larger basket sizes.

### 2. Unexpected Findings

* **Inactive Customer Accounts:** Using a `LEFT JOIN` between `Customers` and `Orders` flagged two registered accounts with zero orders on record: **FISSA Fabrica Inter. Salchichas S.A.** (`FISSA`, Spain) and **Paris spécialités** (`PARIS`, France). Both represent clear targets for sales follow-up.
* **Single-Product Skew in Beverages:** Even though Beverages ranks #1 in revenue, one ultra-luxury wine, **Côte de Blaye** at `$263.50`/unit (nearly 9x the `$28.87` catalog average), generates over half of the category's total sales, while most other drinks are inexpensive sodas and teas.
* **Unshipped Orders & Carrier Trade-Offs:** Filtering `ShippedDate` shows 21 orders were still unshipped when the dataset closed in May 2018. Across the 809 shipped orders, all three carriers land between 3.6% and 5.1% late deliveries, though cost and speed vary:
  * **United Package:** 315 orders | `$87.48` avg freight | `9.2` days to ship | `5.1%` late (16 orders)
  * **Federal Shipping:** 249 orders | `$81.78` avg freight | `7.5` days to ship | `3.6%` late (9 orders)
  * **Speedy Express:** 245 orders | `$65.45` avg freight | `8.6` days to ship | `4.9%` late (12 orders)

---

## Connection to the Motivating Question

Together, these queries show how SQL answers real operational questions directly inside the database:

* **Joins (`INNER` vs. `LEFT`)** separate active sales activity from missing links, such as registered customers who have never placed an order.
* **Conditional Aggregation (`CASE`, `SUM`, `AVG`)** measures carrier shipping times, freight costs, and late-delivery rates side by side.
* **CTEs (`WITH`) and Subqueries** handle multi-step comparisons, like measuring each rep's revenue against the overall team average, without exporting data to a spreadsheet.

## SQL Queries Overview

All six queries live in `FinalScript.sql` and run directly against `northwind-data.db` in DBeaver:

| Query | Key SQL Concepts | Purpose |
| :--- | :--- | :--- |
| **1. Revenue by Category** | `JOIN`, `GROUP BY`, `SUM`, `COUNT`, `ROUND` | Identify which product categories generate the most revenue accounting for line-item discounts and order volume. |
| **2. Customer Activity & Inactive Accounts** | `LEFT JOIN`, `COALESCE`, `COUNT`, `SUM` | Evaluate total spend across all registered customers and use LEFT JOIN to uncover accounts that have never placed an order. |
| **3. Above-Average Priced Products** | `INNER JOIN`, Subqueries, `WHERE`, `AVG` | Filter active products whose unit price exceeds the overall catalog average to see our most expensive items. |
| **4. Annual Sales Trend (2016-2018)** | CTE (`WITH`), `CASE`, `LIKE`, `AVG` | Aggregate order totals first in a CTE and then track annual order volume, net revenue, and average order value across years. |
| **5. Employee Sales vs. Team Average** | CTE (`WITH`), Subquery, `INNER JOIN`, `AVG` | Rank sales reps by total net revenue generated and compare each employee's output against the team-wide average. |
| **6. Shipping Carrier Efficiency** | `INNER JOIN`, `JULIANDAY`, `CASE`, `AVG` | Compare freight costs, transit times, and late shipments across shipping carriers for all fulfilled orders.  |
