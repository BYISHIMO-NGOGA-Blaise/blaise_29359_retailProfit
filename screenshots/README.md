# Phase III evidence checklist

Capture evidence from your own local Oracle instance after running the setup scripts. Keep the PDB name `I_29359_BLAISE_RETAIL_DB`, username, and date/time visible where possible. Do not include passwords or evidence from another student's database.

## Evidence files

### 1. PDB creation

![PDB creation](01_pdb_creation.png)

Shows the `I_29359_BLAISE_RETAIL_DB` PDB as open and read/write.

### 2. Admin connection

![Admin connection](02_admin_connection.png)

Shows the SQL Developer connection settings for `blaise_admin` and service `29359_blaise_retail_db`.

### 3. Tablespace configuration

![Tablespace configuration](03_tablespaces.png)

Shows `RETAIL_DATA`, `RETAIL_IDX`, and `RETAIL_TEMP` with their file names, sizes, autoextend settings, and maximum sizes.

### 4. Phase III verification

![Phase III verification](03_verification.png)

Shows SQL Developer output for the archive log mode, PDB HTTPS port verification, and other setup checks.

### 5. Enterprise Manager Express

![Enterprise Manager Express](05_EOM.png)

Shows Oracle Enterprise Manager Express at `https://localhost:5559/em` for the `I_29359_BLAISE_RETAIL_DB` PDB, logged in as `blaise_admin`.

Evidence should contain only genuine output from the local database.

## Phase IV evidence

### Staging and cleaning

- [04_staging_load.png](04_staging_load.png) — staging load showing 1,000 rows.
- [04_clean_trim.png](04_clean_trim.png) — rows checked for trim changes.
- [04_clean_invalid_dates.png](04_clean_invalid_dates.png) — invalid date count.
- [04_clean_invalid_numbers.png](04_clean_invalid_numbers.png) — invalid numeric count.
- [04_clean_invalid_times.png](04_clean_invalid_times.png) — invalid time count.
- [04_clean_summary.png](04_clean_summary.png) — staging row count after cleaning.

### Loading and validation

- [04_loaded_table_counts.png](04_loaded_table_counts.png) — final lookup, sale, and sale-line row counts.
- [04_constraint_status.png](04_constraint_status.png) — named constraints with `ENABLED` and `VALIDATED` status.
- [09_referential_actions_retry.png](09_referential_actions_retry.png) — marked for retake; its current output shows an incomplete setup/result rather than the full cascade, SET NULL, and NO ACTION evidence.
- [10_view_query_results.png](10_view_query_results.png) — reporting view and join/query results.

## Phase V evidence

- [05_compile_check.png](05_compile_check.png) — Phase V procedures, functions, and package show `VALID`.
- [05_function_tests.png](05_function_tests.png) — function test output.
- [05_package_tests.png](05_package_tests.png) — package status lookup, cancellation, and registration output.
- [05_bulk_check_sales.png](05_bulk_check_sales.png) — explicit cursor and bulk validation output.
- [05_analytic_branch_ranking.png](05_analytic_branch_ranking.png) — branch gross-income ranking.
- [05_analytic_running_daily_sales.png](05_analytic_running_daily_sales.png) — daily and cumulative sales.
- [05_analytic_previous_sale.png](05_analytic_previous_sale.png) — gross income compared with the previous branch sale.
- [05_analytic_moving_rating.png](05_analytic_moving_rating.png) — three-sale moving rating average.
- [05_analytic_product_line_share.png](05_analytic_product_line_share.png) — product-line share of branch gross income.

Still capture [tests/03_procedure_tests.sql](../tests/03_procedure_tests.sql) output. For submission evidence, keep the PDB name visible in SQL Developer or include the result of `SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb_name FROM dual;`.

## Phase VI evidence

- [06_audit_log_allowed_denied.png](06_audit_log_allowed_denied.png) — audit query showing both allowed and denied DML, with database user and operation.
- [06_app_role_grants.png](06_app_role_grants.png) — object privileges granted to `RETAIL_APP_ROLE`.
- [06_denied_attempts.png](06_denied_attempts.png) — denied weekday and holiday attempts recorded in the audit log.
- [06_trace_file_location.png](06_trace_file_location.png) — Oracle trace file path reported by SQL Developer.

Still capture the direct trigger-test output showing the clear denial messages and weekend insert result, the bind-variable injection test result, the `RETAIL_AUDITOR` access-denied result, and both TKPROF outputs with the measured comparison in [docs/phase6_report.md](../docs/phase6_report.md). The trace capture currently shows one trace file path; confirm that separate TKPROF outputs are produced for both transactions. Keep the PDB name visible in each capture.

The existing `06_app_role_grants.png` predates the read-only `RETAIL_BI_ROLE`; recapture the role grants after rerunning `plsql/triggers/07_security_setup.sql` and `tests/06_phase6_security_tests.sql`.

## Phase VII evidence status

The editable pipeline diagram is in [Lucidchart](https://lucid.app/lucidchart/db1479f6-1a75-4e5e-9b33-5c66ad395392/view?referringApp=visual+studio+code) ([edit](https://lucid.app/lucidchart/db1479f6-1a75-4e5e-9b33-5c66ad395392/edit?referringApp=visual+studio+code)), with a PNG preview in [docs/pipeline/](../docs/pipeline/). Confirm the examiner has view access. The Phase VII chart screenshot [07_sales_by_branch_product_line.png](../innovation/screenshots/07_sales_by_branch_product_line.png) shows the first Power BI visual; it does not verify the Oracle connection or represent the finished dashboard. Capture a full report-page screenshot after testing the live refresh.
