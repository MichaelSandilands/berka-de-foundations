SELECT district_id, district_name, unemployment_rate_95, crimes_95
FROM district
WHERE unemployment_rate_95 IS NULL OR crimes_95 IS NULL;

SELECT * FROM raw_client WHERE client_id IN ('1', '2', '3');

SELECT * FROM client WHERE client_id IN (1, 2, 3) ORDER BY client_id;

SELECT a.account_id, a.opened_on, d.district_name, d.region
FROM account AS a
JOIN district AS d ON a.district_id = d.district_id
ORDER BY a.account_id
LIMIT 5;

SELECT COUNT(*) AS rows_after_join
FROM account AS a
JOIN district AS d ON a.district_id = d.district_id;

SELECT COUNT(*) AS rows_after_join
FROM account AS a
JOIN loan AS l ON l.account_id = a.account_id;

SELECT a.account_id, l.loan_id, l.amount, l.loan_status
FROM account AS a
LEFT JOIN loan AS l ON l.account_id = a.account_id
ORDER BY a.account_id
LIMIT 5;

SELECT COUNT(*) AS accounts_without_a_loan
FROM account AS a
LEFT JOIN loan AS l ON l.account_id = a.account_id
WHERE l.loan_id IS NULL;

SELECT a.account_id, dp.role, c.client_id, c.gender, c.birth_date
FROM account AS a
JOIN disp AS dp ON dp.account_id = a.account_id
JOIN client AS c ON c.client_id = dp.client_id
WHERE a.account_id = 2
ORDER BY dp.role DESC;

SELECT COUNT(*) AS rows_after_join
FROM trans AS t
JOIN disp AS dp ON dp.account_id = t.account_id;

SELECT SUM(t.amount) AS total
FROM trans AS t
JOIN disp AS dp ON dp.account_id = t.account_id;

SELECT COUNT(*) AS rows_after_join
FROM trans AS t
JOIN disp AS dp ON dp.account_id = t.account_id
WHERE dp.role = 'owner';

SELECT statement_frequency, COUNT(*) AS accounts
FROM account
GROUP BY statement_frequency
ORDER BY accounts DESC;

SELECT
    COUNT(*) AS all_rows,
    COUNT(k_symbol) AS rows_with_a_code,
    COUNT(DISTINCT k_symbol) AS different_codes
FROM trans;

SELECT
    COUNT(*) AS districts,
    COUNT(unemployment_rate_95) AS with_1995_rate,
    ROUND(AVG(unemployment_rate_95), 2) AS avg_1995,
    ROUND(SUM(unemployment_rate_95) / COUNT(*), 2) AS sum_over_all
FROM district;

SELECT
    loan_status,
    COUNT(*) AS loans,
    SUM(amount) AS total_lent,
    CAST(AVG(amount) AS DECIMAL(15, 2)) AS average_loan,
    MIN(amount) AS smallest,
    MAX(amount) AS largest
FROM loan
GROUP BY loan_status
ORDER BY loans DESC;

SELECT d.district_name, COUNT(*) AS accounts
FROM account AS a
JOIN district AS d ON d.district_id = a.district_id
GROUP BY d.district_id, d.district_name
HAVING COUNT(*) > 100
ORDER BY accounts DESC;

SELECT
    d.district_name,
    COUNT(*) AS transactions,
    SUM(CASE WHEN t.direction = 'credit' THEN t.amount ELSE 0 END) AS money_in,
    SUM(CASE WHEN t.direction = 'debit' THEN t.amount ELSE 0 END) AS money_out
FROM trans AS t
JOIN account AS a ON a.account_id = t.account_id
JOIN district AS d ON d.district_id = a.district_id
GROUP BY d.district_id, d.district_name
ORDER BY money_in DESC
LIMIT 5;

SELECT SUM(t.amount) AS total
FROM trans AS t
JOIN account AS a ON a.account_id = t.account_id
JOIN district AS d ON d.district_id = a.district_id;

SELECT
    SUM(CASE WHEN direction = 'credit' THEN amount ELSE 0 END) AS money_in,
    SUM(CASE WHEN direction = 'debit' THEN amount ELSE 0 END) AS money_out
FROM trans;

SELECT
    d.region,
    COUNT(*) AS loans,
    SUM(CASE WHEN l.loan_status IN ('finished, not paid', 'running, in debt') THEN 1 ELSE 0 END) AS problem_loans,
    ROUND(100.0 * SUM(CASE WHEN l.loan_status IN ('finished, not paid', 'running, in debt') THEN 1 ELSE 0 END) / COUNT(*), 1) AS problem_pct
FROM loan AS l
JOIN account AS a ON a.account_id = l.account_id
JOIN district AS d ON d.district_id = a.district_id
GROUP BY d.region
ORDER BY problem_pct DESC;
