-- Script       : 01_fn_calc_risk_score.sql (Phase V - Function 1)
-- Purpose      : Calculates a 0-100 risk score for a cash advance request

CREATE OR REPLACE FUNCTION fn_calc_risk_score (
  p_borrower_id      IN borrower.borrower_id%TYPE,
  p_grade_id         IN loan_grade.grade_id%TYPE,
  p_percent_income   IN cash_advance_request.percent_of_income%TYPE
) RETURN risk_evaluation_log.risk_score%TYPE
IS
  v_default_flag     borrower.default_on_file%TYPE;
  v_cred_hist        borrower.credit_history_years%TYPE;
  v_grade_code       loan_grade.grade_code%TYPE;
  v_score            NUMBER := 10; -- Base starting risk score
  e_invalid_ratio    EXCEPTION;      -- Custom exception for out-of-range income ratio
BEGIN
  -- Validate that percent_of_income is a valid decimal ratio between 0 and 1
  IF p_percent_income < 0 OR p_percent_income > 1 THEN
    RAISE e_invalid_ratio;
  END IF;

  -- Fetch the borrower's prior default status and credit history length
  SELECT default_on_file, credit_history_years
  INTO v_default_flag, v_cred_hist
  FROM borrower
  WHERE borrower_id = p_borrower_id;

  -- Look up the letter grade (A-G) for the requested loan grade ID
  SELECT grade_code
  INTO v_grade_code
  FROM loan_grade
  WHERE grade_id = p_grade_id;

  -- Add +35 penalty points if the borrower has a prior default on file
  IF v_default_flag = 'Y' THEN
    v_score := v_score + 35;
  END IF;

  -- Add grade-based risk points (higher letter grade = higher risk)
  v_score := v_score + CASE v_grade_code
    WHEN 'A' THEN 0  WHEN 'B' THEN 10 WHEN 'C' THEN 20
    WHEN 'D' THEN 30 WHEN 'E' THEN 40 WHEN 'F' THEN 50 ELSE 55
  END;

  -- Add points based on how much of the borrower's income the advance represents
  IF p_percent_income >= 0.40 THEN
    v_score := v_score + 20;
  ELSIF p_percent_income >= 0.25 THEN
    v_score := v_score + 10;
  END IF;

  -- Add +10 points if the borrower has a short credit history (< 2 years)
  IF v_cred_hist < 2 THEN
    v_score := v_score + 10;
  END IF;

  -- Cap the final risk score so it always stays between 0 and 100
  RETURN LEAST(GREATEST(v_score, 0), 100);
EXCEPTION
  -- Handle invalid income ratio input
  WHEN e_invalid_ratio THEN
    RAISE_APPLICATION_ERROR(-20001, 'percent_of_income must be between 0 and 1.');
  -- Handle missing borrower or loan grade record
  WHEN NO_DATA_FOUND THEN
    RAISE_APPLICATION_ERROR(-20002, 'Borrower or Loan Grade ID not found.');
  -- Catch any unexpected runtime error
  WHEN OTHERS THEN
    RAISE_APPLICATION_ERROR(-20099, 'Unexpected error in fn_calc_risk_score: ' || SQLERRM);
END fn_calc_risk_score;
/
-- Display compilation errors if any occur
SHOW ERRORS;
