# AML transaction monitoring audit

**Do unusual transfer patterns help Internal Audit choose which unalerted customers to review?** This Ironhack Data Analytics Track B capstone tests a review rule on a simulated bank. A team with capacity for 10 extra reviews must decide whether to use the ranking and whether expanding to 50 adds value.

**Beyond the Alert** · [Follow the audit step by step](#project-walkthrough) · [Open the final presentation](slides/Presentation_Beyond_the_Alert_AML_Capstone_Project.pptx) · [Reproduce the analysis](#reproduce-the-analysis)

## Open the Tableau dashboard

1. Open the [Tableau workbook](dashboard/AML%20Review%20Dashboard%20Final.twbx) on GitHub, click **Download raw file** (the down arrow), and open the downloaded file in Tableau Public Desktop. The workbook includes its data.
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

## Project walkthrough

### 1. Start with the decision an audit team has to make

A bank's transaction monitoring system raises alerts for staff to review. Internal Audit also needs a way to examine customers who never triggered one. If I had time to review only ten of those customers, whom would I choose? Would another forty reviews uncover anything the first ten missed?

I tested a specific idea. An unusual rise in the number of people sending money to a customer, followed by money leaving the next day, might help prioritise a review. I defined success as finding more customers with a simulator-labelled suspicious transaction than I would expect from choosing the same number at random. The unit of review was a **customer**. Someone with three accounts would still use only one review slot.

### 2. Obtain the Misata data and establish what each file records

I used the full Misata Studio AML monitoring pack. I kept the original CSVs and worked on separate copies. The five files followed the path from a customer to a possible investigation. There were **10,000 customers**, **17,282 accounts**, **7,180,878 transactions**, **7,145 alerts** and **742 cases**. The ledger records payments from 1 May 2025 through 30 October 2026. A transaction can trigger an alert, and a case identifies its first alert. A suspicious transaction label is a separate piece of information supplied by the simulator. I kept it out of the selection rule so that I could use it later to judge the result. [Source and download instructions](data/raw/README.md)

### 3. Clean the five files in Python and reconcile them to the originals

I built the cleaning notebook in the order the checks depended on each other. First I inspected the key and missing fields in each table. In the customer file I removed the entirely empty postal-code column and checked the coverage of personal and business fields by segment. In accounts I kept identifiers as text to preserve leading zeroes, checked ownership against the customer file and checked opening and closure dates. That gave me an account-to-customer lookup for verifying payments.

I read the ledger in batches of 100,000 rows. A temporary SQLite table let me find duplicate transaction IDs even when two records fell in different batches. I standardised IDs, dates, amounts and flags, checked the customer against the account owner, and wrote a separate cleaned ledger with all 22 columns and every transaction status. I then read the saved file back. All 7,180,878 rows were present. For each month, approved credit and debit counts and AED amounts matched the original separately, down to the fils. Separate checks matter because an error in one direction could otherwise cancel an error in the other. [Cleaning notebook](notebooks/Data%20Cleaning%20AML%20TM.ipynb) · [Cleaned ledger instructions](data/clean/README.md)

I then followed every alert back to its triggering transaction and checked cases against their first alert. **All 7,145 alerts matched the trigger and its customer, but 1,650 named a different account.** This changed how I defined “unalerted”. Requiring an account match could put someone in my review pool even though the bank had already alerted on them. I kept those alerts, recorded the discrepancies and used the customer ID to decide eligibility. [Alert exception records](data/individual_record_outputs/alert_trigger_exceptions.csv)

### 4. Identify eligible customers in pandas, then rebuild the list in MySQL

In pandas I counted each customer's transactions for May 2025 through October 2026. Any recorded status counted as activity, and any alert raised during the period excluded the customer, regardless of its eventual disposition. This produced **7,423 distinct eligible customers**. I saved their IDs and checked the exported list against the in-memory selection. [Population notebook](notebooks/Audit%20Population.ipynb) · [Population by segment](results/audit_population_by_segment.csv)

I mapped the entities and keys in the ERM and ERD. For the MySQL 8 implementation, I used Python to read the cleaned CSV headers and line endings and generate the schema, import statements and row-count checks. The five source tables and the pandas list each have a primary key. The nine relationships shown in the diagrams are logical joins. All six imported row counts had to agree with the source files. [ERM](figures/ERM_AML.pdf) · [ERD](figures/ERD_AML.pdf) · [Import notebook](notebooks/Prepare_Workbench_Import.ipynb) · [SQL schema](sql_scripts/00a_create_tables.sql)

For an independent check, I wrote a SQL query against the customer, transaction and alert tables. It grouped transactions by customer and used `NOT EXISTS` to exclude anyone with an alert during the same period. Only then did I bring in the pandas list for comparison. Each of the 7,423 IDs appeared exactly once on each side, with zero missing, extra or blank IDs. The analytical queries used this reconciled population. [Population SQL](sql_scripts/01_audit_population.sql) · [ID comparison](sql_scripts/02_compare_ids.sql)

### 5. Turn the transfer pattern into two measurable indicators

I wrote three SQL queries in sequence. Each query produced a table that the next one could use. I paired each with a Python notebook that connected to MySQL and checked what the query had produced.

| Business question | What I built in SQL | How I checked it in Python |
|---|---|---|
| What moved each day? | Combined approved transfers and wires across each customer's accounts into **934,128 customer-days**. A sender counted once per day. Incoming money still counted when the sender ID was missing. [Daily activity SQL](sql_scripts/daily_transfer_activity.sql) | Reconciled the daily table to the underlying transactions by direction, comparing counts, AED amounts and missing sender IDs. Checked that every customer-date pair appeared once. [Daily Transfers](notebooks/Daily_Transfers.ipynb) |
| Were there more senders than usual? | Compared today's distinct known senders with that customer's average over the previous **30 calendar days**. Inactive days contributed zero. I required a full history and excluded today from its own baseline. **509,502 customer-days** qualified. [Baseline SQL](sql_scripts/sender_baseline.sql) | Rebuilt one customer's baseline date by date, including days with no transfers, and checked both the average and the increase against SQL. [Sender Baseline](notebooks/Sender_Baseline.ipynb) |
| How much went out the following day? | Divided the next calendar day's approved outgoing AED by today's incoming AED. An observed day with no qualifying outflow counted as zero. I excluded 30 October as a starting date because its next day falls outside the ledger. [Outflow SQL](sql_scripts/next_day_outflow.sql) | Checked that all eligible date pairs appeared once and recalculated an example directly from the transactions. **508,094 days across 7,078 customers** had both indicators. [Next Day Outflow](notebooks/Next_Day_Outflow.ipynb) |

### 6. Explore who could be scored and what looked unusual

Before ranking, I compared retail, small-business, private-banking and corporate customers in pandas. I used the median to describe a typical qualifying day and the 90th percentile to examine the upper end. Median next-day outflow was **0%** in retail and small business, **6.74%** in private banking and **34.36%** in corporate. The same outflow percentage can therefore look quite different across segments. These summaries count customer-days, so customers with more qualifying days contribute more observations.

I also checked where the indicators were less reliable. Sender IDs were missing on **11.82%** of retail incoming transfers, compared with **3.24%** for corporate customers. Across all segments, **345 eligible customers** had no day with both indicators. I kept them in the full audit population when assessing the choice the team actually faced. [Segment analysis notebook](notebooks/Segment_Analysis.ipynb) · [Indicator distributions](results/segment_indicators.csv) · [Coverage and missing senders](results/segment_coverage.csv)

### 7. Freeze the shortlist before checking the answers

In the ranking notebook I used SQL window functions to rank each qualifying day on the two unrounded indicators, weighted equally. I retained each customer's highest-scoring date. Ties went first to the earliest date within a customer, then to numeric customer ID between customers. Python converted the combined rank to a 0–100 score, verified one row per customer and marked the first 10 and first 50 from the same list. A higher score places a customer earlier in the review queue.

I saved the order and dates and recorded a SHA-256 fingerprint of the file. The evaluation notebook checks that fingerprint before it reads any outcomes. This makes it possible to show that seeing the labels did not change who got reviewed or which dates counted. [Ranking notebook](notebooks/Freeze_Ranking.ipynb) · [Frozen ranking](data/individual_record_outputs/frozen_customer_ranking.csv)

### 8. Test the shortlist against the labels and a random review

I asked two questions for each selected customer. Did they have a labelled transaction **anywhere in the period**? Did one fall **on the selected day or the following day**? I counted customers once per outcome, even if they had several labelled transactions. I checked both the broad suspicious label and the more specific `mule_funnel` label. I reconciled all four counts for each of the 50 customers back to the original transaction CSV. The first 10 found zero labelled customers. Ranks 11–50 added another 40 reviews and found zero more. [Outcome notebook](notebooks/Simulator_Outcomes.ipynb) · [Review group results](results/review_outcomes.csv)

To interpret that zero, I calculated the exact chance of choosing no labelled customers when drawing distinct customers at random. Only 74 of the 7,423 eligible customers had a suspicious label. A random selection would find none with a probability of **90.46% for 10 reviews** and **60.49% for 50**. That is why I recommend holding off on this ranking and examining a sample of the 74 unalerted, labelled customers before revising the rule. The Tableau overview shows the decision at either review budget. The customer drill-down lets a reviewer select a rank and inspect the daily behaviour that put that customer on the list. [Benchmark notebook](notebooks/Random_Benchmark.ipynb) · [Benchmark results](results/random_benchmark.csv) · [Dashboard instructions](#open-the-tableau-dashboard)

## Repository guide

| Location | Contents |
|---|---|
| [notebooks](notebooks/) | Source preparation, population checks, segment analysis, ranking and evaluation |
| [sql_scripts](sql_scripts/) | MySQL 8 schema, import scripts, population comparison and three analytical queries |
| [Entity–relationship model (ERM, PDF)](figures/ERM_AML.pdf) | Business entities and their relationships |
| [Entity–relationship diagram (ERD, PDF)](figures/ERD_AML.pdf) | Database tables, keys and joins |
| [Interactive Tableau dashboard](dashboard/AML%20Review%20Dashboard%20Final.twbx) | Review outcomes, random benchmark and daily transfer history for each of the top 50 review ranks. [Opening instructions](#open-the-tableau-dashboard) |
| [results](results/) and [figures](figures/) | Aggregated outputs from the verified full-data run |
| [Final business presentation](slides/Presentation_Beyond_the_Alert_AML_Capstone_Project.pptx) | *Beyond the Alert* slide deck for the audit decision and its limitations |
| [Raw data](data/raw/README.md), [clean data](data/clean/README.md) and [individual record outputs](data/individual_record_outputs/) | How to obtain the original ledger, regenerate its cleaned copy and inspect the records behind the published results |
| [Audit conclusion](#audit-conclusion) and [limitations](#limitations) | Review decision, supporting evidence and proposed follow-up |

## Reproduce the analysis

**First run.** Clone or download the whole repository so that `notebooks/` and `sql_scripts/` sit alongside each other. The project selects Python 3.12 and records the exact package versions in the lockfile. Run the notebooks in the order below and execute their cells from top to bottom. For each of steps 4–6, run the linked SQL script in Workbench before opening its companion notebook. [Project dependencies](pyproject.toml) · [Dependency lockfile](uv.lock)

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
