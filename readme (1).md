# FinTech Credit & Cash Advance Risk Management

## 1. Project Identity
- **Project Title:** FinTech Credit & Cash Advance Risk Management
- **Student Name:** Kundwa Nkwaya Kelche
- **Student ID:** `20251IMA043`
- **Course:** INSY 8311 – Database Development with PL/SQL (Group D)
- **Instructor:** Eric Maniraguha
- **Academic Year:** 2026–2027 (Semester I)
- **Oracle PDB:** `d_20251ima043_kelche_risk_db`
- **Repository:** [GitHub Repository](https://www.google.com/search?q=https%3A%2F%2Fgithub.com%2Fsqlchendwa-spec%2FKundwa_20251IMA043_Final-Exams-Capstone-Project-based-)

---

## 2. Problem Statement & Objectives
- **Problem:** Instant cash advance and credit-line platforms face high default exposure when borrower risk checks are manual or inconsistent. Slow approvals frustrate low-risk customers, while missed red flags allow high-risk requests to slip through.
- **Main Objective:** Build an automated Oracle PL/SQL risk-evaluation database that scores borrower profiles in real time, approves safe cash advances, blocks high-risk requests, and logs every decision for auditing and analytics.
- **Specific Objectives:**
  1. Model the end-to-end credit evaluation workflow in BPMN (Phase I) and normalize historical credit data into 3NF (Phase II).
  2. Provision an isolated Oracle PDB with dedicated data, index, and temporary tablespaces (Phase III).
  3. Enforce data integrity with named constraints, referential rules, indexes, and reporting views (Phase IV).
  4. Automate risk scoring, eligibility checks, credit-limit capping, and bulk re-evaluation in PL/SQL (Phase V).
  5. Enforce weekday/holiday DML restrictions, autonomous audit logging, access control, and SQL-injection protection (Phase VI).
  6. Connect a live Analytics Dashboard (Power BI / Excel Power Query) to Oracle views and present the complete pipeline (Phase VII).

---

## 3. Data Source
- **Dataset:** [Credit Risk Dataset (Kaggle)](https://www.google.com/search?q=https%3A%2F%2Fwww.kaggle.com%2Fdatasets%2Falexdister%2Fcredit-risk-dataset)
- **License & Format:** Public Kaggle dataset (`Credit Risk Data.csv` + `Data Dictionary.csv`, 5.9 MB)
- **Details:** See [data/dataset\_card.md](https://www.google.com/search?q=data%2Fdataset_card.md) for record definitions and raw data quality counts.

---

## 4. Business Process (Phase I)
- **Modeling Tool:** diagrams.net (draw.io)
- **Swimlanes:** `Customer`, `Risk Department`, `Management`, `Finance`, and `Credit Office`
- **Artifacts:** [docs/business\_process/](https://www.google.com/search?q=docs%2Fbusiness_process%2F)

---

## 5. Database Design (Phases II & IV)
- **Normalization:** `UNF → 1NF → 2NF → 3NF` across 6 related tables: `HOME_OWNERSHIP_TYPE`, `BORROWER`, `LOAN_INTENT`, `LOAN_GRADE`, `CASH_ADVANCE_REQUEST`, and `RISK_EVALUATION_LOG`.
- **ERD:** [docs/design/erd.png](https://www.google.com/search?q=docs%2Fdesign%2Ferd.png)
- **Normalization & Data Dictionary:** [docs/design/normalization.md](https://www.google.com/search?q=docs%2Fdesign%2Fnormalization.md) | [docs/design/data\_dictionary.md](https://www.google.com/search?q=docs%2Fdesign%2Fdata_dictionary.md)

---

## 6. How to Run (Step-by-Step)
Connect to Oracle as `SYSDBA` first, then switch to `kelche_admin` on `d_20251ima043_kelche_risk_db`:
1. **Phase III (PDB & Storage):** Run `database/setup/01_create_pdb.sql` through `05_verify.sql`.
2. **Phase IV (Tables, Constraints, Indexes, Views & Data):** Run `database/ddl/01_create_tables.sql` → `04_views.sql`, import `data/raw/Credit Risk Data.csv` into `STG_CREDIT_RISK`, run `database/dml/06_clean.sql` → `07_load_tables.sql`, and verify with `database/tests/08_constraint_tests.sql` → `10_validation.sql`.
3. **Phase V (PL/SQL Engine):** Compile `plsql/functions/` (`01`–`03`), `plsql/procedures/` (`04`–`06`), `plsql/packages/07_pkg_risk_engine.sql`, then run `plsql/analytics/08_window_analytics.sql` and `tests/09_plsql_tests.sql`.
4. **Phase VI (Triggers, Audit & Security):** Compile `plsql/triggers/` (`HOLIDAYS`, `AUDIT_LOG`, `prc_log_audit`, `pkg_dml_guard`, `trg_borrower_dml_guard`, `trg_cash_advance_compound`) and run audit/security/trace tests.

---

## 7. PL/SQL, Triggers & Security Summary
- **Functions:** `fn_calc_risk_score`, `fn_is_borrower_eligible`, `fn_get_risk_tier`.
- **Procedures & Package:** `prc_submit_cash_advance` (`SAVEPOINT` atomic insert + log), `prc_adjust_credit_limit` (`IN OUT` capping), `prc_batch_re_evaluate_pending` (`BULK COLLECT` / `FORALL`), grouped in `pkg_risk_engine` with private helper `priv_classify_level`.
- **Triggers & Auditing:** Simple trigger (`trg_borrower_dml_guard`) and compound trigger (`trg_cash_advance_compound`) block weekday/holiday DML (`ORA-20100`/`-20101`) while `PRAGMA AUTONOMOUS_TRANSACTION` (`prc_log_audit`) persists every `ALLOWED`/`DENIED` attempt in `AUDIT_LOG`.
- **Security:** Least-privilege `risk_viewer` user (read-only on `vw_cash_advance_report`) and bind-variable dynamic SQL preventing SQL injection.

---

## 8. Innovation (Analytics Dashboard)
- **Tool:** Power BI / Excel Power Query connected live to `d_20251ima043_kelche_risk_db` via `vw_cash_advance_report`, `vw_risk_summary_by_grade`, `vw_approved_advances_ro`, and `audit_log`.
- **Details:** See [innovation/README.md](https://www.google.com/search?q=innovation%2FREADME.md).

---

## 9. Data Pipeline, Challenges & Future Work
- **Data Pipeline:** [docs/pipeline/data\_pipeline.png](https://www.google.com/search?q=docs%2Fpipeline%2Fdata_pipeline.png)
- **Challenges & Solutions:**
  - *Dirty raw CSV data:* Outliers like `person_age = 144` and `person_emp_length = 123.0` plus missing interest rates were isolated in a `VARCHAR2` staging table and cleaned via PL/SQL before loading.
  - *Oracle syntax & PDB pathing:* Resolved `ORA-65016` using `FILE_NAME_CONVERT` and avoided `ON UPDATE CASCADE` by using immutable surrogate identity keys.
  - *Mutating-table & rollback auditing:* Solved with a `COMPOUND TRIGGER` and `PRAGMA AUTONOMOUS_TRANSACTION` so denied attempts are still committed to `AUDIT_LOG`.
- **Future Work:** Add `DBMS_SCHEDULER` nightly batch risk alerts, expose Oracle REST Data Services (ORDS) endpoints for mobile loan apps, and integrate machine-learning default probabilities.

---

## 10. References (APA)
- Alexdister. (2026). *Credit Risk Dataset* [Data set]. Kaggle. https://www.kaggle.com/datasets/alexdister/credit-risk-dataset
- Oracle Corporation. (2024). *Oracle Database PL/SQL Language Reference (19c/21c)*. Oracle Help Center. https://docs.oracle.com/en/database/oracle/oracle-database/
- Oracle Corporation. (2024). *Oracle Database Security Guide*. Oracle Help Center. https://docs.oracle.com/en/database/oracle/oracle-database/
