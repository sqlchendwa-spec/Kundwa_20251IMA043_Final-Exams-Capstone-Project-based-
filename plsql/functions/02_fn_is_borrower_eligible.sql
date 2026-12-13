--- Script       : 02_fn_is_borrower_eligible.sql (Phase V - Function 2)
-- Purpose      : Checks if a borrower meets minimum age, income, and limit 

CREATE OR REPLACE FUNCTION fn_is_borrower_eligible (
  p_borrower_id      IN borrower.borrower_id%TYPE,
  p_requested_amount IN cash_advance_request.requested_amount%TYPE
) RETURN CHAR
IS
  c_min_age          CONSTANT NUMBER := 21;   -- Minimum legal age for cash advance
  c_min_income       CONSTANT NUMBER := 6000; -- Minimum annual income required
  v_age              borrower.age%TYPE;
  v_income           borrower.annual_income%TYPE;
  v_credit_limit     borrower.credit_limit%TYPE;
  e_bad_amount       EXCEPTION;               -- Custom exception for invalid amount
BEGIN
  -- Ensure the requested cash advance amount is positive and not null
  IF p_requested_amount IS NULL OR p_requested_amount <= 0 THEN
    RAISE e_bad_amount;
  END IF;

  -- Retrieve borrower age, income, and credit limit (default to 25% of income if NULL)
  SELECT age, annual_income, NVL(credit_limit, annual_income * 0.25)
  INTO v_age, v_income, v_credit_limit
  FROM borrower
  WHERE borrower_id = p_borrower_id;

  -- Return 'Y' only if age, income, and requested amount all pass policy checks
  IF v_age >= c_min_age AND v_income >= c_min_income AND p_requested_amount <= v_credit_limit THEN
    RETURN 'Y';
  ELSE
    RETURN 'N';
  END IF;
EXCEPTION
  -- Handle non-positive or null requested amount
  WHEN e_bad_amount THEN
    RAISE_APPLICATION_ERROR(-20003, 'Requested amount must be greater than zero.');
  -- Handle unknown borrower ID
  WHEN NO_DATA_FOUND THEN
    RAISE_APPLICATION_ERROR(-20004, 'Borrower ID ' || p_borrower_id || ' does not exist.');
  -- Catch any unexpected runtime error
  WHEN OTHERS THEN
    RAISE_APPLICATION_ERROR(-20099, 'Unexpected error in fn_is_borrower_eligible: ' || SQLERRM);
END fn_is_borrower_eligible;
/
-- Display compilation errors if any occur
SHOW ERRORS;
