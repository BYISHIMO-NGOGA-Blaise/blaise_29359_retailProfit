-- Name: Blaise Byishimo Ngoga
-- Student ID: 29359
-- Group: I
-- Project: Retail Sales and Profitability Monitoring System
-- PDB name: i_29359_blaise_retail_db
-- Script: database/ddl/04_views.sql
-- Purpose: Create required reporting/summary/protected views (Task 6).

-- Connect to PDB i_29359_blaise_retail_db before running (SYSDBA: ALTER SESSION SET CONTAINER = i_29359_blaise_retail_db;).
ALTER SESSION SET CURRENT_SCHEMA = blaise_admin;

CREATE OR REPLACE VIEW vw_sale_details AS
SELECT
    s.sale_id,
    s.sale_date,
    s.sale_time,
    b.branch_name,
    c.city_name,
    ct.customer_type_name,
    s.gender,
    pm.payment_method_name,
    pl.product_line_name,
    sl.unit_price,
    sl.quantity,
    sl.tax_amount,
    sl.sales_amount,
    sl.cogs,
    sl.gross_income,
    s.rating,
    s.sale_status
FROM sale s
JOIN branch b          ON b.branch_id = s.branch_id
JOIN city c            ON c.city_id = b.city_id
JOIN customer_type ct  ON ct.customer_type_id = s.customer_type_id
LEFT JOIN payment_method pm ON pm.payment_method_id = s.payment_method_id
JOIN sale_line sl      ON sl.sale_id = s.sale_id
JOIN product_line pl   ON pl.product_line_id = sl.product_line_id;

COMMENT ON TABLE vw_sale_details IS 'Reporting view: one readable row per sale line with branch/city/customer/payment/product details.';

CREATE OR REPLACE VIEW vw_branch_product_daily_summary AS
SELECT
    s.sale_date,
    b.branch_name,
    c.city_name,
    pl.product_line_name,
    COUNT(DISTINCT s.sale_id) AS transaction_count,
    SUM(sl.quantity)          AS total_quantity,
    ROUND(SUM(sl.sales_amount), 2) AS total_sales,
    ROUND(SUM(sl.cogs), 2)         AS total_cogs,
    ROUND(SUM(sl.gross_income), 2) AS total_gross_income,
    ROUND(AVG(s.rating), 2)        AS avg_rating
FROM sale s
JOIN branch b        ON b.branch_id = s.branch_id
JOIN city c          ON c.city_id = b.city_id
JOIN sale_line sl    ON sl.sale_id = s.sale_id
JOIN product_line pl ON pl.product_line_id = sl.product_line_id
WHERE s.sale_status = 'ACTIVE'
GROUP BY s.sale_date, b.branch_name, c.city_name, pl.product_line_name;

COMMENT ON TABLE vw_branch_product_daily_summary IS 'Summary view: daily totals by branch and product line for active sales.';

CREATE OR REPLACE VIEW vw_product_line_lookup AS
SELECT product_line_id, product_line_name
FROM product_line
WITH READ ONLY;

COMMENT ON TABLE vw_product_line_lookup IS 'Protected lookup view: read-only so reporting users cannot alter reference data.';

PROMPT Views created.

