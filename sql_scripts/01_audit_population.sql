-- MySQL 8.x | Audit population for May 2025 through October 2026.
-- Run after loading the clean tables as customers, transactions and alerts.
-- Compare customer IDs and counts with the pandas audit_population.csv.
WITH activity AS (
    SELECT t.customer_id,
           COUNT(*) AS transaction_count,
           SUM(CASE WHEN t.status = 'approved' THEN 1 ELSE 0 END) AS approved_count
    FROM transactions AS t
    WHERE t.txn_at >= '2025-05-01' AND t.txn_at < '2026-11-01'
    GROUP BY t.customer_id
)
SELECT c.customer_id, c.segment, c.kyc_risk_rating, c.expected_monthly_volume,
       a.transaction_count, a.approved_count
FROM customers AS c
JOIN activity AS a ON a.customer_id = c.customer_id
WHERE NOT EXISTS (
    SELECT 1
    FROM alerts AS al
    WHERE al.customer_id = c.customer_id
      AND al.raised_at >= '2025-05-01' AND al.raised_at < '2026-11-01'
)
ORDER BY c.customer_id;
