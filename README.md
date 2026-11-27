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
