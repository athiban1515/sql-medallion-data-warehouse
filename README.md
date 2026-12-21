# SQL Server Data Warehouse & Analytics Project (Medallion Architecture)

An end-to-end data warehouse built in **SQL Server (T-SQL)**. Raw CRM and ERP CSV files are loaded into a **Bronze** layer, cleaned and standardized in **Silver**, modeled as a **Star Schema** in **Gold**, and then analyzed with exploratory and advanced SQL, ending in two reusable reporting views.

![Project architecture](docs/images/project_architecture.png)

## Contents

- [Business problem](#business-problem)
- [Architecture](#architecture)
- [Source data](#source-data)
- [Data layers](#data-layers)
- [Data model (Star Schema)](#data-model-star-schema)
- [Naming conventions](#naming-conventions)
- [Analytics](#analytics)
- [Key results](#key-results)
- [Repository structure](#repository-structure)
- [How to run](#how-to-run)
- [Data quality rules applied](#data-quality-rules-applied)
- [Known limitations and next steps](#known-limitations-and-next-steps)
- [Skills demonstrated](#skills-demonstrated)
- [Credits](#credits)
- [License](#license)

## Business problem

Customer, product and sales data sit in two separate systems (CRM and ERP) with inconsistent IDs, codes and formats. Analysts would have to clean and merge them by hand for every report. This project builds one integrated, cleaned and documented data source that any report can query.

## Architecture

```text
 CRM CSVs (3)        ERP CSVs (3)
      \                  /
       v                v
  BRONZE  - raw copy, BULK INSERT, truncate and reload
       |
       v
  SILVER  - cleaned, standardized, de-duplicated (stored procedure)
       |
       v
  GOLD    - Star Schema views + reporting views
       |
       +--> Exploratory data analysis (6 scripts)
       +--> Advanced analytics (7 scripts)
```

| Layer | Schema | Object type | Load method | Transformation |
|---|---|---|---|---|
| Bronze | `bronze_layer` | 6 tables | `BULK INSERT` via `bronze_layer.load_bronze` (full load: truncate and insert) | None, data kept as in source |
| Silver | `silver_layer` | 6 tables | `silver_layer.load_silver` (full load: truncate and insert) | Cleansing, standardization, validation, integration keys |
| Gold | `gold_layer` | 3 views + 2 reporting views | Views over Silver | Joins, surrogate keys, business rules |

Both load procedures print the duration of each table load and of the whole batch, and wrap the work in `TRY...CATCH`.

## Source data

| System | File | Content |
|---|---|---|
| CRM | `cust_info.csv` | Customers |
| CRM | `prd_info.csv` | Products, with start and end dates |
| CRM | `sales_details.csv` | Sales order lines |
| ERP | `CUST_AZ12.csv` | Birthdate and gender |
| ERP | `LOC_A101.csv` | Customer country |
| ERP | `PX_CAT_G1V2.csv` | Product category, subcategory, maintenance flag |

Files are in `01_datasets/`. Sales cover **9 Dec 2010 to 28 Jan 2014**.

## Data layers

### Bronze: raw data
- One table per source file, same columns as the CSV.
- Full reload each run: `TRUNCATE`, then `BULK INSERT`.
- Purpose: keep an untouched copy so any Silver problem can be traced back to the source.

### Silver: cleansed data
Main transformations in `silver_layer.load_silver`:

| Table | What is done |
|---|---|
| `crm_cust_info` | Removes duplicate customers with `ROW_NUMBER()` (keeps the latest `cst_create_date`), drops rows with no ID, trims names, maps `S/M` to Single/Married and `F/M` to Female/Male, defaults to `n/a` |
| `crm_prd_info` | Splits `prd_key` into `cat_id` and the product key, replaces NULL cost with 0, maps product-line codes (M, R, S, T) to names, derives `prd_end_dt` with `LEAD()` minus one day |
| `crm_sales_details` | Converts integer `YYYYMMDD` values to `DATE` (0 or wrong length becomes NULL), recalculates sales when it is missing, not positive or not equal to quantity × price, derives price from sales ÷ quantity when invalid |
| `erp_cust_az12` | Removes the `NAS` prefix from IDs, sets future birthdates to NULL, standardizes gender |
| `erp_loc_a101` | Removes `-` from IDs, maps `DE` to Germany and `US`/`USA` to United States, blank to `n/a` |
| `erp_px_cat_g1v2` | Loaded as is (already clean) |

Every Silver table also has a `dwh_create_date` audit column (`DEFAULT GETDATE()`).

### Gold: business-ready views
See the next section. Gold views join CRM and ERP, add surrogate keys and expose business-friendly column names.

## Data model (Star Schema)

![Star schema](docs/images/star_schema.png)

| View | Grain | Key points |
|---|---|---|
| `gold_layer.dim_customers` | One row per customer | Joins CRM customers with ERP demographics and location; gender comes from CRM, with ERP as fallback; `customer_key` surrogate key via `ROW_NUMBER()` |
| `gold_layer.dim_products` | One row per current product | Joins CRM products with ERP categories; keeps only current versions (`prd_end_dt IS NULL`); `product_key` surrogate key |
| `gold_layer.fact_sales` | One row per order line | Replaces source IDs with `customer_key` and `product_key`; holds order, ship and due dates, sales amount, quantity and price |
| `gold_layer.report_customers` | One row per customer | Orders, sales, quantity, distinct products, lifespan, recency, average order value, average monthly spend, age group, segment (VIP, Regular, New) |
| `gold_layer.report_products` | One row per product | Orders, sales, quantity, customers, lifespan, recency, average selling price, average order revenue, average monthly revenue, segment (High-Performer, Mid-Range, Low-Performer) |

These are **views**, not tables. They are calculated when queried.

## Naming conventions

- `snake_case`, lowercase, English.
- Bronze and Silver tables: `<source_system>_<entity>`, for example `crm_cust_info`.
- Gold objects: `<category>_<entity>` with `dim_`, `fact_` and `report_` prefixes.
- Surrogate keys end in `_key`; technical audit columns start with `dwh_`.
- Stored procedures: `load_<layer>`.

## Analytics

### Exploratory data analysis (`03_eda/`)

| Script | Focus |
|---|---|
| `01_database_structure.sql` | Objects and columns via `INFORMATION_SCHEMA` |
| `02_dim_table_analysis.sql` | Distinct countries, categories, subcategories, products |
| `03_date_range_analysis.sql` | Sales period and customer age range |
| `04_key_measures.sql` | Total sales, quantity, orders, products, customers |
| `05_magnitude_analysis.sql` | Customers, products and revenue by dimension |
| `06_ranking_analysis.sql` | Top and bottom products and customers (`TOP` and `RANK()`) |

### Advanced analytics (`04_advanced_analytics/`)

| Script | Technique |
|---|---|
| `01_change_over_time_analysis.sql` | Monthly trend with `DATETRUNC()`, `YEAR()`, `FORMAT()` |
| `02_cumulative_sales_analysis.sql` | Running total with `SUM() OVER (ORDER BY ...)` |
| `03_product_performance_analysis.sql` | Year-over-year with `LAG()` and `AVG() OVER (PARTITION BY ...)` |
| `04_product_segmentation_analysis.sql` | Cost bands with `CASE` |
| `05_part_to_whole_analysis.sql` | Category share of total with `SUM() OVER ()` |
| `06_customer_report_analysis.sql` | Customer KPIs and segments (CTEs, view) |
| `07_product_report_analysis.sql` | Product KPIs and segments (CTEs, view) |

Findings are written up in `03_eda/insights.md` and `04_advanced_analytics/insights.md`.

## Key results

| Metric | Value |
|---|---:|
| Total sales | 29,356,250 |
| Quantity sold | 60,423 |
| Orders | 27,659 |
| Customers | 18,484 |
| Products | 295 |
| Average price | 486.04 |

- **Bikes generate 96.46% of sales** (28.3M); Accessories 2.39%; Clothing 1.16%.
- **Peak month: December 2013** (1,874,128). The following month, January 2014, shows a sharp drop, but the data stops on 28 Jan 2014, so the month is incomplete.
- **Customer segments:** 79.17% New, 11.90% Regular, 8.94% VIP (VIP means a customer lifespan of 12 months or more and total sales above 5,000).
- **Product segments (130 products with sales):** 50.77% High-Performer (sales above 50,000), 44.62% Mid-Range (10,000 or more), 4.62% Low-Performer.
- **71.5% of products cost under 500.**
- Customer count and sales do not always move together, for example customers more than doubled from January to February 2013 without a matching jump in sales.

## Repository structure

```text
sql-medallion-data-warehouse/
├── 01_datasets/
│   ├── source_crm/                 cust_info, prd_info, sales_details
│   └── source_erp/                 CUST_AZ12, LOC_A101, PX_CAT_G1V2
├── 02_dwh_scripts/
│   ├── DB&Schema_init.sql
│   ├── bronze_layer/               DDL, load procedure, README
│   ├── silver_layer/               DDL, load and transform procedure, README
│   └── gold_layer/                 star-schema views, README
├── 03_eda/                         6 SQL scripts, README, insights.md
├── 04_advanced_analytics/          7 SQL scripts, README, insights.md
├── docs/images/                    architecture and star-schema diagrams
├── PROJECT_EXECUTION_GUIDE.md      step-by-step run order
├── LICENSE
└── README.md
```

## How to run

**Requirements:** Microsoft SQL Server (Express is enough), SQL Server Management Studio, Git.

1. Clone the repository.
2. Run `02_dwh_scripts/DB&Schema_init.sql`. **This drops and recreates the `DataWarehouse` database.**
3. Run `Bronze_layer_ddl.sql`, then `bronze_layer_data_load.sql`.
4. **Edit the six `BULK INSERT` file paths** in `bronze_layer_data_load.sql` to point to `01_datasets/` on your machine, and make sure the SQL Server service account can read the folder.
5. `EXEC bronze_layer.load_bronze;`
6. Run `silver_layer_ddl.sql`, then `silver_layer_data_load_trans.sql`, then `EXEC silver_layer.load_silver;`
7. Run `gold_layer_ddl.sql`.
8. Run the scripts in `03_eda/` and `04_advanced_analytics/` in numbered order.

Full details and validation queries: [PROJECT_EXECUTION_GUIDE.md](PROJECT_EXECUTION_GUIDE.md).

## Data quality rules applied

| Problem in source | Fix in Silver |
|---|---|
| Duplicate customer IDs | Keep the newest record per ID (`ROW_NUMBER()`) |
| Missing customer ID | Row excluded |
| Codes such as `M`, `F`, `S` | Mapped to readable values |
| Inconsistent gender across CRM and ERP | CRM first, ERP as fallback, else `n/a` |
| Dates stored as integers, with zeros | Converted to `DATE`; invalid becomes NULL |
| Sales not equal to quantity × price | Recalculated |
| Missing or negative price | Derived from sales ÷ quantity |
| Mismatched customer IDs (`NAS` prefix, `-`) | Standardized so CRM and ERP can join |
| Future birthdates | Set to NULL |
| Country codes (`DE`, `US`, `USA`, blank) | Standardized or `n/a` |
| Missing product cost | Replaced with 0 |
| Product versions without end dates | End date derived with `LEAD()` |

## Known limitations and next steps

- **Full reloads only.** There is no incremental loading or history tracking (SCD Type 1 behavior).
- **No automated tests or load log table.** Errors are only printed. A next step is a quality-check script and a logging table.
- **Surrogate keys come from `ROW_NUMBER()` inside views**, so they can change if the underlying data changes. A physical dimension table with an identity key would be stable.
- **Gold objects are views**, which are recalculated on every query. Materializing them as tables would help at larger volumes.
- **`GETDATE()` is used for age and recency**, so those values change every day, and customer ages show 40 to 110 because the data is from 2010 to 2014. Using a fixed reference date (for example the last order date) would make results repeatable.
- **Partial-year comparison:** 2014 contains only January, so year-over-year comparisons for 2014 are not meaningful.
- **Revenue segments are not profitability.** There is no cost-of-sales data.
- **Source gaps remain visible:** some customers have no country, and 7 products have no category.
- The Bronze load script contains absolute file paths from the original machine. Replace them before running.
- Add a data catalog for the Gold layer (columns, types, descriptions) and a BI dashboard on top of the views.

## Skills demonstrated

SQL Server and T-SQL · medallion architecture · ETL with stored procedures · `BULK INSERT` · data cleansing and validation · data integration across two source systems · dimensional modeling (star schema, surrogate keys) · CTEs · window functions (`ROW_NUMBER`, `RANK`, `LAG`, `LEAD`, running totals, `SUM() OVER ()`) · KPI and segmentation reporting · documentation and Git.

## Credits

The warehouse design and build follow the "SQL Data Warehouse from Scratch" project tutorial by Data With Baraa. The EDA, advanced analytics, reporting views, insights write-ups and execution guide were added in this repository. *(Check this line and add the tutorial link.)*

## License

MIT. See [LICENSE](LICENSE).
