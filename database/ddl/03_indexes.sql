
-- Script       : 03_indexes.sql (Phase IV - Indexes & Execution Plan)

-- Foreign key indexes stored in FINTECH_IDX to speed up joins and parent deletes
CREATE INDEX idx_borrower_home_ownership_id ON borrower(home_ownership_id) TABLESPACE fintech_idx;
CREATE INDEX idx_advance_borrower_id ON cash_advance_request(borrower_id) TABLESPACE fintech_idx;
CREATE INDEX idx_advance_intent_id ON cash_advance_request(intent_id) TABLESPACE fintech_idx;
CREATE INDEX idx_advance_grade_id ON cash_advance_request(grade_id) TABLESPACE fintech_idx;
CREATE INDEX idx_risk_log_request_id ON risk_evaluation_log(request_id) TABLESPACE fintech_idx;

-- Composite index for filtering blocked/pending requests sorted by creation time
CREATE INDEX idx_advance_status_created ON cash_advance_request(request_status, created_at) TABLESPACE fintech_idx;

-- Function-based index for case-insensitive loan intent searches
CREATE INDEX idx_loan_intent_upper_name ON loan_intent(UPPER(intent_name)) TABLESPACE fintech_idx;

-- Show execution plan using the composite index
EXPLAIN PLAN FOR
SELECT request_id, borrower_id, requested_amount, created_at
FROM cash_advance_request
WHERE request_status = 'BLOCKED'
ORDER BY created_at DESC;

SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY);
