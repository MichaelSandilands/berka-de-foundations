-- Clean layer: proper types and plain-English codes.
-- Lab 03 cleans account and trans. Later labs clean the other tables.

CREATE OR REPLACE TABLE account AS
SELECT
    CAST(account_id AS INTEGER) AS account_id,
    CAST(district_id AS INTEGER) AS district_id,
    CASE frequency
        WHEN 'POPLATEK MESICNE' THEN 'monthly'
        WHEN 'POPLATEK TYDNE' THEN 'weekly'
        WHEN 'POPLATEK PO OBRATU' THEN 'after transaction'
    END AS statement_frequency,
    CAST(STRPTIME(date, '%y%m%d') AS DATE) AS opened_on
FROM raw_account;

CREATE OR REPLACE TABLE trans AS
SELECT
    CAST(trans_id AS INTEGER) AS trans_id,
    CAST(account_id AS INTEGER) AS account_id,
    CAST(STRPTIME(date, '%y%m%d') AS DATE) AS trans_date,
    CASE type
        WHEN 'PRIJEM' THEN 'credit'
        WHEN 'VYDAJ' THEN 'debit'
        -- VYBER (cash withdrawal) also appears in this column,
        -- although the dataset description lists only PRIJEM and VYDAJ.
        WHEN 'VYBER' THEN 'debit'
    END AS direction,
    operation,
    CAST(amount AS DECIMAL(15, 2)) AS amount,
    CAST(balance AS DECIMAL(15, 2)) AS balance_after,
    NULLIF(TRIM(k_symbol), '') AS k_symbol,
    bank AS partner_bank,
    account AS partner_account
FROM raw_trans;

DESCRIBE trans;

SELECT COUNT(*) AS rows_without_direction
FROM trans
WHERE direction IS NULL;

SELECT
    SUM(CAST(amount AS DOUBLE)) AS total_as_double,
    SUM(amount) AS total_as_decimal
FROM trans;
