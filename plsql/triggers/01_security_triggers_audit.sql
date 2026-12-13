-- 1. Holidays lookup table (stores public holidays when DML changes are restricted)
CREATE TABLE holidays (
  holiday_date DATE         CONSTRAINT pk_holidays PRIMARY KEY,
  holiday_name VARCHAR2(80) NOT NULL
) TABLESPACE fintech_data;

-- Seed sample Rwanda / project holiday dates for trigger testing
INSERT INTO holidays (holiday_date, holiday_name) VALUES (DATE '2026-01-01', 'New Year Day');
INSERT INTO holidays (holiday_date, holiday_name) VALUES (DATE '2026-02-01', 'National Heroes Day');
INSERT INTO holidays (holiday_date, holiday_name) VALUES (DATE '2026-07-01', 'Independence Day');
INSERT INTO holidays (holiday_date, holiday_name) VALUES (DATE '2026-12-25', 'Christmas Day');
COMMIT;

-- 2. Audit log table (records every allowed and blocked DML attempt)
CREATE TABLE audit_log (
  audit_id      NUMBER GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_audit_log PRIMARY KEY,
  table_name    VARCHAR2(50)  NOT NULL,
  operation     VARCHAR2(15)  NOT NULL,
  db_user       VARCHAR2(50)  NOT NULL,
  status        VARCHAR2(20)  NOT NULL,
  details       VARCHAR2(200),
  attempted_at  TIMESTAMP     DEFAULT SYSTIMESTAMP NOT NULL
) TABLESPACE fintech_data;

-- 3. Autonomous audit logger (commits audit rows even if the main transaction rolls back)
CREATE OR REPLACE PROCEDURE prc_log_audit (
  p_table_name IN audit_log.table_name%TYPE,
  p_operation  IN audit_log.operation%TYPE,
  p_status     IN audit_log.status%TYPE,
  p_details    IN audit_log.details%TYPE
) IS
  PRAGMA AUTONOMOUS_TRANSACTION; -- Keeps audit trail intact when a trigger raises an error
BEGIN
  INSERT INTO audit_log (table_name, operation, db_user, status, details)
  VALUES (p_table_name, p_operation, USER, p_status, p_details);
  COMMIT; -- Required inside an autonomous transaction
END prc_log_audit;
/
SHOW ERRORS;

-- 4. Guard package: centralizes weekday vs. weekend and holiday DML rules
CREATE OR REPLACE PACKAGE pkg_dml_guard AS
  -- Raises an error if DML is attempted on a weekend or registered holiday
  PROCEDURE check_dml_window (
    p_table_name IN VARCHAR2,
    p_operation  IN VARCHAR2
  );
END pkg_dml_guard;
/
SHOW ERRORS;

CREATE OR REPLACE PACKAGE BODY pkg_dml_guard AS
  PROCEDURE check_dml_window (
    p_table_name IN VARCHAR2,
    p_operation  IN VARCHAR2
  ) IS
    v_day_abbr VARCHAR2(3);
    v_hol_cnt  NUMBER;
  BEGIN
    -- Get 3-letter uppercase day name (using NLS_DATE_LANGUAGE so it works in any locale)
    v_day_abbr := TO_CHAR(SYSDATE, 'DY', 'NLS_DATE_LANGUAGE=ENGLISH');

    -- Block DML on Saturday or Sunday
    IF v_day_abbr IN ('SAT', 'SUN') THEN
      prc_log_audit(p_table_name, p_operation, 'DENIED', 'Blocked: Weekend DML restriction (' || v_day_abbr || ')');
      RAISE_APPLICATION_ERROR(-20101, 'DML denied on weekends (' || v_day_abbr || ').');
    END IF;

    -- Check if today matches a date in the holidays table
    SELECT COUNT(*) INTO v_hol_cnt
    FROM holidays
    WHERE TRUNC(holiday_date) = TRUNC(SYSDATE);

    -- Block DML on public holidays
    IF v_hol_cnt > 0 THEN
      prc_log_audit(p_table_name, p_operation, 'DENIED', 'Blocked: Public holiday DML restriction');
      RAISE_APPLICATION_ERROR(-20102, 'DML denied on public holidays.');
    END IF;

    -- Log allowed weekday business-day DML attempt
    prc_log_audit(p_table_name, p_operation, 'ALLOWED', 'Permitted on weekday');
  END check_dml_window;
END pkg_dml_guard;
/
SHOW ERRORS;

-- 5. Row/Statement DML guard trigger on BORROWER
CREATE OR REPLACE TRIGGER trg_borrower_dml_guard
BEFORE INSERT OR UPDATE OR DELETE ON borrower
DECLARE
  v_op VARCHAR2(10);
BEGIN
  -- Identify which DML operation fired the trigger
  v_op := CASE
    WHEN INSERTING THEN 'INSERT'
    WHEN UPDATING  THEN 'UPDATE'
    ELSE 'DELETE'
  END;

  -- Enforce weekday/holiday rule and log the attempt
  pkg_dml_guard.check_dml_window('BORROWER', v_op);
END trg_borrower_dml_guard;
/
SHOW ERRORS;

-- 6. Compound trigger on CASH_ADVANCE_REQUEST (avoids mutating-table errors and logs batch size)
CREATE OR REPLACE TRIGGER trg_cash_advance_compound
FOR INSERT OR UPDATE OR DELETE ON cash_advance_request
COMPOUND TRIGGER
  v_row_count NUMBER := 0;
  v_op        VARCHAR2(10);

  -- Runs once before the SQL statement begins
  BEFORE STATEMENT IS
  BEGIN
    v_row_count := 0;
    v_op := CASE
      WHEN INSERTING THEN 'INSERT'
      WHEN UPDATING  THEN 'UPDATE'
      ELSE 'DELETE'
    END;
    -- Check weekday/holiday rule before modifying any rows
    pkg_dml_guard.check_dml_window('CASH_ADVANCE_REQUEST', v_op);
  END BEFORE STATEMENT;

  -- Runs for each affected row
  AFTER EACH ROW IS
  BEGIN
    v_row_count := v_row_count + 1;
  END AFTER EACH ROW;

  -- Runs once after the statement finishes to log total rows affected
  AFTER STATEMENT IS
  BEGIN
    prc_log_audit(
      'CASH_ADVANCE_REQUEST',
      v_op,
      'COMPLETED',
      'Statement processed ' || v_row_count || ' row(s)'
    );
  END AFTER STATEMENT;
END trg_cash_advance_compound;
/
SHOW ERRORS;
