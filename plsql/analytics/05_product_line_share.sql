-- Name: Blaise Byishimo Ngoga
-- Student ID: 29359
-- Group: I
-- Project: Retail Sales and Profitability Monitoring System
-- PDB name: i_29359_blaise_retail_db
-- Script: plsql/analytics/05_product_line_share.sql
-- Business question: What share of each branch's gross income comes from each product line?
SELECT
    b.branch_name,
    pl.product_line_name,
    ROUND(SUM(sl.gross_income),2) AS product_line_gross_income,
    ROUND(RATIO_TO_REPORT(SUM(sl.gross_income)) OVER (PARTITION BY b.branch_name),4) AS branch_income_share,
    ROUND(100 * RATIO_TO_REPORT(SUM(sl.gross_income)) OVER (PARTITION BY b.branch_name),2) AS branch_income_share_pct
FROM sale s
JOIN branch b ON b.branch_id = s.branch_id
JOIN sale_line sl ON sl.sale_id = s.sale_id
JOIN product_line pl ON pl.product_line_id = sl.product_line_id
WHERE s.sale_status = 'ACTIVE'
GROUP BY b.branch_name, pl.product_line_name
ORDER BY b.branch_name, branch_income_share DESC;
