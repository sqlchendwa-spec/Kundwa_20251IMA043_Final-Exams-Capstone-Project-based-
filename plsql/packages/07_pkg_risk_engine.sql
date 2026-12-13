-- Package Specification: public interface for submitting advances and checking totals
CREATE OR REPLACE PACKAGE pkg_risk_engine AS
  c_risk_cutoff CONSTANT NUMBER := 70; -- Shared risk score threshold for blocking

  -- Submits a cash advance request and returns the new ID and decision
  PROCEDURE submit_advance (
    p_borrower_id      IN  cash_advance_request.borrower_id%TYPE,
    p_intent_id        IN  cash_advance_request.intent_id%TYPE,
    p_grade_id         IN  cash_advance_request.grade_id%TYPE,
    p_requested_amount IN  cash_advance_request.requested_amount%TYPE,
    p_interest_rate    IN  cash_advance_request.interest_rate%TYPE,
    p_request_id       OUT cash_advance_request.request_id%TYPE,
    p_decision         OUT risk_evaluation_log.decision%TYPE
  );

  -- Returns the total approved cash advance amount for a given borrower
  FUNCTION get_borrower_total_approved (
    p_borrower_id IN borrower.borrower_id%TYPE
  ) RETURN NUMBER;
END pkg_risk_engine;
/
-- Show any specification compilation errors
SHOW ERRORS;

-- Package Body: implements the public procedures/functions and private helpers
CREATE OR REPLACE PACKAGE BODY pkg_risk_engine AS

  -- Private helper (hidden from external callers) to map a score to a risk tier label
  FUNCTION priv_classify_level (p_score IN NUMBER) RETURN VARCHAR2 IS
  BEGIN
    IF p_score >= 85 THEN RETURN 'CRITICAL';
    ELSIF p_score >= c_risk_cutoff THEN RETURN 'HIGH';
    ELSIF p_score >= 45 THEN RETURN 'MODERATE';
    ELSE RETURN 'LOW';
    END IF;
  END priv_classify_level;

  -- Public wrapper that delegates submission to prc_submit_cash_advance
  PROCEDURE submit_advance (
    p_borrower_id      IN  cash_advance_request.borrower_id%TYPE,
    p_intent_id        IN  cash_advance_request.intent_id%TYPE,
    p_grade_id         IN  cash_advance_request.grade_id%TYPE,
    p_requested_amount IN  cash_advance_request.requested_amount%TYPE,
    p_interest_rate    IN  cash_advance_request.interest_rate%TYPE,
    p_request_id       OUT cash_advance_request.request_id%TYPE,
    p_decision         OUT risk_evaluation_log.decision%TYPE
  ) IS
    v_level VARCHAR2(20);
  BEGIN
    -- Run the core submission and risk evaluation procedure
    prc_submit_cash_advance(
      p_borrower_id, p_intent_id, p_grade_id,
      p_requested_amount, p_interest_rate,
      p_request_id, p_decision
    );
    -- Classify the resulting decision using the private helper
    v_level := priv_classify_level(CASE WHEN p_decision = 'BLOCKED' THEN 80 ELSE 25 END);
  END submit_advance;

  -- Sums all APPROVED requests for one borrower (returns 0 if none exist)
  FUNCTION get_borrower_total_approved (
    p_borrower_id IN borrower.borrower_id%TYPE
  ) RETURN NUMBER IS
    v_total NUMBER;
  BEGIN
    SELECT NVL(SUM(requested_amount), 0)
    INTO v_total
    FROM cash_advance_request
    WHERE borrower_id = p_borrower_id
      AND request_status = 'APPROVED';
    RETURN v_total;
  EXCEPTION
    -- Catch any unexpected query error
    WHEN OTHERS THEN
      RAISE_APPLICATION_ERROR(-20099, 'Error calculating total approved: ' || SQLERRM);
  END get_borrower_total_approved;

END pkg_risk_engine;
/
-- Show any body compilation errors
SHOW ERRORS;
