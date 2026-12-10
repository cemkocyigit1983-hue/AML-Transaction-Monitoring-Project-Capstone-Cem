# Cleaned transaction data

`transactions_clean.csv` is the cleaned ledger used for the MySQL import. It retains all **7,180,878 transactions** and all **22 source columns**, including approved, declined and blocked transactions.

## Reproduce the file

1. Place the five [source CSVs](../raw/README.md) in the local `notebooks/` folder.
2. From the repository root, run `uv sync --locked` and then `uv run jupyter lab`.
3. Open [Data Cleaning AML TM.ipynb](../../notebooks/Data%20Cleaning%20AML%20TM.ipynb) and select **Run All Cells**. The notebook first creates `accounts_clean.csv` to check transaction ownership. It then writes the verified ledger to `notebooks/transactions_clean.csv`, alongside the original.

## Cleaning and reconciliation

The notebook trims transaction IDs, removes trailing `.0` from numeric-looking counterparty and beneficiary account IDs, parses timestamps and amounts, and standardises the cash and suspicious flags. It checks each transaction’s customer against the account owner.

The original run reconciled the raw and cleaned row counts. For every month, approved credit and debit counts and their AED totals matched the source separately, down to the fils.
