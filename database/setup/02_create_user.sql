-- Name: Blaise Byishimo Ngoga
-- Student ID: 29359
-- Group: I
-- Project: Retail Sales and Profitability Monitoring System
-- PDB name: i_29359_blaise_retail_db
-- Run with SYSDBA privileges after 01_create_pdb.sql.
-- Confirms/grants required PDB-local privileges for blaise_admin.

ALTER SESSION SET CONTAINER = i_29359_blaise_retail_db;

-- Admin user is created by 01_create_pdb.sql (lab convention: password = first name).
-- If user already exists, skip CREATE USER and run grants below.
ALTER USER blaise_admin IDENTIFIED BY blaise;
GRANT CREATE SESSION TO blaise_admin;
GRANT DBA TO blaise_admin;

-- Confirm connection context (run in a separate blaise_admin PDB connection for screenshot):
-- SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb_name, USER AS username FROM dual;
