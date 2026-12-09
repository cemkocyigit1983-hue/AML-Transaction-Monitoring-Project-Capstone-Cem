# Database design

The source database records customers, their accounts and payments, monitoring alerts, and investigations. A customer is the unit of review. A transaction belongs to one booked account and one customer. An alert identifies the customer it concerns and one triggering payment. A case identifies a customer and its first alert. Keeping these links separate preserves alerts whose account reference differs from the booked transaction account.

## Entity–relationship diagram

The lines show logical references used in analysis. The six imported tables have declared primary keys. MySQL foreign-key constraints were not declared in the implemented schema. The cleaning notebook checks identity and ownership, and the population query uses explicit joins.

```mermaid
erDiagram
    CUSTOMERS ||--o{ ACCOUNTS : owns
    CUSTOMERS ||--o{ TRANSACTIONS : transacts
    ACCOUNTS ||--o{ TRANSACTIONS : books
    CUSTOMERS ||--o{ ALERTS : receives
    ACCOUNTS ||--o{ ALERTS : referenced_by
    TRANSACTIONS ||--o{ ALERTS : triggers
    CUSTOMERS ||--o{ CASES : investigated_in
    ALERTS ||--o{ CASES : first_alert_for
    CUSTOMERS ||--o| PANDAS_POPULATION : eligible_for_review
    CUSTOMERS {
        varchar customer_id PK
    }
    ACCOUNTS {
        varchar account_id PK
        varchar customer_id
    }
    TRANSACTIONS {
        varchar transaction_id PK
        varchar customer_id
        varchar account_id
        datetime txn_at
    }
    ALERTS {
        varchar alert_id PK
        varchar customer_id
        varchar account_id
        varchar trigger_transaction_id
    }
    CASES {
        varchar case_id PK
        varchar customer_id
        varchar first_alert_id
    }
    PANDAS_POPULATION {
        varchar customer_id PK
    }
```

## Analytical tables

| Table | Grain | Purpose |
|---|---|---|
| `daily_transfer_activity` | Customer and transfer date | Counts known senders across accounts and sums approved incoming and outgoing transfers. Outgoing-only days are retained. |
| `sender_baseline_30d` | Customer and qualifying date | Compares known senders with the same customer’s previous 30 calendar days. |
| `next_day_outflow` | Customer and qualifying date with an observable next day | Compares next-calendar-day outflow with incoming AED on the qualifying date. |

These three tables are created by analytical queries. The notebooks verify the customer–date grain. Together with the six imported tables they make up the nine persistent tables in the project database.

The account-level reconciliation found 1,650 discrepancies among 7,145 alerts. All alerts matched a trigger transaction and agreed on the customer. Eligibility therefore uses the alert’s customer ID. Requiring the account IDs to agree would discard genuine evidence that monitoring had already alerted on that customer.
