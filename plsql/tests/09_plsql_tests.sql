-- Enable DBMS_OUTPUT so test results print to the SQL*Plus console
SET SERVEROUTPUT ON;

DECLARE
  v_req_id     cash_advance_request.request_id%TYPE;
  v_decision   risk_evaluation_log.decision%TYPE;
  v_limit      borrower.credit_limit%TYPE;
  v_cnt_before NUMBER;
  v_cnt_after  NUMBER;
  v_b_id       borrower.borrower_id%TYPE;
  v_i_id       loan_intent.intent_id%TYPE;
  v_g_low      loan_grade.grade_id%TYPE;
  v_g_high     loan_grade.grade_id%TYPE;
BEGIN
  -- Pick sample IDs from existing data for repeatable unit tests
  SELECT MIN(borrower_id) INTO v_b_id   FROM borrower WHERE default_on_file = 'N';
  SELECT MIN(intent_id)   INTO v_i_id   FROM loan_intent;
  SELECT MIN(grade_id)    INTO v_g_low  FROM loan_grade WHERE grade_code = 'A';
  SELECT MIN(grade_id)    INTO v_g_high FROM loan_grade WHERE grade_code IN ('F','G');

  -- TEST 1 (Normal): Safe borrower & grade A should be APPROVED
  pkg_risk_engine.submit_advance(v_b_id, v_i_id, v_g_low, 500, 9.5, v_req_id, v_decision);
  DBMS_OUTPUT.PUT_LINE('[TEST 1 Normal] Expected: APPROVED | Actual: ' || v_decision || ' (req=' || v_req_id || ')');
  ROLLBACK; -- Keep test data clean after verification

  -- TEST 2 (Edge/High-risk): Grade F/G should be BLOCKED
  IF v_g_high IS NOT NULL THEN
    pkg_risk_engine.submit_advance(v_b_id, v_i_id, v_g_high, 500, 18.0, v_req_id, v_decision);
    DBMS_OUTPUT.PUT_LINE('[TEST 2 High-Risk] Expected: BLOCKED | Actual: ' || v_decision || ' (req=' || v_req_id || ')');
    ROLLBACK;
  END IF;

  -- TEST 3 (IN OUT capping): Requesting an oversized credit limit gets capped to policy max
  v_limit := 999999;
  prc_adjust_credit_limit(v_b_id, v_limit);
  DBMS_OUTPUT.PUT_LINE('[TEST 3 IN OUT Cap] Adjusted limit = ' || v_limit);
  ROLLBACK;

  -- TEST 4 (Invalid Input): Negative amount must raise ORA-20010 and leave row count unchanged
  SELECT COUNT(*) INTO v_cnt_before FROM cash_advance_request;
  BEGIN
    prc_submit_cash_advance(v_b_id, v_i_id, v_g_low, -100, 10.0, v_req_id, v_decision);
  EXCEPTION
    WHEN OTHERS THEN
      DBMS_OUTPUT.PUT_LINE('[TEST 4 Invalid] Expected error -20010 | Actual: ' || SQLERRM);
  END;
  -- Verify no partial row was inserted when the procedure raised an error
  SELECT COUNT(*) INTO v_cnt_after FROM cash_advance_request;
  DBMS_OUTPUT.PUT_LINE('[TEST 5 Rollback Proof] Count before=' || v_cnt_before || ' after=' || v_cnt_after);
END;
/

-- Verify all PL/SQL objects compiled cleanly with STATUS = VALID
SELECT object_name, object_type, status
FROM user_objects
WHERE object_type IN ('FUNCTION','PROCEDURE','PACKAGE','PACKAGE BODY')
ORDER BY object_type, object_name;
