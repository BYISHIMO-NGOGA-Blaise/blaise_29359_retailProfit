-- Name: Blaise Byishimo Ngoga
-- Student ID: 29359
-- Group: I
-- Project: Retail Sales and Profitability Monitoring System
-- PDB name: i_29359_blaise_retail_db
-- Script: plsql/analytics/04_moving_avg_rating.sql
-- Business question: What is the 3-sale moving average rating trend per branch?
SELECT
    b.branch_name,
    s.sale_date,
    s.sale_id,
    s.rating,
    ROUND(AVG(s.rating) OVER (PARTITION BY b.branch_name ORDER BY s.sale_date, s.sale_id
          ROWS BETWEEN 2 PRECEDING AND CURRENT ROW),2) AS moving_avg_rating_3
FROM sale s
JOIN branch b ON b.branch_id = s.branch_id
WHERE s.sale_status = 'ACTIVE'
ORDER BY b.branch_name, s.sale_date, s.sale_id;
