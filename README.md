# Northwind Traders — SQL Business Case Study

## Overview
A end-to-end SQL business analysis of Northwind Traders, a fictitious food import/export company. Given the company's transactional database, I identified five business questions and answered each using advanced SQL techniques — then visualised the findings in a Power BI dashboard.

**Tools:** SQLite · VSCode (SQLTools) · Power BI  
**Skills demonstrated:** CTEs · Window functions · Subqueries · HAVING · Multi-table joins

---

## Business Questions & Findings

### Q1 — Who are our highest-value customers? `CTE`
Segmented all 93 customers into High Value (>$5M) and Mid Value (>$3M) tiers.  
**Finding:** 75% of customers fall in the High Value tier, indicating a loyal, high-spending customer base concentrated in the USA, Brazil, and France.

### Q2 — Which employees are our top sales performers? `Window function — RANK, LAG`
Ranked all 9 employees by total revenue and calculated the gap to the next rank.  
**Finding:** Margaret Peacock leads with $51.5M in revenue, only $101K ahead of #2 Steven Buchanan — the top performers are tightly clustered, suggesting consistent team performance.

### Q3 — Which customers spend above the company average? `Subquery`
Used a nested subquery to compute average customer spend, then filtered to customers above that threshold.  
**Finding:** 49 of 93 customers (53%) spend above the average order value, indicating a healthy distribution with no over-reliance on a single account.

### Q4 — Which product categories drive the most revenue? `Aggregation + HAVING`
Aggregated revenue by category and filtered to those exceeding $10,000 in total sales.  
**Finding:** Beverages is the clear top category at $92M — nearly double Confections at #2. Grains/Cereals is the weakest performer.

### Q5 — Which markets and categories should we prioritise? `Multi-table join (5 tables)`
Joined Customers, Orders, Order Details, Products, and Categories to produce a country × category revenue matrix.  
**Finding:** USA + Beverages is the single highest-revenue combination at $12.6M. USA, France, and Germany consistently appear in the top positions across all categories.

### Bonus — Is revenue growing month-over-month? `Window function — LAG`
Revenue trends across 2020–2023 show consistent monthly fluctuations, peaking in late 2021 and late 2022, with notable dips in early 2022 — suggesting recurring seasonal patterns worth monitoring.

---

## Dashboard
![Dashboard](dashboard.png)

---

## Repository Structure
```
├── northwind_analysis.sql   # All SQL queries
├── data/
│   ├── q1_customer_segments.csv
│   ├── q2_employee_ranking.csv
│   ├── q3_above_average_customers.csv
│   ├── q4_category_revenue.csv
│   ├── q5_country_category_revenue.csv
│   └── q6_monthly_trend.csv
├── dashboard.pbix
├── dashboard.png
└── README.md
```

---

## Key Takeaways
- Beverages is Northwind's dominant category across all major markets
- The USA, France, and Germany represent the core revenue base
- Employee performance is remarkably consistent — top 3 employees are within 3% of each other by revenue
- Over half of all customers spend above the average, indicating low revenue concentration risk