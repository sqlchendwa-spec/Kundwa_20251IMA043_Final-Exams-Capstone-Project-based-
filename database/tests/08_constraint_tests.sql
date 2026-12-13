-- Script       : 08_constraint_tests.sql (Phase IV - Constraint Violation Tests)

-- 1. PRIMARY KEY violation (rejected with ORA-00001)
INSERT INTO loan_grade (grade_id, grade_code, risk_tier) VALUES (1, 'Z', 'LOW');

-- 2. UNIQUE violation (rejected with ORA-00001)
INSERT INTO home_ownership_type (ownership_name) VALUES ('RENT');

-- 3. FOREIGN KEY violation (rejected with ORA-02291: parent key not found)
INSERT INTO cash_advance_request (borrower_id, intent_id, grade_id, requested_amount, percent_of_income)
VALUES (9999999, 1, 1, 500, 0.10);

-- 4. CHECK constraint violation (rejected with ORA-02290: age > 100)
INSERT INTO borrower (home_ownership_id, age, annual_income, credit_history_years, default_on_file)
VALUES (1, 144, 50000, 2, 'N');

-- 5. NOT NULL violation (rejected with ORA-01400: annual_income cannot be NULL)
INSERT INTO borrower (home_ownership_id, age, annual_income, credit_history_years, default_on_file)
VALUES (1, 25, NULL, 2, 'N');
