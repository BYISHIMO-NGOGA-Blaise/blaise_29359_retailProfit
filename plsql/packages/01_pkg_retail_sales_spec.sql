-- Name: Blaise Byishimo Ngoga
-- Student ID: 29359
-- Group: I
-- Project: Retail Sales and Profitability Monitoring System
-- PDB name: i_29359_blaise_retail_db
-- Script: plsql/packages/01_pkg_retail_sales_spec.sql

CREATE OR REPLACE PACKAGE pkg_retail_sales AS
    -- Public constants
    k_status_active    CONSTANT sale.sale_status%TYPE := 'ACTIVE';
    k_status_cancelled CONSTANT sale.sale_status%TYPE := 'CANCELLED';

    -- Public API
    FUNCTION get_sale_status (p_sale_id IN sale.sale_id%TYPE) RETURN sale.sale_status%TYPE;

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
    );

    PROCEDURE cancel_sale (
        p_sale_id IN sale.sale_id%TYPE,
        o_message OUT VARCHAR2
    );
END pkg_retail_sales;
/
