-- Clean layer, part 2: the six tables Lab 03 did not clean.
-- Codes are translated using the dataset's own description.
-- Each table's schema is declared first, with constraints, then filled.

CREATE OR REPLACE TABLE district (
    district_id INTEGER PRIMARY KEY,
    district_name VARCHAR NOT NULL,
    region VARCHAR NOT NULL,
    inhabitants INTEGER NOT NULL,
    average_salary INTEGER NOT NULL,
    -- NULL allowed: Jesenik's 1995 figures are unknown.
    unemployment_rate_95 DECIMAL(5, 2),
    unemployment_rate_96 DECIMAL(5, 2) NOT NULL,
    crimes_95 INTEGER,
    crimes_96 INTEGER NOT NULL
);

INSERT INTO district (
    district_id, district_name, region, inhabitants, average_salary,
    unemployment_rate_95, unemployment_rate_96, crimes_95, crimes_96
)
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

CREATE OR REPLACE TABLE client (
    client_id INTEGER PRIMARY KEY,
    gender VARCHAR NOT NULL CHECK (gender IN ('female', 'male')),
    birth_date DATE NOT NULL,
    district_id INTEGER NOT NULL
);

INSERT INTO client (client_id, gender, birth_date, district_id)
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

CREATE OR REPLACE TABLE disp (
    disp_id INTEGER PRIMARY KEY,
    client_id INTEGER NOT NULL,
    account_id INTEGER NOT NULL,
    role VARCHAR NOT NULL CHECK (role IN ('owner', 'authorised user'))
);

INSERT INTO disp (disp_id, client_id, account_id, role)
SELECT
    CAST(disp_id AS INTEGER) AS disp_id,
    CAST(client_id AS INTEGER) AS client_id,
    CAST(account_id AS INTEGER) AS account_id,
    CASE type
        WHEN 'OWNER' THEN 'owner'
        WHEN 'DISPONENT' THEN 'authorised user'
    END AS role
FROM raw_disp;

CREATE OR REPLACE TABLE loan (
    loan_id INTEGER PRIMARY KEY,
    account_id INTEGER NOT NULL,
    granted_on DATE NOT NULL,
    amount DECIMAL(15, 2) NOT NULL CHECK (amount > 0),
    duration_months INTEGER NOT NULL,
    monthly_payment DECIMAL(15, 2) NOT NULL,
    loan_status VARCHAR NOT NULL CHECK (
        loan_status IN (
            'finished, paid', 'finished, not paid', 'running, on track', 'running, in debt'
        )
    ),
    -- A rule across two columns: a loan is repaid in equal monthly payments.
    CHECK (amount = monthly_payment * duration_months)
);

INSERT INTO loan (
    loan_id, account_id, granted_on, amount, duration_months, monthly_payment, loan_status
)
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

CREATE OR REPLACE TABLE card (
    card_id INTEGER PRIMARY KEY,
    disp_id INTEGER NOT NULL,
    card_type VARCHAR NOT NULL CHECK (card_type IN ('classic', 'junior', 'gold')),
    issued_on DATE NOT NULL
);

INSERT INTO card (card_id, disp_id, card_type, issued_on)
SELECT
    CAST(card_id AS INTEGER) AS card_id,
    CAST(disp_id AS INTEGER) AS disp_id,
    type AS card_type,
    -- Unlike the other files, issued includes a time, always 00:00:00.
    CAST(STRPTIME(issued, '%y%m%d %H:%M:%S') AS DATE) AS issued_on
FROM raw_card;

-- Named permanent_order, because ORDER is a reserved word in SQL.
CREATE OR REPLACE TABLE permanent_order (
    order_id INTEGER PRIMARY KEY,
    account_id INTEGER NOT NULL,
    partner_bank VARCHAR NOT NULL,
    -- Account numbers are identifiers, not amounts, so they stay as text.
    partner_account VARCHAR NOT NULL,
    amount DECIMAL(15, 2) NOT NULL CHECK (amount > 0),
    -- NULL allowed: some orders have no purpose code.
    purpose VARCHAR
);

INSERT INTO permanent_order (
    order_id, account_id, partner_bank, partner_account, amount, purpose
)
SELECT
    CAST(order_id AS INTEGER) AS order_id,
    CAST(account_id AS INTEGER) AS account_id,
    bank_to AS partner_bank,
    account_to AS partner_account,
    CAST(amount AS DECIMAL(15, 2)) AS amount,
    CASE NULLIF(TRIM(k_symbol), '')
        WHEN 'POJISTNE' THEN 'insurance'
        WHEN 'SIPO' THEN 'household'
        WHEN 'LEASING' THEN 'leasing'
        WHEN 'UVER' THEN 'loan payment'
    END AS purpose
FROM raw_order;
