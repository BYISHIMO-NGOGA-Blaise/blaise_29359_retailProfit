-- Name: Blaise Byishimo Ngoga
-- Student ID: 29359
-- Group: I
-- Project: Retail Sales and Profitability Monitoring System
-- PDB name: i_29359_blaise_retail_db
-- Script: database/tests/10_validation.sql
-- Purpose: Validate row counts, FK integrity, and constraint status (Task 10).

-- Connect to PDB i_29359_blaise_retail_db before running (SYSDBA: ALTER SESSION SET CONTAINER = i_29359_blaise_retail_db;).
ALTER SESSION SET CURRENT_SCHEMA = blaise_admin;

PROMPT === Row counts: staging vs final ===
SELECT COUNT(*) AS staging_rows FROM stg_supermarket_sales;
SELECT COUNT(*) AS sale_rows FROM sale;
SELECT COUNT(*) AS sale_line_rows FROM sale_line;
SELECT COUNT(DISTINCT invoice_id) AS staging_distinct_invoices FROM stg_supermarket_sales;
SELECT COUNT(*) AS city_rows FROM city;
SELECT COUNT(*) AS branch_rows FROM branch;
SELECT COUNT(*) AS customer_type_rows FROM customer_type;
SELECT COUNT(*) AS payment_method_rows FROM payment_method;
SELECT COUNT(*) AS product_line_rows FROM product_line;

-- Explain any difference: staging rows should equal SALE and SALE_LINE rows (1 line per invoice in this dataset).
-- Differences would indicate duplicates removed, rejected rows, or missing lookups; investigate before sign-off.

PROMPT === Orphan checks (must all return 0) ===
SELECT COUNT(*) AS orphan_branch_city FROM branch b WHERE NOT EXISTS (SELECT 1 FROM city c WHERE c.city_id=b.city_id);
SELECT COUNT(*) AS orphan_sale_branch FROM sale s WHERE NOT EXISTS (SELECT 1 FROM branch b WHERE b.branch_id=s.branch_id);
SELECT COUNT(*) AS orphan_sale_customer_type FROM sale s WHERE NOT EXISTS (SELECT 1 FROM customer_type ct WHERE ct.customer_type_id=s.customer_type_id);
SELECT COUNT(*) AS orphan_sale_payment FROM sale s WHERE s.payment_method_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM payment_method pm WHERE pm.payment_method_id=s.payment_method_id);
SELECT COUNT(*) AS orphan_sale_line_sale FROM sale_line sl WHERE NOT EXISTS (SELECT 1 FROM sale sa WHERE sa.sale_id=sl.sale_id);
SELECT COUNT(*) AS orphan_sale_line_product FROM sale_line sl WHERE NOT EXISTS (SELECT 1 FROM product_line pl WHERE pl.product_line_id=sl.product_line_id);

PROMPT === Constraint status (all should be ENABLED/VALIDATED) ===
SELECT table_name, constraint_name, constraint_type, status, validated, delete_rule
FROM user_constraints
WHERE table_name IN ('CITY','BRANCH','CUSTOMER_TYPE','PAYMENT_METHOD','PRODUCT_LINE','SALE','SALE_LINE')
ORDER BY table_name, constraint_type, constraint_name;

PROMPT === Index status ===
SELECT index_name, table_name, uniqueness, status, tablespace_name
FROM user_indexes
WHERE table_name IN ('CITY','BRANCH','CUSTOMER_TYPE','PAYMENT_METHOD','PRODUCT_LINE','SALE','SALE_LINE')
ORDER BY table_name, index_name;

