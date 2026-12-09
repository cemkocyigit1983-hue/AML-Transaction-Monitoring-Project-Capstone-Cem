-- Pair each sender comparison with the next calendar day's approved outflow.
CREATE TABLE aml_full_pack.next_day_outflow AS
WITH amounts AS (
    SELECT b.*, d.incoming_aed,
           DATE_ADD(b.transfer_day, INTERVAL 1 DAY) AS next_day,
           -- An observed calendar day without any qualifying transfers has zero outflow.
           CASE WHEN n.customer_id IS NULL THEN 0 ELSE n.outgoing_aed END
               AS next_day_outgoing_aed
    FROM aml_full_pack.sender_baseline_30d AS b
    JOIN aml_full_pack.daily_transfer_activity AS d
      ON d.customer_id = b.customer_id AND d.transfer_day = b.transfer_day
    LEFT JOIN aml_full_pack.daily_transfer_activity AS n
      ON n.customer_id = b.customer_id
     AND n.transfer_day = DATE_ADD(b.transfer_day, INTERVAL 1 DAY)
    -- 30 October is the last covered date. Its own following day is outside the data.
    WHERE b.transfer_day < '2026-10-30'
)
SELECT amounts.*,
       -- Keep both exact amounts. The percentage is rounded for presentation.
       ROUND(100 * next_day_outgoing_aed / NULLIF(incoming_aed, 0), 2)
           AS next_day_outflow_pct
FROM amounts;
