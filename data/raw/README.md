# Raw transaction data

`transactions.csv` is the original transaction ledger from the full Misata Studio AML monitoring dataset. It contains one row per simulated transaction, identified by `transaction_id`. The capstone used **7,180,878 transactions** from **1 May 2025 through 30 October 2026**.

## Obtain the file

1. Download the full [AML monitoring dataset from Misata Studio](https://www.misata.studio/datasets/premium/aml-monitoring). The free preview contains fewer records.
2. Keep the original download locally. To run the capstone, extract working copies of `transactions.csv`, `customers.csv`, `accounts.csv`, `alerts.csv` and `cases.csv` into the repository’s local `notebooks/` folder. The cleaning notebook reads these five filenames directly.

## Verify the input

The original run found 7,180,878 rows, zero missing transaction IDs and zero duplicate transaction IDs across the full file. The ledger includes approved, declined and blocked transactions. The `is_suspicious` and `typology` fields are simulator labels used to evaluate the frozen customer ranking.

[Generate the cleaned transaction file](../clean/README.md)
