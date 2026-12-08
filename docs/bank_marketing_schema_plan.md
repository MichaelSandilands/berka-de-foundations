# Bank Marketing: schema plan

Table `marketing_contact`: one row per record of `bank-additional-full.csv`, a
client contacted in a campaign, with details of the last contact.
Evidence is in `bank_marketing_profile.md`.

| Source | Clean column | Type | NULL? | Rule | Why |
| :--- | :--- | :--- | :--- | :--- | :--- |
| (line in file) | `source_row` | INTEGER | No | Primary key | No natural key and 12 exact duplicates; the line identifies the row and traces it to the file. |
| `age` | `age` | INTEGER | No | 16 to 120 | Whole years, 17 to 98 seen. |
| `job` | `job` | VARCHAR | Yes | One of 11 values | `unknown` (330) becomes NULL. |
| `marital` | `marital_status` | VARCHAR | Yes | divorced, married, single | `unknown` (80) becomes NULL. |
| `education` | `education` | VARCHAR | Yes | One of 7 values | `unknown` (1,731) becomes NULL. |
| `default` | `has_credit_in_default` | BOOLEAN | Yes | | yes/no; `unknown` (8,597) becomes NULL. Renamed: `default` is a reserved word. |
| `housing` | `has_housing_loan` | BOOLEAN | Yes | | yes/no; `unknown` (990) becomes NULL. |
| `loan` | `has_personal_loan` | BOOLEAN | Yes | | yes/no; `unknown` (990, the same rows) becomes NULL. |
| `contact` | `contact_type` | VARCHAR | No | cellular, telephone | |
| `month` | `contact_month` | INTEGER | No | 1 to 12 | No year, so no date can be made; the month as a number sorts properly. |
| `day_of_week` | `contact_day_of_week` | VARCHAR | No | mon to fri | |
| `duration` | `call_duration_seconds` | INTEGER | No | 0 or more | The unit goes in the name. |
| `campaign` | `contacts_this_campaign` | INTEGER | No | 1 or more | Includes the last contact. |
| `pdays` | `days_since_previous_contact` | INTEGER | Yes | 0 or more | 999 becomes NULL: "no date of an earlier contact". |
| `previous` | `contacts_before_campaign` | INTEGER | No | 0 or more | |
| `poutcome` | `previous_outcome` | VARCHAR | Yes | failure, success | `nonexistent` becomes NULL: there was no earlier campaign. |
| `emp.var.rate` | `employment_variation_rate` | DECIMAL(3, 1) | No | | Published figures, kept exactly. |
| `cons.price.idx` | `consumer_price_index` | DECIMAL(6, 3) | No | | |
| `cons.conf.idx` | `consumer_confidence_index` | DECIMAL(4, 1) | No | | |
| `euribor3m` | `euribor_3_month_rate` | DECIMAL(5, 3) | No | | |
| `nr.employed` | `employees_thousands` | DECIMAL(5, 1) | No | | |
| `y` | `subscribed` | BOOLEAN | No | | yes/no. |

## Tests beyond the constraints

- 41,188 rows, the number the source publishes.
- Row by row, `job` and `has_credit_in_default` are NULL exactly where the source
  says `unknown`.
- `previous_outcome` is NULL exactly when `contacts_before_campaign` is 0.
- `days_since_previous_contact` is only filled in after an earlier contact.
- No subscription after a 0-second call.

## Known issues, recorded rather than fixed

- 12 exact duplicate rows, kept: the source cannot say whether they are errors.
- 4,110 contacts had earlier contacts, but no date for them.
- No contact date, only a month and a weekday.
