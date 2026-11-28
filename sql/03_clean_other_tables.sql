-- Clean layer, part 2: the six tables Lab 03 did not clean.
-- Codes are translated using the dataset's own description.

CREATE OR REPLACE TABLE district AS
SELECT
    CAST(a1 AS INTEGER) AS district_id,
    a2 AS district_name,
    a3 AS region,
    CAST(a4 AS INTEGER) AS inhabitants,
    CAST(a11 AS INTEGER) AS average_salary,
    -- Jesenik has '?' for its 1995 figures: unknown, so NULL.
    CAST(NULLIF(a12, '?') AS DECIMAL(5, 2)) AS unemployment_rate_95,
    CAST(a13 AS DECIMAL(5, 2)) AS unemployment_rate_96,
    CAST(NULLIF(a15, '?') AS INTEGER) AS crimes_95,
    CAST(a16 AS INTEGER) AS crimes_96
FROM raw_district;

CREATE OR REPLACE TABLE client AS
-- Step 1: split birth_number into its parts, once.
WITH parts AS (
    SELECT
        CAST(client_id AS INTEGER) AS client_id,
        1900 + CAST(SUBSTR(birth_number, 1, 2) AS INTEGER) AS birth_year,
        -- For women, 50 is added to the month.
        CAST(SUBSTR(birth_number, 3, 2) AS INTEGER) AS coded_month,
        CAST(SUBSTR(birth_number, 5, 2) AS INTEGER) AS birth_day,
        CAST(district_id AS INTEGER) AS district_id
    FROM raw_client
)

-- Step 2: decode the parts.
SELECT
    client_id,
    CASE WHEN coded_month > 50 THEN 'female' ELSE 'male' END AS gender,
    MAKE_DATE(
        birth_year,
        CASE WHEN coded_month > 50 THEN coded_month - 50 ELSE coded_month END,
        birth_day
    ) AS birth_date,
    district_id
FROM parts;

CREATE OR REPLACE TABLE disp AS
SELECT
    CAST(disp_id AS INTEGER) AS disp_id,
    CAST(client_id AS INTEGER) AS client_id,
    CAST(account_id AS INTEGER) AS account_id,
    CASE type
        WHEN 'OWNER' THEN 'owner'
        WHEN 'DISPONENT' THEN 'authorised user'
    END AS role
FROM raw_disp;

CREATE OR REPLACE TABLE loan AS
SELECT
    CAST(loan_id AS INTEGER) AS loan_id,
    CAST(account_id AS INTEGER) AS account_id,
    CAST(STRPTIME(date, '%y%m%d') AS DATE) AS granted_on,
    CAST(amount AS DECIMAL(15, 2)) AS amount,
    CAST(duration AS INTEGER) AS duration_months,
    CAST(payments AS DECIMAL(15, 2)) AS monthly_payment,
    CASE status
        WHEN 'A' THEN 'finished, paid'
        WHEN 'B' THEN 'finished, not paid'
        WHEN 'C' THEN 'running, on track'
        WHEN 'D' THEN 'running, in debt'
    END AS loan_status
FROM raw_loan;

CREATE OR REPLACE TABLE card AS
SELECT
    CAST(card_id AS INTEGER) AS card_id,
    CAST(disp_id AS INTEGER) AS disp_id,
    type AS card_type,
    -- Unlike the other files, issued includes a time, always 00:00:00.
    CAST(STRPTIME(issued, '%y%m%d %H:%M:%S') AS DATE) AS issued_on
FROM raw_card;

-- Named permanent_order, because ORDER is a reserved word in SQL.
CREATE OR REPLACE TABLE permanent_order AS
SELECT
    CAST(order_id AS INTEGER) AS order_id,
    CAST(account_id AS INTEGER) AS account_id,
    bank_to AS partner_bank,
    -- Account numbers are identifiers, not amounts, so they stay as text.
    account_to AS partner_account,
    CAST(amount AS DECIMAL(15, 2)) AS amount,
    CASE NULLIF(TRIM(k_symbol), '')
        WHEN 'POJISTNE' THEN 'insurance'
        WHEN 'SIPO' THEN 'household'
        WHEN 'LEASING' THEN 'leasing'
        WHEN 'UVER' THEN 'loan payment'
    END AS purpose
FROM raw_order;
