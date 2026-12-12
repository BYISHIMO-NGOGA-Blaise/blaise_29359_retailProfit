-- Name: Blaise Byishimo Ngoga
-- Student ID: 29359
-- Group: I
-- Project: Retail Sales and Profitability Monitoring System
-- PDB name: i_29359_blaise_retail_db
-- Script: innovation/queries/dashboard_views.sql
-- Read-only source queries for the planned Power BI report.

SELECT sale_date,
       branch_name,
       city_name,
       product_line_name,
       transaction_count,
       total_quantity,
       total_sales,
       total_cogs,
       total_gross_income,
       avg_rating
FROM blaise_admin.vw_branch_product_daily_summary;

SELECT sale_id,
       sale_date,
       branch_name,
       city_name,
       product_line_name,
       quantity,
       sales_amount,
       cogs,
       gross_income,
       rating,
       sale_status
FROM blaise_admin.vw_sale_details;
