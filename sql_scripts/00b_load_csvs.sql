USE aml_full_pack;

SET SESSION sql_mode = 'STRICT_ALL_TABLES,NO_ENGINE_SUBSTITUTION';

-- customers_clean.csv
LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.4/Uploads/customers_clean.csv'
INTO TABLE `customers`
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY ''
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES
(@field0, @field1, @field2, @field3, @field4, @field5, @field6, @field7, @field8, @field9, @field10, @field11, @field12, @field13, @field14, @field15, @field16, @field17, @field18, @field19, @field20, @field21, @field22, @field23, @field24, @field25, @field26, @field27, @field28, @field29, @field30, @field31, @field32)
SET `customer_id` = NULLIF(@field0, ''),
    `segment` = NULLIF(@field1, ''),
    `full_name` = NULLIF(@field2, ''),
    `business_name` = NULLIF(@field3, ''),
    `email` = NULLIF(@field4, ''),
    `country` = NULLIF(@field5, ''),
    `region` = NULLIF(@field6, ''),
    `city` = NULLIF(@field7, ''),
    `street_address` = NULLIF(@field8, ''),
    `phone` = NULLIF(@field9, ''),
    `industry` = NULLIF(@field10, ''),
    `annual_income` = NULLIF(@field11, ''),
    `expected_monthly_volume` = NULLIF(@field12, ''),
    `is_pep` = NULLIF(@field13, ''),
    `risk_score` = NULLIF(@field14, ''),
    `onboarded_at` = NULLIF(@field15, ''),
    `is_suspicious` = NULLIF(@field16, ''),
    `nationality` = NULLIF(@field17, ''),
    `full_name_ar` = NULLIF(@field18, ''),
    `gender` = NULLIF(@field19, ''),
    `occupation` = NULLIF(@field20, ''),
    `residence_permit` = NULLIF(@field21, ''),
    `residency_status` = NULLIF(@field22, ''),
    `onboarding_channel` = NULLIF(@field23, ''),
    `cash_intensive` = NULLIF(@field24, ''),
    `emirates_id` = NULLIF(@field25, ''),
    `trade_licence_number` = NULLIF(@field26, ''),
    `licensing_authority` = NULLIF(@field27, ''),
    `owned_by_pep` = NULLIF(@field28, ''),
    `kyc_risk_rating` = NULLIF(@field29, ''),
    `risk_reason` = NULLIF(@field30, ''),
    `current_risk_rating` = NULLIF(@field31, ''),
    `date_of_birth` = NULLIF(@field32, '');
SHOW WARNINGS;

-- accounts_clean.csv
LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.4/Uploads/accounts_clean.csv'
INTO TABLE `accounts`
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY ''
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES
(@field0, @field1, @field2, @field3, @field4, @field5, @field6, @field7, @field8, @field9)
SET `account_id` = NULLIF(@field0, ''),
    `customer_id` = NULLIF(@field1, ''),
    `account_type` = NULLIF(@field2, ''),
    `opened_at` = NULLIF(@field3, ''),
    `status` = NULLIF(@field4, ''),
    `currency` = NULLIF(@field5, ''),
    `closed_at` = NULLIF(@field6, ''),
    `account_number` = NULLIF(@field7, ''),
    `iban` = NULLIF(@field8, ''),
    `bic` = NULLIF(@field9, '');
SHOW WARNINGS;

-- transactions_clean.csv
LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.4/Uploads/transactions_clean.csv'
INTO TABLE `transactions`
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY ''
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES
(@field0, @field1, @field2, @field3, @field4, @field5, @field6, @field7, @field8, @field9, @field10, @field11, @field12, @field13, @field14, @field15, @field16, @field17, @field18, @field19, @field20, @field21)
SET `transaction_id` = NULLIF(@field0, ''),
    `account_id` = NULLIF(@field1, ''),
    `customer_id` = NULLIF(@field2, ''),
    `counterparty_id` = NULLIF(@field3, ''),
    `txn_at` = NULLIF(@field4, ''),
    `txn_type` = NULLIF(@field5, ''),
    `direction` = NULLIF(@field6, ''),
    `channel` = NULLIF(@field7, ''),
    `amount` = NULLIF(@field8, ''),
    `currency` = NULLIF(@field9, ''),
    `amount_base` = NULLIF(@field10, ''),
    `counterparty_country` = NULLIF(@field11, ''),
    `is_cash` = NULLIF(@field12, ''),
    `is_suspicious` = NULLIF(@field13, ''),
    `typology` = NULLIF(@field14, ''),
    `ring_id` = NULLIF(@field15, ''),
    `location` = NULLIF(@field16, ''),
    `status` = NULLIF(@field17, ''),
    `beneficiary_account_id` = NULLIF(@field18, ''),
    `lookalike_of` = NULLIF(@field19, ''),
    `label_observed` = NULLIF(@field20, ''),
    `labelled_at` = NULLIF(@field21, '');
SHOW WARNINGS;

-- alerts_clean.csv
LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.4/Uploads/alerts_clean.csv'
INTO TABLE `alerts`
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY ''
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES
(@field0, @field1, @field2, @field3, @field4, @field5, @field6, @field7, @field8, @field9, @field10, @field11)
SET `alert_id` = NULLIF(@field0, ''),
    `customer_id` = NULLIF(@field1, ''),
    `account_id` = NULLIF(@field2, ''),
    `trigger_transaction_id` = NULLIF(@field3, ''),
    `rule` = NULLIF(@field4, ''),
    `raised_at` = NULLIF(@field5, ''),
    `score` = NULLIF(@field6, ''),
    `is_true_positive` = NULLIF(@field7, ''),
    `typology` = NULLIF(@field8, ''),
    `reviewed_at` = NULLIF(@field9, ''),
    `disposition` = NULLIF(@field10, ''),
    `analyst` = NULLIF(@field11, '');
SHOW WARNINGS;

-- cases_clean.csv
LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.4/Uploads/cases_clean.csv'
INTO TABLE `cases`
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY ''
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES
(@field0, @field1, @field2, @field3, @field4, @field5, @field6, @field7, @field8, @field9, @field10)
SET `case_id` = NULLIF(@field0, ''),
    `customer_id` = NULLIF(@field1, ''),
    `opened_at` = NULLIF(@field2, ''),
    `closed_at` = NULLIF(@field3, ''),
    `alert_count` = NULLIF(@field4, ''),
    `outcome` = NULLIF(@field5, ''),
    `sar_filed` = NULLIF(@field6, ''),
    `sar_filed_at` = NULLIF(@field7, ''),
    `confirmed_typology` = NULLIF(@field8, ''),
    `investigator` = NULLIF(@field9, ''),
    `first_alert_id` = NULLIF(@field10, '');
SHOW WARNINGS;

-- audit_population.csv
LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.4/Uploads/audit_population.csv'
INTO TABLE `pandas_population`
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY ''
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES
(@field0, @field1, @field2, @field3, @field4, @field5)
SET `customer_id` = NULLIF(@field0, ''),
    `segment` = NULLIF(@field1, ''),
    `kyc_risk_rating` = NULLIF(@field2, ''),
    `expected_monthly_volume` = NULLIF(@field3, ''),
    `transaction_count` = NULLIF(@field4, ''),
    `approved_count` = NULLIF(@field5, '');
SHOW WARNINGS;
