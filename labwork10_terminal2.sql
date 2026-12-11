BEGIN;
DELETE FROM products WHERE shop = 'Joe''s Shop';
INSERT INTO products (shop, product, price)
    VALUES ('Joe''s Shop', 'Fanta', 3.50);
COMMIT;

BEGIN;
DELETE FROM products WHERE shop = 'Joe''s Shop';
INSERT INTO products (shop, product, price)
    VALUES ('Joe''s Shop', 'Fanta', 3.50);
COMMIT;

BEGIN;
INSERT INTO products (shop, product, price)
    VALUES ('Joe''s Shop', 'Sprite', 4.00);
COMMIT;

BEGIN;
UPDATE products SET price = 99.99
    WHERE product = 'Fanta';
ROLLBACK;

BEGIN TRANSACTION ISOLATION LEVEL READ COMMITTED;
SELECT balance FROM accounts WHERE name = 'Alice';
UPDATE accounts SET balance = balance - 700.00
    WHERE name = 'Alice';
COMMIT;

BEGIN TRANSACTION ISOLATION LEVEL REPEATABLE READ;
SELECT balance FROM accounts WHERE name = 'Alice';
UPDATE accounts SET balance = balance - 700.00
    WHERE name = 'Alice';
ROLLBACK;

BEGIN TRANSACTION ISOLATION LEVEL SERIALIZABLE;
SELECT balance FROM accounts WHERE name = 'Alice';
UPDATE accounts SET balance = balance - 700.00
    WHERE name = 'Alice';
ROLLBACK;

BEGIN;
DELETE FROM sells WHERE shop = 'Joe''s Bar';
INSERT INTO sells (shop, product, price)
    VALUES ('Joe''s Bar', 'Heineken', 3.50);
COMMIT;

BEGIN;
DELETE FROM sells WHERE shop = 'Joe''s Bar';
INSERT INTO sells (shop, product, price)
    VALUES ('Joe''s Bar', 'Heineken', 3.50);
COMMIT;
