
/*
===============================================================================
Product Report
===============================================================================
Purpose:
    - Consolidates key product metrics and purchasing behavior.
    - Segments products based on total sales revenue.
    - Calculates product-level sales, order, quantity, and customer metrics.
    - Calculates recency, average selling price, average order revenue,
      and average monthly revenue.
===============================================================================
*/

-- =============================================================================
-- Create Report: gold_layer.report_products
-- =============================================================================

CREATE OR ALTER VIEW gold_layer.report_products AS

WITH base_query AS
(
    /*---------------------------------------------------------------------------
    1. Base Query: Retrieves core columns from fact_sales and dim_products
    ---------------------------------------------------------------------------*/
    SELECT
        sales.order_number,
        sales.order_date,
        sales.customer_key,
        sales.sales_amount,
        sales.quantity,
        prod.product_key,
        prod.product_name,
        prod.category,
        prod.subcategory,
        prod.cost
    FROM gold_layer.fact_sales AS sales
    LEFT JOIN gold_layer.dim_products AS prod
        ON sales.product_key = prod.product_key
    WHERE sales.order_date IS NOT NULL
),

product_aggregations AS
(
    /*---------------------------------------------------------------------------
    2. Product Aggregations: Summarizes metrics at the product level
    ---------------------------------------------------------------------------*/
    SELECT
        product_key,
        product_name,
        category,
        subcategory,
        cost,

        -- Product lifespan and last sale date
        DATEDIFF(MONTH, MIN(order_date), MAX(order_date)) AS lifespan,
        MAX(order_date) AS last_sale_date,

        -- Sales and customer metrics
        COUNT(DISTINCT order_number) AS total_orders,
        COUNT(DISTINCT customer_key) AS total_customers,
        SUM(sales_amount) AS total_sales,
        SUM(quantity) AS total_quantity,

        -- Average selling price per transaction
        ROUND(
            AVG(
                CAST(sales_amount AS DECIMAL(18,2))
                / NULLIF(quantity, 0)
            ), 2
        ) AS avg_selling_price

    FROM base_query

    GROUP BY
        product_key,
        product_name,
        category,
        subcategory,
        cost
)

/*---------------------------------------------------------------------------
3. Final Query: Calculates product segments and additional KPIs
---------------------------------------------------------------------------*/
SELECT
    product_key,
    product_name,
    category,
    subcategory,
    cost,

    -- Sales recency
    last_sale_date,
    DATEDIFF(MONTH, last_sale_date, GETDATE()) AS recency_in_months,

    -- Product segmentation based on total sales
    CASE
        WHEN total_sales > 50000 THEN 'High-Performer'
        WHEN total_sales >= 10000 THEN 'Mid-Range'
        ELSE 'Low-Performer'
    END AS product_segment,

    -- Product-level metrics
    lifespan,
    total_orders,
    total_sales,
    total_quantity,
    total_customers,
    avg_selling_price,

    -- Average Order Revenue
    ROUND(
        total_sales / NULLIF(total_orders, 0), 2
    ) AS avg_order_revenue,

    -- Average Monthly Revenue
    ROUND(
        total_sales / NULLIF(lifespan, 0), 2
    ) AS avg_monthly_revenue

FROM product_aggregations;
GO


-- =============================================================================
-- Validate Product Report
-- =============================================================================

SELECT *
FROM gold_layer.report_products;
GO


-- =============================================================================
-- Product Segment Distribution
-- Purpose: Calculates the number and percentage of products in each segment.
-- =============================================================================

SELECT
    product_segment,
    COUNT(*) AS total_products,
    SUM(COUNT(*)) OVER() AS overall_products,

    ROUND(
        100.0 * COUNT(*)
        / SUM(COUNT(*)) OVER(),
        2
    ) AS percentage

FROM gold_layer.report_products
GROUP BY product_segment
ORDER BY total_products DESC;
