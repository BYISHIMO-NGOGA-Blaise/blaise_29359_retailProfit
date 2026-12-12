-- Name: Blaise Byishimo Ngoga
-- Student ID: 29359
-- Group: I
-- Project: Retail Sales and Profitability Monitoring System
-- PDB name: i_29359_blaise_retail_db
-- Script: database/ddl/03_indexes.sql
-- Purpose: Create FK/search indexes in retail_idx tablespace (Task 5).

-- Connect to PDB i_29359_blaise_retail_db before running (SYSDBA: ALTER SESSION SET CONTAINER = i_29359_blaise_retail_db;).
ALTER SESSION SET CURRENT_SCHEMA = blaise_admin;

-- FK indexes (Oracle does not auto-index FKs)
CREATE INDEX idx_branch_city_id          ON branch(city_id)                TABLESPACE retail_idx;
CREATE INDEX idx_sale_branch_id          ON sale(branch_id)                TABLESPACE retail_idx;
CREATE INDEX idx_sale_customer_type_id   ON sale(customer_type_id)         TABLESPACE retail_idx;
CREATE INDEX idx_sale_payment_method_id  ON sale(payment_method_id)        TABLESPACE retail_idx;
CREATE INDEX idx_sale_line_sale_id       ON sale_line(sale_id)             TABLESPACE retail_idx;
CREATE INDEX idx_sale_line_product_line_id ON sale_line(product_line_id)   TABLESPACE retail_idx;

-- Frequently searched/joined/sorted columns
CREATE INDEX idx_sale_date               ON sale(sale_date)                TABLESPACE retail_idx;
CREATE INDEX idx_sale_status             ON sale(sale_status)              TABLESPACE retail_idx;

-- Composite index (reporting filter: branch + date)
CREATE INDEX idx_sale_branch_date        ON sale(branch_id, sale_date)     TABLESPACE retail_idx;

-- Function-based index (case-insensitive product line lookup/search)
CREATE INDEX idx_product_line_name_upper ON product_line(UPPER(product_line_name)) TABLESPACE retail_idx;

PROMPT Indexes created. Run 04_views.sql next.

