# Phase VII Innovation — Live FinTech Risk Analytics Dashboard

**Student:** Kundwa Nkwaya Kelche (`20251IMA043`, Group D)  
**Project:** FinTech Credit & Cash Advance Risk Management  
**Oracle PDB:** `d_20251ima043_kelche_risk_db`

---

## 1. What It Does
This innovation connects **Power BI Desktop / Excel Power Query** directly to the live Oracle PDB (`d_20251ima043_kelche_risk_db`) so Management, Finance, and Risk Officers can monitor credit exposure without running manual SQL scripts.

Instead of exporting static CSV files that go stale immediately, the dashboard reads governed Oracle views and audit tables in real time while keeping **100% of business rules inside Oracle PL/SQL**.


## 2. Connected Oracle Objects
The dashboard pulls from four governed objects in `kelche_admin`:
- **`VW_RISK_SUMMARY_BY_GRADE`:** Aggregates total requests, approval rates, and block rates across loan grades `A` through `G`.
- **`VW_CASH_ADVANCE_REPORT`:** Joins borrower profiles, loan intents, grades, and evaluation decisions for drill-down risk analysis.
- **`VW_APPROVED_ADVANCES_RO`:** A `WITH READ ONLY` view tracking approved cash outlay and disbursement exposure.
- **`AUDIT_LOG`:** Surfaces `ALLOWED`, `DENIED`, and `COMPLETED` DML attempts recorded by `prc_log_audit` (`PRAGMA AUTONOMOUS_TRANSACTION`).
--

## 3. Tool & Connection Setup
- **Tool:** Power BI Desktop (or Microsoft Excel 2016+ → *Data → Get Data → From Database → From Oracle Database*)
- **Server / Service Name:** `localhost:1521/d_20251ima043_kelche_risk_db`
- **Credentials:** Username `risk_viewer` (least-privilege read-only user) or `kelche_admin` / Password `<your_password>` *(never commit real passwords)*

---

## 4. How to Run
1. Confirm the Oracle listener and PDB `d_20251ima043_kelche_risk_db` are open (`READ WRITE`).
2. Open Power BI Desktop (or Excel) → **Get Data → Oracle Database**.
3. Enter Server: `localhost:1521/d_20251ima043_kelche_risk_db` and sign in as `risk_viewer`.
4. Select **`VW_CASH_ADVANCE_REPORT`**, **`VW_RISK_SUMMARY_BY_GRADE`**, **`VW_APPROVED_ADVANCES_RO`**, and **`AUDIT_LOG`**.
5. Click **Load** and refresh the dashboard visuals.

---

## 5. Dashboard Visuals Explained (`dashboard_preview.png`)
[dashboard_preview.png]

- **KPI Cards (Top Row):** Track total cash advance requests, overall approval rate, blocked rate, and total approved cash outlay at a glance.
- **Exposure by Loan Grade (Bar Chart):** Compares requested and approved dollar exposure across grades `A`–`G` so risk officers can spot concentration in higher-risk tiers.
- **Decision Split (Donut Chart):** Shows the proportion of `APPROVED` vs. `BLOCKED` decisions automatically enforced by `pkg_risk_engine`.
- **Audit Log Activity (Table):** Lists recent database operations (`ALLOWED` vs. `DENIED`), giving security teams visibility into blocked weekend/holiday DML attempts.

---

## 6. Security & Governance
- The dashboard connects using the least-privilege `risk_viewer` account, which only has `SELECT` access on reporting views.
- It cannot insert, update, or delete base tables (`BORROWER`, `CASH_ADVANCE_REQUEST`, `RISK_EVALUATION_LOG`) and cannot bypass Phase VI triggers (`trg_borrower_dml_guard`, `trg_cash_advance_compound`) or `CHECK` constraints.
