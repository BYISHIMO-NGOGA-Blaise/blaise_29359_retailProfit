-- Name: Blaise Byishimo Ngoga
-- Student ID: 29359
-- Group: I
-- Project: Retail Sales and Profitability Monitoring System
-- PDB name: i_29359_blaise_retail_db
-- Run in SQL Developer with Run Script (F5), connected as SYSDBA to the local CDB.

ALTER SESSION SET CONTAINER = CDB$ROOT;

CREATE PLUGGABLE DATABASE i_29359_blaise_retail_db
  ADMIN USER blaise_admin IDENTIFIED BY blaise
  FILE_NAME_CONVERT = ('C:\Oracle21c\oradata\ORCL\pdbseed',
                       'C:\Oracle21c\oradata\ORCL\I_29359_BLAISE_RETAIL_DB');

SHOW PDBS;

ALTER PLUGGABLE DATABASE i_29359_blaise_retail_db OPEN;
ALTER PLUGGABLE DATABASE i_29359_blaise_retail_db SAVE STATE;

SHOW PDBS;
