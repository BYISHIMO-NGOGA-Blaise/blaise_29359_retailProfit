-- Name: Blaise Byishimo Ngoga
-- Student ID: 29359
-- Group: I
-- Project: Retail Sales and Profitability Monitoring System
-- PDB name: i_29359_blaise_retail_db
-- Script: plsql/triggers/07_security_setup.sql
-- Access control + SQL injection prevention demo.
-- Run as BLAISE_ADMIN in the PDB; create the least-privilege users separately with private passwords.

-- 1) Least-privilege roles. Create users with unique local passwords,
-- then grant RETAIL_APP_ROLE to the application user, RETAIL_BI_ROLE to the
-- read-only dashboard user, and CREATE SESSION only to the auditor account.
BEGIN
    EXECUTE IMMEDIATE 'CREATE ROLE retail_app_role';
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE != -1921 THEN
            RAISE;
        END IF;
END;
/

GRANT CREATE SESSION TO retail_app_role;
GRANT SELECT, INSERT, UPDATE, DELETE ON blaise_admin.sale TO retail_app_role;
GRANT SELECT, INSERT, UPDATE, DELETE ON blaise_admin.sale_line TO retail_app_role;
GRANT SELECT ON blaise_admin.vw_sale_details TO retail_app_role;
GRANT EXECUTE ON blaise_admin.pkg_retail_sales TO retail_app_role;

BEGIN
    EXECUTE IMMEDIATE 'CREATE ROLE retail_bi_role';
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE != -1921 THEN
            RAISE;
        END IF;
END;
/

GRANT CREATE SESSION TO retail_bi_role;
GRANT SELECT ON blaise_admin.vw_sale_details TO retail_bi_role;
GRANT SELECT ON blaise_admin.vw_branch_product_daily_summary TO retail_bi_role;

-- 2) SAFE dynamic SQL procedure (bind variables) - prevents SQL injection
CREATE OR REPLACE PROCEDURE prc_safe_sales_lookup (
    p_branch_name IN branch.branch_name%TYPE,
    o_total       OUT NUMBER,
    o_message     OUT VARCHAR2
)
IS
    v_sql VARCHAR2(500);
BEGIN
    -- SAFE: bind variable, no string concatenation of user input into SQL
    v_sql := 'SELECT NVL(SUM(sl.sales_amount),0)
                FROM sale s
                JOIN branch b ON b.branch_id = s.branch_id
                JOIN sale_line sl ON sl.sale_id = s.sale_id
               WHERE UPPER(b.branch_name) = UPPER(:1)
                 AND s.sale_status = ''ACTIVE''';
    EXECUTE IMMEDIATE v_sql INTO o_total USING p_branch_name;
    o_message := 'Lookup completed safely for branch: ' || p_branch_name;
EXCEPTION
    WHEN OTHERS THEN
        o_total := NULL;
        o_message := 'Safe lookup failed ['||SQLCODE||']: '||SQLERRM;
END prc_safe_sales_lookup;
/

-- 3) VULNERABLE example (for demonstration only in report; do NOT use in production)
-- v_sql := 'SELECT ... WHERE UPPER(b.branch_name)=UPPER(''' || p_branch_name || ''')';
-- Input like: Alex'' OR ''1''=''1  would alter logic (SQL injection)

-- 4) SQL injection test is executable from tests/06_phase6_security_tests.sql.

-- 5) Privilege test
-- Create RETAIL_CLERK with a private password and grant RETAIL_APP_ROLE to it.
-- Grant RETAIL_BI_ROLE to a separate Power BI account when the dashboard is built.
-- Create RETAIL_AUDITOR with a different private password and grant only CREATE SESSION.
-- Connect as RETAIL_AUDITOR and run SELECT * FROM blaise_admin.sale;
-- Expected: ORA-00942 or an insufficient-privileges error.
