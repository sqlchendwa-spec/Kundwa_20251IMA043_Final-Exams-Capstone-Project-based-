Phase II - Normalization

This document shows how we take one big record of a loan and break it down into small, safe tables so there are no duplicates or errors.

**Step 1: Unnormalized Form (One  table)
**All borrower data, loan details, and risk decisions are crammed into a single row.

**Step 2: First Normal Form (Remove repeating groups)
**If a borrower had multiple loans or items, we separate them so every row holds only one thing.

**Step 3: Second Normal Form (Remove partial dependencies)
**We separate data that depends only on part of the key. Borrower info goes to a Borrower table, and loan specs go to a Loan table.

**Step 4: Third Normal Form (Remove transitive dependencies)
**We remove facts that don't directly describe the key. For example, borrower credit tier depends on their grade, not the request itself, so we move credit tiers to a separate table.
