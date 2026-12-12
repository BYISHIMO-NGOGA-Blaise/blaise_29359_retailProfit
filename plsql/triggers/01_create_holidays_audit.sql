-- Name: Blaise Byishimo Ngoga
-- Student ID: 29359
-- Group: I
-- Project: Retail Sales and Profitability Monitoring System
-- PDB name: i_29359_blaise_retail_db
-- Script: plsql/triggers/01_create_holidays_audit.sql

BEGIN
    EXECUTE IMMEDIATE 'CREATE TABLE holidays (
        holiday_id    NUMBER(10) GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
        holiday_date  DATE NOT NULL,
        holiday_name  VARCHAR2(100) NOT NULL,
        created_by    VARCHAR2(100) DEFAULT USER NOT NULL,
        created_on    DATE DEFAULT SYSDATE NOT NULL,
        CONSTRAINT uq_holidays_date UNIQUE (holiday_date)
    )';
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE != -955 THEN
            RAISE;
        END IF;
END;
/

BEGIN
    EXECUTE IMMEDIATE 'CREATE TABLE audit_log (
        audit_id      NUMBER(12) GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
        attempt_time  TIMESTAMP DEFAULT SYSTIMESTAMP NOT NULL,
        db_user       VARCHAR2(100) DEFAULT USER NOT NULL,
        os_user       VARCHAR2(100),
        module_name   VARCHAR2(100),
        table_name    VARCHAR2(50) NOT NULL,
        operation     VARCHAR2(10) NOT NULL,
        result_status VARCHAR2(10) NOT NULL,
        reason        VARCHAR2(400),
        details       VARCHAR2(1000)
    )';
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE != -955 THEN
            RAISE;
        END IF;
END;
/

-- Upcoming month holidays (example set; replace with official Rwanda public holidays as needed)
-- "Upcoming month" relative to June 2026 exam period: July 2026 sample
MERGE INTO holidays h
USING (
    SELECT DATE '2026-07-01' AS holiday_date, 'Independence Day' AS holiday_name FROM dual
    UNION ALL
    SELECT DATE '2026-07-04', 'Liberation Day' FROM dual
) src
ON (h.holiday_date = src.holiday_date)
WHEN MATCHED THEN
    UPDATE SET h.holiday_name = src.holiday_name
WHEN NOT MATCHED THEN
    INSERT (holiday_date, holiday_name)
    VALUES (src.holiday_date, src.holiday_name);
COMMIT;
