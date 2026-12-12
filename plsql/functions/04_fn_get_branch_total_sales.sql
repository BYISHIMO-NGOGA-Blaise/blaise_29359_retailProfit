-- Name: Blaise Byishimo Ngoga
-- Student ID: 29359
-- Group: I
-- Project: Retail Sales and Profitability Monitoring System
-- PDB name: i_29359_blaise_retail_db
-- Script: plsql/functions/04_fn_get_branch_total_sales.sql

CREATE OR REPLACE FUNCTION fn_get_branch_total_sales (
    p_branch_id IN branch.branch_id%TYPE
) RETURN NUMBER
IS
    v_total NUMBER;
BEGIN
    IF p_branch_id IS NULL THEN
        RETURN 0;
    END IF;

    SELECT NVL(SUM(sl.sales_amount), 0)
      INTO v_total
      FROM sale s
      JOIN sale_line sl ON sl.sale_id = s.sale_id
     WHERE s.branch_id = p_branch_id
       AND s.sale_status = 'ACTIVE';

    RETURN v_total;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RETURN 0;
    WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(-20040, 'fn_get_branch_total_sales error: ' || SQLERRM);
END fn_get_branch_total_sales;
/
