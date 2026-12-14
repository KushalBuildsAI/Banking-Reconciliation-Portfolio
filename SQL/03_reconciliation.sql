USE banking_reconciliation;
show tables;

SELECT COUNT(Distinct upper(trim(t.transaction_id))) AS unique_amount_mismatch_ids 
from transactions_cleaned AS t
INNER JOIN settlements_cleaned AS s
ON upper(TRIM(t.transaction_id)) = s.transaction_id 
WHERE t.transaction_amount <> s.settled_amount 
AND s.settlement_status="SETTLED" 
AND Upper(trim(t.currency)) = s.currency;






SELECT t.transaction_id,
	t.transaction_amount,
    s.settled_amount,
    t.transaction_amount - s.settled_amount as amount_difference,
    s.fee_charged,
     (t.transaction_amount - s.settled_amount) - s.fee_charged as fee_adjusted_difference
from transactions_cleaned AS t
INNER JOIN settlements_cleaned AS s
ON upper(TRIM(t.transaction_id)) = s.transaction_id 
WHERE t.transaction_amount <> s.settled_amount 
AND s.settlement_status="SETTLED" 
AND Upper(trim(t.currency)) = s.currency
AND (t.transaction_amount - s.settled_amount) - s.fee_charged <> 0;  
 
  
 SELECT COUNT(DISTINCT UPPER(TRIM(t.transaction_id)))
       AS unique_currency_mismatch_ids
  from transactions_cleaned AS t
 INNER JOIN settlements_cleaned as s
 ON upper(trim(t.transaction_id)) = s.transaction_id
 WHERE upper(trim(t.currency)) <> s.currency;
 
 
 
 
 
 
 Select t.transaction_id ,
 t.currency,
 s.currency
 from transactions_cleaned AS t
 INNER JOIN settlements_cleaned as s
 ON upper(trim(t.transaction_id)) = s.transaction_id
 WHERE upper(trim(t.currency)) <> s.currency;
 
SELECT t.transaction_id,
	t.expected_settlement_date,
    s.settlement_date,
    datediff(s.settlement_date,t.expected_settlement_date) AS delay_days
FROM transactions_cleaned AS t
INNER JOIN settlements_cleaned as s
ON upper(trim(t.transaction_id)) = s.transaction_id
WHERE s.settlement_status="SETTLED"
AND datediff(s.settlement_date,t.expected_settlement_date) > 0;

 
-- Quality Review: Late Settlement Status
-- 679 unique IDs with late SETTLED records
-- 622 Completed, 42 Processing, 15 Rejected
-- 57 IDs require status consistency review
-- Excel previously reported 674; difference unresolved
 SELECT t.transaction_status,
       COUNT(DISTINCT UPPER(TRIM(t.transaction_id))) AS late_count 
 FROM transactions_cleaned AS t
INNER JOIN settlements_cleaned as s
ON upper(trim(t.transaction_id)) = s.transaction_id
WHERE s.settlement_status="SETTLED"
AND datediff(s.settlement_date,t.expected_settlement_date) > 0
GROUP BY t.transaction_status;



SELECT COUNT( distinct upper(trim(f.transaction_id)))  AS unique_failed_transactions
FROM settlements_cleaned as f
INNER JOIN settlements_cleaned as s
ON f.transaction_id= s.transaction_id
where f.settlement_status="FAILED"
AND s.settlement_status = "SETTLED";
 
 
 SELECT COUNT(distinct upper(trim(s.transaction_id))) as unique_pending_transactions
 FROM settlements_cleaned AS s
 WHERE s.settlement_status="PENDING";
 
 select COUNT(DISTINCT upper(trim(f.transaction_id))) as pending_and_settled_ids
 from settlements_cleaned as f
 INNER join settlements_cleaned as s
 ON f.transaction_id = s.transaction_id
 WHERE f.settlement_status = "PENDING"
 AND s.settlement_status = "SETTLED";
 
 
 
 
 SELECT s.settlement_status , count(*) AS status_count , count(distinct s.transaction_id) AS unique_transaction_ids
 FROM settlements_cleaned AS s
 GROUP BY settlement_status;
 
 
  
  
 
-- Quality Review: Unmatched Transactions
-- 90 unmatched records:
-- 86 Completed, 3 Processing, 1 Rejected
-- Completed status does not confirm settlement.
-- Investigate missing settlement evidence.
SELECT
    t.transaction_status,
    COUNT(*) AS unmatched_count
FROM transactions_cleaned AS t
LEFT JOIN settlements_cleaned AS s
    ON UPPER(TRIM(t.transaction_id)) = s.transaction_id
WHERE s.transaction_id IS NULL
  AND t.transaction_id IS NOT NULL
  AND TRIM(t.transaction_id) <> ''
GROUP BY t.transaction_status;

 
 
 
 



