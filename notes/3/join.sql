-- ===============================================================================
	
--  JOIN — СОЕДИНЕНИЕ ТАБЛИЦ В SQL
-- ===============================================================================
-- СОДЕРЖАНИЕ
--   1. Что такое JOIN и зачем он нужен
--   2. Ключи, краткие имена таблиц и условие ON
--   3. CROSS JOIN — декартово произведение
--   4. INNER JOIN — внутреннее соединение
--   5. Соединение нескольких таблиц
--   6. NATURAL JOIN — естественное соединение
--   7. LEFT JOIN — левое внешнее соединение
--   8. RIGHT JOIN — правое внешнее соединение
--   9. FULL JOIN — полное внешнее соединение
--  10. Антисоединение: LEFT JOIN ... IS NULL и NOT EXISTS
--  11. Самосоединение (SELF JOIN)
--  12. Соединение по неравенству
--  13. Диапазонное соединение (RANGE JOIN)
--  14. Условия ON и WHERE при внешнем соединении
--  15. JOIN с агрегатами и подзапросами
--  16. Типичные ошибки при использовании JOIN
--  17. Итоговая таблица видов JOIN
--  18. Комплексные задачи для самостоятельной работы
--
-- ===============================================================================
-- 3. CROSS JOIN — ДЕКАРТОВО ПРОИЗВЕДЕНИЕ
-- ===============================================================================
-- CROSS JOIN соединяет каждую строку первой таблицы с каждой строкой
-- второй таблицы.

-- Если в первой таблице N строк, а во второй M строк, результат содержит
-- N * M строк.
-- ===============================================================================

WITH
	t1 (id, num) AS (
		VALUES (1, 'one'),
		       (2, 'two'),
		       (3, 'tree'),
		       (4, 'four'),
		       (5, 'five')
		),
    t2 (id2, num2) AS (
        VALUES (4, 'four'),
               (5, 'five'),
               (6, 'six'),
               (7, 'seven'),
               (8, 'eight')
        )
SELECT *
FROM t1, t2;

-- Но явный CROSS JOIN лучше показывает намерение автора запроса.
--
-- Когда применяется:
--   * построение всех возможных комбинаций;
--   * создание тестовых наборов;
--   * сочетание размеров и цветов товаров;
--   * построение календаря и списка категорий.


WITH colors(id, color_name) AS (
	VALUES (2, 'Red'),
	        (3, 'Blue'),
	        (4, 'Yellow'),
	        (5, 'Green'),
	        (77, 'Pink'),
	        (88, 'Black')),
     things(id, thing_name) AS (
     VALUES (2, 'Wine'),
            (3, 'Sea'),
            (4, 'Sun'),
            (4, 'Lemon'),
            (5, 'Grass'),
            (5, 'Tree'),
            (66, 'Ball'),
            (11, 'Rabbit'))
SELECT *
FROM colors c
	     FULL JOIN things t ON c.id = t.id;



-- ПРАКТИЧЕСКАЯ ЗАДАЧА 3.1
-- Есть набор курсов и набор аудиторий. Получить все возможные пары
-- «курс — аудитория».

WITH
courses(course_id, course_name) AS (
    VALUES
        (1, 'SQL'),
        (2, 'Python'),
        (3, 'Java')
),
rooms(room_id, room_name) AS (
    VALUES
        (101, 'Аудитория 101'),
        (205, 'Аудитория 205')
)
SELECT
    c.course_name,
    r.room_name
FROM courses c
CROSS JOIN rooms r
ORDER BY c.course_id, r.room_id;

SELECT *
FROM subject s1, subject s2
ORDER BY s1.subj_id, s2.subj_id;
-- ===============================================================================
-- 1. ЧТО ТАКОЕ JOIN
-- ===============================================================================
--
-- JOIN — операция SQL, которая объединяет строки двух или более таблиц
-- на основании условия сопоставления.
--
-- Например, в таблице STUDENT хранится код университета (UNIV_ID), но не
-- хранится его название. Название находится в таблице UNIVERSITY.
--
-- Чтобы получить фамилию студента и название его университета, необходимо
-- соединить эти таблицы:

SELECT
    s.STUDENT_ID,
    s.SURNAME,
    s.NAME,
    u.UNIV_NAME
FROM STUDENT AS s
JOIN UNIVERSITY AS u
    ON u.UNIV_ID = s.UNIV_ID;

-- Важно:
--   * JOIN не изменяет исходные таблицы.
--   * JOIN формирует результирующий набор строк.
--   * В результате могут повторяться значения столбцов.
--   * Одна строка левой таблицы может соединиться с несколькими строками
--     правой таблицы.
--   * Если условие соединения не указано, можно случайно получить
--     декартово произведение.

-- Общий синтаксис:
--
-- SELECT список_столбцов
-- FROM таблица_1 [AS] псевдоним_1
-- [INNER | LEFT | RIGHT | FULL | CROSS] JOIN
--      таблица_2 [AS] псевдоним_2
-- ON условие_соединения
-- [WHERE условие_фильтрации]
-- [GROUP BY ...]
-- [HAVING ...]
-- [ORDER BY ...];
--
-- Для INNER, LEFT, RIGHT и FULL обычно указывается ON.
-- Для CROSS JOIN условие ON не требуется.

-- ===============================================================================
-- 2. ПСЕВДОНИМЫ И УСЛОВИЕ ON
-- ===============================================================================

--Псевдонимы сокращают запись и делают запросы понятнее.


-- ===============================================================================
-- 4. INNER JOIN — ВНУТРЕННЕЕ СОЕДИНЕНИЕ
-- ===============================================================================
--
-- INNER JOIN возвращает только те комбинации строк, для которых условие
-- соединения истинно.
--Ключевое слово INNER можно опустить:


-- вывести студентов вместе с названиями их университетов.

SELECT
    s.STUDENT_ID,
    s.SURNAME,
    s.NAME,
    u.UNIV_NAME
FROM STUDENT s
INNER JOIN UNIVERSITY u
    ON u.UNIV_ID = s.UNIV_ID
ORDER BY u.UNIV_NAME, s.SURNAME, s.NAME;

-- Если у студента нет соответствующей строки в UNIVERSITY, такой студент
-- не попадёт в результат INNER JOIN.
-- Если у университета нет студентов, такой университет также не попадёт
-- в результат.

--ЭКВИ-СОЕДИНЕНИЕ

-- Если условие соединения использует равенство: ON t1.id = t2.id
-- такое соединение называют экви-соединением (equi join).

--Большинство типичных соединений таблиц по первичным и внешним ключам
--являются экви-соединениями.


