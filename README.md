# DecodeLabs Data Analytics | Project 3: SQL Data Analysis

**Intern:** Viraj Jadhav | **Batch:** 2026 | **Tool:** SQL (SQLite) + Python for loading the data

## Goal
Use SQL queries to extract business insights from the orders dataset, using `SELECT`, `WHERE`, `ORDER BY`, `GROUP BY` and the basic aggregations `COUNT`, `SUM`, `AVG`.

## Dataset
`data/Dataset_for_Data_Analytics.xlsx`: 1,200 e-commerce orders (Jan 2023 to Jun 2025), 14 columns.

| Column | Meaning |
|---|---|
| OrderID, CustomerID, TrackingNumber | identifiers |
| Date | order date |
| Product | Chair, Desk, Laptop, Monitor, Phone, Printer, Tablet |
| Quantity, UnitPrice, TotalPrice | order size and value (TotalPrice = Quantity x UnitPrice) |
| PaymentMethod | Cash, Credit Card, Debit Card, Gift Card, Online |
| OrderStatus | Cancelled, Delivered, Pending, Returned, Shipped |
| CouponCode | FREESHIP, SAVE10, WINTER15 (309 blanks stored as real `NULL`) |
| ReferralSource | Email, Facebook, Google, Instagram, Referral |
| ShippingAddress, ItemsInCart | delivery address, items in the cart |

Data check before querying: no duplicate OrderIDs, no missing values except CouponCode, and TotalPrice matches Quantity x UnitPrice on every row.

## Repository structure
```
.
├── README.md
├── data/
│   ├── Dataset_for_Data_Analytics.xlsx   # original dataset
│   └── orders.csv                        # same data as CSV
├── database/
│   └── orders.db                         # SQLite database (table: orders)
├── sql/
│   └── queries.sql                       # all 25 queries with business questions
├── scripts/
│   └── build_db_and_run_queries.py       # loads Excel -> SQLite and runs every query
└── results/
    └── query_results.md                  # query + output for each of the 25 queries
```

## How to run
```bash
pip install pandas openpyxl tabulate
python scripts/build_db_and_run_queries.py
```
Or open `database/orders.db` in **DB Browser for SQLite** and paste any query from `sql/queries.sql`.

## What the 25 queries cover
| Section | Queries | Concepts |
|---|---|---|
| A. SELECT basics | Q1-Q3 | `SELECT *`, chosen columns, aliases (`AS`), `DISTINCT`, `LIMIT` |
| B. Filtering | Q4-Q8 | `WHERE`, `AND`, `BETWEEN`, `IN`, `LIKE`, `IS NULL` |
| C. Sorting | Q9-Q10 | `ORDER BY` (single and multi-column, `DESC`) |
| D. Aggregations | Q11-Q12 | `COUNT`, `SUM`, `AVG`, `MIN`, `MAX`, `COUNT(*)` vs `COUNT(column)` |
| E. Grouping | Q13-Q19 | `GROUP BY` on product, status, payment, referral, coupon, year, month |
| F. HAVING | Q20-Q22 | filtering after grouping, `WHERE` + `GROUP BY` + `HAVING` together |
| G. Bonus | Q23-Q25 | percentage contribution (subquery), `CASE WHEN` inside `SUM` |

## Key insights (from the query results)
1. **Business size (Q11):** 1,200 orders from 1,189 customers, about 3,535 units and **1,264,761.96** in total order value. Average order value is **1,053.97**.
2. **Top products (Q13, Q23):** Chair and Printer are almost tied for first place (about 195.6K each, 15.5% of revenue each). Phone is last at 12.0%.
3. **A large share of orders never completes (Q14, Q24, Q25):** Cancelled (250) and Returned (247) orders are **41.4% of all orders** and about **519.7K** of order value. That is more than the value of Delivered and Shipped orders (about 488.8K). Monitor, Tablet and Laptop have the highest cancel/return rate (about 43-44%).
4. **Marketing (Q16):** Instagram brings the most revenue (275.3K), Referral the least (226.8K). Facebook has the highest average order value (1,098.29).
5. **Payments (Q15):** Credit Card orders have the highest average value (1,127.55) and the top revenue; Debit Card is the lowest.
6. **Coupons (Q17):** Average order value is similar with or without a coupon (1,036 to 1,070), so coupons are not visibly changing basket size in this data.
7. **Trend (Q18, Q19):** Revenue fell from 552.6K (2023) to 480.2K (2024); 2025 has only six months of data (231.9K), so it is not directly comparable. The best single month was June 2024 (68.1K).
8. **Repeat customers (Q22):** Only 11 customers ordered more than once, so almost all revenue comes from first-time buyers.

## Things I learned
- **Execution order:** `FROM` -> `WHERE` -> `GROUP BY` -> `HAVING` -> `SELECT` -> `ORDER BY`. That is why an alias created in `SELECT` can be used in `ORDER BY` but not in `WHERE` (the "alias trap").
- **`WHERE` vs `HAVING`:** `WHERE` filters rows before grouping; `HAVING` filters groups after aggregation (Q20, Q21, Q22).
- **NULLs:** `COUNT(*)` counts every row, `COUNT(CouponCode)` skips NULLs (Q12), and `SUM`/`AVG` ignore NULLs.
- **Integer division:** in SQLite `COUNT(*) / total` gives 0, so percentages use `100.0 * ...` (Q14, Q23, Q24).

## Notes
- Dialect is SQLite. For MySQL replace `STRFTIME('%Y', Date)` with `YEAR(Date)` and `STRFTIME('%Y-%m', Date)` with `DATE_FORMAT(Date, '%Y-%m')`.
- Full output for every query is in `results/query_results.md`.

## Query screenshots

**Q1: Preview the table**
![Q1](screenshots/Q.1.png)

**Q11: Overall business KPIs**
![Q11](screenshots/Q.11.png)

**Q13: Revenue by product**

![Q13](screenshots/Q.13.png)

**Q20: Products with average order value above 1,050 (HAVING)**

![Q20](screenshots/Q.20.png)

**Q23: Percentage contribution of each product to revenue**
![Q23](screenshots/Q.23.png)
