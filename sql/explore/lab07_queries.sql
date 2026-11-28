ATTACH IF NOT EXISTS 'data/before.duckdb' AS before (READ_ONLY);
WITH new_columns AS (
    SELECT table_name, column_name, data_type
    FROM information_schema.columns
    WHERE table_catalog = 'berka'
),
old_columns AS (
    SELECT table_name, column_name, data_type
    FROM information_schema.columns
    WHERE table_catalog = 'before'
)
SELECT
    (SELECT COUNT(*) FROM new_columns) AS columns_now,
    (SELECT COUNT(*) FROM (SELECT * FROM new_columns EXCEPT SELECT * FROM old_columns)) AS only_in_new,
    (SELECT COUNT(*) FROM (SELECT * FROM old_columns EXCEPT SELECT * FROM new_columns)) AS only_in_old;

ATTACH IF NOT EXISTS 'data/before.duckdb' AS before (READ_ONLY);
SELECT
    (SELECT COUNT(*) FROM (SELECT * FROM trans EXCEPT ALL SELECT * FROM before.trans)) AS only_in_new,
    (SELECT COUNT(*) FROM (SELECT * FROM before.trans EXCEPT ALL SELECT * FROM trans)) AS only_in_old;

DESCRIBE account;

SELECT table_name, constraint_type, COUNT(*) AS constraints
FROM duckdb_constraints()
GROUP BY table_name, constraint_type
ORDER BY table_name, constraint_type;

EXPLAIN
SELECT a.statement_frequency, COUNT(*) AS transactions, SUM(t.amount) AS total
FROM trans AS t
INNER JOIN account AS a ON t.account_id = a.account_id
WHERE t.trans_date >= DATE '1998-01-01'
GROUP BY a.statement_frequency;

EXPLAIN ANALYZE
SELECT a.statement_frequency, COUNT(*) AS transactions, SUM(t.amount) AS total
FROM trans AS t
INNER JOIN account AS a ON t.account_id = a.account_id
WHERE t.trans_date >= DATE '1998-01-01'
GROUP BY a.statement_frequency;

SELECT row_group_id, count, stats
FROM pragma_storage_info('trans')
WHERE column_name = 'trans_date' AND segment_type = 'DATE'
ORDER BY row_group_id;

SELECT
    approx_count_distinct(account_id) AS estimated_accounts,
    COUNT(DISTINCT account_id) AS actual_accounts
FROM trans;

ANALYZE trans;

EXPLAIN ANALYZE
SELECT * FROM trans WHERE account_id = 576;

EXPLAIN ANALYZE
SELECT * FROM trans WHERE trans_id = 3530482;

COPY trans TO 'data/trans.parquet' (FORMAT parquet);

SELECT SUM(amount) AS total FROM read_parquet('data/trans.parquet');

EXPLAIN ANALYZE
SELECT SUM(amount) FROM read_csv('data/raw/trans.asc', delim = ';', header = true);

EXPLAIN ANALYZE
SELECT SUM(amount) FROM read_parquet('data/trans.parquet');

EXPLAIN ANALYZE
SELECT * FROM read_parquet('data/trans.parquet');
