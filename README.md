# berka-de-foundations

## Set up

Needs uv: https://docs.astral.sh/uv/

    uv sync
    uv run nbstripout --install

The raw Berka data is not in this repository. Lab 01 explains where to download
it and how to check it against the published checksums.

## Build the database

    uv run main.py

This builds `data/berka.duckdb` from the raw files: a raw layer (`raw_` tables,
exactly as received) and a clean layer (`account`, `card`, `client`, `disp`,
`district`, `loan`, `permanent_order` and `trans`). The database file is
not in Git; rebuild it at any time.

## Test

`uv run main.py` builds the database, then runs every test in `tests/`. A test is
a query that returns the rows that are wrong, so no rows means it passed. The
command ends with exit code 1 if any test fails.

## SQL style

    uv run sqlfluff lint sql tests      # report style problems
    uv run sqlfluff format sql tests    # fix layout and capitals

The rules are in `.sqlfluff`. `sql/explore/` holds scratch queries and is not linted.
