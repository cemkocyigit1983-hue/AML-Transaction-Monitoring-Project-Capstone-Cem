USE aml_full_pack;

-- Keep one complete SQL result in this session, independent of the Workbench grid limit.
DROP TEMPORARY TABLE IF EXISTS wb_eligible_customers;
CREATE TEMPORARY TABLE wb_eligible_customers AS
/* ORIGINAL_POPULATION_QUERY */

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
