-- Test: the Bank Marketing clean table matches its source and its rules.
WITH checks (check_name, bad_rows) AS (
    VALUES
    -- Nothing lost: the row count published by UCI.
    ('row count is 41,188', (SELECT ABS(COUNT(*) - 41188) FROM marketing_contact)),
    -- Row by row, a NULL came from an 'unknown' in the source, and only from one.
    ('job NULL exactly where unknown', (
        SELECT COUNT(*) FROM raw_bank_marketing AS r
        INNER JOIN marketing_contact AS m ON r.rowid + 1 = m.source_row
        WHERE (r.job = 'unknown') <> (m.job IS NULL)
    )),
    ('default NULL exactly where unknown', (
        SELECT COUNT(*) FROM raw_bank_marketing AS r
        INNER JOIN marketing_contact AS m ON r.rowid + 1 = m.source_row
        WHERE (r."default" = 'unknown') <> (m.has_credit_in_default IS NULL)
    )),
    -- An earlier outcome exists exactly when there were earlier contacts.
    ('previous outcome matches earlier contacts', (
        SELECT COUNT(*) FROM marketing_contact
        WHERE (previous_outcome IS NULL) <> (contacts_before_campaign = 0)
    )),
    -- A number of days since an earlier contact means there was one.
    ('days since earlier contact only after one', (
        SELECT COUNT(*) FROM marketing_contact
        WHERE days_since_previous_contact IS NOT NULL AND contacts_before_campaign = 0
    )),
    -- The source says a call of 0 seconds means no subscription.
    ('no subscription after a 0-second call', (
        SELECT COUNT(*) FROM marketing_contact
        WHERE call_duration_seconds = 0 AND subscribed
    ))
)

SELECT
    check_name,
    bad_rows
FROM checks
WHERE bad_rows > 0;
