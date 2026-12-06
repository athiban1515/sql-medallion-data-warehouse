# Advanced Analytics

This section contains the advanced analysis performed on the **Gold layer** of the Data Warehouse.

The goal is to go beyond basic exploration and understand business trends, cumulative performance, product performance, customer behavior, and the contribution of different product categories.

## Data Used

The analysis is performed using the following Gold layer views:

- `gold_layer.dim_customers`
- `gold_layer.dim_products`
- `gold_layer.fact_sales`

Two additional reporting views were created as part of this analysis:

- `gold_layer.report_customers`
- `gold_layer.report_products`

## Analysis Approach

The analysis moves from understanding business performance over time to examining individual product and customer performance.

| # | Analysis | Purpose |
|---|---|---|
| 01 | Change Over Time Analysis | Understand monthly changes in sales, customers, and quantity |
| 02 | Cumulative Analysis | Calculate running total sales and understand accumulated performance |
| 03 | Performance Analysis | Compare yearly product sales against previous performance and average sales |
| 04 | Segmentation Analysis | Group products into different cost ranges |
| 05 | Part-to-Whole Analysis | Understand each product category's contribution to total sales |
| 06 | Customer Report | Create a customer-level report with purchasing metrics, KPIs, and customer segments |
| 07 | Product Report | Create a product-level report with sales metrics, KPIs, and product segments |

## Analysis Flow

```text
Change Over Time
       ↓
Cumulative Analysis
       ↓
Performance Analysis
       ↓
Segmentation Analysis
       ↓
Part-to-Whole Analysis
       ↓
Customer Report
       ↓
Product Report
       ↓
Business Insights
```

## SQL Concepts Used

The advanced analysis uses:

- `YEAR()` and `MONTH()`
- `DATETRUNC()`
- `FORMAT()`
- `SUM()` and `AVG()`
- `SUM() OVER()`
- `AVG() OVER()`
- `LAG()`
- `CASE`
- `GROUP BY`
- `ORDER BY`
- `COUNT(DISTINCT)`
- `DATEDIFF()`
- `CTEs`
- `LEFT JOIN`
- `CAST()`
- `ROUND()`
- `NULLIF()`
- `CREATE OR ALTER VIEW`

## Purpose of the Analysis

The main objective is to understand how sales performance changes over time, identify differences in product performance, analyze customer purchasing behavior, and measure the contribution of individual categories to overall sales.

The analysis also creates reusable customer and product reporting views that consolidate important business metrics.

The observations and learnings from each analysis are documented in [`insights.md`](insights.md).
