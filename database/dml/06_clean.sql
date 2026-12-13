--- Script       : 06_clean.sql (Phase IV - Data Cleaning & Outlier Removal)

SET SERVEROUTPUT ON;
DECLARE
  v_trimmed      NUMBER := 0;
  v_outliers_age NUMBER := 0;
  v_outliers_emp NUMBER := 0;
  v_dups_removed NUMBER := 0;
BEGIN
  -- 1. Trim whitespace and standardize text categories to uppercase
  UPDATE stg_credit_risk
  SET person_home_ownership      = UPPER(TRIM(person_home_ownership)),
      loan_intent                = UPPER(TRIM(loan_intent)),
      loan_grade                 = UPPER(TRIM(loan_grade)),
      cb_person_default_on_file  = UPPER(TRIM(cb_person_default_on_file)),
      person_age                 = TRIM(person_age),
      person_income              = TRIM(person_income),
      person_emp_length          = TRIM(person_emp_length),
      loan_amnt                  = TRIM(loan_amnt),
      loan_int_rate              = TRIM(loan_int_rate),
      loan_status                = TRIM(loan_status),
      loan_percent_income        = TRIM(loan_percent_income),
      cb_person_cred_hist_length = TRIM(cb_person_cred_hist_length);
  v_trimmed := SQL%ROWCOUNT;

  -- 2. Remove impossible age outliers (< 18 or > 100, e.g., age 144)
  DELETE FROM stg_credit_risk
  WHERE TO_NUMBER(person_age DEFAULT NULL ON CONVERSION ERROR) IS NULL
     OR TO_NUMBER(person_age DEFAULT -1 ON CONVERSION ERROR) < 18
     OR TO_NUMBER(person_age DEFAULT 999 ON CONVERSION ERROR) > 100;
  v_outliers_age := SQL%ROWCOUNT;

  -- 3. Set impossible employment lengths (> 60 years, e.g., 123.0) to NULL
  UPDATE stg_credit_risk
  SET person_emp_length = NULL
  WHERE TO_NUMBER(person_emp_length DEFAULT -1 ON CONVERSION ERROR) > 60
     OR TO_NUMBER(person_emp_length DEFAULT -1 ON CONVERSION ERROR) < 0;
  v_outliers_emp := SQL%ROWCOUNT;

  -- 4. Remove exact duplicate rows while keeping the first occurrence
  DELETE FROM stg_credit_risk a
  WHERE a.ROWID > (
    SELECT MIN(b.ROWID) FROM stg_credit_risk b
    WHERE NVL(a.person_age,'-') = NVL(b.person_age,'-')
      AND NVL(a.person_income,'-') = NVL(b.person_income,'-')
      AND NVL(a.loan_amnt,'-') = NVL(b.loan_amnt,'-')
      AND NVL(a.loan_grade,'-') = NVL(b.loan_grade,'-')
      AND NVL(a.loan_intent,'-') = NVL(b.loan_intent,'-')
  );
  v_dups_removed := SQL%ROWCOUNT;
  COMMIT;

  DBMS_OUTPUT.PUT_LINE('Trimmed: ' || v_trimmed || ' | Age outliers: ' || v_outliers_age || ' | Emp outliers: ' || v_outliers_emp || ' | Dups: ' || v_dups_removed);
END;
/
