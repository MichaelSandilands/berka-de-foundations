-- Clean layer for the Bank Marketing file: one row per record in the file,
-- a client contacted in a campaign, with details of the last contact.
-- Every decision, and the evidence for it, is in docs/bank_marketing_schema_plan.md.

CREATE OR REPLACE TABLE marketing_contact (
    -- No natural key: 12 rows are exact copies of other rows. The row's
    -- position in the file identifies it, and traces it back to the source.
    source_row INTEGER PRIMARY KEY,
    age INTEGER NOT NULL CHECK (age BETWEEN 16 AND 120),
    -- NULL where the source says 'unknown'.
    job VARCHAR CHECK (
        job IN (
            'admin.', 'blue-collar', 'entrepreneur', 'housemaid', 'management', 'retired',
            'self-employed', 'services', 'student', 'technician', 'unemployed'
        )
    ),
    -- 'divorced' also covers widowed, according to the source.
    marital_status VARCHAR CHECK (marital_status IN ('divorced', 'married', 'single')),
    education VARCHAR CHECK (
        education IN (
            'basic.4y', 'basic.6y', 'basic.9y', 'high.school', 'illiterate',
            'professional.course', 'university.degree'
        )
    ),
    has_credit_in_default BOOLEAN,
    has_housing_loan BOOLEAN,
    has_personal_loan BOOLEAN,
    contact_type VARCHAR NOT NULL CHECK (contact_type IN ('cellular', 'telephone')),
    -- The file has a month but no year, so there is no contact date.
    contact_month INTEGER NOT NULL CHECK (contact_month BETWEEN 1 AND 12),
    contact_day_of_week VARCHAR NOT NULL
    CHECK (contact_day_of_week IN ('mon', 'tue', 'wed', 'thu', 'fri')),
    call_duration_seconds INTEGER NOT NULL CHECK (call_duration_seconds >= 0),
    contacts_this_campaign INTEGER NOT NULL CHECK (contacts_this_campaign >= 1),
    -- NULL where the source has 999: no date of an earlier contact.
    days_since_previous_contact INTEGER CHECK (days_since_previous_contact >= 0),
    contacts_before_campaign INTEGER NOT NULL CHECK (contacts_before_campaign >= 0),
    -- NULL where the source has 'nonexistent': no earlier campaign.
    previous_outcome VARCHAR CHECK (previous_outcome IN ('failure', 'success')),
    -- Published economic indicators, kept exactly as published.
    employment_variation_rate DECIMAL(3, 1) NOT NULL,
    consumer_price_index DECIMAL(6, 3) NOT NULL,
    consumer_confidence_index DECIMAL(4, 1) NOT NULL,
    euribor_3_month_rate DECIMAL(5, 3) NOT NULL,
    employees_thousands DECIMAL(5, 1) NOT NULL,
    subscribed BOOLEAN NOT NULL
);

INSERT INTO marketing_contact (
    source_row, age, job, marital_status, education,
    has_credit_in_default, has_housing_loan, has_personal_loan,
    contact_type, contact_month, contact_day_of_week, call_duration_seconds,
    contacts_this_campaign, days_since_previous_contact, contacts_before_campaign,
    previous_outcome, employment_variation_rate, consumer_price_index,
    consumer_confidence_index, euribor_3_month_rate, employees_thousands, subscribed
)
SELECT
    -- rowid counts the rows in the order they were loaded, from 0.
    CAST(rowid + 1 AS INTEGER) AS source_row,
    CAST(age AS INTEGER) AS age,
    NULLIF(job, 'unknown') AS job,
    NULLIF(marital, 'unknown') AS marital_status,
    NULLIF(education, 'unknown') AS education,
    -- default is a reserved word in SQL, so its name must be in double quotes.
    CASE "default" WHEN 'yes' THEN TRUE WHEN 'no' THEN FALSE END AS has_credit_in_default,
    CASE housing WHEN 'yes' THEN TRUE WHEN 'no' THEN FALSE END AS has_housing_loan,
    CASE loan WHEN 'yes' THEN TRUE WHEN 'no' THEN FALSE END AS has_personal_loan,
    contact AS contact_type,
    CASE month
        WHEN 'jan' THEN 1
        WHEN 'feb' THEN 2
        WHEN 'mar' THEN 3
        WHEN 'apr' THEN 4
        WHEN 'may' THEN 5
        WHEN 'jun' THEN 6
        WHEN 'jul' THEN 7
        WHEN 'aug' THEN 8
        WHEN 'sep' THEN 9
        WHEN 'oct' THEN 10
        WHEN 'nov' THEN 11
        WHEN 'dec' THEN 12
    END AS contact_month,
    day_of_week AS contact_day_of_week,
    CAST(duration AS INTEGER) AS call_duration_seconds,
    CAST(campaign AS INTEGER) AS contacts_this_campaign,
    CAST(NULLIF(pdays, '999') AS INTEGER) AS days_since_previous_contact,
    CAST(previous AS INTEGER) AS contacts_before_campaign,
    NULLIF(poutcome, 'nonexistent') AS previous_outcome,
    -- Names with dots must be in double quotes too.
    CAST("emp.var.rate" AS DECIMAL(3, 1)) AS employment_variation_rate,
    CAST("cons.price.idx" AS DECIMAL(6, 3)) AS consumer_price_index,
    CAST("cons.conf.idx" AS DECIMAL(4, 1)) AS consumer_confidence_index,
    CAST(euribor3m AS DECIMAL(5, 3)) AS euribor_3_month_rate,
    CAST("nr.employed" AS DECIMAL(5, 1)) AS employees_thousands,
    CASE y WHEN 'yes' THEN TRUE WHEN 'no' THEN FALSE END AS subscribed
FROM raw_bank_marketing;
