# AML transaction monitoring audit

**Do unusual transfer patterns help Internal Audit choose which unalerted customers to review?** This Ironhack Data Analytics Track B capstone tests a review rule on a simulated bank. A team with capacity for 10 extra reviews must decide whether to use the ranking and whether expanding to 50 adds value.

## Open the Tableau dashboard

1. Open the [Tableau workbook](dashboard/AML_Review_Dashboard_with_Review_Ranks.twbx) on GitHub, click **Download raw file** (the down arrow), and open the downloaded file in Tableau Public Desktop. The workbook includes its data.
2. Click the **Dashboard 1** tab at the bottom. Under **Reviews**, select **10** or **50** to compare the chance that a random sample finds zero customers with a suspicious transaction label.
3. Click the **Customer drill-down** tab at the bottom. Open the **Review rank** dropdown above the charts and choose **Rank 01** through **Rank 50**. Day **0** is the flagged date and day **+1** is the following calendar day. Hover over the bars to see daily sender counts, the prior 30-day average and transfer amounts in AED.
4. To see the scores and dates for all 50 ranks together, click the **Frozen shortlist** tab. Hover over a score to see the simulator outcome counts.

## Audit conclusion

Of 7,423 active customers with no recorded alert during the review period, 74 had at least one simulator-labelled suspicious transaction, including 33 with a mule-funnel transaction. The rule could score 7,078 customers. The shortlist and review dates were frozen before the simulator labels were checked.

| Review capacity | Ranked customers with any suspicious label | Expected under random selection from 7,423 | Chance a random selection finds zero |
|---|---:|---:|---:|
| 10 | 0 | 0.100 | 90.5% |
| 50 | 0 | 0.498 | 60.5% |

**Recommendation.** Hold off on adopting this ranking to allocate additional reviews or using it to expand the shortlist from 10 customers to 50. The extra 40 reviews found zero additional labelled customers. Among the customers the rule could score, 18 had a mule-funnel transaction on one of their two flagged dates. All 18 ranked below the top 50. [Review outcomes](results/review_outcomes.csv)

Zero findings were also common under random selection. At a budget of 50, a random draw from the full audit population had a 60.5% chance of finding zero customers with a suspicious label. The observed result therefore gives little evidence about whether the ranking performs better or worse than random selection. [Random benchmark](results/random_benchmark.csv)

**Audit follow-up.** Review a sample of the 74 unalerted customers with suspicious labels to understand which transaction patterns the monitoring rules covered and why those events generated no alert. If that review suggests a revised ranking, freeze it and test it on fresh data before recommending a pilot.

### Limitations

- **Sender identification.** Sender IDs were missing on 68,243 of 940,132 incoming transfers. Those transfers contributed to the amounts, but missing IDs can affect both the daily count of distinct senders and the customer's 30-day baseline.
- **Timing and funding.** A customer can fund the next day's outflows from an existing balance. The ratio alone cannot establish that the incoming funds moved back out. A different time window or different indicator weights could change the shortlist.
- **Coverage.** Of the 7,423 eligible customers, 345 had no qualifying day with both indicators and could never enter either shortlist.
- **Scope of the finding.** The outcomes are simulator labels. The evidence supports a review-capacity decision for this dataset at 10 and 50 reviews. It leaves open whether individual customers warranted investigation or how the rule would perform at other budgets.

## How the ranking works

1. Reconcile the five source tables. Identify customers with any recorded transaction and no alert during the review period. Independently compare the customer IDs from pandas and MySQL.
2. Across each customer’s accounts, count the distinct known senders of approved incoming transfers and wires each day. Retain the amounts of transfers with missing sender IDs. Compare the count with that customer’s average over the preceding 30 calendar days, including inactive days.
3. Divide the following calendar day’s approved outgoing AED by the current day’s incoming AED. An existing balance can fund those payments, so this ratio alone cannot trace the same money.
4. Rank all 508,094 qualifying customer-days on both indicators with equal weight. Keep each customer’s highest-scoring date. Break ties within a customer by earliest date and between customers by numeric ID. Take the first 10 and first 50 from the same frozen order.
5. Check transaction-level simulator outcomes for the whole period and separately on the two flagged dates. Reconcile the 50 customers’ counts to the original transactions. Calculate expected random yield and the exact chance of zero without replacement.

![Median and 90th percentile of each indicator across customer segments](figures/segment_indicators.png)

## Repository guide

