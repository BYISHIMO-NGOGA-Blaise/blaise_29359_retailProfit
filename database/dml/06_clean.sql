-- Name: Blaise Byishimo Ngoga
-- Student ID: 29359
-- Group: I
-- Project: Retail Sales and Profitability Monitoring System
-- PDB name: i_29359_blaise_retail_db
-- Script: database/dml/06_clean.sql
-- Purpose: Clean staging data and report how many rows each step changed (Task 8).

-- Connect to PDB i_29359_blaise_retail_db before running (SYSDBA: ALTER SESSION SET CONTAINER = i_29359_blaise_retail_db;).
ALTER SESSION SET CURRENT_SCHEMA = blaise_admin;
SET SERVEROUTPUT ON;

-- Baseline
SELECT COUNT(*) AS staging_rows_before_clean FROM stg_supermarket_sales;

-- Step 1: trim spaces (all text columns)
SELECT COUNT(*) AS rows_with_trim_changes
FROM stg_supermarket_sales
WHERE DECODE(invoice_id, TRIM(invoice_id), 0, 1) = 1
   OR DECODE(branch, TRIM(branch), 0, 1) = 1
   OR DECODE(city, TRIM(city), 0, 1) = 1
   OR DECODE(customer_type, TRIM(customer_type), 0, 1) = 1
   OR DECODE(gender, TRIM(gender), 0, 1) = 1
   OR DECODE(product_line, TRIM(product_line), 0, 1) = 1
   OR DECODE(unit_price, TRIM(unit_price), 0, 1) = 1
   OR DECODE(quantity, TRIM(quantity), 0, 1) = 1
   OR DECODE(tax_5pct, TRIM(tax_5pct), 0, 1) = 1
   OR DECODE(sales, TRIM(sales), 0, 1) = 1
   OR DECODE(sale_date, TRIM(sale_date), 0, 1) = 1
   OR DECODE(sale_time, TRIM(sale_time), 0, 1) = 1
   OR DECODE(payment, TRIM(payment), 0, 1) = 1
   OR DECODE(cogs, TRIM(cogs), 0, 1) = 1
   OR DECODE(gross_margin_pct, TRIM(gross_margin_pct), 0, 1) = 1
   OR DECODE(gross_income, TRIM(gross_income), 0, 1) = 1
   OR DECODE(rating, TRIM(rating), 0, 1) = 1;

BEGIN
  UPDATE stg_supermarket_sales SET
    invoice_id = TRIM(invoice_id), branch = TRIM(branch), city = TRIM(city),
    customer_type = TRIM(customer_type), gender = TRIM(gender), product_line = TRIM(product_line),
    unit_price = TRIM(unit_price), quantity = TRIM(quantity), tax_5pct = TRIM(tax_5pct),
    sales = TRIM(sales), sale_date = TRIM(sale_date), sale_time = TRIM(sale_time),
    payment = TRIM(payment), cogs = TRIM(cogs), gross_margin_pct = TRIM(gross_margin_pct),
    gross_income = TRIM(gross_income), rating = TRIM(rating)
  WHERE DECODE(invoice_id, TRIM(invoice_id), 0, 1) = 1
     OR DECODE(branch, TRIM(branch), 0, 1) = 1
     OR DECODE(city, TRIM(city), 0, 1) = 1
     OR DECODE(customer_type, TRIM(customer_type), 0, 1) = 1
     OR DECODE(gender, TRIM(gender), 0, 1) = 1
     OR DECODE(product_line, TRIM(product_line), 0, 1) = 1
     OR DECODE(unit_price, TRIM(unit_price), 0, 1) = 1
     OR DECODE(quantity, TRIM(quantity), 0, 1) = 1
     OR DECODE(tax_5pct, TRIM(tax_5pct), 0, 1) = 1
     OR DECODE(sales, TRIM(sales), 0, 1) = 1
     OR DECODE(sale_date, TRIM(sale_date), 0, 1) = 1
     OR DECODE(sale_time, TRIM(sale_time), 0, 1) = 1
     OR DECODE(payment, TRIM(payment), 0, 1) = 1
     OR DECODE(cogs, TRIM(cogs), 0, 1) = 1
     OR DECODE(gross_margin_pct, TRIM(gross_margin_pct), 0, 1) = 1
     OR DECODE(gross_income, TRIM(gross_income), 0, 1) = 1
     OR DECODE(rating, TRIM(rating), 0, 1) = 1;
  DBMS_OUTPUT.PUT_LINE('Rows trimmed: ' || SQL%ROWCOUNT);
