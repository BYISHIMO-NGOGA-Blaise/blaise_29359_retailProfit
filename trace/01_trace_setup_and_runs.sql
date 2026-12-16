-- Name: Blaise Byishimo Ngoga
-- Student ID: 29359
-- Group: I
-- Project: Retail Sales and Profitability Monitoring System
-- PDB name: i_29359_blaise_retail_db
-- Script: trace/01_trace_setup_and_runs.sql
-- Run as SYSDBA or user with ALTER SESSION/trace privileges.

SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb_name FROM dual;

-- Identify trace directory
SELECT value AS trace_dir FROM v$diag_info WHERE name = 'Diag Trace';

-- Enable SQL Trace for session (preferred modern method)
ALTER SESSION SET statistics_level = ALL;
ALTER SESSION SET timed_statistics = TRUE;
ALTER SESSION SET max_dump_file_size = UNLIMITED;
ALTER SESSION SET tracefile_identifier = 'PH6_BLAISE';
BEGIN
  pkg_security_rules.g_base_date := DATE '2026-06-10';
  pkg_security_rules.g_test_date := DATE '2026-07-11';
END;
/

-- Transaction A: read-heavy report
EXEC DBMS_SESSION.SESSION_TRACE_ENABLE(waits => TRUE, binds => FALSE);
SELECT b.branch_name, SUM(sl.sales_amount) total_sales
FROM sale s JOIN branch b ON b.branch_id=s.branch_id
JOIN sale_line sl ON sl.sale_id=s.sale_id
GROUP BY b.branch_name;
EXEC DBMS_SESSION.SESSION_TRACE_DISABLE;

-- Transaction B: controlled DML attempt on weekend simulation (uses package test date)
EXEC DBMS_SESSION.SESSION_TRACE_ENABLE(waits => TRUE, binds => FALSE);
BEGIN
  pkg_security_rules.g_test_date := DATE '2026-07-11'; -- Saturday
  DELETE FROM sale_line WHERE sale_id='TRACE-TX';
  DELETE FROM sale WHERE sale_id='TRACE-TX';
  INSERT INTO sale (sale_id,sale_date,sale_time,branch_id,customer_type_id,gender,payment_method_id,rating,sale_status)
  SELECT 'TRACE-TX', DATE '2019-01-01','10:00:00',MIN(branch_id),MIN(customer_type_id),'Female',MIN(payment_method_id),8,'ACTIVE'
  FROM branch,customer_type,payment_method;
  ROLLBACK;
  pkg_security_rules.g_test_date := NULL;
  pkg_security_rules.g_base_date := NULL;
END;
/
EXEC DBMS_SESSION.SESSION_TRACE_DISABLE;

-- Find trace files
SELECT value AS trace_file
FROM v$diag_info WHERE name = 'Default Trace File';

-- After identifying .trc files, run TKPROF from OS shell (examples):
-- tkprof <traceA.trc> trace\trace_tx_a_tkprof.txt sys=no sort=exeela,fchela
-- tkprof <traceB.trc> trace\trace_tx_b_tkprof.txt sys=no sort=exeela,fchela
