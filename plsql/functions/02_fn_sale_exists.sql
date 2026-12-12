-- Name: Blaise Byishimo Ngoga
-- Student ID: 29359
-- Group: I
-- Project: Retail Sales and Profitability Monitoring System
-- PDB name: i_29359_blaise_retail_db
-- Script: plsql/functions/02_fn_sale_exists.sql

CREATE OR REPLACE FUNCTION fn_sale_exists (
    p_sale_id IN sale.sale_id%TYPE
) RETURN BOOLEAN
IS
    v_count NUMBER(1);
BEGIN
    IF p_sale_id IS NULL OR TRIM(p_sale_id) IS NULL THEN
        RETURN FALSE;
    END IF;

    SELECT COUNT(*)
      INTO v_count
      FROM sale
     WHERE sale_id = TRIM(p_sale_id)
       AND ROWNUM = 1;

    RETURN v_count = 1;
EXCEPTION
    WHEN VALUE_ERROR THEN
        RETURN FALSE;
    WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(-20020, 'fn_sale_exists error: ' || SQLERRM);
END fn_sale_exists;
/
