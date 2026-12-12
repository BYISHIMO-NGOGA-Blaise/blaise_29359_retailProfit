# Phase IV - Data Dictionary (Retail Sales and Profitability Monitoring System)

**Student:** Blaise Byishimo Ngoga | **ID:** 29359 | **Group:** I | **PDB:** `i_29359_blaise_retail_db`

This document updates the Phase II logical design into the Phase IV physical Oracle design. It defines every table, justifies design choices, lists column-level data types/constraints, and records foreign-key delete rules.

## 1. Table design and justification

| Table | Purpose (real-world entity/event) | Normalization / why this table exists | Key choice |
|---|---|---|---|
| `STG_SUPERMARKET_SALES` | Temporary staging copy of the raw CSV row as received. | Not a business entity table; intentionally denormalized/text-typed so raw rows load without rejection (Task 7). It is cleaned then moved into 3NF tables. | No business PK; `source_row_num` keeps load order for duplicate checks. |
| `CITY` | Stores a city where a branch operates. | Removes transitive dependency `branch_name -> city_name` from sale records (3NF). City name is stored once. | Surrogate `city_id` IDENTITY PK; `city_name` UNIQUE natural alternate key. |
| `BRANCH` | Stores a supermarket branch. | Separates branch entity from sale transactions; each branch belongs to one city (3NF). Prevents repeating branch/city pairs in SALE. | Surrogate `branch_id` PK; `branch_name` UNIQUE; `city_id` FK. |
| `CUSTOMER_TYPE` | Stores customer segment labels (`Member`, `Normal`). | Reference/lookup table for controlled values used by sales; avoids repeating inconsistent text labels. | Surrogate `customer_type_id` PK; name UNIQUE. |
| `PAYMENT_METHOD` | Stores payment method labels (`Cash`, `Credit card`, `Ewallet`). | Reference/lookup table for controlled values; supports consistent reporting and FK validation. | Surrogate `payment_method_id` PK; name UNIQUE. |
| `PRODUCT_LINE` | Stores product category sold (source has categories, not individual products). | Reference/lookup table separating category from transaction line measures (3NF). | Surrogate `product_line_id` PK; name UNIQUE. |
| `SALE` | Stores one sales transaction/invoice event. | Holds invoice-level attributes dependent on `sale_id` only (date/time/branch/customer type/gender/payment/rating/status). No product-line measures repeated here. | Natural/business PK `sale_id` (Invoice ID from source, unique). |
| `SALE_LINE` | Stores the line-level commercial measures for a sale. | Separates line measures from invoice header; depends on `sale_line_id` and references `sale_id`. Current source yields 1 line per sale, but design supports future multi-line invoices without redesign. | Surrogate `sale_line_id` PK; UNIQUE(`sale_id`,`product_line_id`) prevents duplicate same-product line per invoice. |

## 2. Column data dictionary

### STG_SUPERMARKET_SALES (staging)
| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| invoice_id | VARCHAR2(50) | Yes | — | Raw Invoice ID text as loaded; kept nullable in staging so bad rows are not rejected. |
| branch | VARCHAR2(50) | Yes | — | Raw branch label from CSV. |
| city | VARCHAR2(50) | Yes | — | Raw city label from CSV. |
| customer_type | VARCHAR2(30) | Yes | — | Raw customer segment text. |
| gender | VARCHAR2(20) | Yes | — | Raw gender text. |
| product_line | VARCHAR2(100) | Yes | — | Raw product category text. |
| unit_price | VARCHAR2(30) | Yes | — | Raw unit price text; converted to NUMBER in load step. |
| quantity | VARCHAR2(30) | Yes | — | Raw quantity text; converted to NUMBER. |
| tax_5pct | VARCHAR2(30) | Yes | — | Raw tax amount text. |
| sales | VARCHAR2(30) | Yes | — | Raw sales amount text. |
| sale_date | VARCHAR2(30) | Yes | — | Raw date text (`M/D/YYYY`); parsed to DATE during load. |
| sale_time | VARCHAR2(30) | Yes | — | Raw time text (`H:MM:SS AM/PM`); normalized to HH24:MI:SS. |
| payment | VARCHAR2(30) | Yes | — | Raw payment method text. |
| cogs | VARCHAR2(30) | Yes | — | Raw COGS text. |
| gross_margin_pct | VARCHAR2(30) | Yes | — | Raw gross margin % text; validated but not stored in 3NF final tables (constant/derived). |
| gross_income | VARCHAR2(30) | Yes | — | Raw gross income text. |
| rating | VARCHAR2(30) | Yes | — | Raw rating text. |
| source_row_num | NUMBER(10) | Yes | — | Source/load row number for traceability and duplicate-resolution decisions. |
| load_ts | DATE | Yes | DEFAULT SYSDATE | Load timestamp for audit/debug of staging load. |

