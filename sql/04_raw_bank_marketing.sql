-- Raw layer for the UCI Bank Marketing file, exactly as received.
-- Source: Moro, Rita and Cortez (2014), Bank Marketing, UCI Machine Learning
-- Repository, https://doi.org/10.24432/C5K306, licensed CC BY 4.0.
CREATE OR REPLACE TABLE raw_bank_marketing AS
SELECT *
FROM READ_CSV(
    'data/raw/bank-additional-full.csv',
    delim = ';',
    header = TRUE,
    all_varchar = TRUE
);
