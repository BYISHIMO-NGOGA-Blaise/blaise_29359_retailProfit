-- Name: Blaise Byishimo Ngoga
-- Student ID: 29359
-- Group: I
-- Project: Retail Sales and Profitability Monitoring System
-- PDB name: i_29359_blaise_retail_db
-- Script: plsql/procedures/01_prc_register_sale.sql
-- Purpose: Register a sale + sale line atomically with validation.

CREATE OR REPLACE PROCEDURE prc_register_sale (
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
)
IS
    k_status_active CONSTANT sale.sale_status%TYPE := 'ACTIVE';
    k_tax_rate      CONSTANT NUMBER(5,4) := 0.05;
    v_branch_id       branch.branch_id%TYPE;
    v_customer_type_id customer_type.customer_type_id%TYPE;
    v_payment_method_id payment_method.payment_method_id%TYPE;
    v_product_line_id product_line.product_line_id%TYPE;
    v_expected_gross  sale_line.gross_income%TYPE;
    v_expected_tax    sale_line.tax_amount%TYPE;
    e_invalid_input   EXCEPTION;
    e_duplicate_sale  EXCEPTION;
    PRAGMA EXCEPTION_INIT(e_duplicate_sale, -1); -- ORA-00001 unique constraint
BEGIN
    SAVEPOINT sp_register_sale;

    IF p_sale_id IS NULL OR TRIM(p_sale_id) IS NULL THEN
        RAISE e_invalid_input;
    END IF;
    IF fn_sale_exists(p_sale_id) THEN
        RAISE_APPLICATION_ERROR(-20101, 'Invoice already exists: ' || p_sale_id);
    END IF;
    IF p_sale_date IS NULL THEN
        RAISE_APPLICATION_ERROR(-20102, 'Sale date is required.');
    END IF;
    IF p_sale_time IS NULL OR NOT REGEXP_LIKE(p_sale_time, '^[0-2][0-9]:[0-5][0-9]:[0-5][0-9]$') THEN
        RAISE_APPLICATION_ERROR(-20103, 'Sale time must be HH24:MI:SS.');
    END IF;
    IF p_gender NOT IN ('Male', 'Female') THEN
        RAISE_APPLICATION_ERROR(-20104, 'Gender must be Male or Female.');
    END IF;
    IF NOT fn_is_valid_rating(p_rating) THEN
        RAISE_APPLICATION_ERROR(-20105, 'Rating must be between 0 and 10.');
    END IF;
    IF p_unit_price IS NULL OR p_unit_price <= 0 OR p_quantity IS NULL OR p_quantity <= 0 THEN
        RAISE_APPLICATION_ERROR(-20106, 'Unit price and quantity must be greater than zero.');
    END IF;

    v_branch_id := fn_get_branch_id(p_branch_name);
    IF v_branch_id IS NULL THEN
        RAISE_APPLICATION_ERROR(-20107, 'Branch not found: ' || p_branch_name);
    END IF;

    SELECT customer_type_id INTO v_customer_type_id
      FROM customer_type WHERE UPPER(customer_type_name)=UPPER(TRIM(p_customer_type));

    SELECT payment_method_id INTO v_payment_method_id
      FROM payment_method WHERE UPPER(payment_method_name)=UPPER(TRIM(p_payment_method));

    SELECT product_line_id INTO v_product_line_id
      FROM product_line WHERE UPPER(product_line_name)=UPPER(TRIM(p_product_line_name));

    v_expected_gross := fn_calc_gross_income(p_unit_price, p_quantity);
    v_expected_tax := ROUND(p_unit_price * p_quantity * k_tax_rate, 4);
    IF ABS(NVL(p_gross_income, -1) - v_expected_gross) > 0.01 THEN
        RAISE_APPLICATION_ERROR(-20108, 'Gross income mismatch. Expected ' || v_expected_gross || ' but got ' || p_gross_income);
    END IF;
    IF ABS(NVL(p_tax_amount, -1) - v_expected_tax) > 0.01 THEN
        RAISE_APPLICATION_ERROR(-20109, 'Tax amount mismatch. Expected ' || v_expected_tax || ' but got ' || p_tax_amount);
    END IF;
    IF ABS(NVL(p_sales_amount, -1) - (NVL(p_cogs,0) + NVL(p_gross_income,0))) > 0.01 THEN
        RAISE_APPLICATION_ERROR(-20110, 'Sales amount must equal COGS + gross income.');
    END IF;

    INSERT INTO sale (sale_id, sale_date, sale_time, branch_id, customer_type_id, gender, payment_method_id, rating, sale_status)
    VALUES (TRIM(p_sale_id), p_sale_date, p_sale_time, v_branch_id, v_customer_type_id, p_gender, v_payment_method_id, p_rating, k_status_active);

    INSERT INTO sale_line (sale_id, product_line_id, unit_price, quantity, tax_amount, sales_amount, cogs, gross_income)
    VALUES (TRIM(p_sale_id), v_product_line_id, p_unit_price, p_quantity, p_tax_amount, p_sales_amount, p_cogs, p_gross_income)
    RETURNING sale_line_id INTO o_sale_line_id;

    o_message := 'Sale registered successfully: ' || TRIM(p_sale_id);
EXCEPTION
    WHEN e_invalid_input THEN
        ROLLBACK TO sp_register_sale;
        o_sale_line_id := NULL;
        o_message := 'Invalid input: sale_id is required.';
    WHEN DUP_VAL_ON_INDEX THEN
        ROLLBACK TO sp_register_sale;
        o_sale_line_id := NULL;
        o_message := 'Duplicate invoice or sale line: ' || SQLERRM;
    WHEN NO_DATA_FOUND THEN
        ROLLBACK TO sp_register_sale;
        o_sale_line_id := NULL;
        o_message := 'Lookup value not found (customer type/payment method/product line).';
    WHEN OTHERS THEN
        ROLLBACK TO sp_register_sale;
        o_sale_line_id := NULL;
        o_message := 'Register sale failed [' || SQLCODE || ']: ' || SQLERRM;
END prc_register_sale;
/
