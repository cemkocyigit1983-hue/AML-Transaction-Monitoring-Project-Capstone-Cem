USE aml_full_pack;
SELECT t.*, IF(expected_rows = mysql_rows, 'PASS', 'CHECK') AS import_check
FROM (
SELECT 'customers' AS table_name, 10000 AS expected_rows, COUNT(*) AS mysql_rows FROM `customers`
UNION ALL
SELECT 'accounts' AS table_name, 17282 AS expected_rows, COUNT(*) AS mysql_rows FROM `accounts`
UNION ALL
SELECT 'transactions' AS table_name, 7180878 AS expected_rows, COUNT(*) AS mysql_rows FROM `transactions`
UNION ALL
SELECT 'alerts' AS table_name, 7145 AS expected_rows, COUNT(*) AS mysql_rows FROM `alerts`
UNION ALL
SELECT 'cases' AS table_name, 742 AS expected_rows, COUNT(*) AS mysql_rows FROM `cases`
UNION ALL
SELECT 'pandas_population' AS table_name, 7423 AS expected_rows, COUNT(*) AS mysql_rows FROM `pandas_population`
) AS t;
