-- Name: Blaise Byishimo Ngoga
-- Student ID: 29359
-- Group: I
-- Project: Retail Sales and Profitability Monitoring System
-- PDB name: i_29359_blaise_retail_db
-- Script: database/ddl/02_constraints.sql
-- Purpose: Add named PK/FK/UNIQUE/CHECK constraints; all ENABLED VALIDATE.

-- Connect to PDB i_29359_blaise_retail_db before running (SYSDBA: ALTER SESSION SET CONTAINER = i_29359_blaise_retail_db;).
ALTER SESSION SET CURRENT_SCHEMA = blaise_admin;

-- Primary keys
ALTER TABLE city           ADD CONSTRAINT pk_city           PRIMARY KEY (city_id)           USING INDEX TABLESPACE retail_idx;
ALTER TABLE branch         ADD CONSTRAINT pk_branch         PRIMARY KEY (branch_id)         USING INDEX TABLESPACE retail_idx;
ALTER TABLE customer_type  ADD CONSTRAINT pk_customer_type  PRIMARY KEY (customer_type_id)  USING INDEX TABLESPACE retail_idx;
ALTER TABLE payment_method ADD CONSTRAINT pk_payment_method PRIMARY KEY (payment_method_id) USING INDEX TABLESPACE retail_idx;
ALTER TABLE product_line   ADD CONSTRAINT pk_product_line   PRIMARY KEY (product_line_id)   USING INDEX TABLESPACE retail_idx;
ALTER TABLE sale           ADD CONSTRAINT pk_sale           PRIMARY KEY (sale_id)           USING INDEX TABLESPACE retail_idx;
ALTER TABLE sale_line      ADD CONSTRAINT pk_sale_line      PRIMARY KEY (sale_line_id)      USING INDEX TABLESPACE retail_idx;

-- Unique constraints
ALTER TABLE city           ADD CONSTRAINT uq_city_name           UNIQUE (city_name)           USING INDEX TABLESPACE retail_idx;
ALTER TABLE branch         ADD CONSTRAINT uq_branch_name         UNIQUE (branch_name)         USING INDEX TABLESPACE retail_idx;
ALTER TABLE customer_type  ADD CONSTRAINT uq_customer_type_name  UNIQUE (customer_type_name)  USING INDEX TABLESPACE retail_idx;
ALTER TABLE payment_method ADD CONSTRAINT uq_payment_method_name UNIQUE (payment_method_name) USING INDEX TABLESPACE retail_idx;
ALTER TABLE product_line   ADD CONSTRAINT uq_product_line_name   UNIQUE (product_line_name)   USING INDEX TABLESPACE retail_idx;
ALTER TABLE sale_line      ADD CONSTRAINT uq_sale_line_sale_product UNIQUE (sale_id, product_line_id) USING INDEX TABLESPACE retail_idx;

-- Check constraints (project-specific)
ALTER TABLE sale      ADD CONSTRAINT ck_sale_rating      CHECK (rating >= 0 AND rating <= 10);
ALTER TABLE sale      ADD CONSTRAINT ck_sale_gender      CHECK (gender IN ('Male', 'Female'));
ALTER TABLE sale      ADD CONSTRAINT ck_sale_status      CHECK (sale_status IN ('ACTIVE', 'CANCELLED'));
ALTER TABLE sale      ADD CONSTRAINT ck_sale_time_fmt    CHECK (REGEXP_LIKE(sale_time, '^[0-2][0-9]:[0-5][0-9]:[0-5][0-9]$'));
ALTER TABLE sale      ADD CONSTRAINT ck_sale_date_range  CHECK (sale_date >= DATE '2018-01-01' AND sale_date < DATE '2031-01-01');
ALTER TABLE sale_line ADD CONSTRAINT ck_sale_line_unit_price CHECK (unit_price > 0);
ALTER TABLE sale_line ADD CONSTRAINT ck_sale_line_quantity   CHECK (quantity > 0);
ALTER TABLE sale_line ADD CONSTRAINT ck_sale_line_tax        CHECK (tax_amount >= 0);
ALTER TABLE sale_line ADD CONSTRAINT ck_sale_line_sales      CHECK (sales_amount >= 0);
ALTER TABLE sale_line ADD CONSTRAINT ck_sale_line_cogs       CHECK (cogs >= 0);
ALTER TABLE sale_line ADD CONSTRAINT ck_sale_line_gross      CHECK (gross_income >= 0);

-- Foreign keys (delete rules chosen per Task 4)
ALTER TABLE branch    ADD CONSTRAINT fk_branch_city
  FOREIGN KEY (city_id) REFERENCES city(city_id); -- NO ACTION (default)

ALTER TABLE sale      ADD CONSTRAINT fk_sale_branch
  FOREIGN KEY (branch_id) REFERENCES branch(branch_id); -- NO ACTION

ALTER TABLE sale      ADD CONSTRAINT fk_sale_customer_type
  FOREIGN KEY (customer_type_id) REFERENCES customer_type(customer_type_id); -- NO ACTION

ALTER TABLE sale      ADD CONSTRAINT fk_sale_payment_method
  FOREIGN KEY (payment_method_id) REFERENCES payment_method(payment_method_id)
  ON DELETE SET NULL; -- SET NULL demo (column is nullable)

ALTER TABLE sale_line ADD CONSTRAINT fk_sale_line_sale
  FOREIGN KEY (sale_id) REFERENCES sale(sale_id)
  ON DELETE CASCADE; -- CASCADE demo

ALTER TABLE sale_line ADD CONSTRAINT fk_sale_line_product_line
  FOREIGN KEY (product_line_id) REFERENCES product_line(product_line_id); -- NO ACTION

PROMPT Constraints created. Run 03_indexes.sql next.