--Вывести фамилии студентов, получивших неудовлетворительную оценку
--(оценка равна 2), и название предмета.

SELECT --4828
    s.SURNAME,
    sb.SUBJ_NAME,
    em.MARK,
    em.EXAM_DATE
	FROM STUDENT s
		JOIN EXAM_MARKS em ON em.STUDENT_ID = s.STUDENT_ID
		JOIN SUBJECT sb    ON sb.SUBJ_ID = em.SUBJ_ID
	WHERE em.MARK = 2
	ORDER BY s.SURNAME, sb.SUBJ_NAME;



SELECT --4828
    s.SURNAME,
    sb.SUBJ_NAME,
    em.MARK,
    em.EXAM_DATE
FROM STUDENT s
JOIN EXAM_MARKS em
    ON em.STUDENT_ID = s.STUDENT_ID
JOIN SUBJECT sb
    ON sb.SUBJ_ID = em.SUBJ_ID AND em.MARK = 2
ORDER BY s.SURNAME, sb.SUBJ_NAME;

-- ===============================================================================
-- 5. СОЕДИНЕНИЕ НЕСКОЛЬКИХ ТАБЛИЦ
-- ===============================================================================

--В одном запросе можно использовать несколько JOIN.

Пример: список экзаменационных оценок с ФИО студента и названием предмета.

SELECT
    s.STUDENT_ID,
    s.SURNAME,
    s.NAME,
    sb.SUBJ_NAME,
    em.MARK,
    em.EXAM_DATE
FROM STUDENT s
JOIN EXAM_MARKS em
    ON em.STUDENT_ID = s.STUDENT_ID
JOIN SUBJECT sb
    ON sb.SUBJ_ID = em.SUBJ_ID
ORDER BY s.SURNAME, sb.SUBJ_NAME, em.EXAM_DATE;



SELECT
    s.SURNAME,
    s.NAME,
    u.UNIV_NAME,
    sb.SUBJ_NAME,
    em.MARK,
    em.EXAM_DATE
FROM EXAM_MARKS em
JOIN STUDENT s
    ON s.STUDENT_ID = em.STUDENT_ID
JOIN UNIVERSITY u
    ON u.UNIV_ID = s.UNIV_ID
JOIN SUBJECT sb
    ON sb.SUBJ_ID = em.SUBJ_ID
ORDER BY u.UNIV_NAME, s.SURNAME, em.EXAM_DATE;

-- ===============================================================================
-- 6. NATURAL JOIN — ЕСТЕСТВЕННОЕ СОЕДИНЕНИЕ
-- ===============================================================================

-- NATURAL JOIN автоматически соединяет таблицы по всем столбцам,
-- имеющим одинаковые имена.

-- Например, STUDENT и EXAM_MARKS имеют общий столбец STUDENT_ID:

SELECT
    SURNAME,
    MARK,
    SUBJ_ID
FROM STUDENT
NATURAL JOIN EXAM_MARKS;


-- ВАЖНО:
--   * NATURAL JOIN не требует ON.
--   * Если общих по имени столбцов несколько, соединение выполняется
--     по всем таким столбцам одновременно.
--   * Если имена столбцов изменятся или в таблицах появится новый общий
--     столбец, смысл запроса может неожиданно измениться.
--   * В реальных проектах обычно безопаснее явно писать JOIN ... ON.

SELECT
    SURNAME,
    NAME,
    MARK
FROM STUDENT
NATURAL JOIN EXAM_MARKS
ORDER BY SURNAME, NAME;

-- ===============================================================================
-- 7. LEFT JOIN — ЛЕВОЕ ВНЕШНЕЕ СОЕДИНЕНИЕ
-- ===============================================================================
--
-- LEFT JOIN возвращает:
--   1. Все строки левой таблицы.
--   2. Совпадающие строки правой таблицы.
--   3. Если соответствия справа нет, столбцы правой таблицы заполняются NULL.


SELECT
    u.UNIV_ID,
    u.UNIV_NAME,
    s.STUDENT_ID,
    s.SURNAME,
    s.NAME
FROM UNIVERSITY u
LEFT JOIN STUDENT s
    ON s.UNIV_ID = u.UNIV_ID
ORDER BY u.UNIV_ID, s.SURNAME;

-- Университеты, в которых нет студентов, всё равно останутся в результате.
-- Для них поля STUDENT_ID, SURNAME и NAME будут равны NULL.
--
-- Пример: вывести все университеты, включая те, где пока нет студентов,
-- и посчитать количество студентов.

SELECT
    u.UNIV_ID,
    u.UNIV_NAME,
    COUNT(s.STUDENT_ID) AS STUDENT_COUNT
FROM UNIVERSITY u
LEFT JOIN STUDENT s
    ON s.UNIV_ID = u.UNIV_ID
GROUP BY u.UNIV_ID, u.UNIV_NAME
ORDER BY u.UNIV_ID;

--Почему COUNT(s.STUDENT_ID), а не COUNT(*)?

-- При LEFT JOIN университет без студентов всё равно создаёт одну строку
-- результата, в которой поля STUDENT равны NULL.
-- COUNT(*) посчитает эту строку как 1.
-- COUNT(s.STUDENT_ID) не считает NULL и вернёт 0.

-- Вывести все университеты и количество студентов в каждом из них.
-- Университеты без студентов также должны присутствовать в результате.

SELECT
    u.UNIV_ID,
    u.UNIV_NAME,
    COUNT(s.STUDENT_ID) AS STUDENT_COUNT
FROM UNIVERSITY u
LEFT JOIN STUDENT s
    ON s.UNIV_ID = u.UNIV_ID
GROUP BY u.UNIV_ID, u.UNIV_NAME
ORDER BY STUDENT_COUNT DESC, u.UNIV_ID;

--ЗАДАЧА
-- Для каждого университета вывести количество студентов и
-- количество экзаменационных оценок.
-- Включить университеты без студентов и студентов без экзаменационных оценок.

SELECT
    u.UNIV_ID,
    u.UNIV_NAME,
    COUNT(DISTINCT s.STUDENT_ID) AS STUDENT_COUNT,
    COUNT(em.EXAM_ID) AS EXAM_COUNT
FROM UNIVERSITY u
LEFT JOIN STUDENT s
    ON s.UNIV_ID = u.UNIV_ID
LEFT JOIN EXAM_MARKS em
    ON em.STUDENT_ID = s.STUDENT_ID
GROUP BY u.UNIV_ID, u.UNIV_NAME
ORDER BY u.UNIV_ID;

-- Зачем DISTINCT для студентов?
-- У одного студента может быть несколько экзаменационных записей.
-- После соединения студент повторяется по числу оценок. Без DISTINCT
-- COUNT(s.STUDENT_ID) посчитает не студентов, а строки соединения.

