"""Build the Berka DuckDB database from the raw files, then test it."""

import sys
from pathlib import Path

import duckdb

DB_PATH = Path("data/berka.duckdb")
SQL_FOLDER = Path("sql")
TESTS_FOLDER = Path("tests")


def build(con):
    for sql_file in sorted(SQL_FOLDER.glob("*.sql")):
        print(f"Running {sql_file}")
        con.execute(sql_file.read_text())
    print()
    print("Rows per table:")
    tables = con.execute("SHOW TABLES").fetchall()
    for (table,) in tables:
        count = con.execute(f"SELECT COUNT(*) FROM {table}").fetchone()[0]
        print(f"  {table:<14} {count:>9,}")


def run_tests(con):
    """Run every test. A test is a query that returns the rows that are wrong."""
    print()
    print("Tests:")
    failed = 0
    for test_file in sorted(TESTS_FOLDER.glob("*.sql")):
        bad_rows = con.execute(test_file.read_text()).fetchall()
        if bad_rows:
            failed += 1
            print(f"  FAIL  {test_file.name}: {len(bad_rows)} row(s) returned")
            for row in bad_rows[:5]:
                print("          " + " | ".join(str(value) for value in row))
        else:
            print(f"  pass  {test_file.name}")
    return failed


def main():
    con = duckdb.connect(DB_PATH)
    build(con)
    failed = run_tests(con)
    con.close()
    print()
    if failed:
        print(f"{failed} test file(s) failed.")
        sys.exit(1)
    print("All tests passed.")


if __name__ == "__main__":
    main()
