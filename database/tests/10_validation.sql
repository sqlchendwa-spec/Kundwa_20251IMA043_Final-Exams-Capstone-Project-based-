--- Script       : 10_validation.sql (Phase IV - Row Counts & Integrity Validation)

-- Compare row counts across staging and all 6 normalized tables
SELECT 'STG_CREDIT_RISK'       AS table_name, COUNT(*) AS row_count FROM stg_credit_risk UNION ALL
SELECT 'HOME_OWNERSHIP_TYPE',                 COUNT(*) FROM home_ownership_type UNION ALL
SELECT 'LOAN_INTENT',                         COUNT(*) FROM loan_intent UNION ALL
SELECT 'LOAN_GRADE',                          COUNT(*) FROM loan_grade UNION ALL
SELECT 'BORROWER',                            COUNT(*) FROM borrower UNION ALL
SELECT 'CASH_ADVANCE_REQUEST',                COUNT(*) FROM cash_advance_request UNION ALL
SELECT 'RISK_EVALUATION_LOG',                 COUNT(*) FROM risk_evaluation_log;

-- Confirm zero orphan child rows
SELECT COUNT(*) AS orphan_requests FROM cash_advance_request r
LEFT JOIN borrower b ON r.borrower_id = b.borrower_id WHERE b.borrower_id IS NULL;

-- Confirm all constraints remain ENABLED and VALIDATED
SELECT table_name, constraint_name, constraint_type, status, validated
FROM user_constraints
WHERE table_name IN ('HOME_OWNERSHIP_TYPE','LOAN_INTENT','LOAN_GRADE','BORROWER','CASH_ADVANCE_REQUEST','RISK_EVALUATION_LOG')
ORDER BY table_name, constraint_name;
