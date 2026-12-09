CREATE DATABASE IF NOT EXISTS aml_full_pack CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_bin;

USE aml_full_pack;

CREATE TABLE `customers` (
  `customer_id` VARCHAR(128),
  `segment` TEXT,
  `full_name` TEXT,
  `business_name` TEXT,
  `email` TEXT,
  `country` TEXT,
  `region` TEXT,
  `city` TEXT,
  `street_address` TEXT,
  `phone` TEXT,
  `industry` TEXT,
  `annual_income` TEXT,
  `expected_monthly_volume` DECIMAL(30,8),
  `is_pep` TEXT,
  `risk_score` TEXT,
  `onboarded_at` TEXT,
  `is_suspicious` TEXT,
  `nationality` TEXT,
  `full_name_ar` TEXT,
  `gender` TEXT,
  `occupation` TEXT,
  `residence_permit` TEXT,
  `residency_status` TEXT,
  `onboarding_channel` TEXT,
  `cash_intensive` TEXT,
  `emirates_id` VARCHAR(128),
  `trade_licence_number` TEXT,
  `licensing_authority` TEXT,
  `owned_by_pep` TEXT,
  `kyc_risk_rating` TEXT,
  `risk_reason` TEXT,
  `current_risk_rating` TEXT,
  `date_of_birth` TEXT,
  PRIMARY KEY (`customer_id`)
) ENGINE=InnoDB DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_bin;

CREATE TABLE `accounts` (
  `account_id` VARCHAR(128),
  `customer_id` VARCHAR(128),
  `account_type` TEXT,
  `opened_at` TEXT,
  `status` TEXT,
  `currency` TEXT,
  `closed_at` TEXT,
  `account_number` TEXT,
  `iban` TEXT,
  `bic` TEXT,
  PRIMARY KEY (`account_id`)
) ENGINE=InnoDB DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_bin;

CREATE TABLE `transactions` (
  `transaction_id` VARCHAR(128),
  `account_id` VARCHAR(128),
  `customer_id` VARCHAR(128),
  `counterparty_id` VARCHAR(128),
  `txn_at` DATETIME(6),
  `txn_type` TEXT,
  `direction` TEXT,
  `channel` TEXT,
  `amount` DECIMAL(30,8),
  `currency` TEXT,
  `amount_base` DECIMAL(30,8),
  `counterparty_country` TEXT,
  `is_cash` TEXT,
  `is_suspicious` TEXT,
  `typology` TEXT,
  `ring_id` VARCHAR(128),
  `location` TEXT,
  `status` TEXT,
  `beneficiary_account_id` VARCHAR(128),
  `lookalike_of` TEXT,
  `label_observed` TEXT,
  `labelled_at` TEXT,
  PRIMARY KEY (`transaction_id`)
) ENGINE=InnoDB DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_bin;

CREATE TABLE `alerts` (
  `alert_id` VARCHAR(128),
  `customer_id` VARCHAR(128),
  `account_id` VARCHAR(128),
  `trigger_transaction_id` VARCHAR(128),
  `rule` TEXT,
  `raised_at` DATETIME(6),
  `score` TEXT,
  `is_true_positive` TEXT,
  `typology` TEXT,
  `reviewed_at` TEXT,
  `disposition` TEXT,
  `analyst` TEXT,
  PRIMARY KEY (`alert_id`),
  INDEX ix_alert_customer_date (customer_id, raised_at)
) ENGINE=InnoDB DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_bin;

CREATE TABLE `cases` (
  `case_id` VARCHAR(128),
  `customer_id` VARCHAR(128),
  `opened_at` TEXT,
  `closed_at` TEXT,
  `alert_count` TEXT,
  `outcome` TEXT,
  `sar_filed` TEXT,
  `sar_filed_at` TEXT,
  `confirmed_typology` TEXT,
  `investigator` TEXT,
  `first_alert_id` VARCHAR(128),
  PRIMARY KEY (`case_id`)
) ENGINE=InnoDB DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_bin;

CREATE TABLE `pandas_population` (
  `customer_id` VARCHAR(128),
  `segment` TEXT,
  `kyc_risk_rating` TEXT,
  `expected_monthly_volume` DECIMAL(30,8),
  `transaction_count` BIGINT UNSIGNED,
  `approved_count` BIGINT UNSIGNED,
  PRIMARY KEY (`customer_id`)
) ENGINE=InnoDB DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_bin;
