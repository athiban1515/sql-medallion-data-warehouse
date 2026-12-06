# SQL Server Data Warehouse & Analytics Project

An end-to-end **SQL Server Data Warehouse and Analytics project** built using the Medallion Architecture. This project demonstrates how raw CRM and ERP data can be integrated, transformed, validated, and organized into a business-ready data model for reporting and analysis.

The project covers the complete workflow, from source data ingestion to advanced SQL analytics, using **T-SQL and SQL Server Management Studio (SSMS)**.

## Project Overview

The objective of this project is to build a centralized data warehouse that combines data from CRM and ERP source systems and transforms it into a structured, analytics-ready dataset.

The project follows three main stages:

1. **Data Engineering:** Ingest raw source data, clean and standardize records, and build the data warehouse.
2. **Data Modeling:** Organize the transformed data into a Star Schema with fact and dimension views.
3. **Data Analytics:** Perform exploratory analysis, investigate business patterns, and create reusable customer and product reports.

## Architecture
![SQL Server Data Warehouse Architecture](docs/images/architecture.png)

The data warehouse follows the **Medallion Architecture**, with three layers that progressively improve data quality and usability.

```text
       CRM Source Files          ERP Source Files
              |                         |
              +-----------+-------------+
                          |
                          v
                 BRONZE LAYER
                  Raw Data
                          |
                          v
                 SILVER LAYER
           Cleaned & Transformed Data
                          |
                          v
                  GOLD LAYER
              Business-Ready Data
                  (Star Schema)
                          |
                 +--------+--------+
                 |                 |
                 v                 v
             BASIC EDA      ADVANCED ANALYTICS
                 |                 |
                 +--------+--------+
                          |
                          v
                 BUSINESS INSIGHTS
```

### Bronze Layer – Raw Data

**Purpose:** Store source data in its original form.

- Ingests raw CRM and ERP CSV files into SQL Server.
- Maintains the source structure without applying business transformations.
- Uses `BULK INSERT` for data ingestion.
- Provides the initial landing area for the ETL process.

### Silver Layer – Cleansed & Transformed Data

**Purpose:** Improve data quality and prepare the source data for analytical modeling.

- Cleans and standardizes customer and product attributes.
- Handles NULL values, inconsistent formats, and invalid data.
- Removes duplicate customer records using `ROW_NUMBER()`.
- Standardizes demographic and location information.
- Applies data type conversions and date validations.
- Uses stored procedures to manage the Bronze-to-Silver loading process.

### Gold Layer – Business-Ready Data

**Purpose:** Provide a structured data model for reporting and analytics.

The Gold layer contains three views organized using a Star Schema:

| View | Description |
|---|---|
| `gold_layer.dim_customers` | Customer information enriched with demographic and location attributes |
| `gold_layer.dim_products` | Product information with category and subcategory details |
| `gold_layer.fact_sales` | Sales transactions connected to customer and product dimensions |

**Data Modeling Highlights**

- Uses a Star Schema with fact and dimension views.
- Generates surrogate keys using `ROW_NUMBER()`.
- Integrates CRM and ERP information.
- Connects sales transactions to customer and product dimensions.
- Separates descriptive attributes from transactional measures.

## Exploratory Data Analysis & Advanced Analytics

After building the Gold layer, I performed SQL-based analysis to understand the data and identify business patterns.

### 1. Basic Exploratory Data Analysis

The initial exploration focused on understanding the structure, scale, and characteristics of the data.

| Analysis | Objective |
|---|---|
| Database Exploration | Understand database objects, columns, data types, and relationships |
| Dimension Exploration | Explore unique customer and product attributes |
| Date Range Exploration | Understand the available sales period and customer age range |
| Key Measures | Calculate overall business metrics |
| Magnitude Analysis | Compare customers, products, revenue, and quantity across dimensions |
| Ranking Analysis | Identify top and bottom-performing products and customers |

### 2. Advanced Analytics

The advanced analysis focused on business performance, customer behavior, and product performance.

| Analysis | Objective |
|---|---|
| Change Over Time | Analyze monthly sales, customer activity, and quantity |
| Cumulative Analysis | Calculate running total sales over time |
| Performance Analysis | Compare yearly product sales and identify performance changes |
| Segmentation Analysis | Group products into different cost ranges |
| Part-to-Whole Analysis | Measure each product category's contribution to total sales |
| Customer Report | Create customer-level metrics, KPIs, and customer segments |
| Product Report | Create product-level metrics, KPIs, and product segments |

### Reporting Views

Two reusable reporting views were created in the Gold layer:

- `gold_layer.report_customers`
  - Total orders, sales, quantity, and distinct products purchased.
  - Customer lifespan and last order date.
  - Customer segments: VIP, Regular, and New.
  - KPIs including Recency, Average Order Value, and Average Monthly Spend.