-- ===============================================================================
-- 8. RIGHT JOIN — ПРАВОЕ ВНЕШНЕЕ СОЕДИНЕНИЕ
-- ===============================================================================

-- RIGHT JOIN возвращает:
--   1. Все строки правой таблицы.
--   2. Совпадающие строки левой таблицы.
--   3. Если соответствия слева нет, столбцы левой таблицы заполняются NULL.


-- Вывести всех студентов, в том числе тех, для кого не нашлась
-- строка университета.

SELECT
    u.UNIV_ID,
    u.UNIV_NAME,
    s.STUDENT_ID,
    s.SURNAME
FROM UNIVERSITY u
RIGHT JOIN STUDENT s
    ON s.UNIV_ID = u.UNIV_ID
ORDER BY s.STUDENT_ID;

-- В данном примере RIGHT JOIN сохраняет все строки STUDENT, потому что
-- STUDENT находится справа.

--RIGHT JOIN можно переписать через LEFT JOIN, поменяв таблицы местами:

SELECT
    u.UNIV_ID,
    u.UNIV_NAME,
    s.STUDENT_ID,
    s.SURNAME
FROM STUDENT s
LEFT JOIN UNIVERSITY u
    ON u.UNIV_ID = s.UNIV_ID
ORDER BY s.STUDENT_ID;

-- На практике LEFT JOIN часто используют чаще, поскольку при чтении
-- запроса проще последовательно отслеживать сохраняемую таблицу.

-- ЗАДАЧА
-- Вывести все экзаменационные записи и данные студентов, если студент
-- найден. Даже если для экзаменационной записи не найден студент,
-- сама запись EXAM_MARKS должна остаться в результате.


SELECT
    em.EXAM_ID,
    em.STUDENT_ID,
    s.SURNAME,
    s.NAME,
    em.SUBJ_ID,
    em.MARK
FROM STUDENT s
RIGHT JOIN EXAM_MARKS em
    ON em.STUDENT_ID = s.STUDENT_ID
ORDER BY em.EXAM_ID;

--Эквивалентная запись с LEFT JOIN:

SELECT
    em.EXAM_ID,
    em.STUDENT_ID,
    s.SURNAME,
    s.NAME,
    em.SUBJ_ID,
    em.MARK
FROM EXAM_MARKS em
LEFT JOIN STUDENT s
    ON s.STUDENT_ID = em.STUDENT_ID
ORDER BY em.EXAM_ID;

-- ===============================================================================
-- 9. FULL JOIN — ПОЛНОЕ ВНЕШНЕЕ СОЕДИНЕНИЕ
-- ===============================================================================
--
-- FULL JOIN возвращает:
--   1. Строки, имеющие совпадения в обеих таблицах.
--   2. Строки левой таблицы без совпадений справа.
--   3. Строки правой таблицы без совпадений слева.

--Для отсутствующей стороны значения столбцов заполняются NULL.


WITH
colors(id, color_name) AS (
    VALUES
        (2, 'Red'),
        (3, 'Blue'),
        (4, 'Yellow'),
        (5, 'Green'),
        (77, 'Pink'),
        (88, 'Black')
),
things(id, thing_name) AS (
    VALUES
        (2, 'Wine'),
        (3, 'Sea'),
        (4, 'Sun'),
        (4, 'Lemon'),
        (5, 'Grass'),
        (5, 'Tree'),
        (66, 'Ball'),
        (11, 'Rabbit')
)
SELECT
    c.id AS color_id,
    c.color_name,
    t.id AS thing_id,
    t.thing_name
FROM colors c
FULL JOIN things t
    ON t.id = c.id --and c.color_name is NULL
WHERE c.color_name is NULL
ORDER BY c.id, t.id, t.thing_name;
--ORDER BY COALESCE(c.id, t.id), t.thing_name;

-- Разбор:
--   * id = 2 и id = 3 — совпадения;
--   * id = 4 — одна строка colors соединяется с двумя строками things;
--   * id = 5 — одна строка colors соединяется с двумя строками things;
--   * id = 77 и id = 88 — строки только из colors;
--   * id = 66 и id = 11 — строки только из things.


--Если перенести AND c.color_name IS NULL в ON

-- Что сделает: По сути отменит само соединение таблиц и просто выведет все строки из colors и все строки из things по отдельности (один под другим), заполнив противоположную сторону значениями NULL.
-- Почему так произойдет:
-- 1. Условие в ON проверяется в момент попытки склеить строки.
-- 2. В таблице colors у всех строк color_name заполнен (Red, Blue и т.д.), поэтому проверка c.color_name IS NULL всегда возвращает FALSE.
-- 3. Ни одна строка из colors не сможет соединиться ни с одной строкой из things.
-- 4. Но так как это FULL JOIN, база данных обязана сохранить несовпавшие строки из обеих таблиц, дополнив недостающую половину значениями NULL.


-- ЗАДАЧА
-- Сформировать полный список университетов и студентов.
-- Необходимо сохранить:
--   * все университеты, даже если в них нет студентов;
--   * всех студентов, даже если для них не найден университет.


SELECT
    u.UNIV_ID,
    u.UNIV_NAME,
    s.STUDENT_ID,
    s.SURNAME,
    s.NAME
FROM UNIVERSITY u
FULL JOIN STUDENT s
    ON s.UNIV_ID = u.UNIV_ID AND s.surname is NULL
--ORDER BY COALESCE(u.UNIV_ID, s.UNIV_ID), s.STUDENT_ID;

-- ===============================================================================
-- 10. АНТИСОЕДИНЕНИЕ (ANTI JOIN)
-- ===============================================================================
--
-- Антисоединение — приём, позволяющий найти строки одной таблицы,
-- для которых не существует соответствующих строк в другой таблице.
--
-- В SQL для этого часто используют:
--   1. LEFT JOIN ... WHERE right_table.key IS NULL
--   2. NOT EXISTS


--Пример: найти университеты, в которых нет студентов.
EXPLAIN ANALYZE
SELECT
    u.UNIV_ID,
    u.UNIV_NAME
FROM UNIVERSITY u
LEFT JOIN STUDENT s
    ON s.UNIV_ID = u.UNIV_ID
WHERE s.STUDENT_ID IS NULL
ORDER BY u.UNIV_ID;

-- Как это работает:
--   1. LEFT JOIN сохраняет все университеты.
--   2. Если студент не найден, s.STUDENT_ID становится NULL.
--   3. WHERE оставляет только строки без соответствия.


--Вариант 2. NOT EXISTS
EXPLAIN ANALYZE
SELECT
    u.UNIV_ID,
    u.UNIV_NAME
