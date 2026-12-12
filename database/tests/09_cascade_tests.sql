-- Name: Blaise Byishimo Ngoga
-- Student ID: 29359
-- Group: I
-- Project: Retail Sales and Profitability Monitoring System
-- PDB name: i_29359_blaise_retail_db
-- Script: database/tests/09_cascade_tests.sql
-- Purpose: Demonstrate ON DELETE CASCADE, ON DELETE SET NULL, and NO ACTION (Task 4).

-- Connect to PDB i_29359_blaise_retail_db before running (SYSDBA: ALTER SESSION SET CONTAINER = i_29359_blaise_retail_db;).
ALTER SESSION SET CURRENT_SCHEMA = blaise_admin;

SAVEPOINT before_cascade_tests;

PROMPT === Setup test rows ===
INSERT INTO payment_method (payment_method_name) VALUES ('__TEST_PAY__');
DECLARE v_pay_id NUMBER; v_branch_id NUMBER; v_ct_id NUMBER; v_pl_id NUMBER;
BEGIN
  SELECT payment_method_id INTO v_pay_id FROM payment_method WHERE payment_method_name='__TEST_PAY__';
  SELECT MIN(branch_id) INTO v_branch_id FROM branch;
  SELECT MIN(customer_type_id) INTO v_ct_id FROM customer_type;
  SELECT MIN(product_line_id) INTO v_pl_id FROM product_line;

  INSERT INTO sale (sale_id,sale_date,sale_time,branch_id,customer_type_id,gender,payment_method_id,rating,sale_status)
  VALUES ('CASCADE-001', DATE '2019-01-01','11:00:00',v_branch_id,v_ct_id,'Male',v_pay_id,7.5,'ACTIVE');

  INSERT INTO sale_line (sale_id,product_line_id,unit_price,quantity,tax_amount,sales_amount,cogs,gross_income)
  VALUES ('CASCADE-001', v_pl_id, 10.00, 2, 1.00, 21.00, 20.00, 1.00);
END;
/

PROMPT === Before delete: sale and sale_line exist ===
SELECT sale_id, payment_method_id FROM sale WHERE sale_id='CASCADE-001';
SELECT sale_line_id, sale_id FROM sale_line WHERE sale_id='CASCADE-001';

PROMPT === ON DELETE CASCADE: delete SALE parent -> child SALE_LINE auto-deleted ===
DELETE FROM sale WHERE sale_id='CASCADE-001';
SELECT COUNT(*) AS sale_line_rows_after_cascade FROM sale_line WHERE sale_id='CASCADE-001'; -- expect 0

PROMPT === ON DELETE SET NULL: delete PAYMENT_METHOD parent -> SALE.payment_method_id becomes NULL ===
INSERT INTO sale (sale_id,sale_date,sale_time,branch_id,customer_type_id,gender,payment_method_id,rating,sale_status)
SELECT 'SETNULL-001', DATE '2019-01-01','11:10:00', MIN(branch_id), MIN(customer_type_id), 'Female',
       (SELECT payment_method_id FROM payment_method WHERE payment_method_name='__TEST_PAY__'), 6.0, 'ACTIVE'
FROM branch;
SELECT sale_id, payment_method_id FROM sale WHERE sale_id='SETNULL-001'; -- shows value
DELETE FROM payment_method WHERE payment_method_name='__TEST_PAY__';
SELECT sale_id, payment_method_id AS payment_method_id_after_set_null FROM sale WHERE sale_id='SETNULL-001'; -- expect NULL

PROMPT === NO ACTION: delete parent BRANCH referenced by SALE -> rejected ===
DECLARE
  v_branch_id NUMBER;
BEGIN
  SELECT branch_id INTO v_branch_id
  FROM sale
  WHERE sale_id='SETNULL-001';

  BEGIN
    DELETE FROM branch WHERE branch_id=v_branch_id;
  EXCEPTION
    WHEN OTHERS THEN
      IF SQLCODE = -2292 THEN
        DBMS_OUTPUT.PUT_LINE('Expected NO ACTION error: '||SQLERRM);
      ELSE
        RAISE;
      END IF;
  END;
END;
/

ROLLBACK TO before_cascade_tests;

PROMPT === Key update handling in Oracle (ON UPDATE CASCADE not supported) ===
-- Oracle does not support ON UPDATE CASCADE. For a surrogate key (e.g., city_id identity),
-- do not update the PK; reference it. For a natural/business key that must change (e.g., sale_id correction),
-- use a controlled transaction: insert corrected parent row, update child FK(s) to new value, then delete old parent;
-- or use a deferred constraint if designed for it. In this project sale_id is preserved from source and surrogate keys are immutable.

