# Bank Marketing: raw data profile

Source: Moro, Rita and Cortez (2014), *Bank Marketing*, UCI Machine Learning
Repository, https://doi.org/10.24432/C5K306, licensed CC BY 4.0.
File: `bank-additional-full.csv`, from `bank-additional.zip` inside the UCI download.

## The file

- 41,189 lines: a header and 41,188 records, as the source description says.
- ASCII, CRLF line endings, `;` between fields, text in double quotes.
- 21 fields on every line.
- The archive also holds `.DS_Store`, `.Rhistory` and `__MACOSX/` files left by
  the authors' computers. Only the CSV was copied; the others were not opened.

## The columns

- **No missing values on paper.** `SUMMARIZE` reports 0% NULL in every column, but
  missing values are hidden as text: `unknown` in six columns, `999` in `pdays`,
  and `nonexistent` in `poutcome`.
- **No natural key.** No column, or obvious set of columns, identifies a row, and
  12 rows are exact copies of another row (for example records 1,266 and 1,267,
  which sit next to each other in the file). They
  could be two real contacts or the same one loaded twice; the source cannot tell us.
- **No year.** `month` and `day_of_week` are given, but no year or date. The file is
  ordered by date from May 2008 to November 2010. There are no January or February
  contacts.
- **`unknown` counts:** job 330, marital 80, education 1,731, default 8,597,
  housing 990, loan 990. Housing and loan are `unknown` on exactly the same 990 rows.
- **`default` is almost always no:** 32,588 no, 8,597 unknown, and only 3 yes.
- **`pdays` and the description disagree.** The description says 999 means "not
  previously contacted", but 4,110 rows have `pdays` 999 **and** at least one earlier
  contact (`previous` > 0). 999 really means "no date of an earlier contact".
- **`duration`:** 4 calls of 0 seconds, none of them a subscription, as the
  description says.
- **Numbers:** age 17 to 98. The five economic indicators have at most 1 or 3
  decimal places: emp.var.rate 1, cons.price.idx 3, cons.conf.idx 1, euribor3m 3,
  nr.employed 1.
- **DuckDB's guesses:** `y` would be read as BOOLEAN and the indicators as DOUBLE.
  `approx_unique` says 11 jobs, but there are 12 values including `unknown`: it is
  an estimate.
- **Awkward names:** `default` is a reserved word, and five names contain dots
  (`emp.var.rate`). Both need double quotes in SQL.
