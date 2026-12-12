-- Name: Blaise Byishimo Ngoga
-- Student ID: 29359
-- Group: I
-- Project: Retail Sales and Profitability Monitoring System
-- PDB name: i_29359_blaise_retail_db
-- Script: plsql/triggers/04_simple_triggers.sql
-- Statement-level triggers cover every DML attempt, including statements affecting zero rows.

CREATE OR REPLACE TRIGGER trg_restrict_branch
BEFORE INSERT OR UPDATE OR DELETE ON branch
DECLARE
    v_reason VARCHAR2(400);
BEGIN
    v_reason := pkg_security_rules.restriction_reason(pkg_security_rules.g_test_date);
    IF v_reason IS NOT NULL THEN
        prc_audit_attempt('BRANCH', CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END,
                          'DENIED', v_reason, 'Simple trigger blocked DML');
        RAISE_APPLICATION_ERROR(-20601, v_reason);
    END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_audit_branch
AFTER INSERT OR UPDATE OR DELETE ON branch
BEGIN
    prc_audit_attempt('BRANCH', CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END,
                      'ALLOWED', 'DML allowed by restriction rule', 'Simple trigger audited DML');
END;
/

CREATE OR REPLACE TRIGGER trg_restrict_product_line
BEFORE INSERT OR UPDATE OR DELETE ON product_line
DECLARE
    v_reason VARCHAR2(400);
BEGIN
    v_reason := pkg_security_rules.restriction_reason(pkg_security_rules.g_test_date);
    IF v_reason IS NOT NULL THEN
        prc_audit_attempt('PRODUCT_LINE', CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END,
                          'DENIED', v_reason, 'Simple trigger blocked DML');
        RAISE_APPLICATION_ERROR(-20602, v_reason);
    END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_audit_product_line
AFTER INSERT OR UPDATE OR DELETE ON product_line
BEGIN
    prc_audit_attempt('PRODUCT_LINE', CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END,
                      'ALLOWED', 'DML allowed by restriction rule', 'Simple trigger audited DML');
END;
/

CREATE OR REPLACE TRIGGER trg_restrict_city
BEFORE INSERT OR UPDATE OR DELETE ON city
DECLARE
    v_reason VARCHAR2(400);
BEGIN
    v_reason := pkg_security_rules.restriction_reason(pkg_security_rules.g_test_date);
    IF v_reason IS NOT NULL THEN
        prc_audit_attempt('CITY', CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END,
                          'DENIED', v_reason, 'Simple trigger blocked DML');
        RAISE_APPLICATION_ERROR(-20603, v_reason);
    END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_audit_city
AFTER INSERT OR UPDATE OR DELETE ON city
BEGIN
    prc_audit_attempt('CITY', CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END,
                      'ALLOWED', 'DML allowed by restriction rule', 'Simple trigger audited DML');
END;
/

CREATE OR REPLACE TRIGGER trg_restrict_customer_type
BEFORE INSERT OR UPDATE OR DELETE ON customer_type
DECLARE
    v_reason VARCHAR2(400);
BEGIN
    v_reason := pkg_security_rules.restriction_reason(pkg_security_rules.g_test_date);
    IF v_reason IS NOT NULL THEN
        prc_audit_attempt('CUSTOMER_TYPE', CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END,
                          'DENIED', v_reason, 'Simple trigger blocked DML');
        RAISE_APPLICATION_ERROR(-20604, v_reason);
    END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_audit_customer_type
AFTER INSERT OR UPDATE OR DELETE ON customer_type
BEGIN
    prc_audit_attempt('CUSTOMER_TYPE', CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END,
                      'ALLOWED', 'DML allowed by restriction rule', 'Simple trigger audited DML');
END;
/

CREATE OR REPLACE TRIGGER trg_restrict_payment_method
BEFORE INSERT OR UPDATE OR DELETE ON payment_method
DECLARE
    v_reason VARCHAR2(400);
BEGIN
    v_reason := pkg_security_rules.restriction_reason(pkg_security_rules.g_test_date);
    IF v_reason IS NOT NULL THEN
        prc_audit_attempt('PAYMENT_METHOD', CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END,
                          'DENIED', v_reason, 'Simple trigger blocked DML');
        RAISE_APPLICATION_ERROR(-20605, v_reason);
    END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_audit_payment_method
AFTER INSERT OR UPDATE OR DELETE ON payment_method
BEGIN
    prc_audit_attempt('PAYMENT_METHOD', CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END,
                      'ALLOWED', 'DML allowed by restriction rule', 'Simple trigger audited DML');
END;
/
