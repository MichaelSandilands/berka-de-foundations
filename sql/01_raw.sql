-- Raw layer: each Berka file loaded exactly as received.
-- Every column is text (all_varchar), so DuckDB does not guess any types.
-- Cleaning happens in 02_clean.sql, never here.

CREATE OR REPLACE TABLE raw_account AS
SELECT * FROM read_csv('data/raw/account.asc', delim = ';', header = true, all_varchar = true);

CREATE OR REPLACE TABLE raw_card AS
SELECT * FROM read_csv('data/raw/card.asc', delim = ';', header = true, all_varchar = true);

CREATE OR REPLACE TABLE raw_client AS
SELECT * FROM read_csv('data/raw/client.asc', delim = ';', header = true, all_varchar = true);

CREATE OR REPLACE TABLE raw_disp AS
SELECT * FROM read_csv('data/raw/disp.asc', delim = ';', header = true, all_varchar = true);

CREATE OR REPLACE TABLE raw_district AS
SELECT * FROM read_csv('data/raw/district.asc', delim = ';', header = true, all_varchar = true);

CREATE OR REPLACE TABLE raw_loan AS
SELECT * FROM read_csv('data/raw/loan.asc', delim = ';', header = true, all_varchar = true);

CREATE OR REPLACE TABLE raw_order AS
SELECT * FROM read_csv('data/raw/order.asc', delim = ';', header = true, all_varchar = true);

CREATE OR REPLACE TABLE raw_trans AS
SELECT * FROM read_csv('data/raw/trans.asc', delim = ';', header = true, all_varchar = true);
