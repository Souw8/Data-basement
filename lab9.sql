
DROP TABLE IF EXISTS rentals, bikes, members, stations CASCADE;

-- Create table: stations
CREATE TABLE stations (
    station_id   INT PRIMARY KEY,
    station_name VARCHAR(50) NOT NULL,
    city         VARCHAR(40) NOT NULL,
    capacity     INT NOT NULL
);

-- Create table: bikes
CREATE TABLE bikes (
    bike_id    INT PRIMARY KEY,
    model      VARCHAR(50) NOT NULL,
    station_id INT REFERENCES stations(station_id),
    daily_rate NUMERIC(8,2) NOT NULL
);

-- Create table: members
CREATE TABLE members (
    member_id INT PRIMARY KEY,
    full_name VARCHAR(60) NOT NULL,
    city      VARCHAR(40) NOT NULL,
    joined_on DATE NOT NULL
);

-- Create table: rentals
CREATE TABLE rentals (
    rental_id  INT PRIMARY KEY,
    member_id  INT REFERENCES members(member_id),
    bike_id    INT REFERENCES bikes(bike_id),
    start_date DATE NOT NULL,
    end_date   DATE,
    fee        NUMERIC(8,2)
);

INSERT INTO stations VALUES
 (10, 'Central Park', 'Almaty',   4),
 (20, 'Riverside',    'Almaty',   3),
 (30, 'Expo Gate',    'Astana',   5),
 (40, 'Old Town',     'Shymkent', 2),
 (50, 'Depot',        'Astana',   0);

INSERT INTO bikes VALUES
 (101, 'City Cruiser', 10,  4.50),
 (102, 'City Cruiser', 10,  4.50),
 (103, 'Mountain X',   20,  7.00),
 (104, 'Mountain X',   30,  7.00),
 (105, 'Road Sprint',  30,  9.25),
 (106, 'Folding Mini', 40,  3.75),
 (107, 'Cargo Hauler', 20, 12.00),
 (108, 'Road Sprint',  10,  9.25);

INSERT INTO members VALUES
 (1, 'Aisha Nurlanova', 'Almaty',   DATE '2023-03-14'),
 (2, 'Daniyar Serik',   'Almaty',   DATE '2023-07-02'),
 (3, 'Marta Kowalski',  'Astana',   DATE '2024-01-20'),
 (4, 'Chen Wei',        'Astana',   DATE '2024-05-11'),
 (5, 'Omar Haddad',     'Shymkent', DATE '2024-09-30'),
 (6, 'Elena Petrova',   'Almaty',   DATE '2025-02-05');

INSERT INTO rentals VALUES
 ( 1, 1, 101, DATE '2024-04-05', DATE '2024-04-08', 13.50),
 ( 2, 1, 103, DATE '2024-06-11', DATE '2024-06-16', 35.00),
 ( 3, 1, 108, DATE '2025-02-02', DATE '2025-02-04', 18.50),
 ( 4, 1, 102, DATE '2025-05-20', DATE '2025-05-27', 31.50),
 ( 5, 2, 101, DATE '2024-05-01', DATE '2024-05-02',  4.50),
 ( 6, 2, 107, DATE '2024-11-15', DATE '2024-11-19', 48.00),
 ( 7, 2, 107, DATE '2025-03-08', DATE '2025-03-14', 72.00),
 ( 8, 3, 104, DATE '2024-02-14', DATE '2024-02-18', 28.00),
 ( 9, 3, 105, DATE '2024-08-03', DATE '2024-08-06', 27.75),
 (10, 3, 104, DATE '2025-01-09', DATE '2025-01-10',  7.00),
 (11, 3, 105, DATE '2025-06-01', DATE '2025-06-09', 74.00),
 (12, 4, 104, DATE '2024-07-19', DATE '2024-07-21', 14.00),
 (13, 4, 105, DATE '2025-04-12', DATE '2025-04-15', 27.75),
 (14, 4, 103, DATE '2025-07-23', DATE '2025-07-29', 42.00),
 (15, 5, 106, DATE '2024-10-05', DATE '2024-10-12', 26.25),
 (16, 5, 106, DATE '2025-01-18', DATE '2025-01-20',  7.50),
 (17, 5, 106, DATE '2025-08-14', DATE '2025-08-21', 26.25),
 (18, 2, 102, DATE '2025-09-02', DATE '2025-09-05', 13.50),
 (19, 1, 101, DATE '2025-10-10', NULL,              NULL),
 (20, 4, 108, DATE '2024-12-28', DATE '2025-01-03', 55.50),
 (21, 3, 103, DATE '2025-02-26', DATE '2025-03-02', 28.00),
 (22, 5, 104, DATE '2025-05-05', DATE '2025-05-08', 21.00);



