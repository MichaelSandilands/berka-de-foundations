SUMMARIZE SELECT * FROM read_csv('data/raw/bank-additional-full.csv', delim = ';', header = true);

SELECT "default", COUNT(*) AS contacts
FROM raw_bank_marketing
GROUP BY "default"
ORDER BY "default";

SELECT *, COUNT(*) AS copies
FROM raw_bank_marketing
GROUP BY ALL
HAVING COUNT(*) > 1
LIMIT 3;


SELECT job, COUNT(*) AS contacts FROM raw_bank_marketing GROUP BY job ORDER BY job;

SELECT marital, COUNT(*) AS contacts FROM raw_bank_marketing GROUP BY marital ORDER BY marital;

SELECT education, COUNT(*) AS contacts FROM raw_bank_marketing GROUP BY education ORDER BY education;

SELECT "default", COUNT(*) AS contacts FROM raw_bank_marketing GROUP BY "default" ORDER BY "default";

SELECT housing, COUNT(*) AS contacts FROM raw_bank_marketing GROUP BY housing ORDER BY housing;

SELECT loan, COUNT(*) AS contacts FROM raw_bank_marketing GROUP BY loan ORDER BY loan;

SELECT contact, COUNT(*) AS contacts FROM raw_bank_marketing GROUP BY contact ORDER BY contact;

SELECT month, COUNT(*) AS contacts FROM raw_bank_marketing GROUP BY month ORDER BY month;

SELECT day_of_week, COUNT(*) AS contacts FROM raw_bank_marketing GROUP BY day_of_week ORDER BY day_of_week;

SELECT poutcome, COUNT(*) AS contacts FROM raw_bank_marketing GROUP BY poutcome ORDER BY poutcome;

SELECT housing, loan, COUNT(*) AS contacts
FROM raw_bank_marketing
WHERE housing = 'unknown' OR loan = 'unknown'
GROUP BY housing, loan;

SELECT COUNT(*) - (SELECT COUNT(*) FROM (SELECT DISTINCT * FROM raw_bank_marketing)) AS duplicate_rows
FROM raw_bank_marketing;

SELECT month, COUNT(*) AS contacts FROM raw_bank_marketing GROUP BY month ORDER BY month;

SELECT
    pdays = '999' AS pdays_is_999,
    previous = '0' AS no_earlier_contacts,
    COUNT(*) AS contacts
FROM raw_bank_marketing
GROUP BY pdays_is_999, no_earlier_contacts
ORDER BY pdays_is_999, no_earlier_contacts;

SELECT
    MAX(LENGTH(SPLIT_PART(euribor3m, '.', 2))) AS euribor_decimals,
    MAX(LENGTH(SPLIT_PART("nr.employed", '.', 2))) AS employed_decimals
FROM raw_bank_marketing;