### CITY
| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| city_id | NUMBER(10) | No | PK (`pk_city`), IDENTITY | Surrogate identifier; stable key for FKs; generated to avoid manual key errors. |
| city_name | VARCHAR2(50) | No | NOT NULL, UNIQUE (`uq_city_name`) | Official city name from source; required and unique to prevent duplicate city master rows. |

### BRANCH
| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| branch_id | NUMBER(10) | No | PK (`pk_branch`), IDENTITY | Surrogate branch identifier used by SALE. |
| branch_name | VARCHAR2(20) | No | NOT NULL, UNIQUE (`uq_branch_name`) | Branch label (A/B/C equivalent in source names Alex/Cairo/Giza); unique business label. |
| city_id | NUMBER(10) | No | NOT NULL, FK (`fk_branch_city`) -> CITY(city_id), NO ACTION | Each branch must belong to an existing city; NO ACTION prevents deleting a city still referenced by branches. |

### CUSTOMER_TYPE
| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| customer_type_id | NUMBER(10) | No | PK (`pk_customer_type`), IDENTITY | Surrogate key for customer segment lookup. |
| customer_type_name | VARCHAR2(30) | No | NOT NULL, UNIQUE (`uq_customer_type_name`) | Segment label (Member/Normal); unique controlled value. |

### PAYMENT_METHOD
| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| payment_method_id | NUMBER(10) | No | PK (`pk_payment_method`), IDENTITY | Surrogate key for payment lookup. |
| payment_method_name | VARCHAR2(30) | No | NOT NULL, UNIQUE (`uq_payment_method_name`) | Payment method label; unique controlled value. |

### PRODUCT_LINE
| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| product_line_id | NUMBER(10) | No | PK (`pk_product_line`), IDENTITY | Surrogate key for product category. |
| product_line_name | VARCHAR2(60) | No | NOT NULL, UNIQUE (`uq_product_line_name`) | Product category name; unique so reports aggregate consistently. |

