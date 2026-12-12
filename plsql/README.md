# Phase V - PL/SQL Development
**Student:** Blaise Byishimo Ngoga | **ID:** 29359 | **Group:** I  
**Project:** Retail Sales and Profitability Monitoring System | **PDB:** `i_29359_blaise_retail_db`

## Design questions

### 1. Which business problem does each procedure/function solve, and why should that logic live in the database rather than in the application?
| Object | Type | Business problem solved | Why in DB |
|---|---|---|---|
| `fn_get_branch_id` | Function (lookup) | Resolves a branch name to `branch_id` so sales can be linked correctly. | Centralizes lookup rule; all callers use same canonical ID. |
| `fn_sale_exists` | Function (validation) | Checks whether an invoice already exists before insert. | Prevents duplicate invoices consistently regardless of calling app. |
| `fn_calc_gross_income` | Function (calculation) | Calculates gross income (`unit_price * quantity * margin factor`) / validates expected gross income. | One formula in DB avoids inconsistent calculations across apps/reports. |
| `fn_get_branch_total_sales` | Function (calculation/lookup) | Returns total sales amount for a branch for reporting/validation. | Aggregation runs close to data and is reusable in SQL/PLSQL. |
| `fn_is_valid_rating` | Function (validation) | Validates rating is within allowed range (0-10). | Enforces same business rule everywhere. |
| `prc_register_sale` | Procedure | Registers a validated sale (SALE + SALE_LINE) as one business transaction. | Data-change logic, FK lookups, validation, and atomic insert must be protected at DB layer. |
| `prc_update_sale_status` | Procedure | Cancels/reactivates a sale with controlled status change. | Prevents invalid status values and centralizes update rule. |
| `prc_sync_product_line` | Procedure | Finds or creates a product line and returns its ID. | Avoids duplicate reference rows and gives one controlled upsert path. |
| `prc_bulk_check_sales` | Procedure | Scans many sale lines with an explicit cursor/BULK COLLECT and logs calculation mismatches. | Batch validation runs efficiently near data; uses FORALL bulk DML. |
| `pkg_retail_sales` | Package | Groups sale registration/status/summary operations; hides internal validation helper. | One API surface, shared state/types, private helper not exposed. |

Database logic ensures rules apply for SQL Developer, future apps, Power BI refresh jobs, and imports.

### 2. How will your code keep working if the data type or size of a column changes later?
I use `%TYPE` for parameters/variables tied to columns (e.g., `sale.sale_id%TYPE`, `sale_line.unit_price%TYPE`), `%ROWTYPE` where a whole row is needed, and table-column anchored declarations in cursors. I avoid hardcoded sizes like `VARCHAR2(20)` for table columns except user-message outputs. If a column size/type changes, recompilation against the updated table keeps declarations aligned.

### 3. Which values in your code might change in the future, and how will you avoid writing them directly into the code?
Changeable values include allowed sale statuses, rating min/max, default status, tax rate (5%), and processing limits. I define constants in package/spec or procedure declarative sections (`c_status_active CONSTANT ...`, `c_rating_min CONSTANT ...`, `c_tax_rate CONSTANT ...`) and reuse them. Messages are centralized in exception handlers. No magic status/rate literals are scattered through logic.

### 4. Which Oracle errors can each subprogram raise, and how will you turn them into messages a user can understand?
| Subprogram | Possible Oracle/user errors | Handling/message |
|---|---|---|
| `fn_get_branch_id` | `NO_DATA_FOUND`, `TOO_MANY_ROWS` | Returns NULL / clear message via exception; caller gets "Branch not found". |
| `fn_sale_exists` | `VALUE_ERROR` | Returns FALSE/0 and logs message. |
| `fn_calc_gross_income` | `ZERO_DIVIDE`, `VALUE_ERROR` | Raises user-defined `e_invalid_amount` with readable message. |
| `fn_get_branch_total_sales` | `NO_DATA_FOUND` | Returns 0 for no rows. |
| `fn_is_valid_rating` | `VALUE_ERROR` | Returns FALSE. |
| `prc_register_sale` | `DUP_VAL_ON_INDEX` (ORA-00001), `ORA-02291` FK, `VALUE_ERROR`, user-defined validation errors | Maps to "Invoice already exists", "Invalid branch/customer/payment/product reference", "Invalid number/date/rating input", or specific validation message; rolls back to savepoint. |
| `prc_update_sale_status` | `NO_DATA_FOUND` (custom), `VALUE_ERROR` | "Sale not found" / "Invalid status". |
| `prc_sync_product_line` | `DUP_VAL_ON_INDEX` | Handles race by re-selecting existing row. |
| `prc_bulk_check_sales` | `ORA-06502`, cursor/query errors | Logs error, continues/terminates safely with message. |
| Package subprograms | Same as above | User-defined exceptions (`e_invalid_input`, `e_not_found`, `e_duplicate_sale`) mapped by `SQLCODE`/`SQLERRM` into friendly `DBMS_OUTPUT`/OUT messages. |

