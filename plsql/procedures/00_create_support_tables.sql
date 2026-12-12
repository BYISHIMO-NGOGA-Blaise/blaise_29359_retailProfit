-- Name: Blaise Byishimo Ngoga
-- Student ID: 29359
-- Group: I
-- Project: Retail Sales and Profitability Monitoring System
-- PDB name: i_29359_blaise_retail_db
-- Script: plsql/procedures/00_create_support_tables.sql
-- Purpose: Support table for bulk validation logging (Phase V).

BEGIN
  EXECUTE IMMEDIATE 'DROP TABLE sale_check_log PURGE';
EXCEPTION WHEN OTHERS THEN
  IF SQLCODE != -942 THEN RAISE; END IF;
END;
/

CREATE TABLE sale_check_log (
    check_id      NUMBER(10) GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    sale_id       VARCHAR2(20),
    sale_line_id  NUMBER(10),
    issue_type    VARCHAR2(50),
    expected_value NUMBER(12,4),
    actual_value   NUMBER(12,4),
    checked_on    DATE DEFAULT SYSDATE,
    checked_by    VARCHAR2(100) DEFAULT USER
);
