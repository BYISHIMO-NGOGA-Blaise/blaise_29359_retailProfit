-- Name: Blaise Byishimo Ngoga
-- Student ID: 29359
-- Group: I
-- Project: Retail Sales and Profitability Monitoring System
-- PDB name: i_29359_blaise_retail_db
-- Script: queries/explain_plan_index_demo.sql
-- Purpose: Show execution plan before/after adding idx_sale_branch_date (Task 5).

-- Connect to PDB i_29359_blaise_retail_db before running (SYSDBA if needed).
ALTER SESSION SET CURRENT_SCHEMA = blaise_admin;

PROMPT === BEFORE: composite index absent ===
BEGIN
  EXECUTE IMMEDIATE 'DROP INDEX idx_sale_branch_date';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE != -1418 THEN RAISE; END IF;
END;
/
EXPLAIN PLAN FOR
SELECT sale_id, sale_date, rating
FROM sale
WHERE branch_id = 1
  AND sale_date BETWEEN DATE '2019-01-01' AND DATE '2019-01-31'
ORDER BY sale_date;
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY);

PROMPT === AFTER: composite index recreated ===
CREATE INDEX idx_sale_branch_date
  ON sale(branch_id, sale_date)
  TABLESPACE retail_idx;
EXPLAIN PLAN FOR
SELECT sale_id, sale_date, rating
FROM sale
WHERE branch_id = 1 AND sale_date BETWEEN DATE '2019-01-01' AND DATE '2019-01-31'
ORDER BY sale_date;
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY);

-- Also demonstrate function-based index usage
EXPLAIN PLAN FOR
SELECT product_line_id, product_line_name
FROM product_line
WHERE UPPER(product_line_name) = 'HEALTH AND BEAUTY';
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY);

