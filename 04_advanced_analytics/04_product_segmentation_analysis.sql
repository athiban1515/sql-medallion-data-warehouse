/*
===============================================================================
   Product Segmentation Analysis
===============================================================================

   Purpose:
       - Segment products into different cost ranges.
       - Count the number of products in each cost segment.

   Table explored:
       - gold_layer.dim_products

   SQL concepts used:
       - CASE
       - GROUP BY
       - COUNT()
===============================================================================
*/

-- Segment products by cost and count products in each range
WITH product_segments AS (
    SELECT
        product_key,
        product_name,
        cost,
        CASE
            WHEN cost < 100 THEN 'Below 100'
            WHEN cost < 500 THEN '100-500'
            WHEN cost <= 1000 THEN '500-1000'
            ELSE 'Above 1000'
        END AS cost_range
    FROM gold_layer.dim_products
)
SELECT
    cost_range,
    COUNT(product_key) AS total_products
FROM product_segments
GROUP BY cost_range
ORDER BY total_products DESC;
