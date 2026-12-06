/*
===============================================================================
   Cumulative Analysis
===============================================================================

   Purpose:
       - Calculate running totals for key metrics.
       - Track cumulative sales performance over time.
       - Understand long-term trends in sales and pricing.

   Table explored:
       - gold_layer.fact_sales

   SQL concepts used:
       - DATETRUNC()
       - SUM()
       - OVER()
       - ORDER BY
===============================================================================
*/

-- Calculate monthly sales and running total of sales over time
SELECT
    order_month,
    total_sales,
    SUM(total_sales) OVER (
        ORDER BY order_month
    ) AS running_total_sales
FROM
(
    SELECT
        DATETRUNC(MONTH, order_date) AS order_month,
        SUM(sales_amount) AS total_sales
    FROM gold_layer.fact_sales
    WHERE order_date IS NOT NULL
    GROUP BY DATETRUNC(MONTH, order_date)
) AS monthly_sales;
