-- Name: Blaise Byishimo Ngoga
-- Student ID: 29359
-- Group: I
-- Project: Retail Sales and Profitability Monitoring System
-- PDB name: i_29359_blaise_retail_db
-- Script: tests/05_phase6_trigger_tests.sql
-- Uses pkg_security_rules.g_test_date to simulate weekday/weekend/holiday on any real day.

SET SERVEROUTPUT ON;
SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb_name FROM dual;
BEGIN
  DBMS_OUTPUT.PUT_LINE('PDB_NAME=' || SYS_CONTEXT('USERENV','CON_NAME'));
END;
/

PROMPT === Preflight: Phase IV data, July holiday, and enabled triggers ===
DECLARE
  v_count PLS_INTEGER;
BEGIN
  SELECT COUNT(*) INTO v_count FROM branch;
  IF v_count = 0 THEN
    RAISE_APPLICATION_ERROR(-20801, 'Phase IV branch data is missing; load the Phase IV data first.');
  END IF;

  SELECT COUNT(*) INTO v_count FROM customer_type;
  IF v_count = 0 THEN
    RAISE_APPLICATION_ERROR(-20802, 'Phase IV customer type data is missing; load the Phase IV data first.');
  END IF;

  SELECT COUNT(*) INTO v_count FROM sale;
  IF v_count = 0 THEN
    RAISE_APPLICATION_ERROR(-20808, 'Phase IV sales data is missing; load the Phase IV data before testing UPDATE and DELETE triggers.');
  END IF;

  SELECT COUNT(*) INTO v_count FROM holidays WHERE holiday_date = DATE '2026-07-04';
  IF v_count = 0 THEN
    RAISE_APPLICATION_ERROR(-20803, 'Holiday setup is missing July 4, 2026; run plsql/triggers/01_create_holidays_audit.sql.');
  END IF;

  SELECT COUNT(*) INTO v_count
  FROM user_triggers
  WHERE trigger_name IN (
    'TRG_RESTRICT_BRANCH', 'TRG_AUDIT_BRANCH',
    'TRG_RESTRICT_PRODUCT_LINE', 'TRG_AUDIT_PRODUCT_LINE',
    'TRG_RESTRICT_CITY', 'TRG_AUDIT_CITY',
    'TRG_RESTRICT_CUSTOMER_TYPE', 'TRG_AUDIT_CUSTOMER_TYPE',
    'TRG_RESTRICT_PAYMENT_METHOD', 'TRG_AUDIT_PAYMENT_METHOD',
    'TRG_SALE_RESTRICT_AUDIT', 'TRG_SALE_LINE_RESTRICT_AUDIT'
  )
    AND status = 'ENABLED';
  IF v_count != 12 THEN
    RAISE_APPLICATION_ERROR(-20804, 'Expected twelve enabled Phase VI triggers; compile/enable scripts 04_simple_triggers.sql through 06_compound_trigger_sale_line.sql.');
  END IF;
END;
/

PROMPT === Baseline audit count ===
SELECT COUNT(*) AS audit_rows_before FROM audit_log;

PROMPT === 1) WEEKDAY DENIED (Monday) ===
BEGIN
  DBMS_OUTPUT.PUT_LINE('PDB_NAME=' || SYS_CONTEXT('USERENV','CON_NAME'));
  pkg_security_rules.g_base_date := DATE '2026-06-10';
  pkg_security_rules.g_test_date := DATE '2026-07-06'; -- Monday
  IF fn_is_restricted_day() != 'WEEKDAY' THEN
    RAISE_APPLICATION_ERROR(-20805, 'Expected WEEKDAY restriction for July 6, 2026.');
  END IF;
  DBMS_OUTPUT.PUT_LINE('Test date='||TO_CHAR(pkg_security_rules.g_test_date,'DY DD-MON-YYYY')||' rule='||fn_is_restricted_day());
END;
/
BEGIN
  INSERT INTO sale (sale_id,sale_date,sale_time,branch_id,customer_type_id,gender,payment_method_id,rating,sale_status)
  SELECT 'PH6-WD', DATE '2019-01-01','10:00:00',MIN(branch_id),MIN(customer_type_id),'Female',MIN(payment_method_id),8,'ACTIVE'
  FROM branch,customer_type,payment_method;
  DBMS_OUTPUT.PUT_LINE('UNEXPECTED: weekday insert allowed');
  ROLLBACK;
EXCEPTION WHEN OTHERS THEN
  IF SQLCODE = -20610 THEN
    DBMS_OUTPUT.PUT_LINE('EXPECTED DENIED INSERT: '||SQLERRM);
  ELSE
    RAISE;
  END IF;