FROM UNIVERSITY u
WHERE NOT EXISTS (
    SELECT 1
    FROM STUDENT s
    WHERE s.UNIV_ID = u.UNIV_ID
)
ORDER BY u.UNIV_ID;

-- Оба варианта выражают одну идею: найти университеты, для которых
-- не существует студентов.

--Найти студентов, которые ещё не сдавали ни одного экзамена.

--РЕШЕНИЕ ЧЕРЕЗ LEFT JOIN:

SELECT
    s.STUDENT_ID,
    s.SURNAME,
    s.NAME
FROM STUDENT s
LEFT JOIN EXAM_MARKS em
    ON em.STUDENT_ID = s.STUDENT_ID
WHERE em.EXAM_ID IS NULL
ORDER BY s.STUDENT_ID;

--РЕШЕНИЕ ЧЕРЕЗ NOT EXISTS:

SELECT
    s.STUDENT_ID,
    s.SURNAME,
    s.NAME
FROM STUDENT s
WHERE NOT EXISTS (
    SELECT 1
    FROM EXAM_MARKS em
    WHERE em.STUDENT_ID = s.STUDENT_ID
)
ORDER BY s.STUDENT_ID;

--Найти предметы, по которым ещё не было ни одного экзамена.

SELECT
    sb.SUBJ_ID,
    sb.SUBJ_NAME
FROM SUBJECT sb
LEFT JOIN EXAM_MARKS em
    ON em.SUBJ_ID = sb.SUBJ_ID
WHERE em.EXAM_ID IS NULL
ORDER BY sb.SUBJ_ID;

-- ===============================================================================
-- 11. САМОСОЕДИНЕНИЕ (SELF JOIN)
-- ===============================================================================
--
-- SELF JOIN — соединение таблицы самой с собой.

-- Это не отдельный оператор SQL. Это обычный JOIN, в котором одна таблица
-- используется дважды под разными псевдонимами.


WITH employees(employee_id, employee_name, manager_id) AS (
    VALUES
        (1, 'Иванов', NULL),
        (2, 'Петров', 1),
        (3, 'Сидоров', 1),
        (4, 'Смирнова', 2)
)
SELECT
    e.employee_name AS employee,
    m.employee_name AS manager
FROM employees e
LEFT JOIN employees m
    ON m.employee_id = e.manager_id
ORDER BY e.employee_id;

-- Здесь:
--   e — сотрудник;
--   m — руководитель сотрудника.

--LEFT JOIN нужен, чтобы в результате остался и сотрудник без руководителя.

-- ЗАДАЧА
-- Найти пары студентов одного университета. Не выводить пару студента
-- с самим собой. Каждую пару вывести только один раз.

--РЕШЕНИЕ:

SELECT
    s1.UNIV_ID,
    s1.STUDENT_ID AS STUDENT_1_ID,
    s1.SURNAME AS STUDENT_1,
    s2.STUDENT_ID AS STUDENT_2_ID,
    s2.SURNAME AS STUDENT_2
FROM STUDENT s1
JOIN STUDENT s2
    ON s2.UNIV_ID = s1.UNIV_ID
   AND s1.STUDENT_ID < s2.STUDENT_ID
ORDER BY s1.UNIV_ID, s1.STUDENT_ID, s2.STUDENT_ID;

-- Почему используется s1.STUDENT_ID < s2.STUDENT_ID?
--   * Исключает соединение строки с самой собой.
--   * Не позволяет получить обе перестановки одной пары:
--     (Иванов, Петров) и (Петров, Иванов).
--   * Оставляет одну комбинацию для каждой пары.

-- ==========================================================
-- 1. NOT EXISTS (Эталонный и самый безопасный Anti Join)
-- Результат: 77 (Pink), 88 (Black)
-- ==========================================================
EXPLAIN ANALYZE
WITH
colors(id, color_name) AS (
    VALUES
        (2, 'Red'),
        (3, 'Blue'),
        (4, 'Yellow'),
        (5, 'Green'),
        (77, 'Pink'),
        (88, 'Black')
),
things(id, thing_name) AS (
    VALUES
        (2, 'Wine'),
        (3, 'Sea'),
        (4, 'Sun'),
        (5, 'Grass'),
        (66, 'Ball'),
        (NULL, 'Ghost') -- NULL не мешает работе NOT EXISTS
)
SELECT
    c.id,
    c.color_name
FROM colors c
WHERE NOT EXISTS (
    SELECT 1
    FROM things t
    WHERE t.id = c.id
);


-- ==========================================================
-- 2. LEFT JOIN + IS NULL (Тоже безопасный Anti Join)
-- Результат: 77 (Pink), 88 (Black)
-- ==========================================================
EXPLAIN ANALYZE
WITH
colors(id, color_name) AS (
    VALUES
        (2, 'Red'),
        (3, 'Blue'),
        (4, 'Yellow'),
        (5, 'Green'),
        (77, 'Pink'),
        (88, 'Black')
),
things(id, thing_name) AS (
    VALUES
        (2, 'Wine'),
        (3, 'Sea'),
        (4, 'Sun'),
        (5, 'Grass'),
        (66, 'Ball'),
        (NULL, 'Ghost') -- NULL не мешает работе LEFT JOIN
)
SELECT
    c.id,
    c.color_name
FROM colors c
LEFT JOIN things t
    ON t.id = c.id
WHERE t.id IS NULL;


-- ==========================================================
-- 3. NOT IN (ОПАСНЫЙ способ — ловушка с NULL!)
-- Результат: 0 строк (пустая таблица из-за строки NULL, 'Ghost')
-- ==========================================================
EXPLAIN ANALYZE
WITH
colors(id, color_name) AS (
    VALUES
        (2, 'Red'),
        (3, 'Blue'),
        (4, 'Yellow'),
        (5, 'Green'),
        (77, 'Pink'),
        (88, 'Black')
),
things(id, thing_name) AS (
    VALUES
        (2, 'Wine'),
        (3, 'Sea'),
        (4, 'Sun'),
        (5, 'Grass'),
        (66, 'Ball'),
        (NULL, 'Ghost') -- Именно этот NULL сломает NOT IN!
)
SELECT
    c.id,
    c.color_name
FROM colors c
WHERE c.id NOT IN (
    SELECT t.id
    FROM things t
);




-- ===============================================================================
-- 12. СОЕДИНЕНИЕ ПО НЕРАВЕНСТВУ
-- ===============================================================================

-- В условии JOIN не обязательно использовать равенство.
-- Можно применять <, >, <=, >=, <> и составные условия.

