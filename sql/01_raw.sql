-- Raw layer: each Berka file loaded exactly as received.
-- Every column is text (all_varchar), so DuckDB does not guess any types.
-- Cleaning happens in 02_clean.sql, never here.

CREATE OR REPLACE TABLE raw_account AS
SELECT * FROM READ_CSV('data/raw/account.asc', delim = ';', header = TRUE, all_varchar = TRUE);

CREATE OR REPLACE TABLE raw_card AS
SELECT * FROM READ_CSV('data/raw/card.asc', delim = ';', header = TRUE, all_varchar = TRUE);

CREATE OR REPLACE TABLE raw_client AS
SELECT * FROM READ_CSV('data/raw/client.asc', delim = ';', header = TRUE, all_varchar = TRUE);

CREATE OR REPLACE TABLE raw_disp AS
SELECT * FROM READ_CSV('data/raw/disp.asc', delim = ';', header = TRUE, all_varchar = TRUE);

CREATE OR REPLACE TABLE raw_district AS
SELECT * FROM READ_CSV('data/raw/district.asc', delim = ';', header = TRUE, all_varchar = TRUE);

CREATE OR REPLACE TABLE raw_loan AS
SELECT * FROM READ_CSV('data/raw/loan.asc', delim = ';', header = TRUE, all_varchar = TRUE);

CREATE OR REPLACE TABLE raw_order AS
SELECT * FROM READ_CSV('data/raw/order.asc', delim = ';', header = TRUE, all_varchar = TRUE);

CREATE OR REPLACE TABLE raw_trans AS
SELECT * FROM READ_CSV('data/raw/trans.asc', delim = ';', header = TRUE, all_varchar = TRUE);
