-- Name: Blaise Byishimo Ngoga
-- Student ID: 29359
-- Group: I
-- Project: Retail Sales and Profitability Monitoring System
-- PDB name: i_29359_blaise_retail_db
-- Script: tests/04_package_tests.sql

SET SERVEROUTPUT ON;
SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb_name FROM dual;

-- Use an allowed simulated weekend for register/cancel test DML.
BEGIN
  DBMS_OUTPUT.PUT_LINE('PDB_NAME=' || SYS_CONTEXT('USERENV','CON_NAME'));
  FOR r IN (
    SELECT 1
    FROM user_objects
    WHERE object_name = 'PKG_SECURITY_RULES'
      AND object_type = 'PACKAGE'
      AND status = 'VALID'
  ) LOOP
    EXECUTE IMMEDIATE q'[
      BEGIN
        pkg_security_rules.g_base_date := DATE '2026-06-10';
        pkg_security_rules.g_test_date := DATE '2026-07-11';
      END;
    ]';
    EXIT;
  END LOOP;
END;
/

DECLARE
  v_status sale.sale_status%TYPE;
  v_id sale.sale_id%TYPE;
  v_msg VARCHAR2(4000);
  v_line_id sale_line.sale_line_id%TYPE;
BEGIN
  SELECT sale_id INTO v_id FROM sale WHERE ROWNUM=1;
  v_status := pkg_retail_sales.get_sale_status(v_id);
  DBMS_OUTPUT.PUT_LINE('NORMAL get_sale_status='||v_status||' expected=ACTIVE/CANCELLED');

  v_status := pkg_retail_sales.get_sale_status('NO-SALE-999');
  DBMS_OUTPUT.PUT_LINE('INVALID missing status='||NVL(v_status,'NULL')||' expected=NULL');

  pkg_retail_sales.cancel_sale(v_id, v_msg);
  DBMS_OUTPUT.PUT_LINE('NORMAL cancel_sale msg='||v_msg);
  ROLLBACK;

  pkg_retail_sales.register_sale('TST-PKG-001', DATE '2019-03-10','12:00:00','Alex','Member','Female','Cash',
    7.5,'Health and beauty',50,1,2.5,52.5,50,2.5,v_line_id,v_msg);
  DBMS_OUTPUT.PUT_LINE('NORMAL register via package msg='||v_msg);
  ROLLBACK;
END;
/

BEGIN
  FOR r IN (
    SELECT 1
    FROM user_objects
    WHERE object_name = 'PKG_SECURITY_RULES'
      AND object_type = 'PACKAGE'
      AND status = 'VALID'
  ) LOOP
    EXECUTE IMMEDIATE q'[
      BEGIN
        pkg_security_rules.g_test_date := NULL;
        pkg_security_rules.g_base_date := NULL;
      END;
    ]';
    EXIT;
  END LOOP;
END;
/