### SALE
| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| sale_id | VARCHAR2(20) | No | PK (`pk_sale`) | Invoice ID from source; natural business identifier and duplicate-invoice guard. |
| sale_date | DATE | No | NOT NULL, CHECK (`ck_sale_date_range`) | Transaction date; CHECK limits dates to realistic project range (>=2018-01-01, <2031-01-01). |
| sale_time | VARCHAR2(8) | No | NOT NULL, CHECK (`ck_sale_time_fmt`) | Transaction time normalized as HH24:MI:SS; CHECK enforces format. VARCHAR2 used because source has time-only value. |
| branch_id | NUMBER(10) | No | NOT NULL, FK (`fk_sale_branch`) -> BRANCH(branch_id), NO ACTION | Branch where sale occurred; required for branch profitability reporting. |
| customer_type_id | NUMBER(10) | No | NOT NULL, FK (`fk_sale_customer_type`) -> CUSTOMER_TYPE(customer_type_id), NO ACTION | Customer segment for the sale; required for segmentation analysis. |
| gender | VARCHAR2(10) | No | NOT NULL, CHECK (`ck_sale_gender`) | Gender value recorded in source; CHECK restricts to known source values (`Male`,`Female`). |
| payment_method_id | NUMBER(10) | Yes | FK (`fk_sale_payment_method`) -> PAYMENT_METHOD(payment_method_id), ON DELETE SET NULL | Payment method used; nullable to support ON DELETE SET NULL rule demonstration while preserving sale history. |
| rating | NUMBER(3,1) | No | NOT NULL, CHECK (`ck_sale_rating`) | Customer rating (source scale 1-10, decimals allowed); CHECK enforces 0-10 boundary. |
| sale_status | VARCHAR2(12) | No | NOT NULL, DEFAULT `'ACTIVE'`, CHECK (`ck_sale_status`) | Supports controlled cancellation/archive handling; DEFAULT makes new rows active; CHECK prevents invalid statuses. |
| created_on | DATE | No | NOT NULL, DEFAULT SYSDATE | Row creation timestamp for load/audit traceability. |

### SALE_LINE
| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| sale_line_id | NUMBER(10) | No | PK (`pk_sale_line`), IDENTITY | Surrogate line identifier. |
| sale_id | VARCHAR2(20) | No | NOT NULL, FK (`fk_sale_line_sale`) -> SALE(sale_id), ON DELETE CASCADE | Parent invoice reference; CASCADE removes line rows when a sale is intentionally deleted. |
| product_line_id | NUMBER(10) | No | NOT NULL, FK (`fk_sale_line_product_line`) -> PRODUCT_LINE(product_line_id), NO ACTION | Product category sold; required for product-line profitability analysis. |
| unit_price | NUMBER(10,2) | No | NOT NULL, CHECK (`ck_sale_line_unit_price`) | Unit selling price; must be positive. |
| quantity | NUMBER(10) | No | NOT NULL, CHECK (`ck_sale_line_quantity`) | Units sold; must be positive integer count. |
| tax_amount | NUMBER(12,4) | No | NOT NULL, CHECK (`ck_sale_line_tax`) | Tax amount; non-negative numeric measure from source. |
| sales_amount | NUMBER(12,4) | No | NOT NULL, CHECK (`ck_sale_line_sales`) | Sales total; non-negative numeric measure. |
| cogs | NUMBER(12,4) | No | NOT NULL, CHECK (`ck_sale_line_cogs`) | Cost of goods sold; non-negative numeric measure. |
| gross_income | NUMBER(12,4) | No | NOT NULL, CHECK (`ck_sale_line_gross`) | Gross income; non-negative numeric measure used for profitability reporting. |
| (sale_id, product_line_id) | — | — | UNIQUE (`uq_sale_line_sale_product`) | Prevents duplicate product-line rows for the same invoice in this model. |

## 3. Foreign-key decision table (Task 4)

| Rule | Oracle support | What happens when the parent changes | When and why to apply it |
|---|---|---|---|
| ON DELETE CASCADE | Supported | Oracle automatically deletes matching child rows when the parent row is deleted. | Use when child rows have no business meaning without the parent (e.g., order lines cannot exist without the order). |
| ON DELETE SET NULL | Supported (FK column must be nullable) | Oracle deletes the parent and sets the child FK column to NULL for matching rows. | Use when the child record should remain for history but the parent reference is optional/removable (e.g., supplier removed but product record remains). |
| NO ACTION / RESTRICT | NO ACTION is Oracle's default (no clause written). The RESTRICT keyword is not supported in Oracle; it exists in MySQL and PostgreSQL. | Oracle rejects the parent delete/update if child rows still reference it (integrity error). | Use when child history must be preserved and deleting a referenced parent would break audit/business history. |
| ON UPDATE CASCADE | Not supported in Oracle (available in MySQL, PostgreSQL, SQL Server) | Oracle has no automatic parent-key update propagation to child FKs. | Not applicable in Oracle; use immutable surrogate keys, or handle rare natural-key updates with a controlled manual transaction/deferrable constraint strategy. |

