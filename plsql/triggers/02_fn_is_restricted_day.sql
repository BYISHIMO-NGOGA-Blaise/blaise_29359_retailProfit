-- Name: Blaise Byishimo Ngoga
-- Student ID: 29359
-- Group: I
-- Project: Retail Sales and Profitability Monitoring System
-- PDB name: i_29359_blaise_retail_db
-- Script: plsql/triggers/02_fn_is_restricted_day.sql
-- Wrapper function (uses pkg_security_rules; supports test-date override)

CREATE OR REPLACE FUNCTION fn_is_restricted_day (
    p_check_date IN DATE DEFAULT NULL
) RETURN VARCHAR2
IS
BEGIN
    RETURN pkg_security_rules.is_restricted_day(NVL(p_check_date, pkg_security_rules.g_test_date));
EXCEPTION
    WHEN OTHERS THEN
        RETURN 'ERROR';
END fn_is_restricted_day;
/
