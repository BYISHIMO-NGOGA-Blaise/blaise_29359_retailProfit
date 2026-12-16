# Phase VI Report - Advanced Programming and Auditing
**Student:** Blaise Byishimo Ngoga | **ID:** 29359 | **Group:** I  
**Project:** Retail Sales and Profitability Monitoring System | **PDB:** `i_29359_blaise_retail_db`

## Run order
Run the Phase VI scripts in SQL Developer with **F5 (Run Script)** while connected to the project PDB:
1. `plsql/triggers/01_create_holidays_audit.sql`
2. `plsql/triggers/02_pkg_security_rules.sql`
3. `plsql/triggers/02_fn_is_restricted_day.sql`
4. `plsql/triggers/03_prc_audit_attempt.sql`
5. `plsql/triggers/04_simple_triggers.sql`
6. `plsql/triggers/05_compound_trigger_sale.sql`
7. `plsql/triggers/06_compound_trigger_sale_line.sql`
8. `plsql/triggers/07_security_setup.sql`
9. `tests/05_phase6_trigger_tests.sql` and `tests/06_phase6_security_tests.sql`

The holiday/audit setup preserves existing audit history when rerun. Create `RETAIL_CLERK` and `RETAIL_AUDITOR` locally with separate strong passwords before demonstrating their privileges; do not commit credentials.

## 1. Holidays: “upcoming month” logic
`pkg_security_rules.is_restricted_day` calculates the upcoming-month window from the base/current date:
- `v_next_month_start = TRUNC(ADD_MONTHS(v_base,1),'MM')` (first day of next month)
- `v_next_month_end = ADD_MONTHS(v_next_month_start,1)` (first day of month after next; exclusive)

The base date is `g_base_date`; when unset it falls back to the test date and then `SYSDATE`. The date being checked is the explicit argument, then `g_test_date`, then `SYSDATE`. Monday-Friday is denied first. On weekends, a date is denied as a holiday only if it matches a row in `HOLIDAYS` inside `[v_next_month_start, v_next_month_end)`. `ADD_MONTHS` handles month/year rollover (e.g., December to January). The package test-date variables make weekday/weekend/holiday cases reproducible.

## 2. Triggers: why compound trigger?
I used simple BEFORE/AFTER triggers for the reference tables (`CITY`, `BRANCH`, `CUSTOMER_TYPE`, `PAYMENT_METHOD`, `PRODUCT_LINE`) and a compound trigger for `SALE` and `SALE_LINE`. Together, these protect all seven Phase IV business tables.
The compound trigger coordinates statement timing: BEFORE STATEMENT checks the restriction, writes the denied audit record, and blocks forbidden DML; AFTER STATEMENT logs an allowed statement and its affected-row count. This also logs statements affecting zero rows. The compound trigger keeps shared state (`v_reason`, `v_op`, `v_blocked`, `v_rows`) safely in one object.

## 3. Auditing denied attempts (rolled back changes still logged)
Denied DML raises `RAISE_APPLICATION_ERROR` in the BEFORE trigger, which cancels the DML. To keep the audit record, `prc_audit_attempt` is an autonomous transaction (`PRAGMA AUTONOMOUS_TRANSACTION`) that inserts into `AUDIT_LOG` and issues `COMMIT` inside that autonomous transaction. The main transaction rollback/error does not undo the audit row. This is proven by denied tests followed by `SELECT * FROM audit_log WHERE result_status='DENIED'`.

## 4. Performance (SQL Trace + TKPROF)
Two transactions were traced:
- **Tx A (read-heavy):** branch sales aggregation (`SELECT ... GROUP BY branch_name`).
- **Tx B (DML + rollback):** simulated weekend-allowed insert into SALE then `ROLLBACK`.

Expected/observed comparison method (fill with your TKPROF numbers):
| Metric | Tx A (report) | Tx B (DML+rollback) | Comment |
|---|---:|---:|---|
| Parse count | from TKPROF | from TKPROF | DML may parse more statements (trigger/procedure context). |
| Execute count | from TKPROF | from TKPROF | Tx B executes INSERT/ROLLBACK; Tx A executes query. |
| Fetch count | from TKPROF | from TKPROF | Tx A fetches result rows; Tx B minimal fetch. |
| Elapsed/CPU | from TKPROF | from TKPROF | Compare after running on your machine. |

Based on TKPROF, improvements would include: ensure FK indexes exist (done in Phase 4), avoid full scans for repeated report filters (`branch_id`,`sale_date` index exists), and keep trigger logic lightweight (one restriction check per statement).

## 5. Access control
Role privileges are applied by `plsql/triggers/07_security_setup.sql`. The roles exist after that script runs; create local user accounts with unique private passwords and assign them as follows:
- `retail_app_role`: `CREATE SESSION`, DML on SALE/SALE_LINE, SELECT on reporting view, EXECUTE on `pkg_retail_sales`.
- `retail_bi_role`: `CREATE SESSION` and SELECT only on the two reporting views, for the planned read-only Power BI connection.
- `retail_clerk`: grant `retail_app_role`.
- `retail_bi`: grant `retail_bi_role` when setting up the dashboard.
- `retail_auditor`: grant only `CREATE SESSION` (no object grants) to prove blocked access. The bind-variable injection test is in `tests/06_phase6_security_tests.sql`; verify the privilege denial in a separate connection as `retail_auditor`.

Enforcement is by Oracle GRANTS/roles (least privilege). Triggers enforce business-time rule; privileges enforce who may attempt actions.

## 6. SQL injection
Injection risk exists where user input is concatenated into dynamic SQL. I demonstrated a safe procedure `prc_safe_sales_lookup` using bind variable (`EXECUTE IMMEDIATE ... USING p_branch_name`) and documented the vulnerable concatenation pattern. Test input `Alex' OR '1'='1` is treated as a literal bind value, not SQL code, so it cannot change query logic. Prevention: bind variables, no string-concatenated SQL, least privilege, input validation.

## 7. Testing weekday/weekend/holiday on a normal weekday
Because the rule depends on current date, I added `pkg_security_rules.g_test_date`. Tests set:
- `DATE '2026-07-06'` (Monday) => weekday denied for INSERT/UPDATE/DELETE.
- `DATE '2026-07-11'` (Saturday) => insert allowed (then rolled back).
- `DATE '2026-07-04'` (holiday in upcoming month window when evaluated from June context) => denied.

`tests/05_phase6_trigger_tests.sql` prints rule result and DBMS_OUTPUT expected/actual messages; audit queries prove logging.

## 8. Feedback
What worked well: autonomous audit logging made denied-attempt evidence reliable; compound trigger kept rule/audit logic centralized. Difficulty: making date-rule tests reproducible regardless of actual day and handling Oracle NLS weekday differences. With more time I would add a holiday admin package, automated unit test harness, and richer TKPROF comparison screenshots.

## Evidence checklist (capture after running the scripts)
- [ ] Weekday INSERT/UPDATE/DELETE denied
- [ ] Weekend INSERT allowed
- [ ] Holiday INSERT denied
- [ ] Audit log shows allowed/denied with DB user
- [ ] Clear denied error message
- [ ] TKPROF outputs for both transactions and the actual parse/execute/fetch/time comparison above (replace placeholders with measured values)
- [ ] SQL injection attempt fails / safe bind demo
- [ ] User without privileges blocked

The required `docs/phase6_report.pdf` has not been generated yet. Export it from this report only after inserting the TKPROF measurements and adding genuine screenshots. No TKPROF outputs are currently in `trace/`, so performance measurements are still pending and must not be estimated.
