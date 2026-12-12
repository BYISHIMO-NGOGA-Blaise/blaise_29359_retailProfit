-- Name: Blaise Byishimo Ngoga
-- Student ID: 29359
-- Group: I
-- Project: Retail Sales and Profitability Monitoring System
-- PDB name: i_29359_blaise_retail_db
-- Script: plsql/triggers/02_pkg_security_rules.sql
-- Restriction rule check with test-date override for demonstration.

CREATE OR REPLACE PACKAGE pkg_security_rules AS
    g_test_date DATE := NULL; -- simulated "today" for testing; NULL means SYSDATE
    g_base_date DATE := NULL; -- base date for "upcoming month" calculation; NULL means g_test_date/SYSDATE
    FUNCTION is_restricted_day (p_check_date IN DATE DEFAULT NULL) RETURN VARCHAR2;
    FUNCTION restriction_reason (p_check_date IN DATE DEFAULT NULL) RETURN VARCHAR2;
END pkg_security_rules;
/

CREATE OR REPLACE PACKAGE BODY pkg_security_rules AS

    FUNCTION is_restricted_day (p_check_date IN DATE DEFAULT NULL) RETURN VARCHAR2 IS
        v_day_abbr         VARCHAR2(3);
        v_holiday_cnt      NUMBER := 0;
        v_next_month_start DATE;
        v_next_month_end   DATE;
        v_check            DATE := TRUNC(NVL(p_check_date, NVL(g_test_date, SYSDATE)));
        v_base             DATE := TRUNC(NVL(g_base_date, NVL(g_test_date, SYSDATE)));
    BEGIN
        -- "Upcoming month" = calendar month immediately after the base/current month.
        v_next_month_start := TRUNC(ADD_MONTHS(v_base, 1), 'MM');
        v_next_month_end   := ADD_MONTHS(v_next_month_start, 1);

        v_day_abbr := TO_CHAR(v_check, 'DY', 'NLS_DATE_LANGUAGE=ENGLISH');
        IF v_day_abbr IN ('MON','TUE','WED','THU','FRI') THEN
            RETURN 'WEEKDAY';
        END IF;

        SELECT COUNT(*)
          INTO v_holiday_cnt
          FROM holidays
         WHERE TRUNC(holiday_date) = v_check
           AND TRUNC(holiday_date) >= v_next_month_start
           AND TRUNC(holiday_date) <  v_next_month_end;

        IF v_holiday_cnt > 0 THEN
            RETURN 'HOLIDAY';
        END IF;

        RETURN 'ALLOWED';
    EXCEPTION
        WHEN OTHERS THEN
            RETURN 'ERROR';
    END is_restricted_day;

    FUNCTION restriction_reason (p_check_date IN DATE DEFAULT NULL) RETURN VARCHAR2 IS
        v_check DATE := TRUNC(NVL(p_check_date, NVL(g_test_date, SYSDATE)));
        v_result VARCHAR2(30) := is_restricted_day(v_check);
    BEGIN
        IF v_result = 'WEEKDAY' THEN
            RETURN 'DENIED: Employees cannot INSERT/UPDATE/DELETE on weekdays (' || TO_CHAR(v_check,'DY DD-MON-YYYY') || ').';
        ELSIF v_result = 'HOLIDAY' THEN
            RETURN 'DENIED: Employees cannot INSERT/UPDATE/DELETE on a public holiday in the upcoming month (' || TO_CHAR(v_check,'DD-MON-YYYY') || ').';
        ELSIF v_result = 'ERROR' THEN
            RETURN 'DENIED: Restriction check failed; action blocked for safety.';
        END IF;
        RETURN NULL;
    END restriction_reason;

END pkg_security_rules;
/
