SELECT COUNT(*) - COUNT(DISTINCT trans_id) AS missing_or_repeated
FROM trans;

SELECT COUNT(*) AS orphan_transactions
FROM trans AS t
LEFT JOIN account AS a ON t.account_id = a.account_id
WHERE a.account_id IS NULL;

SELECT COUNT(*) AS not_above_zero
FROM trans
WHERE amount <= 0;

SELECT trans_id, trans_date, direction, amount, k_symbol
FROM trans
WHERE amount <= 0
ORDER BY trans_id
LIMIT 5;

SELECT COUNT(*) - COUNT(operation) AS no_operation
FROM trans;

SELECT k_symbol, COUNT(*) AS transactions
FROM trans
WHERE operation IS NULL
GROUP BY k_symbol;

WITH checks (check_name, bad_rows) AS (
    VALUES
    ('trans.trans_id', (SELECT COUNT(*) - COUNT(DISTINCT trans_id) FROM trans)),
    ('trans.amount', (SELECT COUNT(*) FROM trans WHERE amount < 0))
)
SELECT check_name, bad_rows
FROM checks;

WITH checks (check_name, bad_rows) AS (
    VALUES
    ('trans.trans_id', (SELECT COUNT(*) - COUNT(DISTINCT trans_id) FROM trans)),
    ('trans.amount', (SELECT COUNT(*) FROM trans WHERE amount < 0))
)
SELECT check_name, bad_rows
FROM checks
WHERE bad_rows > 0;

SELECT r.type, COUNT(*) AS transactions
FROM trans AS t
INNER JOIN raw_trans AS r ON CAST(r.trans_id AS INTEGER) = t.trans_id
WHERE t.direction IS NULL
GROUP BY r.type;
