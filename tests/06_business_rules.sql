-- Test: rules about how the bank works hold for every row.
WITH checks (check_name, bad_rows) AS (
    VALUES
    -- A loan is repaid in equal monthly payments.
    ('loan amount = monthly payment x months', (
        SELECT COUNT(*) FROM loan
        WHERE amount <> monthly_payment * duration_months
    )),
    -- Nothing happens on an account before it is opened.
    ('no transaction before the account opened', (
        SELECT COUNT(*) FROM trans AS t
        INNER JOIN account AS a ON t.account_id = a.account_id
        WHERE t.trans_date < a.opened_on
    )),
    ('no loan before the account opened', (
        SELECT COUNT(*) FROM loan AS l
        INNER JOIN account AS a ON l.account_id = a.account_id
        WHERE l.granted_on < a.opened_on
    )),
    -- Every account has exactly one owner.
    ('every account has one owner', (
        SELECT COUNT(*) FROM account AS a
        WHERE (
            SELECT COUNT(*) FROM disp AS dp
            WHERE dp.account_id = a.account_id AND dp.role = 'owner'
        ) <> 1
    ))
)

SELECT
    check_name,
    bad_rows
FROM checks
WHERE bad_rows > 0;
