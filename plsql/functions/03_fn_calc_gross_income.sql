-- Name: Blaise Byishimo Ngoga
-- Student ID: 29359
-- Group: I
-- Project: Retail Sales and Profitability Monitoring System
-- PDB name: i_29359_blaise_retail_db
-- Script: plsql/functions/03_fn_calc_gross_income.sql

CREATE OR REPLACE FUNCTION fn_calc_gross_income (
    p_unit_price IN sale_line.unit_price%TYPE,
    p_quantity   IN sale_line.quantity%TYPE
) RETURN sale_line.gross_income%TYPE
IS
    k_tax_rate CONSTANT NUMBER(5,4) := 0.05; -- 5% source tax rate
    v_gross_income sale_line.gross_income%TYPE;
BEGIN
    IF p_unit_price IS NULL OR p_quantity IS NULL THEN
        RAISE_APPLICATION_ERROR(-20030, 'Unit price and quantity are required.');
    END IF;
    IF p_unit_price <= 0 OR p_quantity <= 0 THEN
        RAISE_APPLICATION_ERROR(-20031, 'Unit price and quantity must be greater than zero.');
    END IF;

    v_gross_income := ROUND((p_unit_price * p_quantity) * k_tax_rate, 4);
    RETURN v_gross_income;
EXCEPTION
    WHEN ZERO_DIVIDE THEN
        RAISE_APPLICATION_ERROR(-20032, 'Calculation error: division by zero.');
    WHEN VALUE_ERROR THEN
        RAISE_APPLICATION_ERROR(-20033, 'Calculation error: invalid numeric value.');
    WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(-20034, 'fn_calc_gross_income error: ' || SQLERRM);
END fn_calc_gross_income;
/
