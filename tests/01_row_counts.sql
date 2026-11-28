-- Test: every clean table has as many rows as its source file.
-- Returns the tables with the wrong count. No rows means the test passes.
WITH counts (table_name, actual, expected) AS (
    VALUES
    ('account', (SELECT COUNT(*) FROM account), 4500),
    ('card', (SELECT COUNT(*) FROM card), 892),
    ('client', (SELECT COUNT(*) FROM client), 5369),
    ('disp', (SELECT COUNT(*) FROM disp), 5369),
    ('district', (SELECT COUNT(*) FROM district), 77),
    ('loan', (SELECT COUNT(*) FROM loan), 682),
    ('permanent_order', (SELECT COUNT(*) FROM permanent_order), 6471),
    ('trans', (SELECT COUNT(*) FROM trans), 1056320)
)

SELECT
    table_name,
    actual,
    expected
FROM counts
WHERE actual <> expected;