WITH numbers(id, value) AS (
    VALUES
        (1, 10),
        (2, 20),
        (3, 30)
)
SELECT
    a.id AS id_1,
    a.value AS value_1,
    b.id AS id_2,
    b.value AS value_2
FROM numbers a
JOIN numbers b
    ON a.value < b.value
ORDER BY a.id, b.id;

-- Результат содержит пары, где значение первой строки меньше значения
-- второй строки.

-- Применение:
--   * сравнение строк внутри одной группы;
--   * поиск предшественников и последователей;
--   * ранжирование без оконных функций;
--   * поиск пар, удовлетворяющих условию сравнения.

--ЗАДАЧА
-- Для каждого студента вывести студентов того же университета,
-- чья стипендия больше. Самого себя не включать.


SELECT
    s1.UNIV_ID,
    s1.STUDENT_ID,
    s1.SURNAME,
    s1.STIPEND,
    s2.STUDENT_ID AS RICHER_STUDENT_ID,
    s2.SURNAME AS RICHER_STUDENT_SURNAME,
    s2.STIPEND AS RICHER_STIPEND
FROM STUDENT s1
JOIN STUDENT s2
    ON s2.UNIV_ID = s1.UNIV_ID
   AND s2.STIPEND > s1.STIPEND
ORDER BY s1.UNIV_ID, s1.STUDENT_ID, s2.STIPEND DESC;

-- ===============================================================================
-- 13. ДИАПАЗОННОЕ СОЕДИНЕНИЕ (RANGE JOIN)
-- ===============================================================================
--
-- Диапазонное соединение сопоставляет строки, если значение попадает
-- в заданный диапазон. Часто используется BETWEEN.
--
-- Пример: отнести товары к ценовым категориям.

WITH
products(product_id, product_name, price) AS (
    VALUES
        (1, 'Телефон', 800),
        (2, 'Ноутбук', 1200),
        (3, 'Планшет', 600),
        (4, 'Часы', 150),
        (5, 'Монитор', 300)
),
discounts(description, price_min, price_max, discount_percent) AS (
    VALUES
        ('Недорогие товары', 0, 500, 5),
        ('Средний сегмент', 501, 1000, 10),
        ('Дорогие товары', 1001, 5000, 15)
)
SELECT
    p.product_name,
    p.price,
    d.description,
    d.discount_percent
FROM products p
JOIN discounts d
    ON p.price BETWEEN d.price_min AND d.price_max
ORDER BY p.price;

-- BETWEEN включает обе границы:
--   value BETWEEN min_value AND max_value
-- эквивалентно:
--   value >= min_value AND value <= max_value.

-- ПРАКТИЧЕСКАЯ ЗАДАЧА
-- Для каждой оценки студента определить категорию:
--   * 2 — неудовлетворительно;
--   * 3 — удовлетворительно;
--   * 4 — хорошо;
--   * 5 — отлично.

--Использовать соединение с таблицей диапазонов, а не CASE.

--РЕШЕНИЕ:

WITH mark_levels(mark_min, mark_max, mark_description) AS (
    VALUES
        (2, 2, 'Неудовлетворительно'),
        (3, 3, 'Удовлетворительно'),
        (4, 4, 'Хорошо'),
        (5, 5, 'Отлично')
)
SELECT
    em.EXAM_ID,
    em.STUDENT_ID,
    em.MARK,
    ml.mark_description
FROM EXAM_MARKS em
JOIN mark_levels ml
    ON em.MARK BETWEEN ml.mark_min AND ml.mark_max
ORDER BY em.EXAM_ID;

--Пример диапазона для дат:

WITH
time_ranges(user_id, start_time, end_time) AS (
    VALUES
        ('u1', TIMESTAMP '2024-06-01 08:00:00',
               TIMESTAMP '2024-06-01 12:00:00'),
        ('u1', TIMESTAMP '2024-06-01 14:00:00',
               TIMESTAMP '2024-06-01 18:00:00')
),
events(user_id, event_time, description) AS (
    VALUES
        ('u1', TIMESTAMP '2024-06-01 10:00:00', 'Вход в систему'),
        ('u1', TIMESTAMP '2024-06-01 13:00:00', 'Открытие файла'),
        ('u1', TIMESTAMP '2024-06-01 15:00:00', 'Отправка письма')
)
SELECT
    e.user_id,
    e.event_time,
    e.description,
    r.start_time,
    r.end_time
FROM events e
JOIN time_ranges r
    ON r.user_id = e.user_id
   AND e.event_time BETWEEN r.start_time AND r.end_time
ORDER BY e.event_time;

-- ===============================================================================
-- 14. УСЛОВИЯ ON И WHERE ПРИ ВНЕШНЕМ СОЕДИНЕНИИ
-- ===============================================================================
--
-- Это один из самых важных нюансов JOIN.
--
-- Для INNER JOIN условие можно часто перенести из ON в WHERE без изменения
-- результата (если речь идёт об обычной фильтрации строк).
--
-- Для LEFT JOIN перенос условия из ON в WHERE может изменить результат.
--
-- Рассмотрим пример.
--
-- Вариант А: условие по оценке находится в ON.

SELECT --7008
    s.STUDENT_ID,
    s.SURNAME,
    em.SUBJ_ID,
    em.MARK
FROM STUDENT s
LEFT JOIN EXAM_MARKS em
    ON em.STUDENT_ID = s.STUDENT_ID
   AND em.MARK = 5
ORDER BY s.STUDENT_ID;

select student_id --4552
from exam_marks
GROUP BY student_id
HAVING count(mark) = 1 and SUM(case when mark is NULL then  1 else 0 end) = 1;


-- Результат:
--   * все студенты сохраняются;
--   * справа присоединяются только оценки, равные 5;
--   * если пятёрки нет, MARK будет NULL.

--Вариант Б: условие находится в WHERE.

SELECT --4 724
    s.STUDENT_ID,
    s.SURNAME,
    em.MARK
FROM STUDENT s
LEFT JOIN EXAM_MARKS em
    ON em.STUDENT_ID = s.STUDENT_ID
WHERE em.MARK = 5
ORDER BY s.STUDENT_ID;

-- Результат:
--   * строки без оценки получают em.MARK = NULL;
--   * условие WHERE em.MARK = 5 для NULL не истинно;
--   * такие студенты исключаются;
--   * по смыслу результат становится похож на INNER JOIN для этого условия.

-- Правило:
--   ON определяет, какие строки считаются совпавшими при соединении.
--   WHERE фильтрует уже сформированный результат соединения.

-- ЗАДАЧА
-- Вывести всех студентов и только их оценки 2.
-- Студенты, у которых нет двоек, тоже должны присутствовать в результате.


