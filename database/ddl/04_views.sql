--- Script       : 04_views.sql (Phase IV - Reporting, Summary & Protected Views)

-- 1. Reporting view joining borrower, lookups, and advance request details
CREATE OR REPLACE VIEW vw_cash_advance_report AS
SELECT r.request_id, b.borrower_id, b.age, b.annual_income,
       h.ownership_name AS home_ownership, i.intent_name AS loan_intent,
       g.grade_code, g.risk_tier, r.requested_amount, r.interest_rate,
       r.percent_of_income, r.request_status, r.created_at
FROM cash_advance_request r
JOIN borrower b ON r.borrower_id = b.borrower_id
LEFT JOIN home_ownership_type h ON b.home_ownership_id = h.home_ownership_id
JOIN loan_intent i ON r.intent_id = i.intent_id
JOIN loan_grade g ON r.grade_id = g.grade_id;

-- 2. Summary view aggregating totals and approval/block counts per grade
CREATE OR REPLACE VIEW vw_risk_summary_by_grade AS
SELECT g.grade_code, g.risk_tier,
       COUNT(r.request_id) AS total_requests,
       ROUND(AVG(r.requested_amount), 2) AS avg_amount,
       SUM(r.requested_amount) AS total_requested_amount,
       SUM(CASE WHEN r.request_status = 'APPROVED' THEN 1 ELSE 0 END) AS approved_count,
       SUM(CASE WHEN r.request_status = 'BLOCKED'  THEN 1 ELSE 0 END) AS blocked_count
FROM loan_grade g
LEFT JOIN cash_advance_request r ON g.grade_id = r.grade_id
GROUP BY g.grade_code, g.risk_tier;

-- 3. Protected read-only view for Finance and Power BI dashboards
CREATE OR REPLACE VIEW vw_approved_advances_ro AS
SELECT request_id, borrower_id, requested_amount, interest_rate, created_at
FROM cash_advance_request
WHERE request_status = 'APPROVED'
WITH READ ONLY;
