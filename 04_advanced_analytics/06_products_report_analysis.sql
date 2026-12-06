
/*
===============================================================================
   Customer Report
===============================================================================

   Purpose:
       - Consolidate key customer metrics and purchasing behaviour.
       - Segment customers by age group and spending behaviour.
       - Calculate customer-level KPIs.

   Tables explored:
       - gold_layer.fact_sales
       - gold_layer.dim_customers

   Customer metrics:
       - Total orders
       - Total sales
       - Total quantity purchased
       - Total distinct products purchased
       - Customer lifespan

   KPIs:
       - Recency
       - Average order value
       - Average monthly spend
===============================================================================
*/

-- =============================================================================
-- Create Report: gold_layer.report_customers
-- =============================================================================

GO

CREATE OR ALTER VIEW gold_layer.report_customers AS

WITH base_query AS (
    /*
    ---------------------------------------------------------------------------
    1. Base Query: Retrieve core customer and transaction details
    ---------------------------------------------------------------------------
    */
    SELECT
        sales.order_number,
        sales.product_key,
        sales.order_date,
        sales.sales_amount,
        sales.quantity,
        cust.customer_key,
        cust.customer_number,
        CONCAT(cust.first_name, ' ', cust.last_name) AS customer_name,
        DATEDIFF(YEAR, cust.birthdate, GETDATE()) AS age
    FROM gold_layer.fact_sales AS sales
    LEFT JOIN gold_layer.dim_customers AS cust
        ON cust.customer_key = sales.customer_key
    WHERE sales.order_date IS NOT NULL
),

customer_aggregation AS (
    /*
    ---------------------------------------------------------------------------
    2. Customer Aggregation: Calculate customer-level metrics
    ---------------------------------------------------------------------------
    */
    SELECT
        customer_key,
        customer_number,
        customer_name,
        age,
        COUNT(DISTINCT order_number) AS total_orders,
        SUM(sales_amount) AS total_sales,
        SUM(quantity) AS total_quantity,
        COUNT(DISTINCT product_key) AS total_products,
        MAX(order_date) AS last_order_date,
        DATEDIFF(
            MONTH,
            MIN(order_date),
            MAX(order_date)
        ) AS lifespan
    FROM base_query
    GROUP BY
        customer_key,
        customer_number,
        customer_name,
        age
)

-- =============================================================================
-- 3. Final Query: Customer Segmentation and KPI Calculations
-- =============================================================================

SELECT
    customer_key,
    customer_number,
    customer_name,
    age,

    -- Group customers by age
    CASE
        WHEN age < 20 THEN 'Under 20'
        WHEN age BETWEEN 20 AND 29 THEN '20-29'
        WHEN age BETWEEN 30 AND 39 THEN '30-39'
        WHEN age BETWEEN 40 AND 49 THEN '40-49'
        ELSE '50 and above'
    END AS age_group,

    -- Segment customers based on spending and lifespan
    CASE
        WHEN lifespan >= 12 AND total_sales > 5000 THEN 'VIP'
        WHEN lifespan >= 12 AND total_sales <= 5000 THEN 'Regular'
        ELSE 'New'
    END AS customer_segment,

    last_order_date,

    -- Calculate months since last order
    DATEDIFF(MONTH, last_order_date, GETDATE()) AS recency,

    total_orders,
    total_sales,
    total_quantity,
    total_products,
    lifespan,

    -- Calculate average order value
    CAST(total_sales AS DECIMAL(18, 2))
        / NULLIF(total_orders, 0) AS avg_order_value,

    -- Calculate average monthly spend
    CAST(total_sales AS DECIMAL(18, 2))
        / NULLIF(lifespan, 0) AS avg_monthly_spend

FROM customer_aggregation;
GO


SELECT TOP 10 *
FROM gold_layer.report_customers;

SELECT
    customer_segment,
    COUNT(*) AS total_customers
FROM gold_layer.report_customers
GROUP BY customer_segment
ORDER BY total_customers DESC;

