-- Name: Blaise Byishimo Ngoga
-- Student ID: 29359
-- Group: I
-- Project: Retail Sales and Profitability Monitoring System
-- PDB name: i_29359_blaise_retail_db
-- Script: plsql/triggers/03_prc_audit_attempt.sql
-- Purpose: Autonomous logger so denied attempts persist after ROLLBACK/trigger error.

CREATE OR REPLACE PROCEDURE prc_audit_attempt (
    p_table_name    IN audit_log.table_name%TYPE,
    p_operation     IN audit_log.operation%TYPE,
    p_result_status IN audit_log.result_status%TYPE,
    p_reason        IN audit_log.reason%TYPE,
    p_details       IN audit_log.details%TYPE DEFAULT NULL
)
IS
    PRAGMA AUTONOMOUS_TRANSACTION;
    v_os_user   audit_log.os_user%TYPE;
    v_module    audit_log.module_name%TYPE;
BEGIN
    BEGIN
        v_os_user := SYS_CONTEXT('USERENV', 'OS_USER');
        v_module  := SYS_CONTEXT('USERENV', 'MODULE');
    EXCEPTION WHEN OTHERS THEN
        v_os_user := NULL;
        v_module  := NULL;
    END;

    INSERT INTO audit_log (
        attempt_time, db_user, os_user, module_name,
        table_name, operation, result_status, reason, details
    ) VALUES (
        SYSTIMESTAMP, USER, v_os_user, v_module,
        UPPER(p_table_name), UPPER(p_operation), UPPER(p_result_status),
        SUBSTR(p_reason,1,400), SUBSTR(p_details,1,1000)
    );
    COMMIT; -- autonomous commit: survives main transaction rollback
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        RAISE_APPLICATION_ERROR(-20690, 'Audit logging failed [' || SQLCODE || ']: ' || SQLERRM);
END prc_audit_attempt;
/
