# Project Execution Guide
## SQL Server Data Warehouse – Medallion Architecture

This guide explains how to set up, execute, and explore the SQL Server Data Warehouse project using SQL Server Management Studio (SSMS).

The project follows the Medallion Architecture:

1. Bronze Layer – Raw data ingestion
2. Silver Layer – Data cleansing and transformation
3. Gold Layer – Business-ready Star Schema
4. Exploratory Data Analysis – Basic data exploration
5. Advanced Analytics – Business analysis and reporting

---

## 1. Prerequisites

Before starting, make sure you have:

- Microsoft SQL Server installed and running.
- SQL Server Management Studio (SSMS).
- Access to the project repository.
- The source CSV files available locally.

**Repository:**  
https://github.com/athiban1515/sql-medallion-data-warehouse

---

## 2. Source Datasets

The project uses CRM and ERP source datasets.

### CRM datasets

Location: `01_datasets/source_crm/`

| File | Description |
|---|---|
| `cust_info.csv` | Customer information |
| `prd_info.csv` | Product information |
| `sales_details.csv` | Sales transaction details |

### ERP datasets

Location: `01_datasets/source_erp/`

| File | Description |
|---|---|
| `CUST_AZ12.csv` | Customer demographic information |
| `LOC_A101.csv` | Customer location information |
| `PX_CAT_G1V2.csv` | Product category information |

Keep these files accessible on your local machine because the Bronze loading procedure uses SQL Server `BULK INSERT` to read them.

---

## 3. Database and Schema Initialization

**SQL file:**

`02_dwh_scripts/DB&Schema_init.sql`

### Execution

1. Open SSMS.
2. Connect to your SQL Server instance.
3. Open `DB&Schema_init.sql`.
4. Execute the script.

### What this script does

- Creates the `DataWarehouse` database.
- Creates the following schemas:
  - `bronze_layer`
  - `silver_layer`
  - `gold_layer`

**Important:** This script drops and recreates the existing `DataWarehouse` database if it already exists. Running it again permanently deletes the existing database and its data. Only execute it when setting up a fresh environment or when you intentionally want to reset the database.

---

## 4. Bronze Layer – Raw Data Ingestion

The Bronze Layer stores the source data in its original structure with minimal transformation.

### Step 1: Create Bronze Tables

**SQL file:**

`02_dwh_scripts/bronze_layer/Bronze_layer_ddl.sql`

Execute this script to create the Bronze tables for the CRM and ERP datasets.

### Step 2: Configure CSV File Paths

**SQL file:**

`02_dwh_scripts/bronze_layer/bronze_layer_data_load.sql`

Before executing the loading procedure, update the CSV file paths in the `BULK INSERT` statements.

The existing script contains absolute paths from the original development environment. Replace them with the corresponding paths on your machine.

For example:

```sql
BULK INSERT bronze_layer.crm_cust_info
FROM 'C:\YourProjectPath\01_datasets\source_crm\cust_info.csv'
WITH (
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    TABLOCK
);
```

Update the paths for all six CSV files.

Also verify that the SQL Server service account has permission to read the files.

### Step 3: Create the Bronze Loading Procedure

Execute:

`02_dwh_scripts/bronze_layer/bronze_layer_data_load.sql`

This creates the stored procedure:

```sql
bronze_layer.load_bronze
```

### Step 4: Load Bronze Data

Execute:

```sql
EXEC bronze_layer.load_bronze;
```

### Expected result

- Raw CRM and ERP data loaded into Bronze tables.
- Existing Bronze records truncated before each full reload.
- Individual and batch loading durations displayed in the Messages tab.

---

## 5. Silver Layer – Data Cleansing and Transformation

The Silver Layer cleans, standardizes, validates, and transforms the raw Bronze data.

### Step 1: Create Silver Tables

**SQL file:**

`02_dwh_scripts/silver_layer/silver_layer_ddl.sql`

Execute this script to create the Silver tables.

### Step 2: Create the Silver Loading Procedure

**SQL file:**

`02_dwh_scripts/silver_layer/silver_layer_data_load_trans.sql`

Execute this script to create:

```sql
silver_layer.load_silver
```

### Step 3: Load Silver Data

Execute:

```sql
EXEC silver_layer.load_silver;
```

### Transformations performed

- Removes duplicate customer records.
- Standardizes customer names and categorical values.
- Handles missing and invalid values.
- Standardizes customer identifiers across source systems.
- Validates dates and sales amounts.
- Derives product validity dates using `LEAD()`.
- Enriches and prepares the data for analytical modeling.

### Expected result

Cleaned and transformed CRM and ERP data loaded into Silver tables.

---

## 6. Gold Layer – Star Schema

The Gold Layer provides business-ready views for analytics and reporting.

### Step 1: Create Gold Views

**SQL file:**

`02_dwh_scripts/gold_layer/gold_layer_ddl.sql`

Execute this script after successfully loading Silver.

It creates three views:

| View | Purpose |
|---|---|
| `gold_layer.dim_customers` | Customer attributes and demographic information |
| `gold_layer.dim_products` | Product attributes and category information |
| `gold_layer.fact_sales` | Sales transactions connected to customer and product dimensions |

The Gold Layer follows a Star Schema design, with `fact_sales` at the center and the two dimension views connected through surrogate keys.

**Note:** These are SQL views, not physical tables. Their results are generated when queried.

