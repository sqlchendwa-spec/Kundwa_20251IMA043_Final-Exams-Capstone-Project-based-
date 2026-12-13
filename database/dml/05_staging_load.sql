--- Script       : 05_staging_load.sql (Phase IV - Text Staging Table)

-- All columns use VARCHAR2(200) so dirty CSV rows load without rejection
CREATE TABLE stg_credit_risk (
  person_age                 VARCHAR2(200),
  person_income              VARCHAR2(200),
  person_home_ownership      VARCHAR2(200),
  person_emp_length          VARCHAR2(200),
  loan_intent                VARCHAR2(200),
  loan_grade                 VARCHAR2(200),
  loan_amnt                  VARCHAR2(200),
  loan_int_rate              VARCHAR2(200),
  loan_status                VARCHAR2(200),
  loan_percent_income        VARCHAR2(200),
  cb_person_default_on_file  VARCHAR2(200),
  cb_person_cred_hist_length VARCHAR2(200)
) TABLESPACE fintech_data;

-- Load Credit Risk Data.csv via SQL Developer Import Data or SQL*Loader, then check count:
SELECT COUNT(*) AS staging_row_count FROM stg_credit_risk;
