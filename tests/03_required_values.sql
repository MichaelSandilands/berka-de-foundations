-- Test: columns that must always have a value are never NULL.
-- COUNT(column) skips NULLs, so COUNT(*) - COUNT(column) counts them.
-- A code the cleaning CASE does not know becomes NULL, so this test
-- also catches new codes appearing in the source.
WITH checks (check_name, bad_rows) AS (
    VALUES
    ('account.statement_frequency', (SELECT COUNT(*) - COUNT(statement_frequency) FROM account)),
    ('account.opened_on', (SELECT COUNT(*) - COUNT(opened_on) FROM account)),
    ('client.gender', (SELECT COUNT(*) - COUNT(gender) FROM client)),
    ('client.birth_date', (SELECT COUNT(*) - COUNT(birth_date) FROM client)),
    ('disp.role', (SELECT COUNT(*) - COUNT(role) FROM disp)),
    ('loan.loan_status', (SELECT COUNT(*) - COUNT(loan_status) FROM loan)),
    ('trans.trans_date', (SELECT COUNT(*) - COUNT(trans_date) FROM trans)),
    ('trans.direction', (SELECT COUNT(*) - COUNT(direction) FROM trans)),
    ('trans.amount', (SELECT COUNT(*) - COUNT(amount) FROM trans)),
    ('trans.balance_after', (SELECT COUNT(*) - COUNT(balance_after) FROM trans))
)

SELECT
    check_name,
    bad_rows
FROM checks
WHERE bad_rows > 0;
