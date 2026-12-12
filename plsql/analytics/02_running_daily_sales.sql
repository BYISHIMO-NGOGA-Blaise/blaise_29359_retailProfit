-- Name: Blaise Byishimo Ngoga
-- Student ID: 29359
-- Group: I
-- Project: Retail Sales and Profitability Monitoring System
-- PDB name: i_29359_blaise_retail_db
-- Script: plsql/analytics/02_running_daily_sales.sql
-- Business question: How do cumulative sales grow day by day?
SELECT
    sale_date,
    ROUND(SUM(sl.sales_amount),2) AS daily_sales,
    ROUND(SUM(SUM(sl.sales_amount)) OVER (ORDER BY sale_date
          ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW),2) AS running_sales_total
FROM sale s
JOIN sale_line sl ON sl.sale_id = s.sale_id
WHERE s.sale_status = 'ACTIVE'
GROUP BY sale_date
ORDER BY sale_date;
