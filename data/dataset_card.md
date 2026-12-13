# Dataset Card — Credit Risk Dataset (`data/raw/Credit Risk Data.csv`)

## 1. Dataset Metadata
- **Project:** FinTech Credit & Cash Advance Risk Management (INSY 8311)
- **Source Link:** https://www.kaggle.com/datasets/alexdister/credit-risk-dataset
- **License:** CC0: Public Domain (Kaggle Open Dataset)
- **Format:** CSV (`Credit Risk Data.csv`)
- **Size:** 32,581 records × 12 columns (5.9 MB)
- **Date Collected:** 2026-12-12
- **What One Record Represents:** One anonymized borrower profile and their associated loan/cash-advance application, including demographics, income, credit history length, requested amount, interest rate, and historical repayment outcome (`0` = repaid, `1` = defaulted).
- **Privacy / Anonymization:** The dataset contains no personally identifiable information (no names, national IDs, phone numbers, or addresses). Surrogate `borrower_id` and `request_id` keys will be assigned in Phase IV.

## 2. Raw Schema Overview
`person_age`, `person_income`, `person_home_ownership`, `person_emp_length`, `loan_intent`, `loan_grade`, `loan_amnt`, `loan_int_rate`, `loan_status`, `loan_percent_income`, `cb_person_default_on_file`, `cb_person_cred_hist_length`

## 3. Data Quality Check (Counts Reported — Not Fixed Yet)
Per Phase II rules, the raw file in `data/raw/` has **not** been modified. All cleaning will be performed in Phase IV.

| Quality Issue | Column(s) Affected | Observed Count / Details | Phase IV Action Planned |
| :--- | :--- | :--- | :--- |
| **Missing values (Nulls)** | `person_emp_length` | **895** missing values (2.75% of rows) | Impute median or flag as unknown during ETL |
| **Missing values (Nulls)** | `loan_int_rate` | **3,116** missing values (9.56% of rows) | Impute by `loan_grade` average rate |
| **Unrealistic age outliers** | `person_age` | Max age = **144** (outliers > 100 years) | Cap or filter invalid ages (> 100) |
| **Unrealistic employment length** | `person_emp_length` | Max length = **123.0** years (e.g., age 22 with 123 yrs) | Flag/cap where `emp_length > age - 14` |
| **Boolean / flag stored as text** | `cb_person_default_on_file` | Stored as `'Y'` / `'N'` text across 32,581 rows | Standardize to `Y`/`N` constraint |
| **Target class imbalance** | `loan_status` | **25,473** non-default (`0`, 78.18%) vs. **7,108** default (`1`, 21.82%) | Preserve both classes for risk scoring |
