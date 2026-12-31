# Bank data foundations: a tested SQL pipeline on two banking datasets

[![Build and test](https://github.com/MichaelSandilands/berka-de-foundations/actions/workflows/build-and-test.yml/badge.svg)](https://github.com/MichaelSandilands/berka-de-foundations/actions/workflows/build-and-test.yml)

A reproducible data pipeline for two public banking datasets, built with SQL and
DuckDB: raw files in, tested tables out. It is Phase 1 of my path to data
engineering in Tier 1 banks, and focuses on the habits banks depend on: data kept
exactly as received, declared schemas, automatic data-quality tests,
reconciliation against an agreed tolerance, and a build that only publishes data
that has passed every test.

## What it shows

- **Layers.** Every source lands in a raw layer, exactly as received and all text,
  then a clean layer with proper types, plain-English codes and declared schemas.
- **Constraints and tests together.** Clean tables declare primary keys,
  `NOT NULL` and `CHECK` constraints, so the database refuses bad rows. Eight test
  files then check what constraints cannot: row counts, relationships between
  tables, business rules, and that clean rows trace back, row by row, to the raw data.
- **Reconciliation.** Account balances are checked against the sum of their
  transactions, within a documented tolerance, on every build.
- **Build, test, publish.** `main.py` builds into a new file, runs every test, and
  only then replaces the published database, in one step. A failed build leaves
  the published data untouched.
- **Reproducible from nothing.** Checksums for every raw file, locked dependency
  versions, and an automated build that starts from a clean machine on every pull
  request.
- **Evidence before decisions.** Each source has a written profile, and the second
  source has a schema plan, column by column, with the evidence for each choice.
- **Reviewed changes.** Work goes through a branch and a pull request, with
  conventional commit messages, so the history reads as the project's log.

## How it works

```mermaid
flowchart LR
    A[Raw files<br/>Berka and UCI] -->|sha256sum -c| B[Raw tables<br/>exactly as received]
    B -->|cast, decode, declare| C[Clean tables<br/>types and constraints]
    C --> D{8 test files}
    D -->|all pass| E[Publish<br/>data/berka.duckdb]
    D -->|any fail| F[Keep the old database<br/>exit code 1]
```

## What I found in the data

- **Berka balances drift from their transactions.** On days with a single
  transaction, the running total matches the bank's balance exactly for only 68 of
  4,500 accounts. The gap is at most 1.00 for 4,364 accounts and at most 2.80 for
  the rest. The cause is unknown, so it is recorded as a known issue and tested
  against a tolerance of 3.00.
- **Berka uses a code its documentation does not list.** `VYBER` (cash withdrawal)
  appears on 16,666 transactions, but the dataset description lists only `PRIJEM`
  and `VYDAJ`.
- **Berka hides missing values.** One district has `?` instead of its 1995 figures.
- **UCI Bank Marketing looks complete, but is not.** A profile reports 0% missing in
  every column, but `unknown` stands in for missing values in six of them.
- **The UCI description is wrong about one column.** It says `pdays` = 999 means "not
  previously contacted", but 4,110 rows have 999 and earlier contacts. In practice,
  999 means "no date of an earlier contact".
- **UCI Bank Marketing has no key and some duplicates:** 12 rows are exact copies of
  another, so each row is identified by its position in the source file.

Details: [Berka profile](docs/raw_data_profile.md),
[Bank Marketing profile](docs/bank_marketing_profile.md) and
[schema plan](docs/bank_marketing_schema_plan.md).

## The tables

| Table | Rows | Source |
| :--- | ---: | :--- |
| `account` | 4,500 | Berka |
| `card` | 892 | Berka |
| `client` | 5,369 | Berka |
| `disp` | 5,369 | Berka |
| `district` | 77 | Berka |
| `loan` | 682 | Berka |
| `permanent_order` | 6,471 | Berka |
| `trans` | 1,056,320 | Berka |
| `marketing_contact` | 41,188 | UCI Bank Marketing |

Each is built from a `raw_` table that holds the source exactly as received.

## Run it yourself

Needs Linux (built on Fedora) and [uv](https://docs.astral.sh/uv/).

    uv sync
    uv run nbstripout --install

### Get the raw data

The raw files are not in Git. Put these nine files in `data/raw/`:

1. **Berka (PKDD'99):** the eight `.asc` files from
   https://github.com/jlacko/berka-dataset.
2. **Bank Marketing:** download
   https://archive.ics.uci.edu/static/public/222/bank+marketing.zip, unzip it, unzip
   `bank-additional.zip` inside it, and copy `bank-additional/bank-additional-full.csv`.

Then check them:

    sha256sum -c data/raw.sha256

### Build and test

    uv run main.py

This builds the raw and clean layers into a new file, runs every test in `tests/`,
and publishes `data/berka.duckdb` only if they all pass. It ends with exit code 1
if any test fails. A test is a query that returns the rows that are wrong, so no
rows means it passed.

### SQL style

    uv run sqlfluff lint sql tests      # report style problems
    uv run sqlfluff format sql tests    # fix layout and capitals

The rules are in `.sqlfluff`. `sql/explore/` holds scratch queries and is not linted.

## Project layout

```
├── main.py              build, test, then publish
├── sql/                 raw and clean layers, run in name order
│   └── explore/         queries written while working through the labs
├── tests/               data-quality tests: each returns the rows that are wrong
├── docs/                data profiles, the schema plan, checksums, known issues
├── data/raw.sha256      fingerprints of all nine raw files
├── lab/                 the eight labs I worked through (see below)
└── .github/workflows/   the automated build and test
```

## How I learned this

I worked through eight labs written with Claude, an AI assistant, as a structured
course. They are in `lab/`, most in versions for three SQL tools (Harlequin, Neovim
and JupyterLab). The labs set the tasks and included reference answers; I ran,
checked and committed every step, through branches and pull requests. Using AI to
learn, while checking every result against the real data, is part of how I work.

## Data and licences

- **The code** is MIT: see [LICENSE](LICENSE). The data is not covered by it.
- **Berka:** the Czech bank financial dataset from the PKDD'99 Discovery Challenge,
  taken from https://github.com/jlacko/berka-dataset. See that repository for its
  terms.
- **Bank Marketing:** Moro, S., Rita, P. and Cortez, P. (2014), UCI Machine Learning
  Repository, https://doi.org/10.24432/C5K306, licensed CC BY 4.0.

## What comes next

This is Phase 1 of six: Python for data engineering, cloud platforms, data modelling
for Tier 1 banks, bank-grade engineering, and streaming. Each phase has its own
repository.
