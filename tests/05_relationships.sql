-- Test: every reference points at a row that exists, so there are no orphans.
-- Each check is a LEFT JOIN anti-join, as in Lab 04.
WITH checks (check_name, bad_rows) AS (
    VALUES
    ('trans.account_id', (
        SELECT COUNT(*) FROM trans AS t
        LEFT JOIN account AS a ON t.account_id = a.account_id
        WHERE a.account_id IS NULL
    )),
    ('account.district_id', (
        SELECT COUNT(*) FROM account AS a
        LEFT JOIN district AS d ON a.district_id = d.district_id
        WHERE d.district_id IS NULL
    )),
    ('disp.client_id', (
        SELECT COUNT(*) FROM disp AS dp
        LEFT JOIN client AS c ON dp.client_id = c.client_id
        WHERE c.client_id IS NULL
    )),
    ('disp.account_id', (
        SELECT COUNT(*) FROM disp AS dp
        LEFT JOIN account AS a ON dp.account_id = a.account_id
        WHERE a.account_id IS NULL
    )),
    ('loan.account_id', (
        SELECT COUNT(*) FROM loan AS l
        LEFT JOIN account AS a ON l.account_id = a.account_id
        WHERE a.account_id IS NULL
    )),
    ('card.disp_id', (
        SELECT COUNT(*) FROM card AS cd
        LEFT JOIN disp AS dp ON cd.disp_id = dp.disp_id
        WHERE dp.disp_id IS NULL
    ))
)

SELECT
    check_name,
    bad_rows
FROM checks
WHERE bad_rows > 0;