END;
/

-- Step 2: normalize known spelling/case variants (example-safe; counts actual changes)
SELECT COUNT(*) AS customer_type_variant_rows
FROM stg_supermarket_sales
WHERE LOWER(customer_type) IN ('member','normal') AND customer_type NOT IN ('Member','Normal');

BEGIN
  UPDATE stg_supermarket_sales
  SET customer_type = CASE LOWER(customer_type) WHEN 'member' THEN 'Member' WHEN 'normal' THEN 'Normal' ELSE customer_type END
  WHERE LOWER(customer_type) IN ('member','normal') AND customer_type NOT IN ('Member','Normal');
  DBMS_OUTPUT.PUT_LINE('Customer type rows normalized: ' || SQL%ROWCOUNT);
END;
/

SELECT COUNT(*) AS payment_variant_rows
FROM stg_supermarket_sales
WHERE LOWER(payment) IN ('cash','credit card','ewallet')
  AND payment NOT IN ('Cash','Credit card','Ewallet');
BEGIN
  UPDATE stg_supermarket_sales
  SET payment = CASE LOWER(payment)
    WHEN 'cash' THEN 'Cash' WHEN 'credit card' THEN 'Credit card' WHEN 'ewallet' THEN 'Ewallet' ELSE payment END
  WHERE LOWER(payment) IN ('cash','credit card','ewallet')
    AND payment NOT IN ('Cash','Credit card','Ewallet');
  DBMS_OUTPUT.PUT_LINE('Payment rows normalized: ' || SQL%ROWCOUNT);
END;
/

-- Step 3: type-conversion readiness checks (no rows changed; invalid rows would be reported)
SELECT COUNT(*) AS invalid_date_rows FROM stg_supermarket_sales
WHERE sale_date IS NULL
   OR NOT REGEXP_LIKE(sale_date, '^[0-9]{1,2}/[0-9]{1,2}/[0-9]{4}$')
   OR VALIDATE_CONVERSION(sale_date AS DATE, 'MM/DD/YYYY') = 0;
SELECT COUNT(*) AS invalid_number_rows FROM stg_supermarket_sales
WHERE unit_price IS NULL OR NOT REGEXP_LIKE(unit_price, '^[0-9]+(\.[0-9]+)?$')
   OR quantity IS NULL OR NOT REGEXP_LIKE(quantity, '^[0-9]+$')
   OR tax_5pct IS NULL OR NOT REGEXP_LIKE(tax_5pct, '^-?[0-9]+(\.[0-9]+)?$')
   OR sales IS NULL OR NOT REGEXP_LIKE(sales, '^-?[0-9]+(\.[0-9]+)?$')
   OR cogs IS NULL OR NOT REGEXP_LIKE(cogs, '^-?[0-9]+(\.[0-9]+)?$')
   OR gross_income IS NULL OR NOT REGEXP_LIKE(gross_income, '^-?[0-9]+(\.[0-9]+)?$')
   OR rating IS NULL OR NOT REGEXP_LIKE(rating, '^[0-9]+(\.[0-9]+)?$');
SELECT COUNT(*) AS invalid_time_rows FROM stg_supermarket_sales
WHERE sale_time IS NULL
   OR NOT REGEXP_LIKE(sale_time, '^[0-9]{1,2}:[0-9]{2}:[0-9]{2} (AM|PM)$')
   OR VALIDATE_CONVERSION(sale_time AS DATE, 'HH12:MI:SS AM') = 0;

-- Step 4: duplicate detection/removal by invoice_id (keep lowest source_row_num / ROWID)
SELECT invoice_id, COUNT(*) AS dup_count
FROM stg_supermarket_sales
WHERE invoice_id IS NOT NULL
GROUP BY invoice_id
HAVING COUNT(*) > 1;

BEGIN
  DELETE FROM stg_supermarket_sales s
  WHERE s.invoice_id IS NOT NULL
    AND ROWID > (
    SELECT MIN(s2.ROWID) FROM stg_supermarket_sales s2 WHERE s2.invoice_id = s.invoice_id
  );
  DBMS_OUTPUT.PUT_LINE('Duplicate rows deleted: ' || SQL%ROWCOUNT);
END;
/

COMMIT;

-- Cleaning summary
SELECT COUNT(*) AS staging_rows_after_clean FROM stg_supermarket_sales;
SELECT COUNT(DISTINCT invoice_id) AS distinct_invoice_ids_after_clean FROM stg_supermarket_sales;

