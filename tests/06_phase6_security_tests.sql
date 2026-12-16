-- Name: Blaise Byishimo Ngoga
-- Student ID: 29359
-- Group: I
-- Project: Retail Sales and Profitability Monitoring System
-- PDB name: i_29359_blaise_retail_db
-- Script: tests/06_phase6_security_tests.sql
-- Run as BLAISE_ADMIN; run the privilege check separately as RETAIL_AUDITOR.

SET SERVEROUTPUT ON;
SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb_name FROM dual;
BEGIN
  DBMS_OUTPUT.PUT_LINE('PDB_NAME=' || SYS_CONTEXT('USERENV','CON_NAME'));
END;
/

PROMPT === SQL injection string is treated as a literal branch name ===
DECLARE
  v_total NUMBER;
  v_message VARCHAR2(4000);
BEGIN
  prc_safe_sales_lookup(q'[Alex' OR '1'='1]', v_total, v_message);
  DBMS_OUTPUT.PUT_LINE(v_message);
  DBMS_OUTPUT.PUT_LINE('Injection input total=' || v_total || ' expected=0');
  IF NVL(v_total, -1) != 0 THEN
    RAISE_APPLICATION_ERROR(-20820, 'The bound injection test returned an unexpected total.');
  END IF;
END;
/

PROMPT === Access control ===
SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb_name, role, privilege
FROM role_sys_privs
WHERE role IN ('RETAIL_APP_ROLE', 'RETAIL_BI_ROLE')
ORDER BY privilege;

SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb_name, grantee, table_name, privilege
FROM user_tab_privs_made
WHERE grantee IN ('RETAIL_APP_ROLE', 'RETAIL_BI_ROLE')
ORDER BY table_name, privilege;

-- Connect separately as RETAIL_AUDITOR (created locally with a private password)
-- and run this block to capture the PDB and expected privilege error together:
-- SET SERVEROUTPUT ON;
-- DECLARE
--   v_count NUMBER;
-- BEGIN
--   DBMS_OUTPUT.PUT_LINE('PDB_NAME=' || SYS_CONTEXT('USERENV','CON_NAME'));
--   BEGIN
--     EXECUTE IMMEDIATE 'SELECT COUNT(*) FROM blaise_admin.sale' INTO v_count;
--     DBMS_OUTPUT.PUT_LINE('UNEXPECTED: RETAIL_AUDITOR can read SALE');
--   EXCEPTION WHEN OTHERS THEN
--     DBMS_OUTPUT.PUT_LINE('EXPECTED ACCESS DENIED: ' || SQLERRM);
--   END;
-- END;
-- /