SELECT
    s.STUDENT_ID,
    s.SURNAME,
    em.MARK,
    em.EXAM_DATE
FROM STUDENT s
LEFT JOIN EXAM_MARKS em
    ON em.STUDENT_ID = s.STUDENT_ID
   AND em.MARK = 2
ORDER BY s.STUDENT_ID, em.EXAM_DATE;

-- ===============================================================================
-- 15. JOIN С АГРЕГАТАМИ И ПОДЗАПРОСАМИ
-- ===============================================================================

-- JOIN можно использовать для присоединения заранее рассчитанных
-- агрегированных данных.

-- Пример: вывести студентов, чья стипендия выше средней стипендии
-- на их курсе в их университете.
--
-- Сначала вычислим среднюю стипендию по каждому сочетанию UNIV_ID и KURS,
-- затем присоединим результат к студентам.

SELECT
    s.STUDENT_ID,
    s.SURNAME,
    s.NAME,
    s.UNIV_ID,
    s.KURS,
    s.STIPEND,
    avg_data.AVG_STIPEND
FROM STUDENT s
JOIN (
    SELECT
        UNIV_ID,
        KURS,
        AVG(STIPEND) AS AVG_STIPEND
    FROM STUDENT
    WHERE STIPEND IS NOT NULL
    GROUP BY UNIV_ID, KURS
) avg_data
    ON avg_data.UNIV_ID = s.UNIV_ID
   AND avg_data.KURS = s.KURS
WHERE s.STIPEND > avg_data.AVG_STIPEND
ORDER BY s.UNIV_ID, s.KURS, s.STIPEND DESC;

-- Здесь JOIN соединяет:
--   * исходные строки студентов;
--   * агрегированный результат, где одна строка соответствует
--     университету и курсу.
--
-- Пример: статистика по университетам.

SELECT
    u.UNIV_ID,
    u.UNIV_NAME,
    COUNT(DISTINCT s.STUDENT_ID) AS STUDENT_COUNT,
    COUNT(em.EXAM_ID) AS EXAM_COUNT,
    ROUND(AVG(em.MARK), 2) AS AVG_MARK
FROM UNIVERSITY u
LEFT JOIN STUDENT s
    ON s.UNIV_ID = u.UNIV_ID
LEFT JOIN EXAM_MARKS em
    ON em.STUDENT_ID = s.STUDENT_ID
GROUP BY u.UNIV_ID, u.UNIV_NAME
ORDER BY AVG_MARK DESC NULLS LAST;

-- Обратите внимание на COUNT(DISTINCT s.STUDENT_ID): один студент может
-- иметь много оценок, поэтому после соединения он повторяется.

-- ЗАДАЧА
-- Для каждого университета вывести:
--   * код и название;
--   * общее количество студентов;
--   * количество студентов, у которых есть хотя бы одна оценка 2;
--   * процент студентов, у которых нет оценок 2.


WITH univ_stats AS (
    SELECT
        u.UNIV_ID,
        u.UNIV_NAME,
        COUNT(DISTINCT s.STUDENT_ID) AS TOTAL_STUDENTS,
        COUNT(DISTINCT CASE
            WHEN em.MARK <= 2 THEN em.STUDENT_ID
        END) AS POOR_STUDENTS
    FROM UNIVERSITY u
    LEFT JOIN STUDENT s
        ON s.UNIV_ID = u.UNIV_ID
    LEFT JOIN EXAM_MARKS em
        ON em.STUDENT_ID = s.STUDENT_ID
    GROUP BY u.UNIV_ID, u.UNIV_NAME
)
SELECT
    UNIV_ID,
    UNIV_NAME,
    TOTAL_STUDENTS,
    POOR_STUDENTS,
    ROUND(
        (TOTAL_STUDENTS - POOR_STUDENTS) * 100.0
        / NULLIF(TOTAL_STUDENTS, 0),
        2
    ) AS SUCCESS_PERCENT
FROM univ_stats
ORDER BY SUCCESS_PERCENT DESC NULLS LAST;

-- Почему используется COUNT(DISTINCT CASE WHEN ...)?
--
-- Если студент получил несколько двоек, его нужно посчитать как одного
-- студента, а не несколько раз.

