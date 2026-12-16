# Evidence checklist (Phases III–VII)

Capture evidence from your own local Oracle instance after running the setup scripts. Keep the PDB name `I_29359_BLAISE_RETAIL_DB`, username, and date/time visible where possible. Do not include passwords or evidence from another student's database.

## Consolidated checklist

Status: **Present** (file shows the required result), **Retake** (file exists but does not show the required result), or **Missing**.

| Phase | Required evidence | File | Status |
|---|---|---|---|
| III | PDB exists and is open (READ WRITE) | `01_pdb_creation.png` | Present |
| III | Admin connection to PDB | `02_admin_connection.png` | Present |
| III | Tablespace sizes / autoextend / max | `03_tablespaces.png` | Present |
| III | Setup verification output | `03_verification.png` | Present |
| III | EM Express showing PDB/user/tablespaces | `05_EOM.png` | Present |
| IV | Staging load = 1,000 rows | `04_staging_load.png` | Present |
| IV | Cleaning-step counts with readable headers | `04_clean_trim.png`, `04_clean_invalid_dates.png`, `04_clean_invalid_numbers.png`, `04_clean_invalid_times.png` | Retake — column headers not legible |
| IV | Staging count after cleaning | `04_clean_summary.png` | Present |
| IV | Lookup/sale/sale-line row counts | `04_loaded_table_counts.png` | Present |
| IV | Constraints ENABLED and VALIDATED | `04_constraint_status.png` | Present |
| IV | CASCADE / SET NULL / NO ACTION demonstrated | `09_cascade_result_partial.png` plus SET NULL/NO ACTION retakes | Partial — cascade result is shown; SET NULL and NO ACTION need retaking |
| IV | Index execution plan before/after | `04_index_plan_before.png`, `04_product_line_function_index_plan.png` | Partial — pre-index full scan/function-based plan shown; post-index composite plan and PDB identification missing |
| IV | View query results | `10_view_query_results.png` | Present |
| V | Objects compile `VALID` | `05_compile_check.png` | Present |
| V | Function tests | `05_function_tests.png` | Present |
| V | Procedure tests | `05_procedure_register_partial.png`, `05_procedure_update_sync_partial.png` plus missing cases | Partial — normal/edge/duplicate and update/sync shown; rollback/bulk evidence incomplete |
| V | Package tests | `05_package_tests.png` | Present — PDB name and package results shown |
| V | Explicit cursor / bulk check | `05_bulk_check_sales.png` | Present |
| V | Five window-function analyses | `05_analytic_*.png` (5 files) | Present |
| VI | Weekday INSERT/UPDATE/DELETE denied | `06_weekday_denial_partial.png` | Partial — PDB and INSERT/UPDATE shown; DELETE output is clipped |
| VI | INSERT on weekend allowed | `06_weekend_and_holiday_results.png` | Present — PDB and successful insert shown |
| VI | INSERT on holiday denied | `06_weekend_and_holiday_results.png` | Present — PDB and denial message shown |
| VI | Audit log shows allowed and denied with user | `06_audit_log_allowed_denied.png`, `06_audit_log_partial.png` | Result shown, but recapture with PDB column |
| VI | Clear denial error message | `06_weekday_denial_partial.png`, `06_weekend_and_holiday_results.png` | Partial — weekday DELETE output is clipped |
| VI | Role grants including `RETAIL_BI_ROLE` | `06_roles_system_privileges.png`, `06_roles_object_privileges.png` | System and object grants shown; recapture with PDB column |
| VI | TKPROF output for both transactions | `trace/*.txt` | Missing |
| VI | SQL-injection attempt blocked | `06_sql_injection_partial.png` | Result shown; recapture with PDB label |
| VI | `RETAIL_AUDITOR` access denied | `06_auditor_denied.png` | Missing |
| VII | Data pipeline diagram | `docs/pipeline/data_pipeline.png` | Present |
| VII | Innovation charts | `innovation/screenshots/07_*.png`, `08_*.png`, `09_*.png` | Present — does not prove Oracle connection |
| VII | Multi-visual Power BI report-page preview | `phase7_powerbi_report_preview.png` | Present — partial capture; does not prove Oracle connection |
| VII | Live dashboard connected to PDB | none | Missing |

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
- `09_cascade_result_partial.png` shows the cascade result (`SALE_LINE_ROWS_AFTER_CASCADE = 0`). It is valid for CASCADE only. SET NULL and NO ACTION still need fresh captures after rerunning the corrected script.
- [10_view_query_results.png](10_view_query_results.png) — reporting view and join/query results.
- `04_index_plan_before.png` shows the pre-index full scan; `04_product_line_function_index_plan.png` shows the function-based product-line index. The **after** plan for the composite sale index is still missing. Neither capture identifies the PDB. Rerun `queries/explain_plan_index_demo.sql` and capture the recreated `IDX_SALE_BRANCH_DATE` plan with the PDB name visible.

### Exact capture plan for `database/tests/09_cascade_tests.sql`

Run the whole script once with **F5 / Run Script**. It contains three separate demonstrations, so take three screenshots rather than trying to fit every result into one:

1. `09_cascade.png` — under **ON DELETE CASCADE**, show the query result `SALE_LINE_ROWS_AFTER_CASCADE = 0`. The existing `09_cascade_result_partial.png` already shows this result.
2. `09_set_null.png` — under **ON DELETE SET NULL**, show `SETNULL-001` with `PAYMENT_METHOD_ID_AFTER_SET_NULL` blank/`NULL`. If both before/after queries are visible, include both.
3. `09_no_action.png` — under **NO ACTION**, show the Script Output message `Expected NO ACTION error: ORA-02292...`.

