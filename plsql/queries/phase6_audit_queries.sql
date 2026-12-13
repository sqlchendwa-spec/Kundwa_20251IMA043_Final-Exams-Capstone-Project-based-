-- 1. View the most recent DML audit log entries (both ALLOWED and DENIED)
SELECT audit_id, table_name, operation, db_user, status, details,
       TO_CHAR(attempted_at, 'YYYY-MM-DD HH24:MI:SS') AS attempted_time
FROM audit_log
ORDER BY audit_id DESC
FETCH FIRST 20 ROWS ONLY;

-- 2. Summarize audit activity by table, operation, and outcome
SELECT table_name, operation, status, COUNT(*) AS total_attempts
FROM audit_log
GROUP BY table_name, operation, status
ORDER BY table_name, operation, status;

-- 3. Verify registered holidays used by pkg_dml_guard
SELECT holiday_date, holiday_name
FROM holidays
ORDER BY holiday_date;

-- 4. SQL Injection Prevention Demo: using bind variables instead of string concatenation
-- Safe bind variable pattern (treats malicious input as literal text, never executable SQL)
VARIABLE v_user_input VARCHAR2(100);
EXEC :v_user_input := 'APPROVED'' OR ''1''=''1';

SELECT request_id, borrower_id, requested_amount, request_status
FROM cash_advance_request
WHERE request_status = :v_user_input;

-- 5. Least-Privilege Read-Only User Setup (risk_viewer)
-- Run as DBA (kelche_admin) inside PDB d_20251ima043_kelche_risk_db
CREATE USER risk_viewer IDENTIFIED BY "<your_password>"
  DEFAULT TABLESPACE fintech_data
  TEMPORARY TABLESPACE fintech_temp;

GRANT CREATE SESSION TO risk_viewer;
-- Grant SELECT only on reporting views (no direct DML on base tables)
GRANT SELECT ON kelche_admin.vw_cash_advance_report TO risk_viewer;
GRANT SELECT ON kelche_admin.vw_risk_summary_by_grade TO risk_viewer;
GRANT SELECT ON kelche_admin.vw_approved_advances_ro TO risk_viewer;
