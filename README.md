# Retail Sales and Profitability Monitoring System

**Student:** Blaise Byishimo Ngoga
**Student ID:** 29359 | **Group:** I
**Course:** INSY 8311 — Database Development with PL/SQL
**Instructor:** Eric Maniraguha
**Database:** Oracle Database 21c
**PDB:** `i_29359_blaise_retail_db`
**Repository:** [BYISHIMO-NGOGA-Blaise/blaise_29359_retailProfit](https://github.com/BYISHIMO-NGOGA-Blaise/blaise_29359_retailProfit)

## Project status

The repository includes scripts for the Oracle schema, data loading, PL/SQL routines, analytics, trigger-based auditing, and tests. Run them against the project PDB to verify database behavior. Current submission gaps:

- The Power BI report has visual previews, but its Oracle connection and refresh are not verified; no `.pbix` file is included.
- SQL Trace has a setup script, but TKPROF output and measured comparisons are not included.
- The Phase VI PDF export is pending.
- Some test evidence still needs retaking. See the [evidence checklist](screenshots/README.md) for the exact results required and their current status.

## Phase status

| Phase | Main artifact(s) in repo | Status |
|---|---|---|
| 0 | [Proposal](docs/proposal/phase0_proposal.md), [research log](docs/research/research_log.md), [registration row](docs/proposal/registration_row.md) | Present |
| 1 | [BPM diagram PDF](docs/design/business_process_diagram.pdf), [Lucidchart link](https://lucid.app/lucidchart/1e3c6019-2c9b-4b33-b22e-f6970620da7a/edit?viewport_loc=-29807%2C-254574%2C1968%2C1010%2C0_0&invitationId=inv_77917777-00f2-4f71-9d9d-9014f0ebc975) | Present (verify public access) |
| 2 | [Normalization](docs/design/normalization.md), [data dictionary](docs/design/data_dictionary.md), [dataset card](data/dataset_card.md) | Present |
| 3 | [PDB setup scripts](database/setup/), setup/evidence screenshots | Present |
| 4 | [DDL/DML/validation scripts](database/), [ERD](docs/design/erd.png), load/constraint evidence | Present; some evidence retakes pending |
| 5 | [PL/SQL procedures/functions/package/analytics](plsql/), [tests](tests/) | Present; procedure-test evidence incomplete |
| 6 | [Triggers/security scripts](plsql/triggers/), [Phase VI report](docs/phase6_report.md), [trace setup](trace/01_trace_setup_and_runs.sql) | Present; TKPROF/PDF/auditor evidence pending |
| 7 | [Pipeline](docs/pipeline/data_pipeline.png), [innovation](innovation/README.md), [presentation draft](docs/presentation/I_29359_Blaise_RetailProfit_presentation.pptx) | Draft/partial; live Power BI not verified |

## Course phase briefs

These eight PDFs at the repository root are the course assignment briefs, not completed student phase reports. They are kept as project references:

| Phase | Document |
|---|---|
| 0 | [Research and Proposal](Phase0_Research_and_Proposal.pdf) |
| 1 | [Business Process Modeling](Phase1_Business_Process_Modeling.pdf) |
| 2 | [Data Sourcing and Normalization](Phase2_Data_Sourcing_and_Normalization.pdf) |
| 3 | [Database Creation](Phase3_Database_Creation.pdf) |
| 4 | [Tables and Data Loading](Phase4_Tables_and_Data_Loading.pdf) |
| 5 | [PL/SQL Development](Phase5_PLSQL_Development.pdf) |
| 6 | [Advanced Programming and Auditing](Phase6_Advanced_Programming_and_Auditing.pdf) |
| 7 | [Documentation, Innovation, and Presentation](Phase7_Documentation_Innovation_and_Presentation.pdf) |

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

The project uses Fares Ashraf's *Supermarket Sales Dataset* (Version 2), from Kaggle. It is licensed under Apache 2.0 and contains 1,000 rows, 17 columns, and 140,285 bytes. The [raw CSV](data/raw/SuperMarket%20Analysis.csv) is kept unchanged; profiling and quality notes are in the [dataset card](data/dataset_card.md).

Dataset: [https://www.kaggle.com/datasets/faresashraf1001/supermarket-sales](https://www.kaggle.com/datasets/faresashraf1001/supermarket-sales)

## Phase I – Business Process Modeling

The modeled process is the retail sale-to-profitability workflow: a customer purchase is recorded at a branch (product line, quantity, unit price, payment method, and customer type), the transaction is validated and stored, and management later reviews aggregated sales and gross income by branch, product line, and date.

- **Modeling tool:** Lucidchart (BPMN/UML swimlane diagram).
- **Published diagram:** [Open the Phase I business process diagram](https://lucid.app/lucidchart/1e3c6019-2c9b-4b33-b22e-f6970620da7a/edit?viewport_loc=-29807%2C-254574%2C1968%2C1010%2C0_0&invitationId=inv_77917777-00f2-4f71-9d9d-9014f0ebc975). Confirm that the link opens for the examiner before submission.
- **Local diagram export:** [docs/design/business_process_diagram.pdf](docs/design/business_process_diagram.pdf).
- **Supporting explanation:** A separate business-process explanation PDF is not currently included. Test the Lucidchart link in a private browser window before submission.

## Database design

The final design separates cities, branches, customer types, payment methods, and product lines from sales and sale lines. The ERD, including its editable source, is [docs/design/erd.png](docs/design/erd.png) and [docs/design/erd_phase4.drawio](docs/design/erd_phase4.drawio). The [data dictionary](docs/design/data_dictionary.md) documents columns, keys, normalization, constraints, and foreign-key delete rules. See [docs/design/normalization.md](docs/design/normalization.md) for the UNF-to-3NF reasoning. The physical dictionary includes `STG_SUPERMARKET_SALES`, but the ERD shows only the seven final business tables; reconcile this before submission if the staging table is expected in the Phase IV ERD.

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

The planned innovation is a Power BI dashboard connected to Oracle views. Three chart screenshots and a partial multi-visual report-page preview have been captured, but they do not prove an Oracle connection or refresh. The complete live report and `.pbix` file are not yet available. See [innovation/README.md](innovation/README.md) for setup and verification steps; do not describe the dashboard as live until it has been tested.

### 8. Presentation draft

The editable [10-slide presentation](docs/presentation/I_29359_Blaise_RetailProfit_presentation.pptx) is a draft. It explicitly marks the Power BI live demo as incomplete; build and verify that innovation before treating the deck as final.

## PL/SQL, triggers, and security

Phase V provides procedures for registering sales, updating sale status, synchronizing product lines, and bulk-checking sale lines; functions provide lookups, validation, and calculations; `PKG_RETAIL_SALES` groups sales operations. The analytics folder contains five ranking, running-total, comparison, moving-average, and contribution-share queries.

Phase VI applies weekday/upcoming-month holiday rules across the seven business tables, audits allowed and denied DML, demonstrates bind-variable dynamic SQL, and defines least-privilege roles. The innovation must read Oracle views and must not replace or bypass database-enforced rules.

## Data pipeline

The eight-stage diagram is available as a [PNG preview](docs/pipeline/data_pipeline.png) and an [editable Lucidchart data-pipeline diagram](https://lucid.app/lucidchart/db1479f6-1a75-4e5e-9b33-5c66ad395392/edit?viewport_loc=-6%2C100%2C1509%2C774%2Cpage1&invitationId=inv_40cae8b7-81b2-41d1-ad98-3f6c24bb2421). It traces the Kaggle CSV through quality checks, normalization, PDB setup, staging/cleaning/loading, PL/SQL, security/auditing, planned Power BI, and current SQL-based results. The Power BI stage remains pending.

## Challenges and future work

The source stores dates, times, and numeric measures as text; these are staged as text, checked, and converted during final loading. Normalizing lookup values required separating repeated branch, city, customer, payment, and product-line attributes. Oracle-specific challenges included PDB-scoped setup, NLS-sensitive conversions, trigger date testing, and preserving denied-attempt audit entries after the business transaction is rejected.

Next, complete the remaining evidence items listed in [screenshots/README.md](screenshots/README.md), including the Phase IV index-plan comparison and referential-action retakes, remaining Phase V procedure-test output, and Phase VI security evidence, TKPROF measurements, and PDF report. Then test Power BI refresh with a read-only account, capture the complete live report page, and record the Power BI version. Longer term, a richer local retailer dataset with inventory and discount fields would enable stock and discount analysis that the current sample cannot support.

## Repository map

- `data/` — raw dataset and dataset card.
- `database/` — PDB setup, schema DDL, loading, and validation scripts.
- `docs/` — proposal, research, Phase I diagram export, design, pipeline, presentation, and the Phase VI report (Markdown only; the required `phase6_report.pdf` export is pending).
- `plsql/` — procedures, functions, package, triggers, and analytics.
- `queries/`, `tests/`, `trace/` — analysis, test scripts, and the performance-trace workflow (TKPROF output files still need to be generated).
- `innovation/` — Power BI connection plan and chart screenshots; the `.pbix` report and live-connection evidence are still missing.
- `screenshots/` — Oracle test evidence and a partial Power BI report-page preview.

## References

Ashraf, F. (2024). *Supermarket sales dataset* (Version 2) [Data set]. Kaggle. https://www.kaggle.com/datasets/faresashraf1001/supermarket-sales

Gaur, V., Fisher, M. L., & Raman, A. (2005). An econometric analysis of inventory turnover performance in retail services. *Management Science, 51*(2), 181–194. https://doi.org/10.1287/mnsc.1040.0298

Grewal, D., Roggeveen, A. L., & Nordfält, J. (2017). The future of retailing. *Journal of Retailing, 93*(1), 1–6. https://doi.org/10.1016/j.jretai.2016.12.008

Microsoft. (n.d.). *Power Query Oracle database connector*. Microsoft Learn. https://learn.microsoft.com/en-us/power-query/connectors/oracle-database

Oracle. (2024). *Database PL/SQL language reference* (21c). https://docs.oracle.com/en/database/oracle/oracle-database/21/lnpls/index.html

Shopify. (n.d.). *Shopify analytics*. Shopify Help Center. https://help.shopify.com/en/manual/reports-and-analytics/shopify-reports

U.S. Census Bureau. (n.d.). *Retail trade surveys*. https://www.census.gov/retail/index.html
