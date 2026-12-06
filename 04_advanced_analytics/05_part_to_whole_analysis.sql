/*
===============================================================================
   Part-to-Whole Analysis
===============================================================================

   Purpose:
       - Identify how much each product category contributes to overall sales.
       - Compare category sales against total sales.
       - Understand the contribution of each category to business revenue.

   Tables explored:
       - gold_layer.fact_sales
       - gold_layer.dim_products

   SQL concepts used:
       - SUM()
       - CTE
       - LEFT JOIN
       - SUM() OVER()
       - CAST()
       - ROUND()
===============================================================================
*/

-- Analyse each category's contribution to overall sales
WITH category_sales AS (
    SELECT
        prod.category,
        SUM(sales.sales_amount) AS total_sales
    FROM gold_layer.fact_sales AS sales
    LEFT JOIN gold_layer.dim_products AS prod
        ON sales.product_key = prod.product_key
    GROUP BY prod.category
)

SELECT
    category,
    total_sales,

    -- Calculate overall sales across all categories
    SUM(total_sales) OVER () AS overall_sales,

    -- Calculate each category's percentage contribution
    ROUND(
        CAST(total_sales AS FLOAT)
        / SUM(total_sales) OVER () * 100,
        2
    ) AS percentage_of_total

FROM category_sales
ORDER BY total_sales DESC;
