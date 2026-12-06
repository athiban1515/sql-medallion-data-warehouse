# Advanced Analytics Insights

This document contains the main observations and learnings from each advanced analysis performed on the Gold layer of the Data Warehouse.

---

## 01. Change Over Time Analysis

### What I explored

- Analyzed monthly sales performance from December 2010 to January 2014.
- Compared monthly sales, active customers, and quantity sold.
- Explored different date-grouping approaches using `YEAR()`, `MONTH()`, `DATETRUNC()`, and `FORMAT()`.

### What I found

- The sales data covers December 2010 to January 2014.
- December 2013 recorded the highest monthly sales at **1,874,128**.
- December 2010 recorded the lowest monthly sales at **43,419**.
- There was a sharp drop from December 2013 to January 2014. The number of customers fell from 2,133 to 834, along with a significant drop in sales.
- Customers increased sharply from 627 in January 2013 to 1,373 in February 2013, but this did not result in a similar increase in overall sales.

### What I learned

- Analyzing metrics over time helps identify periods of growth, decline, and unusual changes.
- Customer count and sales do not always move together.
- An increase in customers does not necessarily result in a proportional increase in sales.
- Monthly analysis provides a useful starting point for investigating sales trends and customer behavior.

---

## 02. Cumulative Analysis

### What I explored

- Calculated monthly sales and the running total of sales over time.
- Used a window function with `SUM() OVER(ORDER BY order_month)` to calculate cumulative sales.

### What I found

- The running total sales keep increasing over time.
- Each month's sales are added to all previous months' sales.
- The running total represents accumulated sales from December 2010 up to each respective month.

### What I learned

- `SUM() OVER(ORDER BY order_month)` calculates a running total without collapsing the monthly rows.
- Running totals help understand the accumulated performance of the business over time.
- Cumulative analysis provides a broader view of business performance and helps identify overall growth patterns.

---

## 03. Performance Analysis

### What I explored

- Compared yearly sales for each product.
- Compared each year's sales against the product's average yearly sales.
- Used `LAG()` to compare current-year sales with the previous available year's sales.
- Identified products with increasing and decreasing sales performance.

### What I found

1. **Strong product sales growth in 2013**

   Many products recorded higher sales in 2013 compared with their previous available year. Several products also performed above their average yearly sales.

2. **Lower sales in 2014**

   Many accessories, clothing items, and other products showed lower sales in 2014 compared with 2013.

3. **Some products continued growing**

   Not every product followed the same pattern. For example, Road-250 Black-44 increased its sales from 279,818 in 2012 to 342,020 in 2013.

4. **Products with only one year of sales**

   Some products appeared in only one year. Their average sales equaled their current sales, resulting in a zero difference from average and an `Avg` status.

5. **Previous-year comparisons are not always consecutive**

   Some products had no sales record for a particular year. `LAG()` compares against the previous available record, which may not be the immediately preceding calendar year.

### What I learned

- `AVG() OVER(PARTITION BY product_name)` calculates average sales separately for each product.
- `LAG()` helps compare current performance with previous available performance.
- `CASE` converts numerical differences into understandable performance categories.
- Product-level analysis helps identify which products are growing and which are declining.
- Comparing performance against an average and comparing it against the previous year answer two different business questions.

### Important Consideration

2014 sales are significantly lower for many products, but the dataset only covers January 2014 for that year. Therefore, comparing partial-year 2014 sales directly with full-year 2013 sales may be misleading.

---

## 04. Segmentation Analysis

### What I explored

- Segmented products into four cost ranges using `CASE`.
- Counted the number of products in each cost range using `GROUP BY` and `COUNT()`.

### What I found

| Product Cost Range | Number of Products |
|---|---:|
| Below 100 | 110 |
| 100–500 | 101 |
| 500–1000 | 45 |
| Above 1000 | 39 |
| **Total** | **295** |

