-- Compare each customer with their own preceding 30 calendar days.
CREATE TABLE aml_full_pack.sender_baseline_30d AS
WITH first_account AS (
    SELECT customer_id, MIN(DATE(opened_at)) AS first_account_day
    FROM aml_full_pack.accounts
    GROUP BY customer_id
),
history AS (
    SELECT d.customer_id, d.transfer_day, d.known_senders, d.incoming_aed,
           -- A range in days skips today. No row on a date adds zero to the sum.
           COALESCE(SUM(d.known_senders) OVER (
               PARTITION BY d.customer_id
               ORDER BY TO_DAYS(d.transfer_day)
               RANGE BETWEEN 30 PRECEDING AND 1 PRECEDING
           ), 0) AS prior_30_sender_total
    FROM aml_full_pack.daily_transfer_activity AS d
)
SELECT h.customer_id, h.transfer_day, h.known_senders, h.prior_30_sender_total,
       -- Keep the exact sum above so later ranking can use unrounded inputs.
       ROUND(h.prior_30_sender_total / 30.0, 3) AS prior_30_avg_senders,
       ROUND(CAST(h.known_senders AS SIGNED) - h.prior_30_sender_total / 30.0, 3) AS sender_increase
FROM history AS h
JOIN aml_full_pack.customers AS c ON c.customer_id = h.customer_id
JOIN first_account AS a ON a.customer_id = h.customer_id
-- Apply today's conditions after the window, so they never remove historical days.
WHERE h.known_senders > 0 AND h.incoming_aed > 0
  AND DATEDIFF(h.transfer_day, GREATEST(
      DATE('2025-05-01'), DATE(c.onboarded_at), a.first_account_day
  )) >= 30;
