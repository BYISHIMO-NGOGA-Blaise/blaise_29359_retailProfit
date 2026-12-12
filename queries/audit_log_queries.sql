-- Name: Blaise Byishimo Ngoga
-- Student ID: 29359
-- Group: I
-- Project: Retail Sales and Profitability Monitoring System
-- PDB name: i_29359_blaise_retail_db
-- Script: queries/audit_log_queries.sql

-- All attempts (latest first)
SELECT audit_id, TO_CHAR(attempt_time,'YYYY-MM-DD HH24:MI:SS.FF') AS attempt_time,
       db_user, os_user, table_name, operation, result_status, reason
FROM audit_log
ORDER BY audit_id DESC;

-- Denied attempts only
SELECT audit_id, attempt_time, db_user, table_name, operation, result_status, reason
FROM audit_log
WHERE result_status = 'DENIED'
ORDER BY audit_id DESC;

-- Allowed attempts only
SELECT audit_id, attempt_time, db_user, table_name, operation, result_status, reason
FROM audit_log
WHERE result_status = 'ALLOWED'
ORDER BY audit_id DESC;

-- Summary by result/operation/table
SELECT table_name, operation, result_status, COUNT(*) AS attempts
FROM audit_log
GROUP BY table_name, operation, result_status
ORDER BY table_name, operation, result_status;

-- Proof: denied attempts are logged (should return rows after denied tests)
SELECT db_user, table_name, operation, result_status, reason, attempt_time
FROM audit_log
WHERE result_status='DENIED'
ORDER BY attempt_time DESC FETCH FIRST 20 ROWS ONLY;