--2

---2/1
create or replace function  rental_period(p_rental_id int)
returns  integer  as $$
declare
    days int;
begin
    select end_date - start_date into days from rentals where rental_id=p_rental_id;
    return days;
    end;
$$ language  plpgsql;


select rental_period(2);
select rental_period(11);
select rental_period(19);
select rental_period(999);

---reasons :1)19 have null in end_date which cant be calculated cause it is null value
---2)999 id value was null because we dont have match for this id


---2/2
create or replace function member_rental_count(p_member_id int)
returns  integer  as $$
declare
    num int;
begin
    select count(*) into num from rentals where p_member_id=member_id;
    return num;
end;
$$ language plpgsql;


select member_rental_count(1);
select member_rental_count(5);
select member_rental_count(6);


--2.3
CREATE OR REPLACE FUNCTION station_city(p_station_id INT)
RETURNS VARCHAR AS $$
DECLARE
    c VARCHAR;
BEGIN
    SELECT city INTO c FROM stations WHERE p_station_id = station_id;
    RETURN c;
END; $$
LANGUAGE plpgsql;


select station_city(30);
select station_city(77); --we dont have 77 station_id therfore there is null value

--2/4
select rental_id,member_id,rental_period(rental_id) as days
from rentals
where rental_period(rental_id)>4
order by days desc;



--3/

--3/1
CREATE OR REPLACE FUNCTION fee_with_discount(p_fee NUMERIC, p_percent NUMERIC)
RETURNS NUMERIC AS $$
BEGIN
    RETURN round(p_fee - (p_fee * p_percent / 100), 2);
END; $$
LANGUAGE plpgsql;

select fee_with_discount(74.00,15);


--3/2
create or replace function member_stats(
    p_member_id int,
    out rental_cnt int,
    out total_fee numeric,
    out last_start date
)
as $$
    begin
    select count(*),coalesce(sum(fee)),max(start_date)
    into rental_cnt,total_fee,last_start
    from rentals
    where p_member_id=member_id;
    end;
    $$language  plpgsql;


select member_stats(3);
select * from member_stats(3);
select * from member_stats(6);


----3.3
create or replace function apply_fee(inout p_fee numeric)
as $$
    begin
        p_fee:=p_fee + 5;
    end;
    $$ language plpgsql;


select apply_fee(1);
select apply_fee(10);

--3.4

CREATE OR REPLACE FUNCTION fee_summary(
    VARIADIC p_fees NUMERIC[],
    OUT total   NUMERIC,
    OUT average NUMERIC,
    OUT largest NUMERIC)
AS $$
BEGIN
    SELECT SUM(p_fees[i]), ROUND(AVG(p_fees[i]), 2), MAX(p_fees[i])
    INTO total, average, largest
    FROM generate_subscripts(p_fees, 1) g(i);
END; $$
LANGUAGE plpgsql;

SELECT * FROM fee_summary(13.50, 35.00, 18.50, 31.50);


