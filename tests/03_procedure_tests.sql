-- Name: Blaise Byishimo Ngoga
-- Student ID: 29359
-- Group: I
-- Project: Retail Sales and Profitability Monitoring System
-- PDB name: i_29359_blaise_retail_db
-- Script: tests/03_procedure_tests.sql
-- Purpose: Normal/edge/invalid tests for procedures + rollback proof.

SET SERVEROUTPUT ON;
SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb_name FROM dual;
BEGIN
  DBMS_OUTPUT.PUT_LINE('PDB_NAME=' || SYS_CONTEXT('USERENV','CON_NAME'));
END;
/

-- Use a simulated allowed weekend for all transaction-test DML.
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
        pkg_security_rules.g_base_date := DATE '2026-06-10';
        pkg_security_rules.g_test_date := DATE '2026-07-11';
      END;
    ]';
    EXIT;
  END LOOP;
END;
/

PROMPT === PRC_REGISTER_SALE: NORMAL ===
BEGIN
  DBMS_OUTPUT.PUT_LINE('PDB_NAME=' || SYS_CONTEXT('USERENV','CON_NAME'));
END;
/
DECLARE
  v_line_id sale_line.sale_line_id%TYPE;
  v_msg VARCHAR2(4000);
  v_count NUMBER;
BEGIN
  DELETE FROM sale_line WHERE sale_id='TST-P5-001';
  DELETE FROM sale WHERE sale_id='TST-P5-001';
  prc_register_sale('TST-P5-001', DATE '2019-03-10','10:15:00','Alex','Member','Female','Ewallet',
    9.0,'Health and beauty',100,2,10,210,200,10,v_line_id,v_msg);
  DBMS_OUTPUT.PUT_LINE('NORMAL msg='||v_msg||' expected=Sale registered successfully');
  SELECT COUNT(*) INTO v_count FROM sale WHERE sale_id='TST-P5-001';
  DBMS_OUTPUT.PUT_LINE('NORMAL sale_count='||v_count||' expected=1');
  ROLLBACK; -- leave DB unchanged after test
END;
/

PROMPT === PRC_REGISTER_SALE: EDGE (boundary rating 0, min valid amounts) ===
DECLARE
  v_line_id sale_line.sale_line_id%TYPE;
  v_msg VARCHAR2(4000);
BEGIN
  DELETE FROM sale_line WHERE sale_id='TST-P5-EDGE';
  DELETE FROM sale WHERE sale_id='TST-P5-EDGE';
  prc_register_sale('TST-P5-EDGE', DATE '2019-03-10','00:00:00','Alex','Normal','Male','Cash',
    0,'Health and beauty',0.01,1,0.0005,0.0105,0.01,0.0005,v_line_id,v_msg);
  DBMS_OUTPUT.PUT_LINE('EDGE msg='||v_msg||' expected=Sale registered successfully');
  ROLLBACK;
END;
/

PROMPT === PRC_REGISTER_SALE: INVALID (duplicate invoice) ===
DECLARE
  v_line_id sale_line.sale_line_id%TYPE;
  v_msg VARCHAR2(4000);
  v_existing sale.sale_id%TYPE;
BEGIN
  SELECT sale_id INTO v_existing FROM sale WHERE ROWNUM=1;
  prc_register_sale(v_existing, DATE '2019-03-10','10:15:00','Alex','Member','Female','Ewallet',
    9.0,'Health and beauty',100,2,10,210,200,10,v_line_id,v_msg);
  DBMS_OUTPUT.PUT_LINE('INVALID duplicate msg='||v_msg||' expected=Invoice already exists');
END;
/

PROMPT === PRC_REGISTER_SALE: INVALID (bad rating/negative qty) ===
DECLARE
  v_line_id sale_line.sale_line_id%TYPE;
  v_msg VARCHAR2(4000);
BEGIN
  prc_register_sale('TST-P5-BAD1', DATE '2019-03-10','10:15:00','Alex','Member','Female','Ewallet',
    11,'Health and beauty',100,2,10,210,200,10,v_line_id,v_msg);
  DBMS_OUTPUT.PUT_LINE('INVALID rating msg='||v_msg||' expected=Rating must be between 0 and 10');
  prc_register_sale('TST-P5-BAD2', DATE '2019-03-10','10:15:00','Alex','Member','Female','Ewallet',
    9,'Health and beauty',100,0,10,210,200,10,v_line_id,v_msg);
  DBMS_OUTPUT.PUT_LINE('INVALID qty msg='||v_msg||' expected=Unit price and quantity must be greater than zero');
