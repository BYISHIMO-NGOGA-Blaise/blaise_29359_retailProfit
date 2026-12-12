-- Name: Blaise Byishimo Ngoga
-- Student ID: 29359
-- Group: I
-- Project: Retail Sales and Profitability Monitoring System
-- PDB name: i_29359_blaise_retail_db
-- Script: plsql/functions/05_fn_is_valid_rating.sql

CREATE OR REPLACE FUNCTION fn_is_valid_rating (
    p_rating IN sale.rating%TYPE
) RETURN BOOLEAN
IS
    k_min_rating CONSTANT sale.rating%TYPE := 0;
    k_max_rating CONSTANT sale.rating%TYPE := 10;
BEGIN
    IF p_rating IS NULL THEN
        RETURN FALSE;
    END IF;
    RETURN p_rating >= k_min_rating AND p_rating <= k_max_rating;
EXCEPTION
    WHEN VALUE_ERROR THEN
        RETURN FALSE;
    WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(-20050, 'fn_is_valid_rating error: ' || SQLERRM);
END fn_is_valid_rating;
/