--3/5
---(a) IN. Номер строки только читается и функцией не меняется. Это режим по умолчанию.
---(b) INOUT. Баланс приходит в функцию и возвращается обратно обновлённым, значит параметр одновременно вход и выход.
--(c) VARIADIC. Станций может быть сколько угодно одного типа (INT), и все они собираются в один массив.
----(d) OUT. Нужно вернуть два значения сразу, и каждый OUT-параметр становится отдельной колонкой результата. RETURNS при этом не нужен.


---4

--4.1
create or replace function total_fee(p_member_id int)
returns integer as $$
declare
    total int;
begin
    select coalesce(sum(fee),0) into total from rentals where p_member_id=member_id;
    return total;
end;
    $$language  plpgsql;

select total_fee(1);
select total_fee(6);

--4/2
create or replace function total_fee(p_member_id int,p_from_date date)
returns numeric as $$
declare
    total numeric;
begin
    select coalesce(sum(fee),0) into total from rentals where p_member_id=member_id and start_date>=p_from_date;
    return total;
end;
    $$language  plpgsql;


select total_fee(1,date '2024-01-01');


--4/3
CREATE OR REPLACE FUNCTION total_fee(p_member_id INT,
                                     p_from_date DATE DEFAULT DATE '2025-01-01')
RETURNS NUMERIC AS $$
DECLARE
    total NUMERIC;
BEGIN
    SELECT COALESCE(SUM(fee), 0) INTO total
    FROM rentals
    WHERE member_id = p_member_id AND start_date >= p_from_date;

    RETURN total;
END; $$
LANGUAGE plpgsql;

select total_fees(1);


---4.4
DROP FUNCTION total_fee(INTEGER);   -- удаляем версию с одним параметром
SELECT total_fee(1);



---4/5
CREATE OR REPLACE FUNCTION total_fee(p_name VARCHAR)
RETURNS NUMERIC AS $$
DECLARE
    total NUMERIC;
BEGIN
    SELECT COALESCE(SUM(r.fee), 0) INTO total
    FROM rentals r
    JOIN members m ON m.member_id=r.member_id
    WHERE p_name=full_name;

    RETURN total;
END; $$
LANGUAGE plpgsql;


SELECT total_fee('Aisha Nurlanova');

select total_fee(1);


---5


---5/1
CREATE OR REPLACE FUNCTION find_bikes(p_pattern VARCHAR)
RETURNS TABLE (found_id INT, found_model VARCHAR, found_rate NUMERIC) AS $$
BEGIN
    RETURN QUERY
    SELECT bike_id, model, daily_rate
    FROM bikes
    WHERE model ilike  p_pattern
    ORDER BY bike_id;
END; $$
LANGUAGE plpgsql;

SELECT * FROM find_bikes('%road%');
SELECT * FROM find_bikes('%Mini');

select find_bikes('%road%');



-- ---------- Exercise 5.2: member_history ----------
-- Имена выходных колонок с префиксом h_, чтобы не совпадали с колонками таблиц.
CREATE OR REPLACE FUNCTION member_history(p_member_id INT)
RETURNS TABLE (h_rental_id INT, h_model VARCHAR, h_station VARCHAR,
               h_days INT, h_fee NUMERIC) AS $$
BEGIN
    RETURN QUERY
    SELECT r.rental_id, b.model, s.station_name, r.end_date - r.start_date, r.fee
    FROM rentals r
    JOIN bikes b    ON b.bike_id = r.bike_id
    JOIN stations s ON s.station_id = b.station_id
    WHERE r.member_id = p_member_id
    ORDER BY r.start_date;
END; $$
LANGUAGE plpgsql;

SELECT * FROM member_history(3);   -- 5 строк, первая аренда 8


-- ---------- Exercise 5.3: конфликт имён колонок ----------
-- CREATE проходит, а вызов падает.
CREATE OR REPLACE FUNCTION bike_list(p_station_id INT)
RETURNS TABLE (bike_id INT, model VARCHAR) AS $$
BEGIN
    RETURN QUERY SELECT bike_id, model FROM bikes WHERE station_id = p_station_id;
END; $$ LANGUAGE plpgsql;

