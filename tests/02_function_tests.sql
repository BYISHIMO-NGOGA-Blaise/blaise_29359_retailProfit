-- Name: Blaise Byishimo Ngoga
-- Student ID: 29359
-- Group: I
-- Project: Retail Sales and Profitability Monitoring System
-- PDB name: i_29359_blaise_retail_db
-- Script: tests/02_function_tests.sql
-- Purpose: Normal, edge, and invalid tests for functions.

SET SERVEROUTPUT ON;
SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb_name FROM dual;

PROMPT === fn_get_branch_id ===
-- Normal
SELECT 'NORMAL' AS case, 'Alex' AS input, fn_get_branch_id('Alex') AS actual, 'non-null branch_id' AS expected FROM dual;
-- Edge (case/space)
SELECT 'EDGE' AS case, '  alex  ' AS input, fn_get_branch_id('  alex  ') AS actual, 'same branch_id' AS expected FROM dual;
-- Invalid
SELECT 'INVALID' AS case, 'NoSuchBranch' AS input, fn_get_branch_id('NoSuchBranch') AS actual, 'NULL' AS expected FROM dual;

PROMPT === fn_sale_exists ===
DECLARE
  v_existing sale.sale_id%TYPE;
BEGIN
  SELECT sale_id INTO v_existing FROM sale WHERE ROWNUM=1;
  DBMS_OUTPUT.PUT_LINE('NORMAL existing='||v_existing||' actual='||CASE WHEN fn_sale_exists(v_existing) THEN 'TRUE' ELSE 'FALSE' END||' expected=TRUE');
  DBMS_OUTPUT.PUT_LINE('EDGE null actual='||CASE WHEN fn_sale_exists(NULL) THEN 'TRUE' ELSE 'FALSE' END||' expected=FALSE');
  DBMS_OUTPUT.PUT_LINE('INVALID missing actual='||CASE WHEN fn_sale_exists('NO-SALE-999') THEN 'TRUE' ELSE 'FALSE' END||' expected=FALSE');
END;
/

PROMPT === fn_calc_gross_income ===
-- Normal
SELECT 'NORMAL' AS case, fn_calc_gross_income(100,2) AS actual, 10 AS expected FROM dual;
-- Edge
SELECT 'EDGE' AS case, fn_calc_gross_income(0.01,1) AS actual, 0.0005 AS expected FROM dual;
-- Invalid (should raise)
BEGIN
  DBMS_OUTPUT.PUT_LINE('INVALID result='||fn_calc_gross_income(-1,2));
EXCEPTION WHEN OTHERS THEN
  DBMS_OUTPUT.PUT_LINE('INVALID expected error actual='||SQLERRM);
END;
/

PROMPT === fn_get_branch_total_sales ===
DECLARE v_branch_id branch.branch_id%TYPE;
BEGIN
  SELECT branch_id INTO v_branch_id FROM branch WHERE ROWNUM=1;
  DBMS_OUTPUT.PUT_LINE('NORMAL branch_id='||v_branch_id||' total='||fn_get_branch_total_sales(v_branch_id)||' expected=>0');
  DBMS_OUTPUT.PUT_LINE('EDGE NULL total='||fn_get_branch_total_sales(NULL)||' expected=0');
  DBMS_OUTPUT.PUT_LINE('INVALID 99999 total='||fn_get_branch_total_sales(99999)||' expected=0');
END;
/

PROMPT === fn_is_valid_rating ===
BEGIN
  DBMS_OUTPUT.PUT_LINE('NORMAL 8.5 actual='||CASE WHEN fn_is_valid_rating(8.5) THEN 'TRUE' ELSE 'FALSE' END||' expected=TRUE');
  DBMS_OUTPUT.PUT_LINE('EDGE 0 actual='||CASE WHEN fn_is_valid_rating(0) THEN 'TRUE' ELSE 'FALSE' END||' expected=TRUE');
  DBMS_OUTPUT.PUT_LINE('EDGE 10 actual='||CASE WHEN fn_is_valid_rating(10) THEN 'TRUE' ELSE 'FALSE' END||' expected=TRUE');
  DBMS_OUTPUT.PUT_LINE('INVALID 10.1 actual='||CASE WHEN fn_is_valid_rating(10.1) THEN 'TRUE' ELSE 'FALSE' END||' expected=FALSE');
  DBMS_OUTPUT.PUT_LINE('INVALID NULL actual='||CASE WHEN fn_is_valid_rating(NULL) THEN 'TRUE' ELSE 'FALSE' END||' expected=FALSE');
END;
/
