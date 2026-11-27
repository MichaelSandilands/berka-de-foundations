"""Build the Berka DuckDB database from the raw files."""

from pathlib import Path

import duckdb

DB_PATH = Path("data/berka.duckdb")
SQL_FOLDER = Path("sql")


def main():
    con = duckdb.connect(DB_PATH)
    for sql_file in sorted(SQL_FOLDER.glob("*.sql")):
        print(f"Running {sql_file}")
        con.execute(sql_file.read_text())

    print()
    print("Rows per table:")
    tables = con.execute("SHOW TABLES").fetchall()
    for (table,) in tables:
        count = con.execute(f"SELECT COUNT(*) FROM {table}").fetchone()[0]
        print(f"  {table:<14} {count:>9,}")
    con.close()


if __name__ == "__main__":
    main()
