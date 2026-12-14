
-- Banking Reconciliation Portfolio
-- Step 1: Database Setup

CREATE DATABASE IF NOT EXISTS banking_reconciliation;

USE banking_reconciliation;

-- Step 2: Create Transactions Staging Table

CREATE TABLE IF NOT EXISTS transactions_staging (
    transaction_id VARCHAR(20),
    transaction_date DATE,
    customer_id VARCHAR(20),
    transaction_amount VARCHAR(20),
    currency VARCHAR(3),
    product_type VARCHAR(50),
    channel VARCHAR(30),
    processing_team VARCHAR(30),
    transaction_status VARCHAR(30),
    expected_settlement_date DATE
);


-- Step 3: Create Settlements Staging Table

CREATE TABLE IF NOT EXISTS settlements_staging (
    transaction_id VARCHAR(30),
    settlement_date VARCHAR(30),
    settled_amount VARCHAR(30),
    currency VARCHAR(10),
    settlement_status VARCHAR(30),
    fee_charged VARCHAR(30),
    settlement_team VARCHAR(50)
);


-- Step 4: Import Source Data
-- Transaction file: transactions_raw_sql.csv
-- Expected records: 3015
-- Settlement file: settlements_rawSQL.csv
-- Expected records: 2937
--
-- Import data into the corresponding staging tables.
-- Do not reimport into already populated tables.




-- Source CSV Format Notes
-- Both files are comma-separated and UTF-8 with BOM.
-- Transaction dates: YYYY-MM-DD
-- Settlement dates: DD-Mon-YYYY
-- Settlement amounts may contain commas inside quotes.
-- Import quoted amounts as a single field.
-- Preserve raw values in staging tables.
-- Date and amount conversions happen during cleaning.


-- Step 5: Import Using MySQL Workbench
-- 1. Right-click the banking_reconciliation schema.
-- 2. Select Table Data Import Wizard.
-- 3. Choose the transactions_raw_sql.csv file.
-- 4. Select the existing transactions_staging table.
-- 5. Verify column mapping and CSV settings.
-- 6. Complete the import into an empty table.
-- 7. Repeat for settlements_rawSQL.csv,
--    selecting settlements_staging.
-- 8. Verify the imported record counts.
--
-- Expected transactions: 3015
-- Expected settlements: 2937
--
-- IMPORTANT:
-- Do not import again into populated tables.
-- Confirm date and quoted amount parsing.