-- ЭТОТ ВЫЗОВ ДОЛЖЕН УПАСТЬ:
SELECT * FROM bike_list(10);
-- ERROR:  column reference "bike_id" is ambiguous
-- DETAIL:  It could refer to either a PL/pgSQL variable or a table column.
-- (скопируй свой точный текст в отчёт)
--
-- Почему только при вызове: тело функции хранится как текст и разбирается при выполнении.
-- При CREATE проверяется только синтаксис. Имена выходных колонок (bike_id, model)
-- становятся переменными внутри функции и конфликтуют с колонками таблицы bikes.

-- Исправление 1: переименовать выходные колонки.
-- Имена выходных колонок менять в OR REPLACE нельзя, поэтому сначала удаляем старую функцию.
DROP FUNCTION bike_list(INT);
CREATE OR REPLACE FUNCTION bike_list(p_station_id INT)
RETURNS TABLE (out_bike_id INT, out_model VARCHAR) AS $$
BEGIN
    RETURN QUERY SELECT bike_id, model FROM bikes WHERE station_id = p_station_id;
END; $$ LANGUAGE plpgsql;

SELECT * FROM bike_list(10);   -- 101, 102, 108

-- Исправление 2: оставить имена, но указать таблицу через алиас (b.bike_id).
DROP FUNCTION bike_list(INT);
CREATE OR REPLACE FUNCTION bike_list(p_station_id INT)
RETURNS TABLE (bike_id INT, model VARCHAR) AS $$
BEGIN
    RETURN QUERY SELECT b.bike_id, b.model FROM bikes b WHERE b.station_id = p_station_id;
END; $$ LANGUAGE plpgsql;

SELECT * FROM bike_list(10);   -- 101, 102, 108


-- ---------- Exercise 5.4: приведение типа ----------
-- COUNT даёт BIGINT, а колонка объявлена INT, поэтому нужен ::INT.
-- Без приведения вызов падает с ошибкой "structure of query does not match function result type".
CREATE OR REPLACE FUNCTION station_board(p_city VARCHAR)
RETURNS TABLE (s_name VARCHAR, s_bikes INT, s_free INT) AS $$
BEGIN
    RETURN QUERY
    SELECT s.station_name,
           COUNT(b.bike_id)::INT,
           (s.capacity - COUNT(b.bike_id))::INT
    FROM stations s
    LEFT JOIN bikes b ON b.station_id = s.station_id
    WHERE s.city = p_city
    GROUP BY s.station_id, s.station_name, s.capacity
    ORDER BY s.station_id;
END; $$
LANGUAGE plpgsql;

SELECT * FROM station_board('Almaty');   -- Central Park 3 bikes, 1 free | Riverside 2, 1
SELECT * FROM station_board('Astana');   -- Expo Gate 2, 3 | Depot 0, 0

-- Версия БЕЗ приведения (чтобы получить ошибку для отчёта), на отдельной функции:
CREATE OR REPLACE FUNCTION station_board_nocast(p_city VARCHAR)
RETURNS TABLE (s_name VARCHAR, s_bikes INT, s_free INT) AS $$
BEGIN
    RETURN QUERY
    SELECT s.station_name, COUNT(b.bike_id), s.capacity - COUNT(b.bike_id)
    FROM stations s
    LEFT JOIN bikes b ON b.station_id = s.station_id
    WHERE s.city = p_city
    GROUP BY s.station_id, s.station_name, s.capacity;
END; $$
LANGUAGE plpgsql;

SELECT * FROM station_board_nocast('Almaty');
-- ERROR:  structure of query does not match function result type
-- DETAIL:  Returned type bigint does not match expected type integer in column 2.
-- (скопируй свой точный текст)

DROP FUNCTION station_board_nocast(VARCHAR);   -- убираем временную функцию


-- ############################################################
-- PART 6: Блоки, DO, подблоки
-- ############################################################

-- ---------- Exercise 6.1: анонимный блок с меткой ----------
DO $$
<<rental_report>>
DECLARE
    total_rentals INTEGER := 0;
