-- Name: Blaise Byishimo Ngoga
-- Student ID: 29359
-- Group: I
-- Project: Retail Sales and Profitability Monitoring System
-- PDB name: i_29359_blaise_retail_db
-- Script: plsql/triggers/06_compound_trigger_sale_line.sql

CREATE OR REPLACE TRIGGER trg_sale_line_restrict_audit
FOR INSERT OR UPDATE OR DELETE ON sale_line
COMPOUND TRIGGER
    v_reason  VARCHAR2(400);
    v_op      VARCHAR2(10);
    v_blocked BOOLEAN := FALSE;
    v_rows    PLS_INTEGER := 0;

BEFORE STATEMENT IS
BEGIN
    v_rows := 0;
    v_blocked := FALSE;
    v_op := CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' WHEN DELETING THEN 'DELETE' ELSE 'UNKNOWN' END;
    v_reason := pkg_security_rules.restriction_reason(pkg_security_rules.g_test_date);
    IF v_reason IS NOT NULL THEN
        v_blocked := TRUE;
        prc_audit_attempt('SALE_LINE', v_op, 'DENIED', v_reason,
                          'Attempt blocked by compound trigger before statement execution');
        RAISE_APPLICATION_ERROR(-20611, v_reason);
    END IF;
END BEFORE STATEMENT;

BEFORE EACH ROW IS
BEGIN
    v_rows := v_rows + 1;
END BEFORE EACH ROW;

AFTER STATEMENT IS
BEGIN
    IF NOT v_blocked THEN
        prc_audit_attempt('SALE_LINE', v_op, 'ALLOWED', 'DML allowed by restriction rule',
                          'Compound trigger allowed statement; affected_rows=' || v_rows);
    END IF;
END AFTER STATEMENT;
END trg_sale_line_restrict_audit;
/
