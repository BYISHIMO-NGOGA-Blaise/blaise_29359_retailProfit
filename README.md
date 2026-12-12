# Retail Sales and Profitability Monitoring System

**Student:** Blaise Byishimo Ngoga
**Student ID:** 29359 | **Group:** I
**Course:** INSY 8311 — Database Development with PL/SQL
**Instructor:** Eric Maniraguha
**Database:** Oracle Database 21c
**PDB:** `i_29359_blaise_retail_db`
**Repository:** [BYISHIMO-NGOGA-Blaise/blaise_29359_retailProfit](https://github.com/BYISHIMO-NGOGA-Blaise/blaise_29359_retailProfit)

## Problem and objectives

Retail managers need a dependable way to compare sales and gross income across branches, product lines, and dates. This project organizes transaction data in Oracle, validates business rules with SQL and PL/SQL, and prepares profitability information for review.

**Main objective:** Build a normalized Oracle database solution for loading, validating, and analyzing retail sales and gross profitability.

**Specific objectives:**
- Normalize the source transactions and document the physical schema.
- Load and clean the source data while validating relationships and row counts.
- Implement reusable sales procedures, lookup/calculation functions, a package, and analytic queries.
- Enforce database rules, audit allowed/denied attempts, and demonstrate least-privilege access.
- Connect an interactive reporting tool to real Oracle views. **Power BI is the planned innovation but is not yet built or verified as a live connection.**

## Data source

The project uses Fares Ashraf's *Supermarket Sales Dataset* (Version 2), from Kaggle. It is licensed under Apache 2.0 and contains 1,000 rows, 17 columns, and 140,285 bytes. The source CSV is in [data/raw/](data/raw/SuperMarket%20Analysis.csv); profiling and quality notes are in the [dataset card](data/dataset_card.md).

Dataset: [https://www.kaggle.com/datasets/faresashraf1001/supermarket-sales](https://www.kaggle.com/datasets/faresashraf1001/supermarket-sales)

## Business process

The process model was made in Lucidchart. [Open the published Phase I diagram](https://lucid.app/lucidchart/1e3c6019-2c9b-4b33-b22e-f6970620da7a/edit?viewport_loc=-29807%2C-254574%2C1968%2C1010%2C0_0&invitationId=inv_77917777-00f2-4f71-9d9d-9014f0ebc975). Confirm that the link opens for the examiner without requiring the author's login before submission.

## Database design

The final design separates cities, branches, customer types, payment methods, and product lines from sales and sale lines. The ERD, including its editable source, is [docs/design/erd.png](docs/design/erd.png) and [docs/design/erd_phase4.drawio](docs/design/erd_phase4.drawio). The [data dictionary](docs/design/data_dictionary.md) documents columns, keys, normalization, constraints, and foreign-key delete rules. See [docs/design/normalization.md](docs/design/normalization.md) for the UNF-to-3NF reasoning.

## How to run

Use your own local Oracle 21c instance. Substitute local file paths where needed. Never commit passwords or connection secrets. Run SQL scripts with **F5 (Run Script)** in SQL Developer unless the instructions below specify the SQL*Loader or Power BI workflow.

### 1. Create and verify the PDB

Follow [database/setup/README.md](database/setup/README.md). In summary, connect as SYSDBA to the local CDB root and run, in order:
1. `database/setup/01_create_pdb.sql`
2. `database/setup/02_create_user.sql`
3. `database/setup/03_tablespaces.sql`
4. `database/setup/04_archive_log.sql`
5. `database/setup/05_verify.sql`

The archive-log script checks the CDB setting. Do not change ARCHIVELOG mode on a shared lab server.

### 2. Create schema objects

Connect as `BLAISE_ADMIN` to the project PDB and run:
1. `database/ddl/01_create_tables.sql`
2. `database/ddl/02_constraints.sql`
3. `database/ddl/03_indexes.sql`
4. `database/ddl/04_views.sql`

### 3. Stage, clean, and load the data

Run `database/dml/05_staging_load.sql` for the SQL Developer Import Data instructions, then import `data/raw/SuperMarket Analysis.csv` into `STG_SUPERMARKET_SALES` as text. Confirm the staging count before continuing. Run:
1. `database/dml/06_clean.sql`
2. `database/dml/07_load_tables.sql`

### 4. Validate Phase IV

Run `database/tests/08_constraint_tests.sql`, `database/tests/09_cascade_tests.sql`, and `database/tests/10_validation.sql`. Then run the queries in `queries/test_queries.sql`; use `queries/explain_plan_index_demo.sql` for the index-plan comparison.

### 5. Compile and test Phase V PL/SQL

Connect as `BLAISE_ADMIN`. Run:
1. `plsql/procedures/00_create_support_tables.sql`
2. `plsql/functions/01_fn_get_branch_id.sql` through `05_fn_is_valid_rating.sql`
3. `plsql/procedures/01_prc_register_sale.sql` through `04_prc_bulk_check_sales.sql`
4. `plsql/packages/01_pkg_retail_sales_spec.sql`, then `02_pkg_retail_sales_body.sql`
5. `tests/01_compile_check.sql` through `04_package_tests.sql`
6. The five SQL files in `plsql/analytics/`

### 6. Install and test Phase VI

Follow the run order in [docs/phase6_report.md](docs/phase6_report.md), then run `tests/05_phase6_trigger_tests.sql` and `tests/06_phase6_security_tests.sql`. For the access-control demonstration, create local `RETAIL_CLERK` and `RETAIL_AUDITOR` users with private passwords; grant the application role to the clerk and only `CREATE SESSION` to the auditor. Do not commit credentials.

The SQL Trace script is `trace/01_trace_setup_and_runs.sql`. The TKPROF output files and measured comparison must be generated on the local Oracle instance; they are not currently present in `trace/`.

### 7. Innovation status

The chosen innovation is a Power BI dashboard connected to Oracle. Power BI Desktop is installed, and one branch/product-line chart screenshot has been captured. The Oracle connection, refresh, and complete dashboard have **not** been verified. See [innovation/README.md](innovation/README.md) for the connection and report-building steps. Do not describe the dashboard as live until you have connected and tested it yourself.

### 8. Presentation draft

The editable [10-slide presentation](docs/presentation/I_29359_Blaise_RetailProfit_presentation.pptx) is a draft. It explicitly marks the Power BI live demo as incomplete; build and verify that innovation before treating the deck as final.

## PL/SQL, triggers, and security

Phase V provides procedures for registering sales, updating sale status, synchronizing product lines, and bulk-checking sale lines; functions provide lookups, validation, and calculations; `PKG_RETAIL_SALES` groups sales operations. The analytics folder contains five ranking, running-total, comparison, moving-average, and contribution-share queries.

Phase VI applies weekday/upcoming-month holiday rules across the seven business tables, audits allowed and denied DML, demonstrates bind-variable dynamic SQL, and defines least-privilege roles. The innovation must read Oracle views and must not replace or bypass database-enforced rules.

## Data pipeline

The eight-stage diagram is available as a [PNG preview](docs/pipeline/data_pipeline.png), a [Lucidchart view link](https://lucid.app/lucidchart/db1479f6-1a75-4e5e-9b33-5c66ad395392/view?referringApp=visual+studio+code), and an [edit link](https://lucid.app/lucidchart/db1479f6-1a75-4e5e-9b33-5c66ad395392/edit?referringApp=visual+studio+code). It traces the Kaggle CSV through quality checks, normalization, PDB setup, staging/cleaning/loading, PL/SQL, security/auditing, planned Power BI, and current SQL-based results. The innovation stage is explicitly marked pending. Confirm the examiner has view access to the Lucidchart document.

## Challenges and future work

The source stores dates, times, and numeric measures as text; these are staged as text, checked, and converted during final loading. Normalizing lookup values required separating repeated branch, city, customer, payment, and product-line attributes. Oracle-specific challenges included PDB-scoped setup, NLS-sensitive conversions, trigger date testing, and preserving denied-attempt audit entries after the business transaction is rejected.

Next, build and test the live Power BI connection using a read-only account, add genuine dashboard screenshots, and record the Power BI version. Also complete the separate clerk/auditor access test, produce both TKPROF outputs and measurements, and regenerate the Phase VI PDF with evidence. Longer term, a richer local retailer dataset with inventory and discount fields would enable stock and discount analysis that the current sample cannot support.

## Repository map

- `data/` — raw dataset and dataset card.
- `database/` — PDB setup, schema DDL, loading, and validation scripts.
- `docs/` — proposal, research, process-model link, design, pipeline, presentation, and Phase VI report.
- `plsql/` — procedures, functions, package, triggers, and analytics.
- `queries/`, `tests/`, `trace/` — analysis, test scripts, and performance-trace workflow.
- `innovation/` — Power BI connection plan; live report and screenshots remain to be added.
- `screenshots/` — evidence captured from local Oracle runs.

## References

Ashraf, F. (2024). *Supermarket sales dataset* (Version 2) [Data set]. Kaggle. https://www.kaggle.com/datasets/faresashraf1001/supermarket-sales

Gaur, V., Fisher, M. L., & Raman, A. (2005). An econometric analysis of inventory turnover performance in retail services. *Management Science, 51*(2), 181–194. https://doi.org/10.1287/mnsc.1040.0298

Grewal, D., Roggeveen, A. L., & Nordfält, J. (2017). The future of retailing. *Journal of Retailing, 93*(1), 1–6. https://doi.org/10.1016/j.jretai.2016.12.008

Microsoft. (n.d.). *Power Query Oracle database connector*. Microsoft Learn. https://learn.microsoft.com/en-us/power-query/connectors/oracle-database

Oracle. (2024). *Database PL/SQL language reference* (21c). https://docs.oracle.com/en/database/oracle/oracle-database/21/lnpls/index.html

Shopify. (n.d.). *Shopify analytics*. Shopify Help Center. https://help.shopify.com/en/manual/reports-and-analytics/shopify-reports

U.S. Census Bureau. (n.d.). *Retail trade surveys*. https://www.census.gov/retail/index.html
