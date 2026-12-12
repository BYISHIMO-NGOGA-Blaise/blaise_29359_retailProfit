-- Name: Blaise Byishimo Ngoga
-- Student ID: 29359
-- Group: I
-- Project: Retail Sales and Profitability Monitoring System
-- PDB name: i_29359_blaise_retail_db
-- Run with SYSDBA privileges after scripts 01 and 02.

ALTER SESSION SET CONTAINER = i_29359_blaise_retail_db;

CREATE TABLESPACE retail_data
  DATAFILE 'C:\Oracle21c\oradata\ORCL\I_29359_BLAISE_RETAIL_DB\retail_data01.dbf'
  SIZE 100M AUTOEXTEND ON NEXT 10M MAXSIZE 1G;

CREATE TABLESPACE retail_idx
  DATAFILE 'C:\Oracle21c\oradata\ORCL\I_29359_BLAISE_RETAIL_DB\retail_idx01.dbf'
  SIZE 50M AUTOEXTEND ON NEXT 10M MAXSIZE 500M;

CREATE TEMPORARY TABLESPACE retail_temp
  TEMPFILE 'C:\Oracle21c\oradata\ORCL\I_29359_BLAISE_RETAIL_DB\retail_temp01.dbf'
  SIZE 50M AUTOEXTEND ON NEXT 10M MAXSIZE 500M;

ALTER USER blaise_admin
  DEFAULT TABLESPACE retail_data
  TEMPORARY TABLESPACE retail_temp
  QUOTA UNLIMITED ON retail_data
  QUOTA UNLIMITED ON retail_idx;

-- Configure Oracle Enterprise Manager Express for this PDB.
EXEC DBMS_XDB_CONFIG.SETHTTPSPORT(5559);
