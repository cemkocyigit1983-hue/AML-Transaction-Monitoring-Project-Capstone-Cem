USE aml_full_pack;

-- Keep one complete SQL result in this session, independent of the Workbench grid limit.
DROP TEMPORARY TABLE IF EXISTS wb_eligible_customers;
CREATE TEMPORARY TABLE wb_eligible_customers AS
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

-- Count occurrences per ID on each side so duplicates cannot hide behind equal totals.
DROP TEMPORARY TABLE IF EXISTS wb_population_id_check;
CREATE TEMPORARY TABLE wb_population_id_check AS
SELECT customer_id, SUM(from_sql) AS sql_rows, SUM(from_pandas) AS pandas_rows
FROM (
    SELECT customer_id, 1 AS from_sql, 0 AS from_pandas FROM wb_eligible_customers
    UNION ALL
    SELECT customer_id, 0 AS from_sql, 1 AS from_pandas FROM pandas_population
) AS both_lists
GROUP BY customer_id;

SELECT SUM(sql_rows) AS mysql_rows,
       SUM(pandas_rows) AS pandas_rows,
       SUM(sql_rows > 0 AND pandas_rows = 0) AS only_in_mysql,
       SUM(pandas_rows > 0 AND sql_rows = 0) AS only_in_pandas,
       SUM(sql_rows > 1) AS repeated_mysql_ids,
       SUM(pandas_rows > 1) AS repeated_pandas_ids,
       SUM(customer_id IS NULL OR TRIM(customer_id) = '') AS blank_ids,
       CASE WHEN COUNT(*) > 0
                  AND SUM(sql_rows <> 1 OR pandas_rows <> 1
                          OR customer_id IS NULL OR TRIM(customer_id) = '') = 0
            THEN 'PASS' ELSE 'CHECK' END AS id_check
FROM wb_population_id_check;

-- An empty second grid is expected after a pass. Counts show the problem for each exception.
SELECT customer_id, sql_rows, pandas_rows
FROM wb_population_id_check
WHERE sql_rows <> 1 OR pandas_rows <> 1 OR customer_id IS NULL OR TRIM(customer_id) = ''
ORDER BY customer_id;
