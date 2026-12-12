-- Name: Blaise Byishimo Ngoga
-- Student ID: 29359
-- Group: I
-- Project: Retail Sales and Profitability Monitoring System
-- PDB name: i_29359_blaise_retail_db
-- Script: database/ddl/01_create_tables.sql
-- Purpose: Create staging and final tables in the Phase III tablespaces.
-- Run as: blaise_admin inside PDB i_29359_blaise_retail_db.

-- Connect to PDB i_29359_blaise_retail_db before running (SYSDBA: ALTER SESSION SET CONTAINER = i_29359_blaise_retail_db;).
ALTER SESSION SET CURRENT_SCHEMA = blaise_admin;

-- Clean re-run (children first)
BEGIN EXECUTE IMMEDIATE 'DROP TABLE sale_line PURGE'; EXCEPTION WHEN OTHERS THEN IF SQLCODE != -942 THEN RAISE; END IF; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE sale PURGE'; EXCEPTION WHEN OTHERS THEN IF SQLCODE != -942 THEN RAISE; END IF; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE branch PURGE'; EXCEPTION WHEN OTHERS THEN IF SQLCODE != -942 THEN RAISE; END IF; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE city PURGE'; EXCEPTION WHEN OTHERS THEN IF SQLCODE != -942 THEN RAISE; END IF; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE customer_type PURGE'; EXCEPTION WHEN OTHERS THEN IF SQLCODE != -942 THEN RAISE; END IF; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE payment_method PURGE'; EXCEPTION WHEN OTHERS THEN IF SQLCODE != -942 THEN RAISE; END IF; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE product_line PURGE'; EXCEPTION WHEN OTHERS THEN IF SQLCODE != -942 THEN RAISE; END IF; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE stg_supermarket_sales PURGE'; EXCEPTION WHEN OTHERS THEN IF SQLCODE != -942 THEN RAISE; END IF; END;
/

-- Task 7 staging table: all text columns so no row is rejected during raw load.
CREATE TABLE stg_supermarket_sales (
    invoice_id        VARCHAR2(50),
    branch            VARCHAR2(50),
    city              VARCHAR2(50),
    customer_type     VARCHAR2(30),
    gender            VARCHAR2(20),
    product_line      VARCHAR2(100),
    unit_price        VARCHAR2(30),
    quantity          VARCHAR2(30),
    tax_5pct          VARCHAR2(30),
    sales             VARCHAR2(30),
    sale_date         VARCHAR2(30),
    sale_time         VARCHAR2(30),
    payment           VARCHAR2(30),
    cogs              VARCHAR2(30),
    gross_margin_pct  VARCHAR2(30),
    gross_income      VARCHAR2(30),
    rating            VARCHAR2(30),
    source_row_num    NUMBER(10),
    load_ts           DATE DEFAULT SYSDATE
) TABLESPACE retail_data;

-- Final tables (constraints named/applied in 02_constraints.sql)
CREATE TABLE city (
    city_id    NUMBER(10) GENERATED ALWAYS AS IDENTITY (START WITH 1 INCREMENT BY 1) NOT NULL,
    city_name  VARCHAR2(50)  NOT NULL
) TABLESPACE retail_data;

CREATE TABLE branch (
    branch_id    NUMBER(10) GENERATED ALWAYS AS IDENTITY (START WITH 1 INCREMENT BY 1) NOT NULL,
    branch_name  VARCHAR2(20)  NOT NULL,
    city_id      NUMBER(10)    NOT NULL
) TABLESPACE retail_data;

CREATE TABLE customer_type (
    customer_type_id    NUMBER(10) GENERATED ALWAYS AS IDENTITY (START WITH 1 INCREMENT BY 1) NOT NULL,
    customer_type_name  VARCHAR2(30) NOT NULL
) TABLESPACE retail_data;

CREATE TABLE payment_method (
    payment_method_id    NUMBER(10) GENERATED ALWAYS AS IDENTITY (START WITH 1 INCREMENT BY 1) NOT NULL,
    payment_method_name  VARCHAR2(30) NOT NULL
) TABLESPACE retail_data;

CREATE TABLE product_line (
    product_line_id    NUMBER(10) GENERATED ALWAYS AS IDENTITY (START WITH 1 INCREMENT BY 1) NOT NULL,
    product_line_name  VARCHAR2(60) NOT NULL
) TABLESPACE retail_data;

CREATE TABLE sale (
    sale_id           VARCHAR2(20)  NOT NULL,
    sale_date         DATE          NOT NULL,
    sale_time         VARCHAR2(8)   NOT NULL, -- stored as HH24:MI:SS (source has time only)
    branch_id         NUMBER(10)    NOT NULL,
    customer_type_id  NUMBER(10)    NOT NULL,
    gender            VARCHAR2(10)  NOT NULL,
    payment_method_id NUMBER(10)    NULL,     -- nullable to demonstrate ON DELETE SET NULL
    rating            NUMBER(3,1)   NOT NULL,
    sale_status       VARCHAR2(12)  DEFAULT 'ACTIVE' NOT NULL,
    created_on        DATE          DEFAULT SYSDATE NOT NULL
) TABLESPACE retail_data;

CREATE TABLE sale_line (
    sale_line_id    NUMBER(10) GENERATED ALWAYS AS IDENTITY (START WITH 1 INCREMENT BY 1) NOT NULL,
    sale_id         VARCHAR2(20)  NOT NULL,
    product_line_id NUMBER(10)    NOT NULL,
    unit_price      NUMBER(10,2)  NOT NULL,
    quantity        NUMBER(10)    NOT NULL,
    tax_amount      NUMBER(12,4)  NOT NULL,
    sales_amount    NUMBER(12,4)  NOT NULL,
    cogs            NUMBER(12,4)  NOT NULL,
    gross_income    NUMBER(12,4)  NOT NULL
) TABLESPACE retail_data;

PROMPT Tables created. Run 02_constraints.sql next.

