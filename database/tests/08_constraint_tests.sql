-- Name: Blaise Byishimo Ngoga
-- Student ID: 29359
-- Group: I
-- Project: Retail Sales and Profitability Monitoring System
-- PDB name: i_29359_blaise_retail_db
-- Script: database/tests/08_constraint_tests.sql
-- Purpose: Prove each constraint type rejects one bad row (Task 3).
-- Connect to PDB i_29359_blaise_retail_db before running.

ALTER SESSION SET CURRENT_SCHEMA = blaise_admin;
SET SERVEROUTPUT ON;

SAVEPOINT before_constraint_tests;

PROMPT === PK violation (duplicate sale_id) ===
BEGIN
  INSERT INTO sale (sale_id,sale_date,sale_time,branch_id,customer_type_id,gender,payment_method_id,rating,sale_status)
  SELECT sale_id, sale_date, sale_time, branch_id, customer_type_id, gender, payment_method_id, rating, sale_status
  FROM sale WHERE ROWNUM=1;
EXCEPTION WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('Expected PK error: '||SQLERRM); END;
/

PROMPT === FK violation (missing parent) ===
BEGIN
  INSERT INTO sale (sale_id,sale_date,sale_time,branch_id,customer_type_id,gender,payment_method_id,rating,sale_status)
  VALUES ('FK-TEST-001', DATE '2019-01-01','10:00:00',9999,1,'Female',1,8.0,'ACTIVE');
EXCEPTION WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('Expected FK error: '||SQLERRM); END;
/

PROMPT === UNIQUE violation (duplicate city_name) ===
BEGIN
  INSERT INTO city (city_name) VALUES ('Yangon');
EXCEPTION WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('Expected UNIQUE error: '||SQLERRM); END;
/

PROMPT === CHECK violation (negative/zero unit price) ===
DECLARE v_sale_id VARCHAR2(20); v_pl_id NUMBER;
BEGIN
  SELECT sale_id INTO v_sale_id FROM sale WHERE ROWNUM=1;
  SELECT product_line_id INTO v_pl_id FROM product_line WHERE product_line_id NOT IN (SELECT product_line_id FROM sale_line WHERE sale_id=v_sale_id) AND ROWNUM=1;
  INSERT INTO sale_line (sale_id,product_line_id,unit_price,quantity,tax_amount,sales_amount,cogs,gross_income)
  VALUES (v_sale_id, v_pl_id, -1, 1, 0, 0, 0, 0);
EXCEPTION WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('Expected CHECK error: '||SQLERRM); END;
/

PROMPT === CHECK violation (invalid gender) ===
BEGIN
  INSERT INTO sale (sale_id,sale_date,sale_time,branch_id,customer_type_id,gender,payment_method_id,rating,sale_status)
  VALUES ('CK-TEST-001', DATE '2019-01-01','10:00:00',1,1,'Unknown',1,8.0,'ACTIVE');
EXCEPTION WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('Expected CHECK error: '||SQLERRM); END;
/

PROMPT === NOT NULL violation ===
BEGIN
  INSERT INTO sale (sale_id,sale_date,sale_time,branch_id,customer_type_id,gender,payment_method_id,rating,sale_status)
  VALUES (NULL, DATE '2019-01-01','10:00:00',1,1,'Female',1,8.0,'ACTIVE');
EXCEPTION WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('Expected NOT NULL error: '||SQLERRM); END;
/

PROMPT === DEFAULT proof (sale_status/created_on defaulted) ===
DELETE FROM sale_line WHERE sale_id='DEFAULT-001';
DELETE FROM sale WHERE sale_id='DEFAULT-001';
INSERT INTO sale (sale_id,sale_date,sale_time,branch_id,customer_type_id,gender,payment_method_id,rating)
SELECT 'DEFAULT-001', DATE '2019-01-01','10:00:00', MIN(branch_id), MIN(customer_type_id), 'Female', MIN(payment_method_id), 8.0
FROM branch, customer_type, payment_method;
SELECT sale_id, sale_status, created_on FROM sale WHERE sale_id='DEFAULT-001';

ROLLBACK TO before_constraint_tests;

PROMPT === Constraint status (all ENABLED/VALIDATED) ===
SELECT owner, constraint_name, constraint_type, table_name, status, validated, delete_rule
FROM user_constraints
WHERE table_name IN ('CITY','BRANCH','CUSTOMER_TYPE','PAYMENT_METHOD','PRODUCT_LINE','SALE','SALE_LINE')
ORDER BY table_name, constraint_type, constraint_name;
