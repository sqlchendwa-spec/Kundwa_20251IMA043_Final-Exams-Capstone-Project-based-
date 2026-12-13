
-- Script       : 04_prc_submit_cash_advance.sql (Phase V - Procedure 1)
-- Purpose      : Evaluates and inserts a new cash advance request and log 

CREATE OR REPLACE PROCEDURE prc_submit_cash_advance (
  p_borrower_id      IN  cash_advance_request.borrower_id%TYPE,
  p_intent_id        IN  cash_advance_request.intent_id%TYPE,
  p_grade_id         IN  cash_advance_request.grade_id%TYPE,
  p_requested_amount IN  cash_advance_request.requested_amount%TYPE,
  p_interest_rate    IN  cash_advance_request.interest_rate%TYPE,
  p_request_id       OUT cash_advance_request.request_id%TYPE,
  p_decision         OUT risk_evaluation_log.decision%TYPE
)
IS
  c_high_risk_cutoff CONSTANT NUMBER := 70; -- Score >= 70 is automatically blocked
  v_income           borrower.annual_income%TYPE;
  v_pct_income       cash_advance_request.percent_of_income%TYPE;
  v_eligible         CHAR(1);
  v_score            risk_evaluation_log.risk_score%TYPE;
  v_risk_level       risk_evaluation_log.risk_level%TYPE;
  e_invalid_amount   EXCEPTION;             -- Custom exception for invalid request amount
BEGIN
  -- Reject null or non-positive requested amounts before any database work
  IF p_requested_amount IS NULL OR p_requested_amount <= 0 THEN
    RAISE e_invalid_amount;
  END IF;

  -- Mark a transaction savepoint so partial inserts can be rolled back on error
  SAVEPOINT sp_before_advance;

  -- Look up the borrower's annual income to compute the debt-to-income ratio
  SELECT annual_income INTO v_income
  FROM borrower
  WHERE borrower_id = p_borrower_id;

  -- Calculate ratio (capped at 1.00) and call Phase V eligibility + scoring functions
  v_pct_income := LEAST(ROUND(p_requested_amount / v_income, 2), 1);
  v_eligible   := fn_is_borrower_eligible(p_borrower_id, p_requested_amount);
  v_score      := fn_calc_risk_score(p_borrower_id, p_grade_id, v_pct_income);

  -- Decide APPROVED vs BLOCKED and assign a risk level label
  IF v_eligible = 'N' OR v_score >= c_high_risk_cutoff THEN
    p_decision   := 'BLOCKED';
    v_risk_level := CASE WHEN v_score >= 85 THEN 'CRITICAL' ELSE 'HIGH' END;
  ELSE
    p_decision   := 'APPROVED';
    v_risk_level := CASE WHEN v_score >= 45 THEN 'MODERATE' ELSE 'LOW' END;
  END IF;

  -- Insert the new cash advance request and capture its generated request_id
  INSERT INTO cash_advance_request (
    borrower_id, intent_id, grade_id, requested_amount,
    interest_rate, percent_of_income, loan_status, request_status
  ) VALUES (
    p_borrower_id, p_intent_id, p_grade_id, p_requested_amount,
    p_interest_rate, v_pct_income, 0, p_decision
  )
  RETURNING request_id INTO p_request_id;

  -- Record the automated evaluation decision in risk_evaluation_log
  INSERT INTO risk_evaluation_log (
    request_id, risk_score, risk_level, decision, reviewed_by
  ) VALUES (
    p_request_id, v_score, v_risk_level, p_decision, 'PRC_SUBMIT_CASH_ADVANCE'
  );

EXCEPTION
  -- Handle invalid amount input
  WHEN e_invalid_amount THEN
    RAISE_APPLICATION_ERROR(-20010, 'Requested cash advance amount must be positive.');
  -- Roll back to savepoint if borrower, intent, or grade does not exist
  WHEN NO_DATA_FOUND THEN
    ROLLBACK TO sp_before_advance;
    RAISE_APPLICATION_ERROR(-20011, 'Borrower, Intent, or Grade record not found.');
  -- Roll back to savepoint on any unexpected error so no orphan row remains
  WHEN OTHERS THEN
    ROLLBACK TO sp_before_advance;
    RAISE_APPLICATION_ERROR(-20099, 'Failed to submit cash advance: ' || SQLERRM);
END prc_submit_cash_advance;
/
-- Display compilation errors if any occur
SHOW ERRORS;
