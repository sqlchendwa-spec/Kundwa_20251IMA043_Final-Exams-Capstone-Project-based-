--- Script       : 03_fn_get_risk_tier.sql (Phase V - Function 3)
-- Purpose      : Returns the human-readable risk tier label for a loan grade ID

CREATE OR REPLACE FUNCTION fn_get_risk_tier (
  p_grade_id IN loan_grade.grade_id%TYPE
) RETURN loan_grade.risk_tier%TYPE
IS
  v_tier loan_grade.risk_tier%TYPE; -- Stores the looked-up risk tier label
BEGIN
  -- Look up the risk tier (e.g., Low, Medium, High) from the loan_grade table
  SELECT risk_tier
  INTO v_tier
  FROM loan_grade
  WHERE grade_id = p_grade_id;

  -- Return the matching risk tier to the caller
  RETURN v_tier;
EXCEPTION
  -- Handle invalid or missing grade ID
  WHEN NO_DATA_FOUND THEN
    RAISE_APPLICATION_ERROR(-20005, 'Loan grade ID ' || p_grade_id || ' not found.');
  -- Catch any unexpected runtime error
  WHEN OTHERS THEN
    RAISE_APPLICATION_ERROR(-20099, 'Unexpected error in fn_get_risk_tier: ' || SQLERRM);
END fn_get_risk_tier;
/
-- Display compilation errors if any occur
SHOW ERRORS;