-- ===============================================================================
-- 16. ТИПИЧНЫЕ ОШИБКИ ПРИ ИСПОЛЬЗОВАНИИ JOIN
-- ===============================================================================
--
-- ОШИБКА 1. Не указано условие соединения.
--
-- SELECT *
-- FROM STUDENT s
-- JOIN UNIVERSITY u ON TRUE;
--
-- Это фактически декартово произведение: каждый студент соединяется
-- с каждым университетом. Если это не было целью, необходимо добавить
-- условие связи:
--
-- ON s.UNIV_ID = u.UNIV_ID
--
-- ОШИБКА 2. Соединение по неправильным столбцам.
--
-- Неправильно:
-- ON s.STUDENT_ID = em.SUBJ_ID
--
-- Правильно:
-- ON s.STUDENT_ID = em.STUDENT_ID
--
-- Перед написанием JOIN определите, какие ключи связывают таблицы.
--
-- ОШИБКА 3. Ожидание одной строки на студента после соединения с оценками.
--
-- У одного студента может быть несколько экзаменационных записей.
-- Поэтому соединение STUDENT и EXAM_MARKS создаёт несколько строк
-- на одного студента — по одной на каждую оценку.
--
-- ОШИБКА 4. Использование COUNT(*) вместо COUNT(ключ правой таблицы)
-- при LEFT JOIN.
--
-- Если справа нет соответствующей записи, LEFT JOIN всё равно создаёт
-- строку с NULL в столбцах правой таблицы.
-- COUNT(*) посчитает эту строку, а COUNT(right_table.primary_key) — нет.
--
-- ОШИБКА 5. Потеря строк при фильтрации в WHERE после LEFT JOIN.
--
-- Условие по правой таблице, которое должно ограничивать только
-- присоединяемые строки, часто нужно поместить в ON.
--
-- ОШИБКА 6. NATURAL JOIN без проверки общих имён столбцов.
--
-- Автоматическое соединение может использовать больше столбцов,
-- чем предполагал автор запроса. Для надёжности используйте ON.
--
-- ОШИБКА 7. Дубли при соединении «один ко многим».
--
-- Если одной строке первой таблицы соответствует несколько строк второй,
-- первая строка повторится. Это нормальное поведение JOIN, а не ошибка
-- СУБД. При подсчётах учитывайте кардинальность связи.
--
-- ===============================================================================
-- 17. ИТОГОВАЯ ТАБЛИЦА ВИДОВ JOIN
-- ===============================================================================
--
-- Тип JOIN       Что возвращает
-- -------------  -----------------------------------------------------------
-- INNER JOIN     Только строки, для которых найдено совпадение с обеих сторон.
-- LEFT JOIN      Все строки слева и совпадения справа; иначе справа NULL.
-- RIGHT JOIN     Все строки справа и совпадения слева; иначе слева NULL.
-- FULL JOIN      Все строки обеих таблиц; отсутствующая сторона заполняется NULL.
-- CROSS JOIN     Все возможные комбинации строк двух таблиц.
-- NATURAL JOIN   Соединение по всем столбцам с одинаковыми именами.
-- SELF JOIN      Обычный JOIN таблицы самой с собой под разными псевдонимами.
-- ANTI JOIN      Приём поиска строк без соответствия: LEFT JOIN ... IS NULL
--                или NOT EXISTS.
-- RANGE JOIN     Соединение по диапазону, например BETWEEN.
-- NON-EQUI JOIN  Соединение по условию неравенства: <, >, <=, >= и т.д.
--
-- Важно:
--   * NATURAL JOIN — синтаксическая форма соединения, а не отдельный
--     алгоритм соединения.
--   * SELF JOIN — способ использовать одну таблицу дважды.
--   * ANTI JOIN и RANGE JOIN — распространённые названия приёмов,
--     а не отдельные ключевые слова PostgreSQL.
--   * INNER, LEFT, RIGHT, FULL и CROSS — основные варианты JOIN.
--
-- ===============================================================================
-- 18. КОМПЛЕКСНЫЕ ЗАДАЧИ ДЛЯ САМОСТОЯТЕЛЬНОЙ РАБОТЫ
-- ===============================================================================
--
-- ЗАДАЧА 18.1. INNER JOIN
-- Вывести фамилии и имена студентов, название университета и рейтинг
-- университета. Включить только студентов, у которых есть университет.
--
-- ЗАДАЧА 18.2. LEFT JOIN
-- Вывести все университеты и количество студентов в каждом университете.
-- Вузы без студентов должны присутствовать с количеством 0.
--
-- ЗАДАЧА 18.3. RIGHT JOIN
-- Вывести все экзаменационные записи и фамилии студентов. Сохранить
-- экзаменационные записи, даже если студент не найден.
--
-- ЗАДАЧА 18.4. FULL JOIN
-- Сформировать полный список соответствий между университетами и студентами:
-- сохранить и университеты без студентов, и студентов без университета.
--
-- ЗАДАЧА 18.5. CROSS JOIN
-- Сформировать все комбинации предметов и семестров от 1 до 8.
-- Вывести SUBJ_ID, SUBJ_NAME и номер семестра.
--
-- ЗАДАЧА 18.6. ANTI JOIN
-- Найти студентов, которые не сдавали экзамены.
--
-- ЗАДАЧА 18.7. SELF JOIN
-- Найти все пары студентов одного университета, у которых одинаковая
-- стипендия. Каждую пару вывести один раз, не соединять студента с самим
-- собой.
--
-- ЗАДАЧА 18.8. NON-EQUI JOIN
-- Для каждого студента вывести студентов того же университета,
-- чья стипендия выше.
--
-- ЗАДАЧА 18.9. RANGE JOIN
-- Создать диапазоны стипендий:
--   0–4999       — низкая;
--   5000–9999    — средняя;
--   10000–999999 — высокая.
-- Отнести каждого студента к диапазону.
--
-- ЗАДАЧА 18.10. НЕСКОЛЬКО JOIN
-- Вывести для каждой оценки фамилию студента, название университета,
-- название предмета, оценку и дату экзамена.
--
-- ЗАДАЧА 18.11. LEFT JOIN + GROUP BY
-- Для каждого университета вывести количество студентов и среднюю
-- оценку. Вузы без студентов также должны присутствовать.
--
-- ЗАДАЧА 18.12. АНТИ-СОЕДИНЕНИЕ
-- Найти университеты, в которых нет ни одного студента, получившего
-- оценку 2. Университеты без экзаменационных записей тоже должны
-- попасть в результат.
--
-- ===============================================================================
-- РЕШЕНИЯ К КОМПЛЕКСНЫМ ЗАДАЧАМ
-- ===============================================================================


/* 18.1. INNER JOIN */
SELECT
    s.SURNAME,
    s.NAME,
    u.UNIV_NAME,
    u.RATING
FROM STUDENT s
JOIN UNIVERSITY u
    ON u.UNIV_ID = s.UNIV_ID
ORDER BY u.UNIV_NAME, s.SURNAME;

/* 18.2. LEFT JOIN */
SELECT
    u.UNIV_ID,
    u.UNIV_NAME,
    COUNT(s.STUDENT_ID) AS STUDENT_COUNT
FROM UNIVERSITY u
LEFT JOIN STUDENT s
    ON s.UNIV_ID = u.UNIV_ID
GROUP BY u.UNIV_ID, u.UNIV_NAME
ORDER BY u.UNIV_ID;

/* 18.3. RIGHT JOIN */
SELECT
    em.EXAM_ID,
    em.STUDENT_ID,
    s.SURNAME,
    em.MARK
FROM STUDENT s
RIGHT JOIN EXAM_MARKS em
    ON em.STUDENT_ID = s.STUDENT_ID
ORDER BY em.EXAM_ID;

/* 18.4. FULL JOIN */
SELECT
    u.UNIV_ID,
    u.UNIV_NAME,
    s.STUDENT_ID,
    s.SURNAME
FROM UNIVERSITY u
FULL JOIN STUDENT s
    ON s.UNIV_ID = u.UNIV_ID
ORDER BY COALESCE(u.UNIV_ID, s.UNIV_ID), s.STUDENT_ID;

/* 18.5. CROSS JOIN */
SELECT
    sb.SUBJ_ID,
    sb.SUBJ_NAME,
    semesters.semester_no
FROM SUBJECT sb
CROSS JOIN generate_series(1, 8) AS semesters(semester_no)
ORDER BY sb.SUBJ_ID, semesters.semester_no;

/* 18.6. ANTI JOIN */
SELECT
    s.STUDENT_ID,
    s.SURNAME,
    s.NAME
FROM STUDENT s
LEFT JOIN EXAM_MARKS em
    ON em.STUDENT_ID = s.STUDENT_ID
WHERE em.EXAM_ID IS NULL
ORDER BY s.STUDENT_ID;

/* 18.7. SELF JOIN */
SELECT
    s1.UNIV_ID,
    s1.STUDENT_ID AS STUDENT_1_ID,
    s1.SURNAME AS STUDENT_1,
    s2.STUDENT_ID AS STUDENT_2_ID,
    s2.SURNAME AS STUDENT_2,
    s1.STIPEND
