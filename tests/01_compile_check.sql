-- Name: Blaise Byishimo Ngoga
-- Student ID: 29359
-- Group: I
-- Project: Retail Sales and Profitability Monitoring System
-- PDB name: i_29359_blaise_retail_db
-- Script: tests/01_compile_check.sql
-- Purpose: Prove all Phase V objects compiled.

SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb_name FROM dual;

SELECT object_name, object_type, status
FROM user_objects
WHERE object_name IN (
  'FN_GET_BRANCH_ID','FN_SALE_EXISTS','FN_CALC_GROSS_INCOME','FN_GET_BRANCH_TOTAL_SALES','FN_IS_VALID_RATING',
  'PRC_REGISTER_SALE','PRC_UPDATE_SALE_STATUS','PRC_SYNC_PRODUCT_LINE','PRC_BULK_CHECK_SALES','PKG_RETAIL_SALES'
)
ORDER BY object_type, object_name;

SELECT name, type, sequence, line, position, text
FROM user_errors
WHERE name IN (
  'FN_GET_BRANCH_ID','FN_SALE_EXISTS','FN_CALC_GROSS_INCOME','FN_GET_BRANCH_TOTAL_SALES','FN_IS_VALID_RATING',
  'PRC_REGISTER_SALE','PRC_UPDATE_SALE_STATUS','PRC_SYNC_PRODUCT_LINE','PRC_BULK_CHECK_SALES','PKG_RETAIL_SALES'
)
ORDER BY name, sequence;
