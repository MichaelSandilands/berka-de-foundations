# Raw data profile: Berka

Checked on: YYYY-MM-DD
Source: https://github.com/jlacko/berka-dataset
Checksum manifest: data/raw.sha256

| File | Size | Lines (wc -l) | Records (expected) | Encoding / line endings | Delimiter | Quoted text? | Fields per row | Notes |
| :--- | ---: | ---: | ---: | :--- | :--- | :--- | :--- | :--- |
| account.asc | 152K | 4501 | 4,500 | ASCII text, with CRLF line terminators | ; | "" | 4 | No Non-ASCII Characters, No Empty Fields |
| card.asc | 31K | 893 | 892 | ASCII text, with CRLF line terminators | ; | "" | 4 | No Non-ASCII Characters, No Empty Fields |
| client.asc | 93K | 5370 | 5,369 | ASCII text, with CRLF line terminators | ; | "" | 3 | No Non-ASCII Characters, No Empty Fields |
| disp.asc | 127K | 5370 | 5,369 | ASCII text, with CRLF line terminators | ; | "" | 4 | No Non-ASCII Characters, No Empty Fields |
| district.asc | 6.5K | 78 | 77 | ASCII text, with CRLF line terminators | ; | "" | 16 | No Non-ASCII Characters, No Empty Fields |
| loan.asc | 27K | 683 | 682 | ASCII text, with CRLF line terminators | ; | "" | 7 | No Non-ASCII Characters, No Empty Fields |
| order.asc | 268K | 6472 | 6,471 | ASCII text, with CRLF line terminators | ; | "" | 6 | No Non-ASCII Characters, No Empty Fields |
| trans.asc | 67M | 1056321 | 1,056,320 | ASCII text, with CRLF line terminators | ; | "" | 10 | No Non-ASCII Characters, 760931 Empty Cells |

## Known issues

- **trans: balance does not always match the transactions.** On days with a single
  transaction, the running total of amounts matches `balance` exactly for only 68
  of 4,500 accounts. The gap is at most 1.00 for 4,364 accounts and at most 2.80
  for the other 68. Cause unknown. Found in Lab 05; check repeated in Lab 06.
- **trans: order within a day is not recorded.** When an account has several
  transactions on one day, the bank's booking order cannot be recovered from the
  data. Compare balances at the end of each day, not row by row.
- **disp: no client has more than one account**, although the dataset description
  allows it. SQL still joins through `disp`, so it would cope if one did.
- **trans: tolerance agreed for the balance gap.** `tests/07_balance_reconciliation.sql`
  fails if any account's gap is more than 3.00. It runs with every build (Lab 06).
