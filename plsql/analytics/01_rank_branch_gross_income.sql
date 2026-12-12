-- Name: Blaise Byishimo Ngoga
-- Student ID: 29359
-- Group: I
-- Project: Retail Sales and Profitability Monitoring System
-- PDB name: i_29359_blaise_retail_db
-- Script: plsql/analytics/01_rank_branch_gross_income.sql
-- Business question: Which branches generate the highest gross income and how do they rank?
SELECT
    b.branch_name,
    ROUND(SUM(sl.gross_income),2) AS total_gross_income,
    RANK() OVER (ORDER BY SUM(sl.gross_income) DESC) AS gross_income_rank,
    DENSE_RANK() OVER (ORDER BY SUM(sl.gross_income) DESC) AS dense_gross_income_rank
FROM sale s
JOIN branch b ON b.branch_id = s.branch_id
JOIN sale_line sl ON sl.sale_id = s.sale_id
WHERE s.sale_status = 'ACTIVE'
GROUP BY b.branch_name
ORDER BY gross_income_rank;