- The Below 100 segment has the highest number of products, with 110 products.
- The 100–500 segment contains 101 products.
- The 500–1000 segment contains 45 products.
- The Above 1000 segment has the fewest products, with 39.
- Approximately **71.5% of products have a cost below 500**.

### What I learned

- `CASE` is used to create custom categories based on specified conditions.
- `GROUP BY` and `COUNT()` help summarize records within each category.
- Segmentation helps understand how products are distributed across different cost ranges.

---

## 05. Part-to-Whole Analysis

### What I explored

- Analyzed sales contribution by product category.
- Calculated total sales for each category using `SUM()`.
- Used `SUM() OVER()` to calculate overall sales across all categories.
- Calculated each category's percentage contribution to overall sales.

### What I found

| Product Category | Total Sales | Contribution |
|---|---:|---:|
| Bikes | 28,316,272 | 96.46% |
| Accessories | 700,262 | 2.39% |
| Clothing | 339,716 | 1.16% |
| **Total** | **29,356,250** | **100%** |

- Bikes contribute the most to overall sales, generating **28,316,272 (96.46%)**.
- Accessories contribute 700,262 (2.39%).
- Clothing contributes 339,716 (1.16%).
- Bikes account for the overwhelming majority of overall sales.

### What I learned

- `SUM() OVER()` calculates the overall total while retaining individual category rows.
- `CAST()` ensures decimal division when calculating percentages.
- `ROUND()` controls the number of decimal places in the result.
- Part-to-whole analysis helps understand how much each category contributes to the overall business.
- Percentage contribution helps identify the business's dependence on particular product categories.

---

## 06. Customer Report

### What I explored

- Created a reusable customer report view (`gold_layer.report_customers`) by combining customer details from `gold_layer.dim_customers` with transaction data from `gold_layer.fact_sales`.
- Aggregated customer-level metrics:
  - Total orders
  - Total sales
  - Total quantity purchased
  - Distinct products purchased
  - Last order date
  - Customer lifespan
- Segmented customers into age groups using `CASE`.
- Classified customers into VIP, Regular, and New segments based on spending and lifespan.
- Calculated customer KPIs:
  - **Recency:** Months since the last order.
  - **Average Order Value (AOV):** Total sales divided by total orders.
  - **Average Monthly Spend:** Total sales divided by customer lifespan in months.

### What I found

The report contains **18,482 customers**.

**Customer Segment Distribution**

| Customer Segment | Customers | Percentage |
|---|---:|---:|
| New | 14,629 | 79.17% |
| Regular | 2,200 | 11.90% |
| VIP | 1,653 | 8.94% |
| **Total** | **18,482** | **100%** |

- New customers form the largest segment, representing approximately 79% of the customer base.
- Regular and VIP customers together account for approximately 20.83%.
- The report provides customer-level purchasing information, including order history, spending, product variety, and calculated KPIs.
- Recency values are high because the dataset contains historical sales, with the latest orders dating back to January 2014.

### What I learned

- CTEs help divide complex queries into logical steps, making them easier to read and maintain.
- `JOIN` combines customer information with transaction data.
- `GROUP BY` and aggregate functions calculate metrics at the customer level.
- `COUNT(DISTINCT)` counts unique orders and products rather than transaction rows.
- `CASE` creates meaningful customer segments and age groups using business rules.
- `DATEDIFF()` calculates age, customer lifespan, and recency.
- `NULLIF()` helps prevent division-by-zero errors when calculating KPIs.
- `CREATE OR ALTER VIEW` creates a reusable reporting view that can be queried without rewriting the entire SQL statement.

### Important Considerations

- Customer segmentation is based on defined business rules:
  - **VIP:** At least 12 months of order history and spending above 5,000.
  - **Regular:** At least 12 months of order history and spending of 5,000 or less.
  - **New:** Customers who do not meet the above conditions.
