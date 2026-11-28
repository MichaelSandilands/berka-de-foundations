-- Clean layer: proper types and plain-English codes.
-- Each table's schema is declared first, with constraints, then filled.

CREATE OR REPLACE TABLE account (
    account_id INTEGER PRIMARY KEY,
    district_id INTEGER NOT NULL,
    statement_frequency VARCHAR NOT NULL
    CHECK (statement_frequency IN ('monthly', 'weekly', 'after transaction')),
    opened_on DATE NOT NULL
);

INSERT INTO account (account_id, district_id, statement_frequency, opened_on)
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

CREATE OR REPLACE TABLE trans (
    trans_id INTEGER PRIMARY KEY,
    account_id INTEGER NOT NULL,
    trans_date DATE NOT NULL,
    direction VARCHAR NOT NULL CHECK (direction IN ('credit', 'debit')),
    operation VARCHAR,
    amount DECIMAL(15, 2) NOT NULL CHECK (amount >= 0),
    balance_after DECIMAL(15, 2) NOT NULL,
    k_symbol VARCHAR,
    partner_bank VARCHAR,
    partner_account VARCHAR
);

INSERT INTO trans (
    trans_id, account_id, trans_date, direction, operation,
    amount, balance_after, k_symbol, partner_bank, partner_account
)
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
