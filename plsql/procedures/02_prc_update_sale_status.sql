-- Name: Blaise Byishimo Ngoga
-- Student ID: 29359
-- Group: I
-- Project: Retail Sales and Profitability Monitoring System
-- PDB name: i_29359_blaise_retail_db
-- Script: plsql/procedures/02_prc_update_sale_status.sql

CREATE OR REPLACE PROCEDURE prc_update_sale_status (
    p_sale_id     IN  sale.sale_id%TYPE,
    p_new_status  IN  sale.sale_status%TYPE,
    o_old_status  OUT sale.sale_status%TYPE,
    o_message     OUT VARCHAR2
)
IS
    k_active    CONSTANT sale.sale_status%TYPE := 'ACTIVE';
    k_cancelled CONSTANT sale.sale_status%TYPE := 'CANCELLED';
    e_not_found EXCEPTION;
BEGIN
    SAVEPOINT sp_update_sale_status;

    IF p_new_status NOT IN (k_active, k_cancelled) THEN
        RAISE_APPLICATION_ERROR(-20201, 'Invalid status. Use ACTIVE or CANCELLED.');
    END IF;

    SELECT sale_status INTO o_old_status
      FROM sale
     WHERE sale_id = TRIM(p_sale_id)
     FOR UPDATE;

    UPDATE sale
       SET sale_status = p_new_status
     WHERE sale_id = TRIM(p_sale_id);

    IF SQL%ROWCOUNT = 0 THEN
        RAISE e_not_found;
    END IF;

    o_message := 'Sale ' || p_sale_id || ' status changed from ' || o_old_status || ' to ' || p_new_status;
EXCEPTION
    WHEN NO_DATA_FOUND OR e_not_found THEN
        ROLLBACK TO sp_update_sale_status;
        o_old_status := NULL;
        o_message := 'Sale not found: ' || p_sale_id;
    WHEN OTHERS THEN
        ROLLBACK TO sp_update_sale_status;
        o_message := 'Update status failed [' || SQLCODE || ']: ' || SQLERRM;
END prc_update_sale_status;
/
