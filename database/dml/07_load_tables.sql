-- Name: Blaise Byishimo Ngoga
-- Student ID: 29359
-- Group: I
-- Project: Retail Sales and Profitability Monitoring System
-- PDB name: i_29359_blaise_retail_db
-- Script: database/dml/07_load_tables.sql
-- Purpose: Insert cleaned staging data into final tables (Task 9). Parents first.
-- Run in SQL Developer with Run Script (F5) to display DBMS_OUTPUT counts.

-- Connect to PDB i_29359_blaise_retail_db before running (SYSDBA: ALTER SESSION SET CONTAINER = i_29359_blaise_retail_db;).
ALTER SESSION SET CURRENT_SCHEMA = blaise_admin;
ALTER SESSION SET NLS_NUMERIC_CHARACTERS = '.,';
SET SERVEROUTPUT ON;

-- Lookup/reference tables (parents)
BEGIN
  INSERT INTO city (city_name)
  SELECT DISTINCT s.city
  FROM stg_supermarket_sales s
  WHERE s.city IS NOT NULL
    AND NOT EXISTS (SELECT 1 FROM city c WHERE c.city_name = s.city);
  DBMS_OUTPUT.PUT_LINE('City rows inserted: ' || SQL%ROWCOUNT);
END;
/

BEGIN
  INSERT INTO branch (branch_name, city_id)
  SELECT DISTINCT s.branch, c.city_id
  FROM stg_supermarket_sales s
  JOIN city c ON c.city_name = s.city
  WHERE s.branch IS NOT NULL
    AND NOT EXISTS (SELECT 1 FROM branch b WHERE b.branch_name = s.branch);
  DBMS_OUTPUT.PUT_LINE('Branch rows inserted: ' || SQL%ROWCOUNT);
END;
/

BEGIN
  INSERT INTO customer_type (customer_type_name)
  SELECT DISTINCT s.customer_type
  FROM stg_supermarket_sales s
  WHERE s.customer_type IS NOT NULL
    AND NOT EXISTS (SELECT 1 FROM customer_type ct WHERE ct.customer_type_name = s.customer_type);
  DBMS_OUTPUT.PUT_LINE('Customer type rows inserted: ' || SQL%ROWCOUNT);
END;
/

BEGIN
  INSERT INTO payment_method (payment_method_name)
  SELECT DISTINCT s.payment
  FROM stg_supermarket_sales s
  WHERE s.payment IS NOT NULL
    AND NOT EXISTS (SELECT 1 FROM payment_method pm WHERE pm.payment_method_name = s.payment);
  DBMS_OUTPUT.PUT_LINE('Payment method rows inserted: ' || SQL%ROWCOUNT);
END;
/

BEGIN
  INSERT INTO product_line (product_line_name)
  SELECT DISTINCT s.product_line
  FROM stg_supermarket_sales s
  WHERE s.product_line IS NOT NULL
    AND NOT EXISTS (SELECT 1 FROM product_line pl WHERE pl.product_line_name = s.product_line);
  DBMS_OUTPUT.PUT_LINE('Product line rows inserted: ' || SQL%ROWCOUNT);
END;
/

-- SALE (parent transaction table)
BEGIN
  INSERT INTO sale (
      sale_id, sale_date, sale_time, branch_id, customer_type_id, gender,
      payment_method_id, rating, sale_status, created_on
  )
  SELECT
      s.invoice_id,
      TO_DATE(s.sale_date, 'MM/DD/YYYY'),
      TO_CHAR(TO_DATE(s.sale_time, 'HH12:MI:SS AM'), 'HH24:MI:SS'),
      b.branch_id,
      ct.customer_type_id,
      s.gender,
      pm.payment_method_id,
      TO_NUMBER(s.rating),
      'ACTIVE',
      SYSDATE
  FROM stg_supermarket_sales s
  JOIN branch b          ON b.branch_name = s.branch
  JOIN customer_type ct  ON ct.customer_type_name = s.customer_type
  LEFT JOIN payment_method pm ON pm.payment_method_name = s.payment
  WHERE s.invoice_id IS NOT NULL
    AND s.sale_date IS NOT NULL
    AND s.sale_time IS NOT NULL
    AND NOT EXISTS (SELECT 1 FROM sale sa WHERE sa.sale_id = s.invoice_id);
  DBMS_OUTPUT.PUT_LINE('Sale rows inserted: ' || SQL%ROWCOUNT);
END;
/

-- SALE_LINE (child table)
BEGIN
  INSERT INTO sale_line (
      sale_id, product_line_id, unit_price, quantity, tax_amount,
      sales_amount, cogs, gross_income
  )
  SELECT
      s.invoice_id,
      pl.product_line_id,
      TO_NUMBER(s.unit_price),
      TO_NUMBER(s.quantity),
      TO_NUMBER(s.tax_5pct),
      TO_NUMBER(s.sales),
      TO_NUMBER(s.cogs),
      TO_NUMBER(s.gross_income)
  FROM stg_supermarket_sales s
  JOIN sale sa ON sa.sale_id = s.invoice_id
  JOIN product_line pl ON pl.product_line_name = s.product_line
  WHERE NOT EXISTS (
      SELECT 1 FROM sale_line sl
      WHERE sl.sale_id = s.invoice_id AND sl.product_line_id = pl.product_line_id
  );
  DBMS_OUTPUT.PUT_LINE('Sale line rows inserted: ' || SQL%ROWCOUNT);
END;
/

COMMIT;

-- Post-load counts
SELECT 'CITY' AS table_name, COUNT(*) AS row_count FROM city
UNION ALL SELECT 'BRANCH', COUNT(*) FROM branch
UNION ALL SELECT 'CUSTOMER_TYPE', COUNT(*) FROM customer_type
UNION ALL SELECT 'PAYMENT_METHOD', COUNT(*) FROM payment_method
UNION ALL SELECT 'PRODUCT_LINE', COUNT(*) FROM product_line
UNION ALL SELECT 'SALE', COUNT(*) FROM sale
UNION ALL SELECT 'SALE_LINE', COUNT(*) FROM sale_line;

