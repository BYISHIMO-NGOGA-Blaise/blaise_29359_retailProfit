-- Name: Blaise Byishimo Ngoga
-- Student ID: 29359
-- Group: I
-- Project: Retail Sales and Profitability Monitoring System
-- PDB name: i_29359_blaise_retail_db
-- SQL*Loader control file for Task 7 (Option B)
OPTIONS (SKIP=1, ERRORS=0)
LOAD DATA
INFILE 'data/raw/SuperMarket Analysis.csv'
BADFILE 'database/dml/staging_load.bad'
DISCARDFILE 'database/dml/staging_load.dsc'
APPEND
INTO TABLE stg_supermarket_sales
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
TRAILING NULLCOLS
(
  invoice_id,
  branch,
  city,
  customer_type,
  gender,
  product_line,
  unit_price,
  quantity,
  tax_5pct,
  sales,
  sale_date,
  sale_time,
  payment,
  cogs,
  gross_margin_pct,
  gross_income,
  rating,
  source_row_num RECNUM
)

