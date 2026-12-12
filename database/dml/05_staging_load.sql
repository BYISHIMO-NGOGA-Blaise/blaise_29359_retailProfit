-- Name: Blaise Byishimo Ngoga
-- Student ID: 29359
-- Group: I
-- Project: Retail Sales and Profitability Monitoring System
-- PDB name: i_29359_blaise_retail_db
-- Script: database/dml/05_staging_load.sql
-- Purpose: Load raw CSV into staging table (Task 7). Keep all staging columns as text.
-- Recommended: SQL Developer Import Data wizard (table: STG_SUPERMARKET_SALES).
-- Alternative shown: SQL*Loader.

-- Connect to PDB i_29359_blaise_retail_db before running (SYSDBA: ALTER SESSION SET CONTAINER = i_29359_blaise_retail_db;).
ALTER SESSION SET CURRENT_SCHEMA = blaise_admin;

-- Option A (recommended for this project): SQL Developer
-- 1. Right-click STG_SUPERMARKET_SALES > Import Data.
-- 2. Select data/raw/SuperMarket Analysis.csv (or data/SuperMarket Analysis.csv).
-- 3. Map columns in order:
--    INVOICE_ID,BRANCH,CITY,CUSTOMER_TYPE,GENDER,PRODUCT_LINE,UNIT_PRICE,QUANTITY,
--    TAX_5PCT,SALES,SALE_DATE,SALE_TIME,PAYMENT,COGS,GROSS_MARGIN_PCT,GROSS_INCOME,RATING
-- 4. Leave all target columns as VARCHAR2/text; SOURCE_ROW_NUM/LOAD_TS can be left null/default.
-- 5. Finish and verify row count = 1000.

-- Option B: SQL*Loader (run from OS shell, not SQL worksheet)
-- Save as database/dml/stg_supermarket_sales.ctl then run:
-- sqlldr blaise_admin/<password>@//localhost:1521/i_29359_blaise_retail_db control=database/dml/stg_supermarket_sales.ctl log=database/dml/staging_load.log bad=database/dml/staging_load.bad
--
-- Control file content (stg_supermarket_sales.ctl):
-- OPTIONS (SKIP=1, ERRORS=0)
-- LOAD DATA
-- INFILE 'data/raw/SuperMarket Analysis.csv'
-- BADFILE 'database/dml/staging_load.bad'
-- DISCARDFILE 'database/dml/staging_load.dsc'
-- APPEND
-- INTO TABLE stg_supermarket_sales
-- FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
-- TRAILING NULLCOLS
-- (
--   invoice_id,
--   branch,
--   city,
--   customer_type,
--   gender,
--   product_line,
--   unit_price,
--   quantity,
--   tax_5pct,
--   sales,
--   sale_date,
--   sale_time,
--   payment,
--   cogs,
--   gross_margin_pct,
--   gross_income,
--   rating,
--   source_row_num RECNUM
-- )

-- Post-load verification
SELECT COUNT(*) AS staging_rows FROM stg_supermarket_sales;
SELECT COUNT(*) AS distinct_invoice_ids FROM (SELECT DISTINCT invoice_id FROM stg_supermarket_sales);
SELECT COUNT(*) AS null_invoice_ids FROM stg_supermarket_sales WHERE invoice_id IS NULL;

