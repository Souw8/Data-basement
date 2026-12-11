DROP TABLE IF EXISTS accounts;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS sells;

CREATE TABLE accounts (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    balance DECIMAL(10, 2) DEFAULT 0.00
);

CREATE TABLE products (
    id SERIAL PRIMARY KEY,
    shop VARCHAR(100) NOT NULL,
    product VARCHAR(100) NOT NULL,
    price DECIMAL(10, 2) NOT NULL
);

INSERT INTO accounts (name, balance) VALUES
    ('Alice', 1000.00),
    ('Bob', 500.00),
    ('Wally', 750.00);

INSERT INTO products (shop, product, price) VALUES
    ('Joe''s Shop', 'Coke', 2.50),
    ('Joe''s Shop', 'Pepsi', 3.00);

BEGIN;
UPDATE accounts SET balance = balance - 100.00
    WHERE name = 'Alice';
UPDATE accounts SET balance = balance + 100.00
    WHERE name = 'Bob';
COMMIT;

SELECT * FROM accounts ORDER BY id;

BEGIN;
UPDATE accounts SET balance = balance - 500.00
    WHERE name = 'Alice';
SELECT * FROM accounts WHERE name = 'Alice';
ROLLBACK;
SELECT * FROM accounts WHERE name = 'Alice';

BEGIN;
UPDATE accounts SET balance = balance - 100.00
    WHERE name = 'Alice';
SAVEPOINT my_savepoint;
UPDATE accounts SET balance = balance + 100.00
    WHERE name = 'Bob';
ROLLBACK TO my_savepoint;
UPDATE accounts SET balance = balance + 100.00
    WHERE name = 'Wally';
COMMIT;

SELECT * FROM accounts ORDER BY id;

BEGIN TRANSACTION ISOLATION LEVEL READ COMMITTED;
SELECT * FROM products WHERE shop = 'Joe''s Shop';
SELECT * FROM products WHERE shop = 'Joe''s Shop';
COMMIT;

BEGIN TRANSACTION ISOLATION LEVEL SERIALIZABLE;
SELECT * FROM products WHERE shop = 'Joe''s Shop';
SELECT * FROM products WHERE shop = 'Joe''s Shop';
COMMIT;
SELECT * FROM products WHERE shop = 'Joe''s Shop';

BEGIN TRANSACTION ISOLATION LEVEL REPEATABLE READ;
SELECT MAX(price), MIN(price) FROM products
    WHERE shop = 'Joe''s Shop';
SELECT MAX(price), MIN(price) FROM products
    WHERE shop = 'Joe''s Shop';
COMMIT;
SELECT MAX(price), MIN(price) FROM products
    WHERE shop = 'Joe''s Shop';

BEGIN TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
SELECT * FROM products WHERE shop = 'Joe''s Shop';
SELECT * FROM products WHERE shop = 'Joe''s Shop';
SELECT * FROM products WHERE shop = 'Joe''s Shop';
COMMIT;

DO $$
DECLARE
    bob_balance DECIMAL(10, 2);
BEGIN
    SELECT balance INTO bob_balance
    FROM accounts
    WHERE name = 'Bob'
    FOR UPDATE;

    IF bob_balance IS NULL THEN
        RAISE EXCEPTION 'Account Bob not found';
    END IF;

    IF bob_balance < 200.00 THEN
        RAISE EXCEPTION 'Insufficient funds: Bob has %, needs 200.00', bob_balance;
    END IF;

    UPDATE accounts SET balance = balance - 200.00 WHERE name = 'Bob';
    UPDATE accounts SET balance = balance + 200.00 WHERE name = 'Wally';

    RAISE NOTICE 'Transfer completed';
EXCEPTION
    WHEN OTHERS THEN
        RAISE NOTICE 'Transfer cancelled: %', SQLERRM;
END;
$$;

SELECT * FROM accounts ORDER BY id;

BEGIN;
INSERT INTO products (shop, product, price)
    VALUES ('Joe''s Shop', 'Juice', 5.00);
SAVEPOINT sp_after_insert;
UPDATE products SET price = 6.00
    WHERE product = 'Juice';
SAVEPOINT sp_after_update;
DELETE FROM products
    WHERE product = 'Juice';
ROLLBACK TO sp_after_insert;
COMMIT;

SELECT * FROM products ORDER BY id;

UPDATE accounts SET balance = 1000.00 WHERE name = 'Alice';

BEGIN TRANSACTION ISOLATION LEVEL READ COMMITTED;
SELECT balance FROM accounts WHERE name = 'Alice';
UPDATE accounts SET balance = balance - 700.00
    WHERE name = 'Alice';
COMMIT;

SELECT * FROM accounts WHERE name = 'Alice';

UPDATE accounts SET balance = 1000.00 WHERE name = 'Alice';

BEGIN TRANSACTION ISOLATION LEVEL REPEATABLE READ;
SELECT balance FROM accounts WHERE name = 'Alice';
UPDATE accounts SET balance = balance - 700.00
    WHERE name = 'Alice';
COMMIT;

SELECT * FROM accounts WHERE name = 'Alice';

UPDATE accounts SET balance = 1000.00 WHERE name = 'Alice';

BEGIN TRANSACTION ISOLATION LEVEL SERIALIZABLE;
SELECT balance FROM accounts WHERE name = 'Alice';
UPDATE accounts SET balance = balance - 700.00
    WHERE name = 'Alice';
COMMIT;

SELECT * FROM accounts WHERE name = 'Alice';

CREATE TABLE sells (
    shop VARCHAR(100) NOT NULL,
    product VARCHAR(100) NOT NULL,
    price DECIMAL(10, 2) NOT NULL
);

INSERT INTO sells (shop, product, price) VALUES
    ('Joe''s Bar', 'Bud', 2.50),
    ('Joe''s Bar', 'Miller', 3.00);

SELECT MAX(price) FROM sells WHERE shop = 'Joe''s Bar';
SELECT MIN(price) FROM sells WHERE shop = 'Joe''s Bar';

DELETE FROM sells;
INSERT INTO sells (shop, product, price) VALUES
    ('Joe''s Bar', 'Bud', 2.50),
    ('Joe''s Bar', 'Miller', 3.00);

BEGIN TRANSACTION ISOLATION LEVEL REPEATABLE READ;
SELECT MAX(price) FROM sells WHERE shop = 'Joe''s Bar';
SELECT MIN(price) FROM sells WHERE shop = 'Joe''s Bar';
COMMIT;

SELECT MAX(price), MIN(price) FROM sells WHERE shop = 'Joe''s Bar';
