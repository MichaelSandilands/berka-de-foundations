SELECT COUNT(*) AS row_count FROM raw_trans;

SHOW TABLES;

DESCRIBE raw_trans;

SELECT * FROM raw_trans LIMIT 5;

SELECT
    0.1::DOUBLE + 0.2::DOUBLE AS as_double,
    0.1::DECIMAL(15, 2) + 0.2::DECIMAL(15, 2) AS as_decimal;

SELECT
    STRPTIME('930101', '%y%m%d') AS parsed,
    CAST(STRPTIME('930101', '%y%m%d') AS DATE) AS as_date;

SELECT
    NULLIF(TRIM(' '), '') AS cleaned,
    NULLIF(TRIM('UROK'), '') AS kept;

DESCRIBE trans;

SELECT COUNT(*) AS rows_without_direction
FROM trans
WHERE direction IS NULL;

SELECT
    SUM(CAST(amount AS DOUBLE)) AS total_as_double,
    SUM(amount) AS total_as_decimal
FROM trans;

SELECT * FROM account LIMIT 5;

SELECT account_id, opened_on
FROM account
LIMIT 5;

SELECT account_id, statement_frequency, opened_on
FROM account
WHERE statement_frequency = 'weekly'
LIMIT 5;

SELECT account_id, opened_on
FROM account
WHERE opened_on >= DATE '1997-01-01'
ORDER BY opened_on
LIMIT 5;

SELECT account_id, statement_frequency, opened_on
FROM account
WHERE opened_on BETWEEN DATE '1996-01-01' AND DATE '1996-12-31'
  AND statement_frequency <> 'monthly'
ORDER BY opened_on
LIMIT 5;

SELECT COUNT(*) AS weekly_or_after_transaction
FROM account
WHERE statement_frequency IN ('weekly', 'after transaction');

SELECT trans_id, account_id, trans_date, amount
FROM trans
ORDER BY amount DESC
LIMIT 5;

SELECT trans_id, account_id, trans_date, amount
FROM trans
WHERE account_id = 576
ORDER BY trans_date, trans_id
LIMIT 5;

SELECT DISTINCT direction
FROM trans
ORDER BY direction;

SELECT DISTINCT direction, operation
FROM trans
ORDER BY direction, operation;

SELECT
    trans_id,
    trans_date,
    year(trans_date) AS trans_year,
    amount
FROM trans
WHERE account_id = 576
ORDER BY trans_date, trans_id
LIMIT 3;

SELECT COUNT(*) AS equals_null FROM trans WHERE k_symbol = NULL;

SELECT COUNT(*) AS is_null FROM trans WHERE k_symbol IS NULL;

SELECT COUNT(*) AS is_not_null FROM trans WHERE k_symbol IS NOT NULL;

SELECT COUNT(*) AS not_urok FROM trans WHERE k_symbol <> 'UROK';

SELECT trans_id, k_symbol, COALESCE(k_symbol, '(none)') AS k_symbol_shown
FROM trans
WHERE account_id = 576
ORDER BY trans_date, trans_id
LIMIT 4;
