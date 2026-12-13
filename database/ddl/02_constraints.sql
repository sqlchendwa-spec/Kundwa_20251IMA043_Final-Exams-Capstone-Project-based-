--- Script       : 02_constraints.sql (Phase IV - Named Constraints & Delete Rules)

-- Primary keys
ALTER TABLE home_ownership_type  ADD CONSTRAINT pk_home_ownership_type  PRIMARY KEY (home_ownership_id);
ALTER TABLE loan_intent          ADD CONSTRAINT pk_loan_intent          PRIMARY KEY (intent_id);
ALTER TABLE loan_grade           ADD CONSTRAINT pk_loan_grade           PRIMARY KEY (grade_id);
ALTER TABLE borrower             ADD CONSTRAINT pk_borrower             PRIMARY KEY (borrower_id);
ALTER TABLE cash_advance_request ADD CONSTRAINT pk_cash_advance_request PRIMARY KEY (request_id);
ALTER TABLE risk_evaluation_log  ADD CONSTRAINT pk_risk_evaluation_log  PRIMARY KEY (eval_id);

-- Unique constraints prevent duplicate lookup labels
ALTER TABLE home_ownership_type ADD CONSTRAINT uq_home_type_name   UNIQUE (ownership_name);
ALTER TABLE loan_intent         ADD CONSTRAINT uq_loan_intent_name UNIQUE (intent_name);
ALTER TABLE loan_grade          ADD CONSTRAINT uq_loan_grade_code  UNIQUE (grade_code);

-- Foreign keys covering ON DELETE SET NULL, NO ACTION (default), and ON DELETE CASCADE
ALTER TABLE borrower ADD CONSTRAINT fk_borrower_home_type
  FOREIGN KEY (home_ownership_id) REFERENCES home_ownership_type(home_ownership_id) ON DELETE SET NULL;
ALTER TABLE cash_advance_request ADD CONSTRAINT fk_advance_borrower
  FOREIGN KEY (borrower_id) REFERENCES borrower(borrower_id);
ALTER TABLE cash_advance_request ADD CONSTRAINT fk_advance_intent
  FOREIGN KEY (intent_id) REFERENCES loan_intent(intent_id);
ALTER TABLE cash_advance_request ADD CONSTRAINT fk_advance_grade
  FOREIGN KEY (grade_id) REFERENCES loan_grade(grade_id);
ALTER TABLE risk_evaluation_log ADD CONSTRAINT fk_risk_log_request
  FOREIGN KEY (request_id) REFERENCES cash_advance_request(request_id) ON DELETE CASCADE;

-- Check constraints enforce valid ranges and allowed status codes
ALTER TABLE borrower ADD CONSTRAINT ck_borrower_age       CHECK (age BETWEEN 18 AND 100);
ALTER TABLE borrower ADD CONSTRAINT ck_borrower_income    CHECK (annual_income > 0);
ALTER TABLE borrower ADD CONSTRAINT ck_borrower_emp_len   CHECK (emp_length_years IS NULL OR (emp_length_years >= 0 AND emp_length_years <= 60));
ALTER TABLE borrower ADD CONSTRAINT ck_borrower_cred_hist CHECK (credit_history_years >= 0);
ALTER TABLE borrower ADD CONSTRAINT ck_borrower_default   CHECK (default_on_file IN ('Y', 'N'));
ALTER TABLE borrower ADD CONSTRAINT ck_borrower_credit_limit CHECK (credit_limit IS NULL OR credit_limit >= 0);

ALTER TABLE loan_grade ADD CONSTRAINT ck_loan_grade_code CHECK (grade_code IN ('A','B','C','D','E','F','G'));
ALTER TABLE loan_grade ADD CONSTRAINT ck_loan_grade_tier CHECK (risk_tier IN ('LOW','MEDIUM','HIGH','CRITICAL'));

ALTER TABLE cash_advance_request ADD CONSTRAINT ck_advance_amount      CHECK (requested_amount > 0);
ALTER TABLE cash_advance_request ADD CONSTRAINT ck_advance_int_rate    CHECK (interest_rate IS NULL OR (interest_rate > 0 AND interest_rate <= 100));
ALTER TABLE cash_advance_request ADD CONSTRAINT ck_advance_pct_income  CHECK (percent_of_income >= 0 AND percent_of_income <= 1);
ALTER TABLE cash_advance_request ADD CONSTRAINT ck_advance_loan_status CHECK (loan_status IN (0, 1));
ALTER TABLE cash_advance_request ADD CONSTRAINT ck_advance_req_status  CHECK (request_status IN ('PENDING','APPROVED','BLOCKED'));

ALTER TABLE risk_evaluation_log ADD CONSTRAINT ck_risk_log_score    CHECK (risk_score BETWEEN 0 AND 100);
ALTER TABLE risk_evaluation_log ADD CONSTRAINT ck_risk_log_level    CHECK (risk_level IN ('LOW','MODERATE','HIGH','CRITICAL'));
ALTER TABLE risk_evaluation_log ADD CONSTRAINT ck_risk_log_decision CHECK (decision IN ('APPROVED','BLOCKED','MANUAL_REVIEW'));

-- Verify all constraints are ENABLED and VALIDATED
SELECT constraint_name, constraint_type, table_name, status, validated
FROM user_constraints
WHERE table_name IN ('HOME_OWNERSHIP_TYPE','LOAN_INTENT','LOAN_GRADE','BORROWER','CASH_ADVANCE_REQUEST','RISK_EVALUATION_LOG')
ORDER BY table_name, constraint_type;
