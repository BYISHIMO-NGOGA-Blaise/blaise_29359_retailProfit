-- Name: Blaise Byishimo Ngoga
-- Student ID: 29359
-- Group: I
-- Project: Retail Sales and Profitability Monitoring System
-- PDB name: i_29359_blaise_retail_db
-- Script: plsql/functions/01_fn_get_branch_id.sql

CREATE OR REPLACE FUNCTION fn_get_branch_id (
    p_branch_name IN branch.branch_name%TYPE
) RETURN branch.branch_id%TYPE
IS
    v_branch_id branch.branch_id%TYPE;
BEGIN
    SELECT branch_id
      INTO v_branch_id
      FROM branch
     WHERE UPPER(branch_name) = UPPER(TRIM(p_branch_name));

    RETURN v_branch_id;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RETURN NULL;
    WHEN TOO_MANY_ROWS THEN
        RAISE_APPLICATION_ERROR(-20010, 'More than one branch matches: ' || p_branch_name);
    WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(-20011, 'fn_get_branch_id error: ' || SQLERRM);
END fn_get_branch_id;
/
