-- One row per customer and calendar day, across all of their accounts.
CREATE TABLE aml_full_pack.daily_transfer_activity AS
SELECT
    t.customer_id,
    DATE(t.txn_at) AS transfer_day,
    COUNT(CASE WHEN t.direction = 'credit' THEN 1 END) AS incoming_transfers,
    COUNT(CASE WHEN t.direction = 'debit' THEN 1 END) AS outgoing_transfers,

    -- A sender counts once per day. Blank and missing IDs contribute no sender.
    COUNT(DISTINCT CASE WHEN t.direction = 'credit'
          THEN NULLIF(TRIM(t.counterparty_id), '') END) AS known_senders,
    COUNT(CASE WHEN t.direction = 'credit'
               AND NULLIF(TRIM(t.counterparty_id), '') IS NULL
          THEN 1 END) AS incoming_missing_sender,

    -- The amounts include every qualifying transfer, even when the sender is unknown.
    SUM(CASE WHEN t.direction = 'credit' THEN t.amount_base ELSE 0 END) AS incoming_aed,
    SUM(CASE WHEN t.direction = 'debit' THEN t.amount_base ELSE 0 END) AS outgoing_aed
FROM aml_full_pack.transactions AS t
JOIN aml_full_pack.pandas_population AS p ON p.customer_id = t.customer_id
WHERE t.status = 'approved'
  AND t.txn_at >= '2025-05-01' AND t.txn_at < '2026-11-01'
  AND (
      (t.direction = 'credit' AND t.txn_type IN ('transfer_in', 'wire_in'))
   OR (t.direction = 'debit'  AND t.txn_type IN ('transfer_out', 'wire_out'))
  )
GROUP BY t.customer_id, DATE(t.txn_at);
