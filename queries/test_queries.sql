-- Name: Blaise Byishimo Ngoga
-- Student ID: 29359
-- Group: I
-- Project: Retail Sales and Profitability Monitoring System
-- PDB name: i_29359_blaise_retail_db
-- Script: queries/test_queries.sql
-- Purpose: Join, GROUP BY, subquery, and view tests (Task 10 / Deliverables).

-- Connect to PDB i_29359_blaise_retail_db before running (SYSDBA if needed).
ALTER SESSION SET CURRENT_SCHEMA = blaise_admin;

PROMPT === Join: sale details ===
SELECT sale_id, sale_date, branch_name, city_name, customer_type_name, product_line_name,
       quantity, sales_amount, gross_income, rating
FROM vw_sale_details
WHERE ROWNUM <= 10
ORDER BY sale_date, sale_id;

PROMPT === GROUP BY: totals by branch ===
SELECT branch_name,
       COUNT(DISTINCT sale_id) AS transactions,
       ROUND(SUM(sales_amount),2) AS total_sales,
       ROUND(SUM(gross_income),2) AS total_gross_income,
       ROUND(AVG(rating),2) AS avg_rating
FROM vw_sale_details
GROUP BY branch_name
ORDER BY total_gross_income DESC;

PROMPT === GROUP BY: totals by product line ===
SELECT product_line_name,
       COUNT(*) AS line_count,
       ROUND(SUM(sales_amount),2) AS total_sales,
       ROUND(SUM(gross_income),2) AS total_gross_income
FROM vw_sale_details
GROUP BY product_line_name
ORDER BY total_gross_income DESC;

PROMPT === Subquery: sales above branch average gross income ===
SELECT sale_id, branch_name, gross_income
FROM vw_sale_details v
WHERE gross_income > (
    SELECT AVG(v2.gross_income)
    FROM vw_sale_details v2
    WHERE v2.branch_name = v.branch_name
)
ORDER BY branch_name, gross_income DESC
FETCH FIRST 10 ROWS ONLY;

PROMPT === View tests ===
SELECT * FROM vw_branch_product_daily_summary ORDER BY sale_date, branch_name FETCH FIRST 10 ROWS ONLY;
SELECT * FROM vw_product_line_lookup ORDER BY product_line_name;

PROMPT === Protected view test (should fail with ORA-42399/ORA-01733 depending on operation) ===
-- DELETE FROM vw_product_line_lookup WHERE product_line_id = 1;