BEGIN
    SELECT COUNT(*) INTO total_rentals FROM rentals;
    RAISE NOTICE 'The rentals table holds % rows.', total_rentals;
END rental_report $$;
-- NOTICE:  The rentals table holds 22 rows.

-- Вопрос: что будет, если метка после END не совпадает с верхней?
-- Ответ: ошибка при выполнении: end label "xxx" differs from block's label "rental_report".
-- Проверка:
DO $$
<<rental_report>>
DECLARE
    total_rentals INTEGER := 0;
BEGIN
    SELECT COUNT(*) INTO total_rentals FROM rentals;
END wrong_label $$;
-- ERROR:  end label "wrong_label" differs from block's label "rental_report"


-- ---------- Exercise 6.2: подблок и скрытая переменная ----------
DO $$
<<rental_report>>
DECLARE
    fee_total NUMERIC;
BEGIN
    SELECT SUM(fee) INTO fee_total FROM rentals;
    RAISE NOTICE '1) outer before subblock: %', fee_total;

    DECLARE
        fee_total NUMERIC;     -- скрывает внешнюю переменную с тем же именем
    BEGIN
        SELECT SUM(fee) INTO fee_total FROM rentals WHERE start_date >= DATE '2025-01-01';
        RAISE NOTICE '2) subblock own value: %', fee_total;
        RAISE NOTICE '3) outer value via label: %', rental_report.fee_total;
    END;

    RAISE NOTICE '4) outer after subblock: %', fee_total;
END rental_report $$;
-- 1) 621.50 (весь итог) | 2) 369.00 (с 2025-01-01) | 3) 621.50 | 4) 621.50

-- Вопрос: изменило ли присваивание в подблоке внешнюю переменную? Что это говорит о области видимости?
-- Ответ: нет. Это две разные переменные с одним именем: внутренняя скрывает внешнюю,
--   пока подблок открыт. Объявление живёт только внутри своего блока (локальная область).
--   Внешнюю переменную из подблока читают через метку блока: rental_report.fee_total.


-- ---------- Exercise 6.3: объявления локальны ----------
-- Часть 1: вторая подблок пытается прочитать переменную из первого, ошибка.
DO $$
<<rental_report>>
BEGIN
    DECLARE
        in_first INTEGER := 5;
    BEGIN
        RAISE NOTICE 'first subblock: %', in_first;
    END;

    BEGIN
        RAISE NOTICE 'second subblock: %', in_first;
    END;
END rental_report $$;
-- ERROR:  column "in_first" does not exist

-- Часть 2: объявление поднято во внешний блок, оба подблока видят переменную.
DO $$
<<rental_report>>
DECLARE
    in_first INTEGER := 5;
BEGIN
    BEGIN
        RAISE NOTICE 'first subblock: %', in_first;
    END;

    BEGIN
        RAISE NOTICE 'second subblock: %', in_first;
    END;
END rental_report $$;
-- NOTICE:  first subblock: 5
-- NOTICE:  second subblock: 5


-- ---------- Exercise 6.4: из блока в функцию ----------
-- FILTER (WHERE ...) считает сумму только по подходящим строкам.
-- Аренда 19 с fee = NULL просто не прибавляет ничего.
CREATE OR REPLACE FUNCTION fee_split(p_from_date DATE,
                                     OUT before_total NUMERIC,
                                     OUT after_total  NUMERIC)
AS $$
BEGIN
    SELECT COALESCE(SUM(fee) FILTER (WHERE start_date <  p_from_date), 0),
           COALESCE(SUM(fee) FILTER (WHERE start_date >= p_from_date), 0)
    INTO before_total, after_total
    FROM rentals;
END; $$
LANGUAGE plpgsql;

SELECT * FROM fee_split(DATE '2025-01-01');   -- 252.50 | 369.00 (в сумме 621.50)
-- Проверка, что числа складываются в итог всей таблицы:
SELECT before_total + after_total AS sum_of_parts, (SELECT SUM(fee) FROM rentals) AS table_total
FROM fee_split(DATE '2025-01-01');