### Step 2: Verify Gold Views

Execute:

```sql
SELECT TOP 10 * FROM gold_layer.dim_customers;

SELECT TOP 10 * FROM gold_layer.dim_products;

SELECT TOP 10 * FROM gold_layer.fact_sales;
```

### Expected result

Three business-ready views available for reporting and analytical queries.

---

## 7. Basic Exploratory Data Analysis

After successfully creating the Gold views, execute the following scripts in order.

**Folder:** `03_eda/`

| Order | SQL filename | Purpose |
|---|---|---|
| 01 | `01_database_structure.sql` | Explore database objects, tables, views, and columns |
| 02 | `02_dim_table_analysis.sql` | Explore customer and product dimensions |
| 03 | `03_date_range_analysis.sql` | Understand available date ranges |
| 04 | `04_key_measures.sql` | Calculate key business metrics |
| 05 | `05_magnitude_analysis.sql` | Analyze data distribution and magnitude |
| 06 | `06_ranking_analysis.sql` | Identify top and bottom performers |

These scripts help understand the structure, dimensions, measures, distributions, and rankings in the Gold Layer.

Refer to `03_eda/README.md` and `03_eda/insights.md` for the analysis approach and findings.

---

## 8. Advanced Analytics

After completing basic EDA, execute the following scripts.

**Folder:** `04_advanced_analytics/`

| Order | SQL filename | Analysis |
|---|---|---|
| 01 | `01_change_over_time_analysis.sql` | Analyze changes in sales and customers over time |
| 02 | `02_cumulative_sales_analysis.sql` | Calculate running totals and cumulative averages |
| 03 | `03_product_performance_analysis.sql` | Evaluate product performance over time |
| 04 | `04_product_segmentation_analysis.sql` | Segment products based on cost |
| 05 | `05_part_to_whole_analysis.sql` | Analyze category contribution to total sales |
| 06 | `06_customer_report_analysis.sql` | Build customer-level analytical reporting |
| 07 | `07_product_report_analysis.sql` | Build product-level analytical reporting |

### Reporting Views

The final two scripts create reusable reporting views:

- `gold_layer.report_customers`
- `gold_layer.report_products`

These views consolidate customer and product metrics into business-friendly reporting datasets.

Refer to `04_advanced_analytics/README.md` and `04_advanced_analytics/insights.md` for detailed findings.

---

## 9. Complete Execution Order

Execute the scripts in the following sequence when setting up the project from scratch.

| Step | SQL file | Action |
|---|---|---|
| 01 | `DB&Schema_init.sql` | Create database and schemas |
| 02 | `Bronze_layer_ddl.sql` | Create Bronze tables |
| 03 | `bronze_layer_data_load.sql` | Create Bronze loading procedure |
| 04 | `EXEC bronze_layer.load_bronze` | Load raw data |
| 05 | `silver_layer_ddl.sql` | Create Silver tables |
| 06 | `silver_layer_data_load_trans.sql` | Create Silver loading procedure |
| 07 | `EXEC silver_layer.load_silver` | Load transformed data |
| 08 | `gold_layer_ddl.sql` | Create Gold views |
| 09 | `01_database_structure.sql` to `06_ranking_analysis.sql` | Perform basic EDA |
| 10 | `01_change_over_time_analysis.sql` to `07_product_report_analysis.sql` | Perform advanced analytics |

**Important:** Execute each script in its own step and verify that it completes successfully before proceeding to the next stage.

---

## 10. Final Validation

After completing the pipeline, use the following queries to verify the Gold Layer.

```sql
USE DataWarehouse;
GO

-- Verify Gold views
SELECT TABLE_NAME
FROM INFORMATION_SCHEMA.VIEWS
WHERE TABLE_SCHEMA = 'gold_layer';

-- Check customer dimension
SELECT COUNT(*) AS total_customers
FROM gold_layer.dim_customers;

-- Check product dimension
SELECT COUNT(*) AS total_products
FROM gold_layer.dim_products;

-- Check sales fact
SELECT COUNT(*) AS total_sales_records
FROM gold_layer.fact_sales;

-- Check total sales
SELECT SUM(sales_amount) AS total_sales
FROM gold_layer.fact_sales;

-- Verify customer report
SELECT TOP 10 *
FROM gold_layer.report_customers;

-- Verify product report
SELECT TOP 10 *
FROM gold_layer.report_products;
```

---

## 11. Project Workflow Summary

The complete workflow transforms raw CRM and ERP datasets into structured, business-ready analytical data.

```text
CRM & ERP CSV Files
        |
        v
Database & Schema Initialization
        |
        v
Bronze Layer
Raw Data Ingestion
        |
        v
Silver Layer
Data Cleansing & Transformation
        |
        v
Gold Layer
Star Schema & Reporting Views
        |
        v
Basic EDA
        |
        v
Advanced Analytics
        |
        v
Customer & Product Reports
        |
        v
Business Insights
```

## Technologies Used

- Microsoft SQL Server
- SQL Server Management Studio (SSMS)
- T-SQL
- Medallion Architecture
- Star Schema Data Modeling
- Stored Procedures
- BULK INSERT
- Common Table Expressions
- Window Functions
- Exploratory Data Analysis
- Analytical Reporting

---

**Project Repository:**  
https://github.com/athiban1515/sql-medallion-data-warehouse
