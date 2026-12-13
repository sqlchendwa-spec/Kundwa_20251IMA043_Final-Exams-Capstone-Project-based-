--- Script       : 07_load_tables.sql (Phase IV - Load Parent Tables Before Children)

-- 1. Load lookup parent tables first
INSERT INTO home_ownership_type (ownership_name)
SELECT DISTINCT person_home_ownership FROM stg_credit_risk
WHERE person_home_ownership IS NOT NULL
  AND person_home_ownership NOT IN (SELECT ownership_name FROM home_ownership_type);

INSERT INTO loan_intent (intent_name)
SELECT DISTINCT loan_intent FROM stg_credit_risk
WHERE loan_intent IS NOT NULL
  AND loan_intent NOT IN (SELECT intent_name FROM loan_intent);

INSERT INTO loan_grade (grade_code, risk_tier)
SELECT DISTINCT loan_grade,
       CASE WHEN loan_grade IN ('A','B') THEN 'LOW'
            WHEN loan_grade IN ('C','D') THEN 'MEDIUM'
            WHEN loan_grade = 'E'        THEN 'HIGH'
            ELSE 'CRITICAL' END
FROM stg_credit_risk
WHERE loan_grade IN ('A','B','C','D','E','F','G')
  AND loan_grade NOT IN (SELECT grade_code FROM loan_grade);

-- 2. Load BORROWER records
INSERT INTO borrower (home_ownership_id, age, annual_income, emp_length_years, credit_history_years, default_on_file, credit_limit)
SELECT h.home_ownership_id, TO_NUMBER(s.person_age), TO_NUMBER(s.person_income),
       TO_NUMBER(s.person_emp_length), TO_NUMBER(s.cb_person_cred_hist_length),
       s.cb_person_default_on_file, ROUND(TO_NUMBER(s.person_income) * 0.25, 2)
FROM stg_credit_risk s
JOIN home_ownership_type h ON s.person_home_ownership = h.ownership_name
WHERE ROWNUM <= 1000;

-- 3. Load CASH_ADVANCE_REQUEST matched to loaded borrowers
INSERT INTO cash_advance_request (borrower_id, intent_id, grade_id, requested_amount, interest_rate, percent_of_income, loan_status, request_status)
SELECT b.borrower_id, i.intent_id, g.grade_id, TO_NUMBER(s.loan_amnt), TO_NUMBER(s.loan_int_rate),
       LEAST(GREATEST(TO_NUMBER(s.loan_percent_income), 0), 1), TO_NUMBER(s.loan_status),
       CASE WHEN b.default_on_file = 'Y' OR g.grade_code IN ('F','G') THEN 'BLOCKED' ELSE 'APPROVED' END
FROM (SELECT s.*, ROW_NUMBER() OVER (ORDER BY ROWID) AS rn FROM stg_credit_risk s WHERE ROWNUM <= 1000) s
JOIN (SELECT borrower_id, default_on_file, ROW_NUMBER() OVER (ORDER BY borrower_id) AS rn FROM borrower) b ON s.rn = b.rn
JOIN loan_intent i ON s.loan_intent = i.intent_name
JOIN loan_grade  g ON s.loan_grade  = g.grade_code;

-- 4. Load initial RISK_EVALUATION_LOG rows
INSERT INTO risk_evaluation_log (request_id, risk_score, risk_level, decision, reviewed_by)
SELECT request_id,
       CASE WHEN request_status = 'BLOCKED' THEN 85 ELSE 25 END,
       CASE WHEN request_status = 'BLOCKED' THEN 'HIGH' ELSE 'LOW' END,
       request_status, 'INITIAL_BATCH_LOAD'
FROM cash_advance_request;
COMMIT;