The script rolls its test rows back. The result grids now include a `PDB_NAME` column, and the NO ACTION output prints the PDB name with its expected error. Capture those outputs; no separate PDB query tab is needed.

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

### Exact capture plan for `tests/03_procedure_tests.sql`

Run the script once with **F5 / Run Script**. `05_procedure_register_partial.png` now shows the PDB name, normal/edge registration, and duplicate handling. The rollback proof and second procedure group are still incomplete. Capture these two logical groups (you do not need one image per test case):

1. `05_procedure_register_sale.png` — Script Output showing `PRC_REGISTER_SALE` normal and edge successes, duplicate/bad-input messages, and the rollback proof ending with `After ROLLBACK ... expected=...`. The new image shows normal, edge, and duplicate cases; take another capture for the bad-input and rollback output, keeping the PDB line visible.
2. `05_procedure_update_sync_bulk.png` — Script Output showing `PRC_UPDATE_SALE_STATUS` (cancel/reactivate and missing/invalid cases), `PRC_SYNC_PRODUCT_LINE` (existing/new/blank), and `PRC_BULK_CHECK_SALES` completion. The old image shows update and sync, but lacks the PDB label and bulk-check result; rerun and capture these outputs.

If a group does not fit legibly on screen, use an additional screenshot; do not shrink the text until it is unreadable. The updated procedure script prints `PDB_NAME=...` in Script Output at each logical group. Run `tests/04_package_tests.sql` separately; its Script Output also prints the PDB name with the status lookup, cancellation, and package registration output.

## Phase VI evidence

- [06_audit_log_allowed_denied.png](06_audit_log_allowed_denied.png) — audit query showing both allowed and denied DML, with database user and operation.
- [06_audit_log_partial.png](06_audit_log_partial.png) — partial audit-log capture; rerun the updated query so the PDB column is visible.
- `06_roles_system_privileges.png` and `06_roles_object_privileges.png` — system and object grants for `RETAIL_APP_ROLE` and `RETAIL_BI_ROLE`; recapture after the updated test adds the PDB column.
- [06_trace_file_location.png](06_trace_file_location.png) — Oracle trace file path reported by SQL Developer.

### Exact capture plan for `tests/05_phase6_trigger_tests.sql`

Run the script once with **F5 / Run Script**. Capture these four results; they correspond directly to the four rubric claims:

1. `06_weekday_denied.png` — Script Output showing the `WEEKDAY` rule and all three `EXPECTED DENIED` messages for INSERT, UPDATE, and DELETE. `06_weekday_denial_partial.png` has the PDB and the first two denials, but the DELETE output is clipped; retake with the full section visible.
2. `06_weekend_allowed.png` — Script Output showing `WEEKEND ALLOWED` and `EXPECTED ALLOWED: weekend insert succeeded`. `06_weekend_and_holiday_results.png` shows this result with the PDB name.
3. `06_holiday_denied.png` — Script Output showing the `HOLIDAY` rule and `EXPECTED DENIED HOLIDAY` message. `06_weekend_and_holiday_results.png` shows this result with the PDB name.
4. `06_audit_log_allowed_denied.png` — final audit query result showing both `ALLOWED` and `DENIED`, including `DB_USER`, table, and operation. The existing image shows relevant rows but needs rerunning with the added PDB column.

The new weekend and holiday capture includes the PDB name. Rerun the weekday scenario and audit query to capture the complete DELETE denial and the audit grid with its PDB column. If an output section is taller than the window, take overlapping readable captures.

### Exact capture plan for `tests/06_phase6_security_tests.sql`

1. `06_sql_injection_bind.png` — show the injection test message and `Injection input total=0 expected=0`; rerun the updated script so the PDB name appears with the output.
2. `06_roles_system_privileges.png` and `06_roles_object_privileges.png` — show system privileges and object grants for both `RETAIL_APP_ROLE` and `RETAIL_BI_ROLE`; rerun the updated query so each result includes the PDB column.
3. `06_auditor_denied.png` — connect separately as `RETAIL_AUDITOR` and show the actual failed query against `BLAISE_ADMIN.SALE` with the Oracle insufficient-privileges error. Do not capture or expose the account password.

The auditor-denial image is still missing. Trigger/security screenshots are not substitutes for TKPROF files. Save the two actual TKPROF outputs as `trace/trace_tx_a_tkprof.txt` and `trace/trace_tx_b_tkprof.txt`, then record measured values in [docs/phase6_report.md](../docs/phase6_report.md). A trace-file path by itself is not performance evidence.

## Phase VII evidence status

The editable data-pipeline diagram is in [Lucidchart](https://lucid.app/lucidchart/db1479f6-1a75-4e5e-9b33-5c66ad395392/edit?viewport_loc=-6%2C100%2C1509%2C774%2Cpage1&invitationId=inv_40cae8b7-81b2-41d1-ad98-3f6c24bb2421), with a PNG preview in [docs/pipeline/](../docs/pipeline/). The Phase VII screenshots show a [clustered-column chart](../innovation/screenshots/07_sales_by_branch_product_line.png), a [branch-sales pie chart](../innovation/screenshots/08_sales_by_branch.png), and a [branch gross-income doughnut chart](../innovation/screenshots/09_gross_income_by_branch.png). A [multi-visual report-page preview](phase7_powerbi_report_preview.png) is also present, but it is a partial capture. None of these images verifies the Oracle connection or refresh. Capture a full report-page screenshot after testing the live refresh.
