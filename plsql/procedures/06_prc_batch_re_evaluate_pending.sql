
-- Script       : 06_prc_batch_re_evaluate_pending.sql (Phase V - Procedure 3)
-- Purpose      : Batch-evaluates all PENDING requests via BULK COLLECT & FORALL

CREATE OR REPLACE PROCEDURE prc_batch_re_evaluate_pending (
  p_processed_count OUT NUMBER
)
IS
  c_high_risk_cutoff CONSTANT NUMBER := 70; -- Score >= 70 results in BLOCKED

  -- Explicit cursor selecting all cash advance requests still waiting for review
  CURSOR cur_pending IS
    SELECT request_id, borrower_id, grade_id, percent_of_income
    FROM cash_advance_request
    WHERE request_status = 'PENDING';

  -- Associative array/table types for bulk in-memory processing
  TYPE t_req_tab IS TABLE OF cur_pending%ROWTYPE;
  TYPE t_dec_tab IS TABLE OF cash_advance_request.request_status%TYPE INDEX BY PLS_INTEGER;
  TYPE t_scr_tab IS TABLE OF risk_evaluation_log.risk_score%TYPE INDEX BY PLS_INTEGER;

  v_reqs    t_req_tab;
  v_decs    t_dec_tab;
  v_scores  t_scr_tab;
BEGIN
  p_processed_count := 0;
  -- Savepoint ensures batch updates and log inserts stay atomic
  SAVEPOINT sp_batch_eval;

  -- Load all pending requests into memory in one bulk fetch
  OPEN cur_pending;
  FETCH cur_pending BULK COLLECT INTO v_reqs;
  CLOSE cur_pending;

  -- Exit early if there are no pending requests to process
  IF v_reqs.COUNT = 0 THEN
    RETURN;
  END IF;

  -- Score each pending request and determine APPROVED vs BLOCKED in memory
  FOR i IN 1 .. v_reqs.COUNT LOOP
    v_scores(i) := fn_calc_risk_score(v_reqs(i).borrower_id, v_reqs(i).grade_id, v_reqs(i).percent_of_income);
    v_decs(i)   := CASE WHEN v_scores(i) >= c_high_risk_cutoff THEN 'BLOCKED' ELSE 'APPROVED' END;
  END LOOP;

  -- Bulk-update request statuses in a single context switch
  FORALL i IN 1 .. v_reqs.COUNT
    UPDATE cash_advance_request
    SET request_status = v_decs(i)
    WHERE request_id = v_reqs(i).request_id;

  -- Bulk-insert evaluation audit rows for every processed request
  FORALL i IN 1 .. v_reqs.COUNT
    INSERT INTO risk_evaluation_log (request_id, risk_score, risk_level, decision, reviewed_by)
    VALUES (
      v_reqs(i).request_id,
      v_scores(i),
      CASE WHEN v_scores(i) >= 70 THEN 'HIGH' ELSE 'LOW' END,
      v_decs(i),
      'BATCH_CURSOR_ENGINE'
    );

  -- Return total number of requests evaluated
  p_processed_count := v_reqs.COUNT;
EXCEPTION
  -- Close cursor if still open, roll back partial batch work, and raise error
  WHEN OTHERS THEN
    IF cur_pending%ISOPEN THEN CLOSE cur_pending; END IF;
    ROLLBACK TO sp_batch_eval;
    RAISE_APPLICATION_ERROR(-20099, 'Batch re-evaluation failed: ' || SQLERRM);
END prc_batch_re_evaluate_pending;
/
-- Display compilation errors if any occur
SHOW ERRORS;
