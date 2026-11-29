"""Build the Berka DuckDB database from the raw files, test it, then publish it."""

import sys
from pathlib import Path

import duckdb

DB_PATH = Path("data/berka.duckdb")
NEW_DB_PATH = Path("data/berka_new.duckdb")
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
        print(f"  {table:<18} {count:>9,}")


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
    # Build into a new, empty file, so nothing is left over from an earlier build.
    NEW_DB_PATH.unlink(missing_ok=True)
    con = duckdb.connect(NEW_DB_PATH)
    try:
        build(con)
        failed = run_tests(con)
    finally:
        con.close()
    print()
    if failed:
        print(f"{failed} test file(s) failed.")
        print(f"{DB_PATH} was not changed. The failed build is in {NEW_DB_PATH}.")
        sys.exit(1)
    # Publish: replace the old database with the new one in a single step.
    NEW_DB_PATH.replace(DB_PATH)
    print(f"All tests passed. Published {DB_PATH}.")


if __name__ == "__main__":
    main()