Every subprogram has `EXCEPTION WHEN ... THEN` and an `OTHERS` fallback that reports `SQLCODE` and context.

### 5. Where should each COMMIT happen: inside the procedure or in the program that calls it? Why?
For this project, the **caller controls COMMIT/ROLLBACK**. Procedures perform validation and DML, then return success/error messages; on failure they `ROLLBACK TO SAVEPOINT` to undo partial work. This keeps `prc_register_sale` atomic (SALE + SALE_LINE together) while letting a calling script/test decide whether to commit. A COMMIT inside a procedure would make it impossible for the caller to roll back a larger business transaction. The test scripts explicitly issue `COMMIT` or `ROLLBACK` to prove behavior.

### 6. What does each window-function result tell you about your business, and what decision could someone make from it?
| Query | Window function | Business meaning | Decision |
|---|---|---|---|
| Branch gross-income ranking | `RANK()/DENSE_RANK() OVER (ORDER BY SUM(gross_income) DESC)` | Shows which branch generates highest gross income. | Prioritize high performers for best-practice sharing; investigate low-ranked branches. |
| Running daily sales total | `SUM(...) OVER (ORDER BY sale_date ROWS UNBOUNDED PRECEDING)` | Shows cumulative sales growth over time. | Detect periods of slow growth and plan promotions. |
| Sale vs previous sale in branch | `LAG(gross_income) OVER (PARTITION BY branch ORDER BY sale_date, sale_id)` | Compares each sale's gross income to prior sale in same branch. | Spot sudden drops/spikes and investigate causes. |
| Moving average rating by branch | `AVG(rating) OVER (PARTITION BY branch ORDER BY sale_date ROWS BETWEEN 2 PRECEDING AND CURRENT ROW)` | Smooths rating trend. | Trigger service-quality review when moving average declines. |
| Product-line share within branch | `RATIO_TO_REPORT(SUM(gross_income)) OVER (PARTITION BY branch)` | Shows each product line's contribution to branch gross income. | Adjust stock/promotions toward profitable product lines. |

### 7. How will you prove that every object you created compiled without errors?
After compiling each script in SQL Developer, I run:
```sql
SELECT object_name, object_type, status
FROM user_objects
WHERE object_name IN ('FN_GET_BRANCH_ID','FN_SALE_EXISTS','FN_CALC_GROSS_INCOME','FN_GET_BRANCH_TOTAL_SALES','FN_IS_VALID_RATING',
'PRC_REGISTER_SALE','PRC_UPDATE_SALE_STATUS','PRC_SYNC_PRODUCT_LINE','PRC_BULK_CHECK_SALES','PKG_RETAIL_SALES')
ORDER BY object_type, object_name;
```
and `SELECT * FROM user_errors WHERE name = '<OBJECT>' ORDER BY sequence;` for any invalid object. Screenshots show `VALID` status and PDB name.

### 8. What naming convention will you use for procedures, functions, packages, cursors, exceptions, parameters and variables, and why does a convention matter?
| Element | Convention | Example |
|---|---|---|
| Procedure | `prc_<verb>_<noun>` | `prc_register_sale` |
| Function | `fn_<verb/result>_<noun>` | `fn_calc_gross_income` |
| Package | `pkg_<domain>` | `pkg_retail_sales` |
| Cursor | `c_<name>` | `c_sale_lines` |
| Exception | `e_<meaning>` | `e_invalid_input` |
| IN parameter | `p_<name>` | `p_sale_id` |
| OUT parameter | `o_<name>` or `p_<name>_out` | `o_message` |
| IN OUT parameter | `io_<name>` | `io_product_line_id` |
| Local variable | `v_<name>` | `v_branch_id` |
| Constant | `c_<name>` or `k_<name>` | `k_status_active` |
| Type | `t_<name>` | `t_sale_line_tab` |

A convention makes ownership/intent obvious, prevents name collisions with columns, speeds code review, and reduces bugs when multiple scripts are maintained.