- `gold_layer.report_products`
  - Total orders, sales, quantity, and unique customers.
  - Product lifespan and last sale date.
  - Product segments: High-Performer, Mid-Range, and Low-Performer.
  - KPIs including Recency, Average Selling Price, Average Order Revenue, and Average Monthly Revenue.

## Key Business Insights

The analysis produced several observations from the available sales data.

### Overall Business Metrics

| Metric | Value |
|---|---:|
| Total Sales | 29,356,250 |
| Total Quantity Sold | 60,423 |
| Total Orders | 27,659 |
| Total Products | 295 |
| Total Customers | 18,484 |
| Average Price | 486.04 |

### Sales Performance

- The available sales data covers **December 2010 to January 2014**.
- December 2013 recorded the highest monthly sales at **1,874,128**.
- Bikes contributed **96.46%** of total sales, making them the dominant product category.
- Customer activity and sales did not always move together, showing that an increase in customers does not necessarily result in a proportional increase in revenue.

### Customer Analysis

- The customer report contains 18,482 customers with valid recorded sales dates.
- **79.17%** of customers were classified as New.
- **11.90%** were classified as Regular.
- **8.94%** were classified as VIP.
- Regular and VIP customers together accounted for approximately **20.83%** of the reported customer base.

### Product Analysis

- The product dimension contains 295 products.
- Approximately **71.5%** of products have a cost below 500.
- The product report contains 130 products with valid recorded sales.
- **50.77%** were classified as High-Performers.
- **44.62%** were classified as Mid-Range.
- **4.62%** were classified as Low-Performers.
- Overall, 95.38% of the products in the report generated at least 10,000 in historical sales.

*Note: Customer and product segments are based on defined business rules and historical sales data. Revenue-based product segments do not represent profitability.*

## Tech Stack & Skills Demonstrated

| Category | Technologies / Concepts |
|---|---|
| Database | Microsoft SQL Server |
| Development Environment | SQL Server Management Studio (SSMS) |
| Query Language | T-SQL |
| Data Ingestion | CSV, `BULK INSERT` |
| Data Transformation | Stored Procedures, DDL, DML |
| Data Cleaning | `TRIM()`, `ISNULL()`, `CASE`, `TRY_CONVERT()` |
| Data Validation | NULL handling, duplicate handling, date and value validation |
| SQL Programming | CTEs, Joins, Subqueries, Aggregate Functions |
| Advanced SQL | Window Functions, `ROW_NUMBER()`, `RANK()`, `LAG()`, `LEAD()` |
| Data Modeling | Medallion Architecture, Star Schema, Fact and Dimension Views |
| Analytics | EDA, Time-Series Analysis, Ranking, Segmentation, KPI Reporting |
| Version Control | Git and GitHub |

## Repository Structure

```text
sql-medallion-data-warehouse/
│
├── 01_datasets/
│   ├── CRM source files
│   └── ERP source files
│
├── 02_dwh_scripts/
│   ├── Database and schema setup
│   ├── Bronze layer scripts
│   ├── Silver layer scripts
│   └── Gold layer scripts
│
├── 03_eda/
│   ├── Basic exploratory analysis
│   ├── SQL analysis scripts
│   └── insights.md
│
├── 04_advanced_analytics/
│   ├── Advanced analysis scripts
│   ├── Customer report
│   ├── Product report
│   └── insights.md
│
├── LICENSE
└── README.md
```

## How to Run the Project

### Prerequisites

- Microsoft SQL Server
- SQL Server Management Studio (SSMS)
- Git
- Access to the project source CSV files

### Execution Steps

1. Clone or download this repository.
2. Open SQL Server Management Studio and connect to your SQL Server instance.
3. Execute the database and schema setup scripts from `02_dwh_scripts`.
4. Execute the Bronze layer scripts to create the raw tables and loading procedure.
5. Configure the source file paths in the Bronze loading procedure to match your local dataset location.
6. Execute the Bronze loading procedure to ingest the CRM and ERP CSV files.
7. Execute the Silver layer scripts and loading procedure to clean and transform the data.
8. Execute the Gold layer scripts to create the dimension and fact views.
9. Run the SQL scripts in `03_eda` to explore the Gold layer.
10. Run the scripts in `04_advanced_analytics` to perform advanced analysis and generate reporting views.

*Note: The source file paths used by `BULK INSERT` must be updated to match your local environment. SQL Server must also have access to those files.*

## Project Learnings

Through this project, I gained practical experience in:

- Designing a data warehouse using the Medallion Architecture.
- Integrating data from multiple source systems.
- Developing SQL-based ETL processes using stored procedures.
- Cleaning, transforming, and validating data using T-SQL.
- Building a Star Schema using fact and dimension views.
- Applying SQL window functions to solve analytical problems.
- Performing exploratory data analysis and advanced business analysis.
- Creating reusable reporting views with customer and product KPIs.
- Translating SQL query results into meaningful business observations.

## License

This project is licensed under the [MIT License](LICENSE).
