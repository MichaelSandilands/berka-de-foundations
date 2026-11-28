WITH accounts_per_client AS (
    SELECT client_id, COUNT(*) AS accounts
    FROM disp
    GROUP BY client_id
)
SELECT accounts, COUNT(*) AS clients
FROM accounts_per_client
GROUP BY accounts
ORDER BY accounts;

WITH clients_per_account AS (
    SELECT account_id, COUNT(*) AS clients
    FROM disp
    GROUP BY account_id
)
SELECT clients, COUNT(*) AS accounts
FROM clients_per_account
GROUP BY clients
ORDER BY clients;

WITH parts AS (
    SELECT
        CAST(client_id AS INTEGER) AS client_id,
        1900 + CAST(substr(birth_number, 1, 2) AS INTEGER) AS birth_year,
        CAST(substr(birth_number, 3, 2) AS INTEGER) AS coded_month,
        CAST(substr(birth_number, 5, 2) AS INTEGER) AS birth_day,
        CAST(district_id AS INTEGER) AS district_id
    FROM raw_client
),
new_client AS (
    SELECT
        client_id,
        CASE WHEN coded_month > 50 THEN 'female' ELSE 'male' END AS gender,
        make_date(
            birth_year,
            CASE WHEN coded_month > 50 THEN coded_month - 50 ELSE coded_month END,
            birth_day
        ) AS birth_date,
        district_id
    FROM parts
)
SELECT
    (SELECT COUNT(*) FROM (SELECT * FROM new_client EXCEPT SELECT * FROM client)) AS only_in_new,
    (SELECT COUNT(*) FROM (SELECT * FROM client EXCEPT SELECT * FROM new_client)) AS only_in_old;


SELECT
    l.loan_id,
    d.district_name,
    l.amount,
    CAST(AVG(l.amount) OVER (PARTITION BY d.district_id) AS DECIMAL(15, 2)) AS district_average
FROM loan AS l
JOIN account AS a ON a.account_id = l.account_id
JOIN district AS d ON d.district_id = a.district_id
ORDER BY d.district_name, l.loan_id
LIMIT 5;

WITH ranked AS (
    SELECT
        d.region,
        l.loan_id,
        l.amount,
        ROW_NUMBER() OVER (PARTITION BY d.region ORDER BY l.amount DESC, l.loan_id) AS position
    FROM loan AS l
    JOIN account AS a ON a.account_id = l.account_id
    JOIN district AS d ON d.district_id = a.district_id
)
SELECT region, position, loan_id, amount
FROM ranked
WHERE position <= 3
ORDER BY region, position
LIMIT 9;

SELECT
    d.region,
    l.loan_id,
    l.amount,
    ROW_NUMBER() OVER (PARTITION BY d.region ORDER BY l.amount DESC, l.loan_id) AS position
FROM loan AS l
JOIN account AS a ON a.account_id = l.account_id
JOIN district AS d ON d.district_id = a.district_id
QUALIFY position <= 3
ORDER BY d.region, position
LIMIT 9;

SELECT d.region, l.loan_id, l.amount
FROM loan AS l
JOIN account AS a ON a.account_id = l.account_id
JOIN district AS d ON d.district_id = a.district_id
QUALIFY ROW_NUMBER() OVER (PARTITION BY d.region ORDER BY l.amount DESC, l.loan_id) <= 3
ORDER BY d.region, l.amount DESC
LIMIT 3;

WITH ranked AS (
    SELECT
        d.region,
        l.loan_id,
        l.amount,
        ROW_NUMBER() OVER (PARTITION BY d.region ORDER BY l.amount DESC, l.loan_id) AS position
    FROM loan AS l
    JOIN account AS a ON a.account_id = l.account_id
    JOIN district AS d ON d.district_id = a.district_id
),
by_cte AS (
    SELECT region, loan_id, amount, position
    FROM ranked
    WHERE position <= 3
),
by_qualify AS (
    SELECT
        d.region,
        l.loan_id,
        l.amount,
        ROW_NUMBER() OVER (PARTITION BY d.region ORDER BY l.amount DESC, l.loan_id) AS position
    FROM loan AS l
    JOIN account AS a ON a.account_id = l.account_id
    JOIN district AS d ON d.district_id = a.district_id
    QUALIFY position <= 3
)
SELECT
    (SELECT COUNT(*) FROM by_cte) AS cte_rows,
    (SELECT COUNT(*) FROM by_qualify) AS qualify_rows,
    (SELECT COUNT(*) FROM (SELECT * FROM by_cte EXCEPT SELECT * FROM by_qualify)) AS only_in_cte,
    (SELECT COUNT(*) FROM (SELECT * FROM by_qualify EXCEPT SELECT * FROM by_cte)) AS only_in_qualify;