END;
/
BEGIN
  UPDATE sale SET rating = 9 WHERE sale_id = (SELECT MIN(sale_id) FROM sale);
  DBMS_OUTPUT.PUT_LINE('UNEXPECTED: weekday update allowed');
  ROLLBACK;
EXCEPTION WHEN OTHERS THEN
  IF SQLCODE = -20610 THEN
    DBMS_OUTPUT.PUT_LINE('EXPECTED DENIED UPDATE: '||SQLERRM);
  ELSE
    RAISE;
  END IF;
END;
/
BEGIN
  DELETE FROM sale WHERE sale_id = (SELECT MIN(sale_id) FROM sale);
  DBMS_OUTPUT.PUT_LINE('UNEXPECTED: weekday delete allowed');
  ROLLBACK;
EXCEPTION WHEN OTHERS THEN
  IF SQLCODE = -20610 THEN
    DBMS_OUTPUT.PUT_LINE('EXPECTED DENIED DELETE: '||SQLERRM);
  ELSE
    RAISE;
  END IF;
END;
/

PROMPT === 2) WEEKEND ALLOWED (Saturday) ===
BEGIN
  DBMS_OUTPUT.PUT_LINE('PDB_NAME=' || SYS_CONTEXT('USERENV','CON_NAME'));
  pkg_security_rules.g_base_date := DATE '2026-06-10';
  pkg_security_rules.g_test_date := DATE '2026-07-11'; -- Saturday
  IF fn_is_restricted_day() != 'ALLOWED' THEN
    RAISE_APPLICATION_ERROR(-20806, 'Expected ALLOWED result for Saturday July 11, 2026.');
  END IF;
  DBMS_OUTPUT.PUT_LINE('Test date='||TO_CHAR(pkg_security_rules.g_test_date,'DY DD-MON-YYYY')||' rule='||fn_is_restricted_day());
END;
/
BEGIN
  DELETE FROM sale_line WHERE sale_id='PH6-WE';
  DELETE FROM sale WHERE sale_id='PH6-WE';
  INSERT INTO sale (sale_id,sale_date,sale_time,branch_id,customer_type_id,gender,payment_method_id,rating,sale_status)
  SELECT 'PH6-WE', DATE '2019-01-01','10:00:00',MIN(branch_id),MIN(customer_type_id),'Female',MIN(payment_method_id),8,'ACTIVE'
  FROM branch,customer_type,payment_method;
  DBMS_OUTPUT.PUT_LINE('EXPECTED ALLOWED: weekend insert succeeded');
  ROLLBACK;
EXCEPTION WHEN OTHERS THEN
  DBMS_OUTPUT.PUT_LINE('UNEXPECTED: '||SQLERRM);
  ROLLBACK;
END;
/

PROMPT === 3) UPCOMING-MONTH HOLIDAY DENIED (Saturday holiday) ===
BEGIN
  DBMS_OUTPUT.PUT_LINE('PDB_NAME=' || SYS_CONTEXT('USERENV','CON_NAME'));
  pkg_security_rules.g_base_date := DATE '2026-06-10'; -- upcoming month = July 2026
  pkg_security_rules.g_test_date := DATE '2026-07-04'; -- holiday in upcoming month
  IF fn_is_restricted_day() != 'HOLIDAY' THEN
    RAISE_APPLICATION_ERROR(-20807, 'Expected HOLIDAY restriction for July 4, 2026.');
  END IF;
  DBMS_OUTPUT.PUT_LINE('Test date='||TO_CHAR(pkg_security_rules.g_test_date,'DY DD-MON-YYYY')||' rule='||fn_is_restricted_day());
END;
/
BEGIN
  INSERT INTO sale (sale_id,sale_date,sale_time,branch_id,customer_type_id,gender,payment_method_id,rating,sale_status)
  SELECT 'PH6-HD', DATE '2019-01-01','10:00:00',MIN(branch_id),MIN(customer_type_id),'Female',MIN(payment_method_id),8,'ACTIVE'
  FROM branch,customer_type,payment_method;
  DBMS_OUTPUT.PUT_LINE('UNEXPECTED: holiday insert allowed');
  ROLLBACK;
EXCEPTION WHEN OTHERS THEN
  IF SQLCODE = -20610 THEN
    DBMS_OUTPUT.PUT_LINE('EXPECTED DENIED HOLIDAY: '||SQLERRM);
  ELSE
    RAISE;
  END IF;
END;
/

PROMPT === Reset test date ===
BEGIN
  pkg_security_rules.g_test_date := NULL;
  pkg_security_rules.g_base_date := NULL;
END;
/

PROMPT === Audit log evidence ===
SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb_name,
       audit_id, db_user, table_name, operation, result_status, SUBSTR(reason,1,90) AS reason
FROM audit_log
ORDER BY audit_id DESC FETCH FIRST 20 ROWS ONLY;
