--- Script       : 09_cascade_tests.sql (Phase IV - Referential Action Tests)

-- A. ON DELETE CASCADE: deleting a request automatically deletes its audit logs
SELECT COUNT(*) AS logs_before FROM risk_evaluation_log WHERE request_id = 1;
DELETE FROM cash_advance_request WHERE request_id = 1;
SELECT COUNT(*) AS logs_after_cascade FROM risk_evaluation_log WHERE request_id = 1;
ROLLBACK;

-- B. ON DELETE SET NULL: deleting a housing type sets BORROWER.home_ownership_id to NULL
INSERT INTO home_ownership_type (ownership_name) VALUES ('TEMP_TEST_HOUSING');
INSERT INTO borrower (home_ownership_id, age, annual_income, credit_history_years, default_on_file)
SELECT home_ownership_id, 30, 45000, 4, 'N' FROM home_ownership_type WHERE ownership_name = 'TEMP_TEST_HOUSING';
DELETE FROM home_ownership_type WHERE ownership_name = 'TEMP_TEST_HOUSING';
SELECT borrower_id, home_ownership_id FROM borrower WHERE age = 30 AND annual_income = 45000;
ROLLBACK;

-- C. NO ACTION (default): deleting a borrower with requests is rejected (ORA-02292)
DELETE FROM borrower WHERE borrower_id = 1;
