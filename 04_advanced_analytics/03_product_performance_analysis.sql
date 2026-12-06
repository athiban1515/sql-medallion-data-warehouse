
/*
===============================================================================
   Performance Analysis (Year-over-Year)
===============================================================================

   Purpose:
       - Compare yearly product sales against the product's average sales.
       - Compare current-year sales with previous-year sales.
       - Identify products with increasing or decreasing sales performance.

   Tables explored:
       - gold_layer.fact_sales
       - gold_layer.dim_products

   SQL concepts used:
       - YEAR()
       - SUM()
       - CTE
       - LAG()
       - AVG() OVER()
       - PARTITION BY
       - CASE
===============================================================================
*/


-- Analyse yearly product sales against average and previous-year sales
WITH yearly_product_sales AS (
    SELECT
        YEAR(sales.order_date) AS order_year,
        prod.product_name,
        SUM(sales.sales_amount) AS current_sales
    FROM gold_layer.fact_sales AS sales
    LEFT JOIN gold_layer.dim_products AS prod
        ON sales.product_key = prod.product_key
    WHERE sales.order_date IS NOT NULL
    GROUP BY
        YEAR(sales.order_date),
        prod.product_name
)

SELECT
    order_year,
    product_name,
    current_sales,

    -- Compare current sales against the product's average yearly sales
    AVG(current_sales) OVER (
        PARTITION BY product_name
    ) AS avg_sales,

    current_sales - AVG(current_sales) OVER (
        PARTITION BY product_name
    ) AS diff_avg,

    CASE
        WHEN current_sales - AVG(current_sales) OVER (
            PARTITION BY product_name
        ) > 0 THEN 'Above Avg'

        WHEN current_sales - AVG(current_sales) OVER (
            PARTITION BY product_name
        ) < 0 THEN 'Below Avg'

        ELSE 'Avg'
    END AS avg_change,

    -- Compare current-year sales with previous-year sales
    LAG(current_sales) OVER (
        PARTITION BY product_name
        ORDER BY order_year
    ) AS previous_year_sales,

    current_sales - LAG(current_sales) OVER (
        PARTITION BY product_name
        ORDER BY order_year
    ) AS diff_previous_year,

    CASE
        WHEN current_sales - LAG(current_sales) OVER (
            PARTITION BY product_name
            ORDER BY order_year
        ) > 0 THEN 'Increase'

        WHEN current_sales - LAG(current_sales) OVER (
            PARTITION BY product_name
            ORDER BY order_year
        ) < 0 THEN 'Decrease'

        ELSE 'No Change'
    END AS previous_year_change

FROM yearly_product_sales
ORDER BY
    product_name,
    order_year;
