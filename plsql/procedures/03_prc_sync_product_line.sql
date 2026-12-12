-- Name: Blaise Byishimo Ngoga
-- Student ID: 29359
-- Group: I
-- Project: Retail Sales and Profitability Monitoring System
-- PDB name: i_29359_blaise_retail_db
-- Script: plsql/procedures/03_prc_sync_product_line.sql

CREATE OR REPLACE PROCEDURE prc_sync_product_line (
    p_product_line_name IN     product_line.product_line_name%TYPE,
    io_product_line_id  IN OUT product_line.product_line_id%TYPE,
    o_message           OUT    VARCHAR2
)
IS
    v_id product_line.product_line_id%TYPE;
BEGIN
    SAVEPOINT sp_sync_product_line;

    IF p_product_line_name IS NULL OR TRIM(p_product_line_name) IS NULL THEN
        RAISE_APPLICATION_ERROR(-20301, 'Product line name is required.');
    END IF;

    BEGIN
        SELECT product_line_id INTO v_id
          FROM product_line
         WHERE UPPER(product_line_name) = UPPER(TRIM(p_product_line_name));
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            INSERT INTO product_line (product_line_name)
            VALUES (TRIM(p_product_line_name))
            RETURNING product_line_id INTO v_id;
    END;

    io_product_line_id := v_id;
    o_message := 'Product line synchronized: ' || TRIM(p_product_line_name) || ' (ID=' || v_id || ')';
EXCEPTION
    WHEN DUP_VAL_ON_INDEX THEN
        SELECT product_line_id INTO io_product_line_id
          FROM product_line
         WHERE UPPER(product_line_name)=UPPER(TRIM(p_product_line_name));
        o_message := 'Product line already existed (race handled): ' || p_product_line_name;
    WHEN OTHERS THEN
        ROLLBACK TO sp_sync_product_line;
        o_message := 'Sync product line failed [' || SQLCODE || ']: ' || SQLERRM;
END prc_sync_product_line;
/
