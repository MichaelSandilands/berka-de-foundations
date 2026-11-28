-- Test: codes are one of the known values; amounts and dates are in range.
-- NOT IN and NOT BETWEEN skip NULLs. 03_required_values.sql catches those.
WITH checks (check_name, bad_rows) AS (
    VALUES
    ('trans.direction', (
        SELECT COUNT(*) FROM trans
        WHERE direction NOT IN ('credit', 'debit')
    )),
    ('client.gender', (
        SELECT COUNT(*) FROM client
        WHERE gender NOT IN ('female', 'male')
    )),
    ('disp.role', (
        SELECT COUNT(*) FROM disp
        WHERE role NOT IN ('owner', 'authorised user')
    )),
    ('loan.loan_status', (
        SELECT COUNT(*) FROM loan
        WHERE loan_status NOT IN (
            'finished, paid', 'finished, not paid', 'running, on track', 'running, in debt'
        )
    )),
    ('trans.amount', (
        SELECT COUNT(*) FROM trans
        WHERE amount < 0
    )),
    ('trans.trans_date', (
        SELECT COUNT(*) FROM trans
        WHERE trans_date NOT BETWEEN DATE '1993-01-01' AND DATE '1998-12-31'
    ))
)

SELECT
    check_name,
    bad_rows
FROM checks
WHERE bad_rows > 0;