| Location | Contents |
|---|---|
| [notebooks](notebooks/) | Source preparation, population checks, segment analysis, ranking and evaluation |
| [sql_scripts](sql_scripts/) | MySQL 8 schema, import scripts, population comparison and three analytical queries |
| [Entity–relationship model (ERM, PDF)](figures/ERM_AML.pdf) | Business entities and their relationships |
| [Entity–relationship diagram (ERD, PDF)](figures/ERD_AML.pdf) | Database tables, keys and joins |
| [Interactive Tableau dashboard](dashboard/AML_Review_Dashboard_with_Review_Ranks.twbx) | Review outcomes, random benchmark and daily transfer history for each of the top 50 review ranks. [Opening instructions](#open-the-tableau-dashboard) |
| [results](results/) and [figures](figures/) | Aggregated outputs from the verified full-data run |
| [Audit conclusion](#audit-conclusion) and [limitations](#limitations) | Review decision, supporting evidence and proposed follow-up |

## Reproduce the analysis

**Data.** The analysis uses the full purchased AML monitoring pack, with transaction coverage from 1 May 2025 through 30 October 2026. Obtain the full dataset from [Misata Studio](https://www.misata.studio/datasets/premium/aml-monitoring). Extract `customers.csv`, `accounts.csv`, `transactions.csv`, `alerts.csv` and `cases.csv` into `notebooks/` on your computer. The free preview has different totals. The Tableau workbook includes the aggregate results and daily measures for the top 50 review ranks. The source pack is needed to reproduce the analysis from the original transactions.

**Environment.** Install uv and a local MySQL 8.x server with Workbench. From the repository root, the following commands start JupyterLab on Windows PowerShell. Substitute your local MySQL username. The notebooks prompt separately for its password.

```powershell
uv sync --locked
$env:AML_MYSQL_USER = "your_mysql_username"
uv run jupyter lab
```

On macOS or Linux, set the username with `export AML_MYSQL_USER="your_mysql_username"`. Open each notebook inside `notebooks/` so its working directory contains the CSVs.

| Order | Run | Checkpoint |
|---|---|---|
| 1 | [Data Cleaning AML TM](notebooks/Data%20Cleaning%20AML%20TM.ipynb) | 7,180,878 transaction rows reconciled and 7,145 alerts accounted for |
| 2 | [Audit Population](notebooks/Audit%20Population.ipynb) | 7,423 eligible customer IDs |
| 3 | [Prepare Workbench Import](notebooks/Prepare_Workbench_Import.ipynb) | Generates local scripts in `notebooks/workbench_sql/`; see the import instructions below |
| 4 | [Daily transfer SQL](sql_scripts/daily_transfer_activity.sql), then [Daily Transfers](notebooks/Daily_Transfers.ipynb) | 934,128 distinct customer-days |
| 5 | [Sender baseline SQL](sql_scripts/sender_baseline.sql), then [Sender Baseline](notebooks/Sender_Baseline.ipynb) | 509,502 qualifying customer-days |
| 6 | [Next-day SQL](sql_scripts/next_day_outflow.sql), then [Next Day Outflow](notebooks/Next_Day_Outflow.ipynb) | 508,094 qualifying days across 7,078 customers |
| 7 | [Segment Analysis](notebooks/Segment_Analysis.ipynb) | Median and 90th percentile by segment and missing sender ID coverage |
| 8 | [Freeze Ranking](notebooks/Freeze_Ranking.ipynb) | One frozen ranking with 10 and 50 review flags; includes a SHA-256 fingerprint |
| 9 | [Simulator Outcomes](notebooks/Simulator_Outcomes.ipynb) | Top 10 plus the additional 40 reconcile to the top 50 |
| 10 | [Random Benchmark](notebooks/Random_Benchmark.ipynb) | Raw and SQL outcomes agree for all 50 customers; 12 benchmark rows |

**MySQL import at step 3.** A first-time build uses a fresh `aml_full_pack` schema. In Workbench, run `SELECT @@secure_file_priv;` to identify the server import folder. The import notebook accepts that folder, or `WIZARD` for the Workbench import wizard. Run the generated `00a_create_tables.sql`. For a folder import, copy the five cleaned CSVs and `audit_population.csv` to that folder, then run the generated `00b_load_csvs.sql`. For a wizard import, load each file into its corresponding empty table; `audit_population.csv` maps to `pandas_population`. Run `00c_check_import.sql` and check for six passes. With `aml_full_pack` selected, run [the population query](sql_scripts/01_audit_population.sql), then the generated `02_compare_ids.sql`. The ID comparison should pass with zero exceptions. The snapshot in `sql_scripts/` records the original Windows import settings. A completed database can be inspected with `SHOW TABLES FROM aml_full_pack;`.

The notebooks write regenerated CSVs and charts locally under `notebooks/`. The frozen ranking check uses the fingerprint recorded in the original full-data run. A mismatch warrants checking the input pack, the sort order and CSV serialisation before examining labels.
