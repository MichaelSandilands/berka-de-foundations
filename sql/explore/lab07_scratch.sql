CREATE TABLE customer (
    customer_id INTEGER PRIMARY KEY,
    full_name VARCHAR NOT NULL,
    joined_on DATE NOT NULL
);

DESCRIBE customer;

INSERT INTO customer (customer_id, full_name, joined_on) VALUES
    (1, 'Ana Novak', DATE '2024-03-01'),
    (2, 'Petr Svoboda', DATE '2025-07-15');

SELECT * FROM customer;

INSERT INTO customer (customer_id, full_name, joined_on) VALUES (1, 'Eva Dvorak', DATE '2026-01-10');

INSERT INTO customer (customer_id, full_name, joined_on) VALUES (3, NULL, DATE '2026-01-10');

ALTER TABLE customer ADD COLUMN email VARCHAR;

SELECT * FROM customer;

CREATE TABLE account (
    account_id INTEGER PRIMARY KEY,
    customer_id INTEGER NOT NULL REFERENCES customer (customer_id),
    balance DECIMAL(15, 2) NOT NULL CHECK (balance >= 0)
);

INSERT INTO account (account_id, customer_id, balance) VALUES (10, 1, 500.00), (11, 2, 1200.00);

INSERT INTO account (account_id, customer_id, balance) VALUES (12, 99, 0.00);

UPDATE account SET balance = balance - 800.00 WHERE account_id = 10;

INSERT INTO account (account_id, customer_id, balance) VALUES (12, 1, 50.00), (13, 99, 10.00);

SELECT COUNT(*) AS accounts FROM account;

BEGIN TRANSACTION;
UPDATE account SET balance = balance - 300.00 WHERE account_id = 11;
UPDATE account SET balance = balance + 300.00 WHERE account_id = 10;
COMMIT;
SELECT account_id, balance FROM account ORDER BY account_id;

BEGIN TRANSACTION;
UPDATE account SET balance = balance - 900.00 WHERE account_id = 11;
SELECT account_id, balance FROM account ORDER BY account_id;
ROLLBACK;
SELECT account_id, balance FROM account ORDER BY account_id;

ALTER TABLE customer RENAME COLUMN full_name TO customer_name;

CREATE INDEX account_customer_idx ON account (customer_id);

SELECT index_name, table_name FROM duckdb_indexes();

GRANT SELECT ON account TO analyst;

DROP TABLE customer;

DROP TABLE account;
DROP TABLE customer;
SHOW TABLES;
