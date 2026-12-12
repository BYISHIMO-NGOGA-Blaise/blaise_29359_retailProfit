-- Name: Blaise Byishimo Ngoga
-- Student ID: 29359
-- Group: I
-- Project: Retail Sales and Profitability Monitoring System
-- PDB name: i_29359_blaise_retail_db
-- Script: plsql/analytics/03_lag_previous_sale.sql
-- Business question: How does each sale's gross income compare with the previous sale in the same branch?
SELECT
    b.branch_name,
    s.sale_id,
    s.sale_date,
    sl.gross_income,
    LAG(sl.gross_income) OVER (PARTITION BY b.branch_name ORDER BY s.sale_date, s.sale_id) AS previous_gross_income,
    ROUND(sl.gross_income - LAG(sl.gross_income) OVER (PARTITION BY b.branch_name ORDER BY s.sale_date, s.sale_id),4) AS diff_from_previous
FROM sale s
JOIN branch b ON b.branch_id = s.branch_id
JOIN sale_line sl ON sl.sale_id = s.sale_id
WHERE s.sale_status = 'ACTIVE'
ORDER BY b.branch_name, s.sale_date, s.sale_id;