### Project foreign-key decisions

| Foreign key name | Child table | Parent table | Rule chosen | Why this rule |
|---|---|---|---|---|
| fk_branch_city | BRANCH | CITY | NO ACTION | A city must not be deleted while branches reference it; branch location history would become invalid. |
| fk_sale_branch | SALE | BRANCH | NO ACTION | Sales history must remain traceable to a branch; deleting a branch with sales would break profitability reporting. |
| fk_sale_customer_type | SALE | CUSTOMER_TYPE | NO ACTION | Customer-segment history on sales must not be orphaned by deleting a lookup value. |
| fk_sale_payment_method | SALE | PAYMENT_METHOD | ON DELETE SET NULL | If a payment method is retired, historical sales remain but the optional payment reference is cleared; demonstrates SET NULL safely. |
| fk_sale_line_sale | SALE_LINE | SALE | ON DELETE CASCADE | A sale line is part of a sale; if a sale is intentionally removed by an authorized maintenance action, its dependent lines must be removed too. |
| fk_sale_line_product_line | SALE_LINE | PRODUCT_LINE | NO ACTION | Product-line sales history must not lose its category reference; prevents accidental deletion of referenced categories. |

### ON UPDATE CASCADE handling in Oracle (3-5 lines)
Oracle does not support `ON UPDATE CASCADE`. This design avoids the problem by using immutable surrogate identity keys (`city_id`, `branch_id`, etc.) and by preserving `sale_id` as the source invoice identifier. If a natural key ever had to change, I would run a controlled transaction: insert the new parent key, update child foreign-key values to the new parent key, verify counts, then delete the old parent row; for complex cases a deferrable FK can allow temporary inconsistency inside the transaction.

## 4. Index justification

| Index | Table(column) | Type | Why |
|---|---|---|---|
| idx_branch_city_id | BRANCH(city_id) | B-tree | FK index; supports joins CITY->BRANCH and avoids child-table lock/scan on parent delete checks. |
| idx_sale_branch_id | SALE(branch_id) | B-tree | FK/report filter index for branch-based reporting. |
| idx_sale_customer_type_id | SALE(customer_type_id) | B-tree | FK index for joins/filtering by customer type. |
| idx_sale_payment_method_id | SALE(payment_method_id) | B-tree | FK index; needed because parent deletes use SET NULL checks. |
| idx_sale_line_sale_id | SALE_LINE(sale_id) | B-tree | FK index; critical for SALE->SALE_LINE joins and ON DELETE CASCADE parent delete. |
| idx_sale_line_product_line_id | SALE_LINE(product_line_id) | B-tree | FK index for product-line aggregation joins. |
| idx_sale_date | SALE(sale_date) | B-tree | Frequent date filtering/sorting in profitability reports. |
| idx_sale_status | SALE(sale_status) | B-tree | Supports active/cancelled filtering in summary views. |
| idx_sale_branch_date | SALE(branch_id, sale_date) | Composite B-tree | Supports common report pattern: filter by branch and date range together. |
| idx_product_line_name_upper | PRODUCT_LINE(UPPER(product_line_name)) | Function-based | Supports case-insensitive product-line lookups without full table scan mismatch. |

## 5. View justification

| View | Type | Purpose |
|---|---|---|
| vw_sale_details | Reporting join view | Readable denormalized reporting output joining sale, branch, city, customer type, payment method, sale line, and product line. |
| vw_branch_product_daily_summary | Summary view (GROUP BY) | Daily totals/KPIs by branch and product line (transactions, quantity, sales, COGS, gross income, avg rating) for active sales. |
| vw_product_line_lookup | Protected view (WITH READ ONLY) | Exposes lookup rows for reporting users while preventing DML through the view. |