-- ############################################################
-- PART 7: Практические сценарии
-- ############################################################

-- ---------- Exercise 7.1: station_load ----------
-- Станция 50 имеет capacity = 0: деление на ноль. NULLIF(capacity, 0) превращает 0 в NULL,
-- а деление на NULL даёт NULL (ошибки нет).
-- Решение: возвращаем NULL для процента. Процент загрузки при нулевой вместимости не
-- определён, 0% был бы ложью (станция не "пустая", у неё просто нет мест).
CREATE OR REPLACE FUNCTION station_load(p_station_id INT,
                                        OUT bikes_parked  INT,
                                        OUT capacity_pct  NUMERIC)
AS $$
BEGIN
    SELECT COUNT(b.bike_id)::INT,
           ROUND(100.0 * COUNT(b.bike_id) / NULLIF(s.capacity, 0), 1)
    INTO bikes_parked, capacity_pct
    FROM stations s
    LEFT JOIN bikes b ON b.station_id = s.station_id
    WHERE s.station_id = p_station_id
    GROUP BY s.capacity;
END; $$
LANGUAGE plpgsql;

SELECT s.station_id, s.station_name, l.*
FROM stations s, LATERAL station_load(s.station_id) l
ORDER BY s.station_id;
-- 10: 3 bikes 75.0 | 20: 2, 66.7 | 30: 2, 40.0 | 40: 1, 50.0 | 50: 0, NULL




-- ---------- Exercise 7.2: top_members ----------
CREATE OR REPLACE FUNCTION top_members(p_limit INT DEFAULT 3)
RETURNS TABLE (t_name VARCHAR, t_rentals INT, t_spent NUMERIC) AS $$
BEGIN
    RETURN QUERY
    SELECT m.full_name,
           COUNT(r.rental_id)::INT,
           COALESCE(SUM(r.fee), 0)
    FROM members m
    LEFT JOIN rentals r ON r.member_id = m.member_id
    GROUP BY m.member_id, m.full_name
    ORDER BY COALESCE(SUM(r.fee), 0) DESC, m.member_id
    LIMIT p_limit;
END; $$
LANGUAGE plpgsql;

SELECT * FROM top_members();    -- топ-3: Marta 164.75, Chen Wei 139.25, Daniyar 138.00
SELECT * FROM top_members(6);   -- все 6, Elena (0, 0) в конце

-- Вопрос: какой участник имеет больше аренд, чем стоящий выше, но ранжирован ниже? Это баг?
-- Ответ: Aisha Nurlanova (5 аренд, 98.50) ниже Daniyar (4 аренды, 138.00) и Chen Wei (4 аренды, 139.25).
--   Не баг: рейтинг по СУММЕ платежей, а не по числу аренд. Одна из аренд Aisha (19) ещё открыта
--   и имеет fee = NULL, а у Daniyar и Chen Wei аренды дороже (Cargo Hauler, Road Sprint).


-- ---------- Exercise 7.3: rental_invoice ----------
-- Открытая аренда (end_date IS NULL) считается до CURRENT_DATE.
-- CASE даёт тип text, а колонка объявлена VARCHAR, поэтому нужен ::VARCHAR.
CREATE OR REPLACE FUNCTION rental_invoice(p_rental_id INT)
RETURNS TABLE (i_member VARCHAR, i_model VARCHAR, i_days INT,
               i_amount NUMERIC, i_status VARCHAR) AS $$
BEGIN
    RETURN QUERY
    SELECT m.full_name,
           b.model,
           COALESCE(r.end_date, CURRENT_DATE) - r.start_date,
           ROUND((COALESCE(r.end_date, CURRENT_DATE) - r.start_date) * b.daily_rate, 2),
           (CASE WHEN r.end_date IS NULL THEN 'OPEN' ELSE 'CLOSED' END)::VARCHAR
    FROM rentals r
    JOIN members m ON m.member_id = r.member_id
    JOIN bikes b   ON b.bike_id   = r.bike_id
    WHERE r.rental_id = p_rental_id;
