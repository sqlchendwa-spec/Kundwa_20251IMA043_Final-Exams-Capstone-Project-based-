-- Script       : 05_prc_adjust_credit_limit.sql (Phase V - Procedure 2)
-- Purpose      : Updates a borrower's credit limit and caps it to policy rules

CREATE OR REPLACE PROCEDURE prc_adjust_credit_limit (
  p_borrower_id IN     borrower.borrower_id%TYPE,
  p_new_limit   IN OUT borrower.credit_limit%TYPE
)
IS
  c_max_income_ratio CONSTANT NUMBER := 0.35; -- Max credit limit is 35% of income
  v_income           borrower.annual_income%TYPE;
  v_default_flag     borrower.default_on_file%TYPE;
  v_max_allowed      NUMBER;
  e_negative_limit   EXCEPTION;               -- Custom exception for negative/null limit
BEGIN
  -- Reject null or negative credit limit values
  IF p_new_limit IS NULL OR p_new_limit < 0 THEN
    RAISE e_negative_limit;
  END IF;

  -- Fetch borrower's annual income and prior default flag
  SELECT annual_income, default_on_file
  INTO v_income, v_default_flag
  FROM borrower
  WHERE borrower_id = p_borrower_id;

  -- Restrict borrowers with a prior default to 10% of income; others get up to 35%
  IF v_default_flag = 'Y' THEN
    v_max_allowed := ROUND(v_income * 0.10, 2);
  ELSE
    v_max_allowed := ROUND(v_income * c_max_income_ratio, 2);
  END IF;

  -- Cap the IN OUT parameter so the caller receives the actual enforced limit
  IF p_new_limit > v_max_allowed THEN
    p_new_limit := v_max_allowed;
  END IF;

  -- Save the validated credit limit on the borrower record
  UPDATE borrower
  SET credit_limit = p_new_limit
  WHERE borrower_id = p_borrower_id;

EXCEPTION
  -- Handle negative or null limit input
  WHEN e_negative_limit THEN
    RAISE_APPLICATION_ERROR(-20012, 'Credit limit cannot be negative or null.');
  -- Handle unknown borrower ID
  WHEN NO_DATA_FOUND THEN
    RAISE_APPLICATION_ERROR(-20013, 'Borrower ID ' || p_borrower_id || ' not found.');
  -- Catch any unexpected runtime error
  WHEN OTHERS THEN
    RAISE_APPLICATION_ERROR(-20099, 'Failed to adjust credit limit: ' || SQLERRM);
END prc_adjust_credit_limit;
/
-- Display compilation errors if any occur
SHOW ERRORS;