- Customer lifespan measures the time between the first and last recorded orders, not the time since registration.
- Recency uses `GETDATE()`, so it changes over time and reflects the current date rather than the dataset's last transaction date.
- Customers without recorded orders are excluded because the report starts from the fact table.
- Average monthly spend is `NULL` when customer lifespan is zero because division by zero is avoided using `NULLIF()`.

---

## 07. Product Report

### What I explored

- Created a reusable product report view (`gold_layer.report_products`) by combining product details from `gold_layer.dim_products` with sales transactions from `gold_layer.fact_sales`.
- Aggregated product-level metrics:
  - Total orders
  - Total sales revenue
  - Total quantity sold
  - Total unique customers
  - Product lifespan
- Segmented products into High-Performer, Mid-Range, and Low-Performer categories based on total sales revenue.
- Calculated additional KPIs:
  - **Recency:** Months since the last recorded sale.
  - **Average Selling Price:** Average selling price per unit across transactions.
  - **Average Order Revenue:** Total sales divided by the number of distinct orders.
  - **Average Monthly Revenue:** Total sales divided by product lifespan in months.
- Analyzed product segment distribution by calculating the number and percentage of products in each segment.

### What I found

**Product Segment Distribution**

| Product Segment | Products | Percentage |
|---|---:|---:|
| High-Performer | 66 | 50.77% |
| Mid-Range | 58 | 44.62% |
| Low-Performer | 6 | 4.62% |
| **Total** | **130** | **100%** |

- High-Performers represent the largest segment, accounting for 66 products (50.77%).
- Mid-Range products account for 58 products (44.62%).
- Only 6 products (4.62%) fall into the Low-Performer category.
- Overall, 124 products (95.38%) generated at least 10,000 in total sales.
- The report provides a consolidated view of product revenue, sales volume, customer reach, and purchasing activity.

### What I learned

- CTEs help organize complex queries into logical steps.
- `JOIN` combines product and transaction data.
- `GROUP BY` with aggregate functions generates product-level metrics.
- `COUNT(DISTINCT)` calculates unique orders and customers.
- `CASE` statements classify products based on revenue thresholds.
- `DATEDIFF()` calculates product lifespan and sales recency.
- `NULLIF()` prevents division-by-zero errors in KPI calculations.
- Window functions with `SUM() OVER()` calculate overall product counts while retaining segment-level results.
- `ROUND()` controls the number of decimal places in calculated KPI values.
- `CREATE OR ALTER VIEW` creates a reusable reporting view.

### Important Considerations

- Product segments are based on fixed revenue thresholds:
  - **High-Performer:** Above 50,000.
  - **Mid-Range:** 10,000 to 50,000.
  - **Low-Performer:** Below 10,000.
- Product lifespan represents the number of month boundaries between the first and last recorded sales, not the product's age since launch.
- Recency is calculated relative to the current system date using `GETDATE()`. Since the dataset contains historical sales ending in January 2014, recency values are high.
- The report includes products with valid recorded sales dates. Products without recorded sales are not included.
- Average monthly revenue returns `NULL` when lifespan is zero because `NULLIF()` prevents division by zero.
- Revenue-based segments do not necessarily indicate product profitability, since product costs and other expenses are not deducted.

---

# Overall Learnings

The advanced analysis helped me move beyond basic data exploration and examine the business from different perspectives.

The main observations are:

- Monthly sales analysis revealed significant changes in customer activity and revenue over time.
- Running totals helped understand accumulated sales performance.
- Product-level performance analysis identified differences in yearly sales trends.
- Product cost segmentation showed that approximately 71.5% of products have a cost below 500.
- Bikes account for 96.46% of total sales, showing a strong concentration of revenue in one product category.
- Customer segmentation showed that New customers represent the largest segment at 79.17%.
- Product segmentation showed that 95.38% of products generated at least 10,000 in historical sales.
- Customer and Product Reports transformed transaction-level data into reusable business reporting views.

These analyses demonstrate how SQL can be used not only to retrieve and aggregate data, but also to identify business patterns, calculate meaningful KPIs, segment customers and products, and create reusable reporting datasets.
