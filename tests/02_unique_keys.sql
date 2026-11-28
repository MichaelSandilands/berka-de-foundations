-- Test: every key is filled in and identifies exactly one row.
-- COUNT(DISTINCT key) skips NULLs and repeats, so any gap between it
-- and COUNT(*) is a missing or repeated key.
WITH checks (check_name, bad_rows) AS (
    VALUES
    ('account.account_id', (SELECT COUNT(*) - COUNT(DISTINCT account_id) FROM account)),
    ('card.card_id', (SELECT COUNT(*) - COUNT(DISTINCT card_id) FROM card)),
    ('client.client_id', (SELECT COUNT(*) - COUNT(DISTINCT client_id) FROM client)),
    ('disp.disp_id', (SELECT COUNT(*) - COUNT(DISTINCT disp_id) FROM disp)),
    ('district.district_id', (SELECT COUNT(*) - COUNT(DISTINCT district_id) FROM district)),
    ('loan.loan_id', (SELECT COUNT(*) - COUNT(DISTINCT loan_id) FROM loan)),
    ('permanent_order.order_id', (SELECT COUNT(*) - COUNT(DISTINCT order_id) FROM permanent_order)),
    ('trans.trans_id', (SELECT COUNT(*) - COUNT(DISTINCT trans_id) FROM trans))
)

SELECT
    check_name,
    bad_rows
FROM checks
WHERE bad_rows > 0;
