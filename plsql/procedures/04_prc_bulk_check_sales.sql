-- Name: Blaise Byishimo Ngoga
-- Student ID: 29359
-- Group: I
-- Project: Retail Sales and Profitability Monitoring System
-- PDB name: i_29359_blaise_retail_db
-- Script: plsql/procedures/04_prc_bulk_check_sales.sql
-- Purpose: Explicit cursor + BULK COLLECT + FORALL to validate sale_line calculations.

CREATE OR REPLACE PROCEDURE prc_bulk_check_sales (
    p_limit    IN  PLS_INTEGER DEFAULT 500,
    o_checked  OUT PLS_INTEGER,
    o_flagged  OUT PLS_INTEGER,
    o_message  OUT VARCHAR2
)
IS
    CURSOR c_sale_lines IS
        SELECT sl.sale_line_id, sl.sale_id, sl.unit_price, sl.quantity,
               sl.tax_amount, sl.sales_amount, sl.cogs, sl.gross_income
          FROM sale_line sl
          JOIN sale s ON s.sale_id = sl.sale_id
         WHERE s.sale_status = 'ACTIVE'
         ORDER BY sl.sale_line_id;

    TYPE t_sale_line_tab IS TABLE OF c_sale_lines%ROWTYPE;
    v_rows t_sale_line_tab := t_sale_line_tab();

    TYPE t_id_tab IS TABLE OF sale_line.sale_line_id%TYPE;
    TYPE t_sale_tab IS TABLE OF sale.sale_id%TYPE;
    TYPE t_issue_tab IS TABLE OF VARCHAR2(50);
    TYPE t_num_tab IS TABLE OF NUMBER(12,4);
    v_ids t_id_tab := t_id_tab();
    v_sales t_sale_tab := t_sale_tab();
    v_issues t_issue_tab := t_issue_tab();
    v_expected t_num_tab := t_num_tab();
    v_actual t_num_tab := t_num_tab();

    k_tax_rate CONSTANT NUMBER(5,4) := 0.05;
    v_expected_gross sale_line.gross_income%TYPE;
BEGIN
    o_checked := 0;
    o_flagged := 0;
    SAVEPOINT sp_bulk_check;

    IF p_limit IS NULL OR p_limit <= 0 THEN
        RAISE_APPLICATION_ERROR(-20501, 'Bulk processing limit must be greater than zero.');
    END IF;

    OPEN c_sale_lines;
    LOOP
        FETCH c_sale_lines BULK COLLECT INTO v_rows LIMIT p_limit;
        EXIT WHEN v_rows.COUNT = 0;

        FOR i IN 1 .. v_rows.COUNT LOOP
            o_checked := o_checked + 1;
            v_expected_gross := ROUND(v_rows(i).unit_price * v_rows(i).quantity * k_tax_rate, 4);

            IF ABS(v_rows(i).gross_income - v_expected_gross) > 0.01 THEN
                v_ids.EXTEND; v_sales.EXTEND; v_issues.EXTEND; v_expected.EXTEND; v_actual.EXTEND;
                v_ids(v_ids.LAST) := v_rows(i).sale_line_id;
                v_sales(v_sales.LAST) := v_rows(i).sale_id;
                v_issues(v_issues.LAST) := 'GROSS_INCOME_MISMATCH';
                v_expected(v_expected.LAST) := v_expected_gross;
                v_actual(v_actual.LAST) := v_rows(i).gross_income;
            END IF;

            IF ABS(v_rows(i).sales_amount - (v_rows(i).cogs + v_rows(i).gross_income)) > 0.01 THEN
                v_ids.EXTEND; v_sales.EXTEND; v_issues.EXTEND; v_expected.EXTEND; v_actual.EXTEND;
                v_ids(v_ids.LAST) := v_rows(i).sale_line_id;
                v_sales(v_sales.LAST) := v_rows(i).sale_id;
                v_issues(v_issues.LAST) := 'SALES_COGS_GROSS_MISMATCH';
                v_expected(v_expected.LAST) := v_rows(i).cogs + v_rows(i).gross_income;
                v_actual(v_actual.LAST) := v_rows(i).sales_amount;
            END IF;
        END LOOP;

        IF v_ids.COUNT > 0 THEN
            FORALL i IN 1 .. v_ids.COUNT
                INSERT INTO sale_check_log (sale_line_id, sale_id, issue_type, expected_value, actual_value)
                VALUES (v_ids(i), v_sales(i), v_issues(i), v_expected(i), v_actual(i));
            o_flagged := o_flagged + v_ids.COUNT;
            v_ids.DELETE; v_sales.DELETE; v_issues.DELETE; v_expected.DELETE; v_actual.DELETE;
        END IF;
    END LOOP;
    CLOSE c_sale_lines;

    o_message := 'Bulk check complete. Checked=' || o_checked || ' Flagged=' || o_flagged;
EXCEPTION
    WHEN OTHERS THEN
        IF c_sale_lines%ISOPEN THEN
            CLOSE c_sale_lines;
        END IF;
        ROLLBACK TO sp_bulk_check;
        o_message := 'Bulk check failed [' || SQLCODE || ']: ' || SQLERRM;
        RAISE;
END prc_bulk_check_sales;
/
