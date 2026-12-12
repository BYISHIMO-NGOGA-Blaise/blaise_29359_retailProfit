-- Name: Blaise Byishimo Ngoga
-- Student ID: 29359
-- Group: I
-- Project: Retail Sales and Profitability Monitoring System
-- PDB name: i_29359_blaise_retail_db
-- Script: plsql/packages/02_pkg_retail_sales_body.sql

CREATE OR REPLACE PACKAGE BODY pkg_retail_sales AS

    -- Private helper (hidden from other users)
    FUNCTION is_valid_status (p_status IN sale.sale_status%TYPE) RETURN BOOLEAN IS
    BEGIN
        RETURN p_status IN (k_status_active, k_status_cancelled);
    END is_valid_status;

    FUNCTION get_sale_status (p_sale_id IN sale.sale_id%TYPE) RETURN sale.sale_status%TYPE IS
        v_status sale.sale_status%TYPE;
    BEGIN
        SELECT sale_status INTO v_status FROM sale WHERE sale_id = TRIM(p_sale_id);
        RETURN v_status;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RETURN NULL;
        WHEN OTHERS THEN
            RAISE_APPLICATION_ERROR(-20401, 'get_sale_status error: ' || SQLERRM);
    END get_sale_status;

    PROCEDURE register_sale (
        p_sale_id           IN  sale.sale_id%TYPE,
        p_sale_date         IN  sale.sale_date%TYPE,
        p_sale_time         IN  sale.sale_time%TYPE,
        p_branch_name       IN  branch.branch_name%TYPE,
        p_customer_type     IN  customer_type.customer_type_name%TYPE,
        p_gender            IN  sale.gender%TYPE,
        p_payment_method    IN  payment_method.payment_method_name%TYPE,
        p_rating            IN  sale.rating%TYPE,
        p_product_line_name IN  product_line.product_line_name%TYPE,
        p_unit_price        IN  sale_line.unit_price%TYPE,
        p_quantity          IN  sale_line.quantity%TYPE,
        p_tax_amount        IN  sale_line.tax_amount%TYPE,
        p_sales_amount      IN  sale_line.sales_amount%TYPE,
        p_cogs              IN  sale_line.cogs%TYPE,
        p_gross_income      IN  sale_line.gross_income%TYPE,
        o_sale_line_id      OUT sale_line.sale_line_id%TYPE,
        o_message           OUT VARCHAR2
    ) IS
    BEGIN
        -- Delegate to standalone procedure (same DB logic; package provides grouped API)
        prc_register_sale(p_sale_id, p_sale_date, p_sale_time, p_branch_name, p_customer_type, p_gender,
                          p_payment_method, p_rating, p_product_line_name, p_unit_price, p_quantity,
                          p_tax_amount, p_sales_amount, p_cogs, p_gross_income, o_sale_line_id, o_message);
    EXCEPTION
        WHEN OTHERS THEN
            o_message := 'pkg_retail_sales.register_sale error [' || SQLCODE || ']: ' || SQLERRM;
    END register_sale;

    PROCEDURE cancel_sale (
        p_sale_id IN sale.sale_id%TYPE,
        o_message OUT VARCHAR2
    ) IS
        v_old_status sale.sale_status%TYPE;
        v_msg VARCHAR2(4000);
    BEGIN
        IF NOT is_valid_status(k_status_cancelled) THEN
            RAISE_APPLICATION_ERROR(-20402, 'Invalid internal status constant.');
        END IF;

        prc_update_sale_status(p_sale_id, k_status_cancelled, v_old_status, v_msg);
        o_message := v_msg;
    EXCEPTION
        WHEN OTHERS THEN
            o_message := 'pkg_retail_sales.cancel_sale error [' || SQLCODE || ']: ' || SQLERRM;
    END cancel_sale;

END pkg_retail_sales;
/
