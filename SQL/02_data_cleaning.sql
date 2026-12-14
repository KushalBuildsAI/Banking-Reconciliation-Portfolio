
-- Banking Reconciliation Portfolio
-- Step 1: Remove Exact Duplicate Transactions

USE banking_reconciliation;

CREATE TABLE IF NOT EXISTS transactions_deduplicate AS
SELECT DISTINCT *
FROM transactions_staging;


-- Step 2: Clean Transaction Data

CREATE TABLE IF NOT EXISTS transactions_cleaned AS
SELECT
    UPPER(TRIM(transaction_id)) AS transaction_id,
    transaction_date,
    TRIM(customer_id) AS customer_id,
    CAST(NULLIF(TRIM(transaction_amount), '')
     AS DECIMAL(12,2)) AS transaction_amount,
    UPPER(TRIM(currency)) AS currency,
    TRIM(product_type) AS product_type,
    TRIM(channel) AS channel,
    TRIM(processing_team) AS processing_team,
   UPPER(TRIM(transaction_status)) AS transaction_status,
    expected_settlement_date
FROM transactions_deduplicate;


-- Step 3: Clean Settlement Data

CREATE TABLE IF NOT EXISTS settlements_cleaned AS
SELECT
    UPPER(TRIM(transaction_id)) AS transaction_id,
    STR_TO_DATE(TRIM(settlement_date), '%d-%b-%Y')
        AS settlement_date,
    CAST(REPLACE(TRIM(settled_amount), ',', '')
        AS DECIMAL(12,2)) AS settled_amount,
    UPPER(TRIM(currency)) AS currency,
    UPPER(TRIM(settlement_status)) AS settlement_status,
    CAST(TRIM(fee_charged) AS DECIMAL(12,2))
        AS fee_charged,
    TRIM(settlement_team) AS settlement_team
FROM settlements_staging;


SELECT
    settlement_date,
    STR_TO_DATE(TRIM(settlement_date), '%d-%b-%Y')
        AS converted_date,
    settled_amount,
    CAST(REPLACE(TRIM(settled_amount), ',', '')
        AS DECIMAL(12,2)) AS converted_amount
FROM settlements_staging
LIMIT 5;


SELECT
    COUNT(*) AS total_records,
    SUM(
        STR_TO_DATE(TRIM(settlement_date), '%d-%b-%Y')
        IS NULL
    ) AS invalid_dates,
    SUM(
        CASE
            WHEN settled_amount IS NULL
              OR REPLACE(TRIM(settled_amount), ',', '')
                 NOT REGEXP '^[0-9]+([.][0-9]{1,2})?$'
            THEN 1
            ELSE 0
        END
    ) AS invalid_amount_formats
FROM settlements_staging;


-- Settlement Data Quality Validation
-- Total records checked: 2937
-- Invalid settlement dates: 0
-- Invalid amount formats: 0
-- All records passed the tested format checks.




SELECT
    (SELECT COUNT(*)
     FROM transactions_deduplicate
     WHERE transaction_amount IS NULL
        OR TRIM(transaction_amount) = '')
        AS original_missing_amounts,

    (SELECT COUNT(*)
     FROM transactions_cleaned
     WHERE transaction_amount IS NULL)
        AS cleaned_null_amounts;

-- Transaction Amount Validation
-- Missing raw amounts: 11
-- NULL cleaned amounts: 11
-- Missing-value counts match.