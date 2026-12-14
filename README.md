# Banking Transaction Reconciliation & Data Quality Analysis

**Portfolio project | MySQL · SQL · Excel / Power Query · Synthetic financial data**

## Business problem

Financial operations teams need to compare payment transaction records with settlement records to identify missing matches, inconsistent amounts, currency mismatches, delays, and records needing investigation. These exceptions can affect the accuracy of operational reporting and may warrant follow-up by payment operations teams.

## Project objective

Build a SQL-based reconciliation workflow that imports simulated banking records, checks data quality, matches transactions to settlements, and produces an evidence-based exception report.

> **Data disclaimer:** All transaction and settlement records are synthetic and AI-generated. This project demonstrates analytical methods, not real financial incidents, client losses, or production-bank experience.

## Dataset and data-quality checks

| Measure | Result |
|---|---:|
| Raw transaction rows | 3,015 |
| Exact duplicate transaction-row occurrences | 15 |
| Distinct transaction rows after deduplication | 3,000 |
| Transaction rows with missing amounts | 11 |
| Transaction rows with missing/blank IDs | 9 |
| Settlement rows | 2,937 |
| Settlement dates failing the tested parsing rule | 0 |
| Settlement amounts failing the tested format rule | 0 |

## Reconciliation findings

| Exception / observation | Result |
|---|---:|
| Transactions with usable IDs and no matching settlement record | 90 |
| Of these, transactions marked `Completed` | 86 |
| Settlement rows with no matching transaction ID | 23 |
| Successful, same-currency settlement IDs with an amount difference | 77 |
| Amount differences equal to recorded fees | 12 |
| Remaining potential amount discrepancies after fee comparison | 65 |
| Unique IDs with currency mismatches | 18 |
| Unique IDs with late records marked `SETTLED` | 679 |
| Late-settled IDs whose transaction status is `Processing` or `Rejected` | 57 |
| Unique IDs with at least one `FAILED` settlement record | 82 |
| Unique IDs with at least one `PENDING` settlement record | 115 |

**Interpretation:** These are potential exceptions requiring investigation—not confirmed payment failures, fraudulent transactions, unauthorised fees, or financial losses. Categories can overlap. Counts use the specific record/ID definitions shown, so they should not be added together.

## Methods

- Imported source CSV files to MySQL staging tables.
- Removed exact duplicate transaction rows and standardised whitespace, IDs, currency codes and statuses.
- Converted textual financial amounts to `DECIMAL(12,2)` and settlement dates to `DATE`; retained missing transaction amounts as `NULL`.
- Used SQL joins, filters, date differences, aggregates and distinct-ID counts to identify reconciliation exceptions.
- Documented validation results and unresolved differences for transparent reporting.

## Files

```text
Banking_Reconciliation_Portfolio/
├── README.md
├── DATA/
│   ├── transactions_raw_sql.csv
│   └── settlements_rawSQL.csv
└── SQL/
    ├── 01_data_import.sql
    ├── 02_data_cleaning.sql
    └── 03_reconciliation.sql
```

## Reproducing the analysis (work in progress)

1. Use MySQL 8 and MySQL Workbench. Create the staging tables using `SQL/01_data_import.sql`.
2. Import the two CSV files into **empty** staging tables using the documented CSV settings and verify the row counts (3,015 and 2,937).
3. Run `SQL/02_data_cleaning.sql` in a fresh project database, then run `SQL/03_reconciliation.sql`.
4. Compare the output against the results above. Avoid reimporting into populated tables.

**Reproducibility status (13 December 2026):** The reconstructed transaction table (3,000 rows) and settlement table (2,937 rows) were each compared against the previously cleaned MySQL tables. Multiset row-level comparisons—including repeated-row frequencies—returned **zero differing row patterns and zero unmatched occurrences** for both datasets, after standardising transaction-ID case (and transaction-status case for the transaction comparison). The 22 non-standardised transaction IDs in the previously cleaned table accounted for the earlier 44 differing row patterns. This validates the reconstructed cleaned outputs against the existing tables **under the documented normalisation**, not an end-to-end import into a new database. An independent fresh-database CSV import and full replay are still pending.

Scripts using `CREATE TABLE IF NOT EXISTS` do not refresh pre-existing tables. Use a fresh schema for replay; never execute import/cleaning steps over populated production tables.

## Limitations and next steps

- A previous Excel / Power Query late-settlement count was **674**, while the SQL count is **679**. The five-ID difference remains unresolved and should not be concealed.
- Recorded fees explaining 12 amount differences do **not** establish compliance with any bank's actual fee policy; that would require authorised policy records.
- Settlement statuses and transaction statuses can differ; a `Completed` transaction does not by itself confirm settlement, and a missing match does not prove failure.
- Complete an independent fresh-database import/replay, then create a small Power BI exception-monitoring dashboard from the verified output.

## What this demonstrates

Practical SQL data preparation, record reconciliation, exception investigation, validation, business-impact reasoning and communication of limitations for entry-level data operations and financial data analysis work.



## Power BI Dashboard

An initial Power BI report built using cleaned transaction and
settlement data imported from MySQL.

The report includes:
- Total transaction and settlement record counts
- Unmatched transactions KPI
- Unmatched transactions by transaction status
- Settlement records by settlement status

The analysis uses synthetic financial data.

### Dashboard Preview

![Banking Reconciliation Dashboard](POWER_BI/dashboard_preview.png)

The editable Power BI report is available in the POWER_BI folder.
Refreshing the report requires access to the underlying MySQL data source.