END; $$
LANGUAGE plpgsql;

SELECT * FROM rental_invoice(11);   -- Marta Kowalski | Road Sprint | 8 | 74.00 | CLOSED
SELECT * FROM rental_invoice(19);   -- Aisha Nurlanova | City Cruiser | (зависит от даты) | OPEN

-- Вопрос: совпадает ли сумма для 11 с fee в таблице? Почему для 19 каждый день разная?
--   Можно ли вызывать такую функцию immutable?
-- Ответ: для 11 да: 8 дней * 9.25 = 74.00, как в таблице. Для 19 end_date = NULL, и мы
--   считаем до CURRENT_DATE, который меняется каждый день, значит и сумма растёт.
--   Функция, зависящая от CURRENT_DATE, НЕ может быть IMMUTABLE (IMMUTABLE = для тех же
--   аргументов всегда тот же результат). Максимум STABLE: результат постоянен внутри одного запроса.


-- ---------- Exercise 7.4: city_report ----------
-- Версия 1: все аренды города.
CREATE OR REPLACE FUNCTION city_report(p_city VARCHAR)
RETURNS TABLE (c_members INT, c_rentals INT, c_revenue NUMERIC) AS $$
BEGIN
    RETURN QUERY
    SELECT COUNT(DISTINCT m.member_id)::INT,
           COUNT(r.rental_id)::INT,
           COALESCE(SUM(r.fee), 0)
    FROM members m
    LEFT JOIN rentals r ON r.member_id = m.member_id
    WHERE m.city = p_city;
END; $$
LANGUAGE plpgsql;

-- Версия 2 (перегрузка): только аренды, начатые с p_from_date.
-- Условие по дате стоит в ON, иначе участники без подходящих аренд пропадут.
CREATE OR REPLACE FUNCTION city_report(p_city VARCHAR, p_from_date DATE)
RETURNS TABLE (c_members INT, c_rentals INT, c_revenue NUMERIC) AS $$
BEGIN
    RETURN QUERY
    SELECT COUNT(DISTINCT m.member_id)::INT,
           COUNT(r.rental_id)::INT,
           COALESCE(SUM(r.fee), 0)
    FROM members m
    LEFT JOIN rentals r ON r.member_id = m.member_id
                       AND r.start_date >= p_from_date
    WHERE m.city = p_city;
END; $$
LANGUAGE plpgsql;

SELECT * FROM city_report('Almaty');                        -- 3 участника
SELECT * FROM city_report('Almaty', DATE '2025-01-01');     -- 3 участника

-- Вопрос: условие по дате в ON или в WHERE? Разница для Almaty?
-- Для сравнения версия с условием в WHERE (временная функция):
CREATE OR REPLACE FUNCTION city_report_where(p_city VARCHAR, p_from_date DATE)
RETURNS TABLE (c_members INT, c_rentals INT, c_revenue NUMERIC) AS $$
BEGIN
    RETURN QUERY
    SELECT COUNT(DISTINCT m.member_id)::INT,
           COUNT(r.rental_id)::INT,
           COALESCE(SUM(r.fee), 0)
    FROM members m
    LEFT JOIN rentals r ON r.member_id = m.member_id
    WHERE m.city = p_city AND r.start_date >= p_from_date;
END; $$
LANGUAGE plpgsql;

SELECT * FROM city_report_where('Almaty', DATE '2025-01-01');   -- 2 участника
DROP FUNCTION city_report_where(VARCHAR, DATE);
-- Ответ: условие должно быть в ON. В WHERE строки без аренды (r.* = NULL) отбрасываются,
--   LEFT JOIN превращается в обычный INNER JOIN, и Elena (участник 6, без аренд) пропадает:
--   в Almaty получаем 2 участника вместо 3.