SELECT account_id, trans_date, trans_id, amount, balance_after
FROM trans
QUALIFY ROW_NUMBER() OVER (PARTITION BY account_id ORDER BY trans_date DESC, trans_id DESC) = 1
ORDER BY account_id
LIMIT 3;

WITH ranked AS (
    SELECT
        loan_id,
        duration_months,
        ROW_NUMBER() OVER (ORDER BY duration_months DESC, loan_id) AS row_number,
        RANK() OVER (ORDER BY duration_months DESC) AS rank,
        DENSE_RANK() OVER (ORDER BY duration_months DESC) AS dense_rank
    FROM loan
)
SELECT *
FROM ranked
WHERE row_number BETWEEN 144 AND 147
ORDER BY row_number;

SELECT
    trans_id,
    trans_date,
    direction,
    amount,
    balance_after,
    SUM(CASE WHEN direction = 'credit' THEN amount ELSE -amount END) OVER (
        PARTITION BY account_id
        ORDER BY trans_date, trans_id
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS running_balance
FROM trans
WHERE account_id = 576
ORDER BY trans_date, trans_id
LIMIT 6;

WITH running AS (
    SELECT
        trans_id, account_id, trans_date, direction, amount, balance_after,
        SUM(CASE WHEN direction = 'credit' THEN amount ELSE -amount END) OVER (
            PARTITION BY account_id ORDER BY trans_date, trans_id
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS running_by_row,
        SUM(CASE WHEN direction = 'credit' THEN amount ELSE -amount END) OVER (
            PARTITION BY account_id ORDER BY trans_date
            RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS running_by_day
    FROM trans
    WHERE account_id = 1
)
SELECT trans_id, trans_date, direction, amount, balance_after, running_by_row, running_by_day
FROM running
WHERE trans_date BETWEEN DATE '1995-08-21' AND DATE '1995-09-05'
ORDER BY trans_date, trans_id;

WITH running AS (
    SELECT
        account_id,
        trans_date,
        balance_after,
        SUM(CASE WHEN direction = 'credit' THEN amount ELSE -amount END) OVER (
            PARTITION BY account_id ORDER BY trans_date
            RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS end_of_day_total,
        COUNT(*) OVER (PARTITION BY account_id, trans_date) AS transactions_that_day
    FROM trans
),
gaps AS (
    SELECT account_id, MAX(ABS(balance_after - end_of_day_total)) AS largest_gap
    FROM running
    WHERE transactions_that_day = 1
    GROUP BY account_id
),
banded AS (
    SELECT
        largest_gap,
        CASE
            WHEN largest_gap = 0 THEN 'exact'
            WHEN largest_gap <= 1 THEN 'up to 1.00'
            ELSE 'more than 1.00'
        END AS gap_band
    FROM gaps
)
SELECT gap_band, COUNT(*) AS accounts, MAX(largest_gap) AS worst
FROM banded
GROUP BY gap_band
ORDER BY worst;

SELECT
    trans_id,
    trans_date,
    trans_date - LAG(trans_date) OVER (ORDER BY trans_date, trans_id) AS days_since_previous
FROM trans
WHERE account_id = 576
ORDER BY trans_date, trans_id
LIMIT 5;

WITH monthly AS (
    SELECT
        CAST(date_trunc('month', trans_date) AS DATE) AS month,
        SUM(CASE WHEN direction = 'credit' THEN amount ELSE 0 END) AS money_in
    FROM trans
    GROUP BY CAST(date_trunc('month', trans_date) AS DATE)
),
with_previous AS (
    SELECT
        month,
        money_in,
        LAG(money_in) OVER (ORDER BY month) AS previous_month
    FROM monthly
)
SELECT
    month,
    money_in,
    previous_month,
    money_in - previous_month AS change,
    ROUND(100.0 * (money_in - previous_month) / previous_month, 1) AS change_pct
FROM with_previous
ORDER BY month
LIMIT 6;
