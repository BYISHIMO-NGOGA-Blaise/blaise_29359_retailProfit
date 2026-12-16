# Phase VII innovation: Power BI dashboard

**Status: Power BI Desktop is installed from the Microsoft Store, and three individual visuals plus a multi-visual report-page preview have been captured.** The screenshots do not prove their data source or the Oracle connection. The Power BI version, Oracle refresh, and complete dashboard are not yet verified. Save the `.pbix` file locally and capture the finished report after testing against the local Oracle PDB.

## Planned dashboard

Use Power BI Desktop to explore Oracle sales and profitability views with:
- KPI cards for sales, COGS, gross income, and transaction count.
- A daily sales/gross-income trend.
- Gross-income comparisons by branch and product line.
- Date, branch, and product-line filters.

The Oracle database remains the source of truth. Use reporting views for analysis; PL/SQL, constraints, and triggers continue enforcing database rules.

## Connect Power BI to Oracle

1. In Power BI Desktop, note the version from **About**. The Microsoft Store build is already installed.
2. Confirm the Oracle PDB is open and the reporting views exist:
   - `BLAISE_ADMIN.VW_SALE_DETAILS`
   - `BLAISE_ADMIN.VW_BRANCH_PRODUCT_DAILY_SUMMARY`
3. Run [`plsql/triggers/07_security_setup.sql`](../plsql/triggers/07_security_setup.sql) as `BLAISE_ADMIN` in the project PDB. This creates `RETAIL_BI_ROLE` and grants it read access to the two views.
4. Have a database administrator create a dedicated `RETAIL_BI` account in the PDB and grant it `RETAIL_BI_ROLE`. Set the password privately in SQL Developer; do not put it in this repository or share it in chat. The setup script creates the role, not the account.
5. In Power BI Desktop choose **Home > Get data > Get data from another source > Database > Oracle database**. Use **Server** `localhost:1521/i_29359_blaise_retail_db` and select **Import**.
6. When prompted, choose **Database** authentication and enter the `RETAIL_BI` username and its private password. Do not use SYS/SYSDBA or `BLAISE_ADMIN`.
7. In Navigator, select `VW_BRANCH_PRODUCT_DAILY_SUMMARY` and `VW_SALE_DETAILS`; choose **Transform Data** to confirm columns and types, then **Close & Apply**.
8. The current Microsoft documentation says the built-in Oracle managed ODP.NET driver is the default for Import mode in Power BI Desktop from June 2026. If Power BI reports a missing Oracle provider, check **File > Options and settings > Options > Preview features** for **Enable using bundled Oracle Managed ODP Provider for Import Mode**, then restart Power BI. See Microsoft's [Oracle connector documentation](https://learn.microsoft.com/en-us/power-query/connectors/oracle-database).

## Build the report

Build the first dashboard with Power BI's built-in field summarization; no custom formulas are needed. Use `VW_BRANCH_PRODUCT_DAILY_SUMMARY` for the visuals:
- **Clustered column chart:** `BRANCH_NAME` on the X-axis, `PRODUCT_LINE_NAME` in the Legend, and `TOTAL_SALES` in Values. Set Values to **Sum**.
- **Cards:** add a Card visual for each of `TOTAL_SALES`, `TOTAL_COGS`, `TOTAL_GROSS_INCOME`, and `TRANSACTION_COUNT`. For each field, use **Sum**.
- **Daily trend:** `SALE_DATE` on the X-axis and `TOTAL_SALES` plus `TOTAL_GROSS_INCOME` in Values; use **Sum**.
- **Branch comparison:** `BRANCH_NAME` on the category axis and `TOTAL_GROSS_INCOME` in Values; use **Sum**.
- **Product-line comparison:** `PRODUCT_LINE_NAME` on the category axis and `TOTAL_GROSS_INCOME` in Values; use **Sum**.
- Add slicers for `SALE_DATE`, `BRANCH_NAME`, and `PRODUCT_LINE_NAME`; verify each slicer filters the visuals.

To add a field, select the visual and drag the field from the Data pane into the matching visual well. If Power BI shows a field menu, choose the aggregation above. Do not use **Don't summarize** for these additive totals.

Refresh the report and compare totals with Oracle queries in `queries/test_queries.sql`. Test weekday DML denial separately in SQL Developer; the dashboard is read-only and must not bypass Phase VI triggers. Save the report locally (for example, `innovation/RetailProfit.pbix`), capture genuine screenshots under `innovation/screenshots/`, and record the version and verification date below.

### Screenshots and report-page preview

[07_sales_by_branch_product_line.png](screenshots/07_sales_by_branch_product_line.png) shows a clustered-column chart of total sales by branch and product line. Rename the visual title in Power BI to **Sales by Branch and Product Line**. This cropped chart alone does not verify the Oracle connection or show a complete dashboard.

[08_sales_by_branch.png](screenshots/08_sales_by_branch.png) shows a pie chart of total sales by branch. It provides additional visual evidence for Giza, Alex, and Cairo sales share, but it also does not verify the Oracle connection or refresh and should not be presented as a complete dashboard.

[09_gross_income_by_branch.png](screenshots/09_gross_income_by_branch.png) shows a doughnut chart of summed total gross income by branch. The captured values show Giza at 5.27K, Alex at 5.06K, and Cairo at 5.06K, totaling 15.38K. This visual is additional evidence only and does not verify the Oracle connection or refresh.

[phase7_powerbi_report_preview.png](../screenshots/phase7_powerbi_report_preview.png) shows several visuals on a Power BI report page. It is a useful layout preview, but the capture is partial and does not verify the Oracle data source or refresh.

## Verification record

- Power BI Desktop version: **installed from Microsoft Store; version not yet recorded**
- Oracle connection and refresh: **not yet verified**
- Report file: **not present in the workspace**
- Screenshots: **three charts and one partial report-page preview captured; live connection and complete dashboard evidence still needed**

Do not mark this innovation complete until the report refreshes from the local PDB and the live demonstration succeeds.
