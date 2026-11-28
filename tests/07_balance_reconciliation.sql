-- Test: the bank's balance stays within tolerance of the sum of its transactions.
-- Known issue (docs/raw_data_profile.md): the two drift apart by up to 2.80.
-- The agreed tolerance is 3.00, so a bigger gap means something new is wrong.
-- Returns the accounts outside tolerance, largest gap first.
WITH running AS (
    SELECT
        account_id,
        trans_date,
        balance_after,
        SUM(CASE WHEN direction = 'credit' THEN amount ELSE -amount END) OVER (
            PARTITION BY account_id ORDER BY trans_date
            RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS end_of_day_total,
        COUNT(*) OVER (PARTITION BY account_id, trans_date) AS transactions_that_day
    FROM trans
),

gaps AS (
    SELECT
        account_id,
        MAX(ABS(balance_after - end_of_day_total)) AS largest_gap
    FROM running
    WHERE transactions_that_day = 1
    GROUP BY account_id
)

SELECT
    account_id,
    largest_gap
FROM gaps
WHERE largest_gap > 3.00
ORDER BY largest_gap DESC, account_id ASC;