END;
/

PROMPT === PRC_REGISTER_SALE: TRANSACTION ROLLBACK PROOF (fails mid-way duplicate) ===
DECLARE
  v_line_id sale_line.sale_line_id%TYPE;
  v_msg VARCHAR2(4000);
  v_before NUMBER; v_after NUMBER;
BEGIN
  SELECT COUNT(*) INTO v_before FROM sale;
  prc_register_sale('TST-P5-RB', DATE '2019-03-10','10:15:00','Alex','Member','Female','Ewallet',
    9.0,'Health and beauty',100,2,10,210,200,10,v_line_id,v_msg);
  -- force second call same ID to fail
  prc_register_sale('TST-P5-RB', DATE '2019-03-10','10:15:00','Alex','Member','Female','Ewallet',
    9.0,'Health and beauty',100,2,10,210,200,10,v_line_id,v_msg);
  DBMS_OUTPUT.PUT_LINE('Second call msg='||v_msg);
  SELECT COUNT(*) INTO v_after FROM sale;
  DBMS_OUTPUT.PUT_LINE('Rollback proof before='||v_before||' after(before final rollback)='||v_after||' (TST row may exist from first success until rollback)');
  ROLLBACK;
  SELECT COUNT(*) INTO v_after FROM sale;
  DBMS_OUTPUT.PUT_LINE('After ROLLBACK count='||v_after||' expected='||v_before);
END;
/

PROMPT === PRC_UPDATE_SALE_STATUS ===
BEGIN
  DBMS_OUTPUT.PUT_LINE('PDB_NAME=' || SYS_CONTEXT('USERENV','CON_NAME'));
END;
/
DECLARE
  v_old sale.sale_status%TYPE;
  v_msg VARCHAR2(4000);
  v_id sale.sale_id%TYPE;
BEGIN
  SELECT sale_id INTO v_id FROM sale WHERE ROWNUM=1;
  prc_update_sale_status(v_id,'CANCELLED',v_old,v_msg);
  DBMS_OUTPUT.PUT_LINE('NORMAL cancel msg='||v_msg);
  prc_update_sale_status(v_id,'ACTIVE',v_old,v_msg);
  DBMS_OUTPUT.PUT_LINE('NORMAL reactivate msg='||v_msg);
  ROLLBACK;
  prc_update_sale_status('NO-SALE-999','CANCELLED',v_old,v_msg);
  DBMS_OUTPUT.PUT_LINE('INVALID missing msg='||v_msg||' expected=Sale not found');
  prc_update_sale_status(v_id,'BROKEN',v_old,v_msg);
  DBMS_OUTPUT.PUT_LINE('INVALID status msg='||v_msg||' expected=Invalid status');
END;
/

PROMPT === PRC_SYNC_PRODUCT_LINE ===
BEGIN
  DBMS_OUTPUT.PUT_LINE('PDB_NAME=' || SYS_CONTEXT('USERENV','CON_NAME'));
END;
/
DECLARE
  v_id product_line.product_line_id%TYPE := NULL;
  v_msg VARCHAR2(4000);
BEGIN
  prc_sync_product_line('Health and beauty', v_id, v_msg);
  DBMS_OUTPUT.PUT_LINE('NORMAL existing msg='||v_msg);
  v_id := NULL;
  prc_sync_product_line('Test New Line', v_id, v_msg);
  DBMS_OUTPUT.PUT_LINE('EDGE new msg='||v_msg||' id='||v_id);
  ROLLBACK;
  prc_sync_product_line('', v_id, v_msg);
  DBMS_OUTPUT.PUT_LINE('INVALID blank msg='||v_msg);
EXCEPTION WHEN OTHERS THEN
  DBMS_OUTPUT.PUT_LINE('INVALID blank actual='||SQLERRM);
  ROLLBACK;
END;
/

PROMPT === PRC_BULK_CHECK_SALES ===
BEGIN
  DBMS_OUTPUT.PUT_LINE('PDB_NAME=' || SYS_CONTEXT('USERENV','CON_NAME'));
END;
/
DECLARE
  v_checked PLS_INTEGER; v_flagged PLS_INTEGER; v_msg VARCHAR2(4000);
BEGIN
  prc_bulk_check_sales(100, v_checked, v_flagged, v_msg);
  DBMS_OUTPUT.PUT_LINE('NORMAL msg='||v_msg||' expected=Bulk check complete');
  ROLLBACK; -- remove test log rows
END;
/

PROMPT === Restore real restriction-date behavior ===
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