FROM STUDENT s1
JOIN STUDENT s2
    ON s2.UNIV_ID = s1.UNIV_ID
   AND s2.STIPEND = s1.STIPEND
   AND s1.STUDENT_ID < s2.STUDENT_ID
ORDER BY s1.UNIV_ID, s1.STUDENT_ID, s2.STUDENT_ID;

/* 18.8. NON-EQUI JOIN */
SELECT
    s1.STUDENT_ID,
    s1.SURNAME,
    s1.STIPEND,
    s2.STUDENT_ID AS RICHER_STUDENT_ID,
    s2.SURNAME AS RICHER_STUDENT,
    s2.STIPEND AS RICHER_STIPEND
FROM STUDENT s1
JOIN STUDENT s2
    ON s2.UNIV_ID = s1.UNIV_ID
   AND s2.STIPEND > s1.STIPEND
ORDER BY s1.UNIV_ID, s1.STUDENT_ID, s2.STIPEND DESC;

/* 18.9. RANGE JOIN */
WITH stipend_ranges(min_stipend, max_stipend, category) AS (
    VALUES
        (0, 4999, 'Низкая'),
        (5000, 9999, 'Средняя'),
        (10000, 999999999, 'Высокая')
)
SELECT
    s.STUDENT_ID,
    s.SURNAME,
    s.STIPEND,
    r.category
FROM STUDENT s
JOIN stipend_ranges r
    ON s.STIPEND BETWEEN r.min_stipend AND r.max_stipend
ORDER BY s.STIPEND;

/* 18.10. НЕСКОЛЬКО JOIN */
SELECT
    s.SURNAME,
    u.UNIV_NAME,
    sb.SUBJ_NAME,
    em.MARK,
    em.EXAM_DATE
FROM EXAM_MARKS em
JOIN STUDENT s
    ON s.STUDENT_ID = em.STUDENT_ID
JOIN UNIVERSITY u
    ON u.UNIV_ID = s.UNIV_ID
JOIN SUBJECT sb
    ON sb.SUBJ_ID = em.SUBJ_ID
ORDER BY u.UNIV_NAME, s.SURNAME, em.EXAM_DATE;

/* 18.11. LEFT JOIN + GROUP BY */
SELECT
    u.UNIV_ID,
    u.UNIV_NAME,
    COUNT(DISTINCT s.STUDENT_ID) AS STUDENT_COUNT,
    ROUND(AVG(em.MARK), 2) AS AVG_MARK
FROM UNIVERSITY u
LEFT JOIN STUDENT s
    ON s.UNIV_ID = u.UNIV_ID
LEFT JOIN EXAM_MARKS em
    ON em.STUDENT_ID = s.STUDENT_ID
GROUP BY u.UNIV_ID, u.UNIV_NAME
ORDER BY AVG_MARK DESC NULLS LAST, u.UNIV_ID;

/* 18.12. ANTI JOIN: университеты без студентов с оценкой 2 */
SELECT
    u.UNIV_ID,
    u.UNIV_NAME
FROM UNIVERSITY u
WHERE NOT EXISTS (
    SELECT 1
    FROM STUDENT s
    JOIN EXAM_MARKS em
        ON em.STUDENT_ID = s.STUDENT_ID
    WHERE s.UNIV_ID = u.UNIV_ID
      AND em.MARK = 2
)
ORDER BY u.UNIV_ID;

/*
===============================================================================
КОНЕЦ ЛЕКЦИИ
===============================================================================

Рекомендуемый порядок выполнения на занятии:
  1. CROSS JOIN — показать декартово произведение.
  2. INNER JOIN — соединить STUDENT и UNIVERSITY.
  3. Несколько JOIN — добавить EXAM_MARKS и SUBJECT.
  4. LEFT JOIN — показать университеты без студентов.
  5. RIGHT JOIN — сравнить с LEFT JOIN, поменяв таблицы местами.
  6. FULL JOIN — сохранить строки обеих сторон.
  7. ANTI JOIN — найти отсутствующие соответствия.
  8. SELF JOIN и соединение по неравенству.
  9. RANGE JOIN.
 10. ON и WHERE — разобрать влияние на LEFT JOIN.
 11. JOIN с GROUP BY и агрегатами.

Главная мысль:
Выбирая тип JOIN, сначала ответьте на вопрос:
«Какие строки я обязан сохранить — только совпавшие, все строки левой
таблицы, все строки правой таблицы или строки обеих таблиц?»
*/


SELECT s.*
	 , AVG(stipend) OVER (PARTITION BY univ_id, kurs)
	 , COUNT(subj_id) OVER (PARTITION BY em.student_id)
	 , SUM(CASE WHEN mark = 5 THEN 1 ELSE 0 END) OVER (PARTITION BY em.student_id)
	 , SUM(CASE WHEN mark = 4 THEN 1 ELSE 0 END) OVER (PARTITION BY em.student_id)
	 , SUM(CASE WHEN mark = 3 THEN 1 ELSE 0 END) OVER (PARTITION BY em.student_id)
	 , SUM(CASE WHEN mark = 2 THEN 1 ELSE 0 END) OVER (PARTITION BY em.student_id)
	 , AVG(mark) OVER (PARTITION BY em.student_id)                                avg_mark
	 , ROW_NUMBER() OVER (PARTITION BY univ_id ORDER BY stipend DESC NULLS LAST ) rn
	 , DENSE_RANK() OVER (PARTITION BY univ_id ORDER BY stipend DESC NULLS LAST ) rn2
FROM student s
	     NATURAL JOIN exam_marks em
ORDER BY univ_id, rn;


WITH subscriber_moves (id, subscriber_id, cell_id, event_time) AS (
	VALUES
	(1, '7 920 333 88 88', 'cell_A', TIMESTAMP '2024-06-01 08:00:00'),
	(2, '7 920 333 88 88', 'cell_B', TIMESTAMP '2024-06-01 08:15:00'),
	(3, '7 920 333 88 88', 'cell_C', TIMESTAMP '2024-06-01 08:45:00'),

	(4, '7 920 777 55 55', 'cell_A', TIMESTAMP '2024-06-01 09:00:00'),
	(5, '7 920 777 55 55', 'cell_B', TIMESTAMP '2024-06-01 09:10:00'),
	(6, '7 920 777 55 55', 'cell_C', TIMESTAMP '2024-06-01 09:25:00')
)
--ON t1.id = t2.id - 1
--WHERE t1.subscriber_id = t2.subscriber_id
--ORDER BY t2.subscriber_id, t2.event_time;
