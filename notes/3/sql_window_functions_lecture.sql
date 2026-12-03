/*
  ЛЕКЦИЯ-ПРАКТИКУМ: ОКОННЫЕ ФУНКЦИИ И СОЕДИНЕНИЯ ПО ДИАПАЗОНУ

  Цели лекции:
    1. Понять разницу между GROUP BY и оконными функциями.
    2. Научиться нумеровать, ранжировать и сравнивать строки внутри групп.
    3. Рассчитать накопительные и скользящие показатели.
    4. Выполнять соединения по интервалам и диапазонам.
    5. Увидеть, где оконная функция заменяет громоздкое self JOIN.

*/


-- Полезные индексы для реальных, не временных, таблиц:
-- CREATE INDEX ON exam_marks (student_id, exam_date, exam_id);
-- CREATE INDEX ON exam_marks (subj_id, student_id);

-- ================================================================
-- 1. GROUP BY против оконной функции
-- ================================================================

-- GROUP BY схлопывает строки: после запроса останется одна строка на студента.
SELECT student_id, ROUND(AVG(mark), 2) AS avg_mark
FROM exam_marks
GROUP BY student_id
ORDER BY student_id;

-- Оконный AVG сохраняет каждую исходную строку и добавляет показатель группы.
SELECT
    em.student_id,
    em.exam_date,
    em.mark,
    AVG(em.mark) OVER (PARTITION BY em.student_id)AS student_avg,
    AVG(em.mark) OVER () AS all_students_avg
FROM tmp_exam_marks AS em
ORDER BY em.student_id, em.exam_date, em.exam_id;

-- ================================================================
-- 2. Первый экзамен: ROW_NUMBER вместо self JOIN и MIN + JOIN
-- ================================================================

-- Рекомендуемый вариант: один проход логики сортировки и явное правило tie-break.
WITH numbered AS (
    SELECT
        em.*,
        ROW_NUMBER() OVER (
            PARTITION BY em.student_id
            ORDER BY em.exam_date, em.exam_id
        ) AS rn
    FROM tmp_exam_marks AS em
)
SELECT
    n.student_id, s.surname, sub.subj_name, n.mark, n.exam_date
FROM numbered AS n
JOIN tmp_student AS s ON s.student_id = n.student_id
JOIN tmp_subject AS sub ON sub.subj_id = n.subj_id
WHERE n.rn = 1
ORDER BY n.student_id;

-- Эквивалент без окна. Работает, но требует self JOIN и дополнительной логики.
SELECT em.student_id, em.exam_id, em.exam_date, em.mark
FROM exam_marks AS em
LEFT JOIN exam_marks AS earlier
       ON earlier.student_id = em.student_id
      AND (earlier.exam_date < em.exam_date
           OR (earlier.exam_date = em.exam_date AND earlier.exam_id < em.exam_id))
GROUP BY em.student_id, em.exam_id, em.exam_date, em.mark
HAVING COUNT(earlier.exam_id) = 0
ORDER BY em.student_id;

-- ================================================================
-- 3. Рейтинг студентов: RANK, DENSE_RANK и ROW_NUMBER
-- ================================================================

WITH metrics AS (
    SELECT
        s.univ_id,
        u.univ_name,
        s.student_id,
        s.surname,
        ROUND(AVG(em.mark)::numeric, 2) AS avg_mark
    FROM tmp_student AS s
    JOIN tmp_university AS u ON u.univ_id = s.univ_id
    JOIN tmp_exam_marks AS em ON em.student_id = s.student_id
    GROUP BY s.univ_id, u.univ_name, s.student_id, s.surname
)
SELECT
    univ_name, surname, avg_mark,
    RANK() OVER (PARTITION BY univ_id ORDER BY avg_mark DESC) AS rank_with_gaps,
    DENSE_RANK() OVER (PARTITION BY univ_id ORDER BY avg_mark DESC) AS dense_rank,
    ROW_NUMBER() OVER (PARTITION BY univ_id ORDER BY avg_mark DESC, student_id) AS row_number
FROM metrics
ORDER BY univ_name, dense_rank, surname;

-- Топ-3 места без пропусков в ранге.
WITH metrics AS (
    SELECT s.univ_id, u.univ_name, s.student_id, s.surname,
           ROUND(AVG(em.mark)::numeric, 2) AS avg_mark
    FROM tmp_student s
    JOIN tmp_university u ON u.univ_id = s.univ_id
    JOIN tmp_exam_marks em ON em.student_id = s.student_id
    GROUP BY s.univ_id, u.univ_name, s.student_id, s.surname
), ranked AS (
    SELECT metrics.*, DENSE_RANK() OVER (
        PARTITION BY univ_id ORDER BY avg_mark DESC
    ) AS rnk
    FROM metrics
)
SELECT univ_name, surname, avg_mark, rnk
FROM ranked
WHERE rnk <= 3
ORDER BY univ_name, rnk, surname;

-- ================================================================
-- 4. Нарастающий итог и скользящее окно
-- ================================================================

SELECT
    em.student_id,
    s.surname,
    em.exam_date,
    sub.subj_name,
    em.mark,
    SUM(em.mark) OVER (
        PARTITION BY em.student_id
        ORDER BY em.exam_date, em.exam_id
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS cumulative_points,
    ROUND(AVG(em.mark) OVER (
        PARTITION BY em.student_id
        ORDER BY em.exam_date, em.exam_id
        ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
    )::numeric, 2) AS moving_avg_3_exams
FROM tmp_exam_marks em
JOIN tmp_student s ON s.student_id = em.student_id
JOIN tmp_subject sub ON sub.subj_id = em.subj_id
ORDER BY em.student_id, em.exam_date, em.exam_id;

-- ROWS и RANGE — не одно и то же.
-- ROWS считает физические строки, RANGE — значения сортировочного ключа.
SELECT
    em.student_id, em.exam_date, em.exam_id, em.mark,
    SUM(em.mark) OVER (
        PARTITION BY em.student_id
        ORDER BY em.exam_date
        RANGE BETWEEN INTERVAL '30 days' PRECEDING AND CURRENT ROW
    ) AS points_in_last_30_days
FROM tmp_exam_marks em
ORDER BY em.student_id, em.exam_date, em.exam_id;

-- ================================================================
-- 5. LAG/LEAD: изменение оценки и соседние события
-- ================================================================

WITH changes AS (
    SELECT
        em.*, s.surname,
        LAG(em.mark) OVER w AS previous_mark,
        LEAD(em.mark) OVER w AS next_mark,
        LAG(em.exam_date) OVER w AS previous_exam_date
    FROM tmp_exam_marks em
    JOIN tmp_student s ON s.student_id = em.student_id
    WINDOW w AS (
        PARTITION BY em.student_id ORDER BY em.exam_date, em.exam_id
    )
)
SELECT
    student_id, surname, exam_date, mark AS current_mark,
    previous_mark,
    mark - previous_mark AS mark_diff,
    next_mark,
    exam_date - previous_exam_date AS days_since_previous_exam
FROM changes
ORDER BY student_id, exam_date;

-- ================================================================
-- 6. Квантиль и доля: NTILE, PERCENT_RANK, CUME_DIST
-- ================================================================

WITH student_metrics AS (
    SELECT
        s.univ_id, u.univ_name, s.student_id, s.surname, s.stipend,
        ROUND(AVG(em.mark)::numeric, 2) AS avg_mark
    FROM tmp_student s
    JOIN tmp_university u ON u.univ_id = s.univ_id
    JOIN tmp_exam_marks em ON em.student_id = s.student_id
    WHERE s.stipend IS NOT NULL
    GROUP BY s.univ_id, u.univ_name, s.student_id, s.surname, s.stipend
)
SELECT *,
    NTILE(4) OVER (PARTITION BY univ_id ORDER BY stipend) AS stipend_quartile,
    NTILE(4) OVER (PARTITION BY univ_id ORDER BY avg_mark) AS mark_quartile,
    ROUND(PERCENT_RANK() OVER (
        PARTITION BY univ_id ORDER BY avg_mark
    )::numeric, 3) AS relative_position,
    ROUND(CUME_DIST() OVER (
        PARTITION BY univ_id ORDER BY avg_mark
    )::numeric, 3) AS cumulative_share
FROM student_metrics
ORDER BY univ_name, stipend DESC;

-- Студенты с высокой стипендией, но низкой успеваемостью.
WITH q AS (
    SELECT s.univ_id, u.univ_name, s.surname, s.stipend,
           AVG(em.mark) AS avg_mark,
           NTILE(4) OVER (PARTITION BY s.univ_id ORDER BY s.stipend) AS stipend_q,
           NTILE(4) OVER (PARTITION BY s.univ_id ORDER BY AVG(em.mark)) AS mark_q
    FROM tmp_student s
    JOIN tmp_university u ON u.univ_id = s.univ_id
    JOIN tmp_exam_marks em ON em.student_id = s.student_id
    WHERE s.stipend IS NOT NULL
    GROUP BY s.univ_id, u.univ_name, s.surname, s.stipend
)
SELECT univ_name, surname, stipend, ROUND(avg_mark::numeric, 2) AS avg_mark
FROM q
WHERE stipend_q = 4 AND mark_q = 1;

-- ================================================================
-- 7. Gaps and Islands: максимальная серия успешных экзаменов
-- ================================================================

WITH flags AS (
    SELECT
        em.*,
        s.surname,
        ROW_NUMBER() OVER (
            PARTITION BY em.student_id ORDER BY em.exam_date, em.exam_id
        ) AS rn_all,
        ROW_NUMBER() OVER (
            PARTITION BY em.student_id, (em.mark >= 4)
            ORDER BY em.exam_date, em.exam_id
        ) AS rn_by_flag
    FROM tmp_exam_marks em
    JOIN tmp_student s ON s.student_id = em.student_id
), islands AS (
    SELECT student_id, surname, rn_all - rn_by_flag AS island_id,
           COUNT(*) AS streak_length
    FROM flags
    WHERE mark >= 4
    GROUP BY student_id, surname, rn_all - rn_by_flag
)
SELECT student_id, surname, MAX(streak_length) AS max_good_streak
FROM islands
GROUP BY student_id, surname
HAVING MAX(streak_length) >= 3
ORDER BY max_good_streak DESC, surname;

-- ================================================================
-- 8. Сравнение с self JOIN: разница между текущей и предыдущей оценкой
-- ================================================================

-- Оконный вариант: короткий и напрямую выражает смысл задачи.
SELECT
    em.student_id, em.exam_id, em.exam_date, em.mark,
    em.mark - LAG(em.mark) OVER (
        PARTITION BY em.student_id ORDER BY em.exam_date, em.exam_id
    ) AS diff_from_previous
FROM tmp_exam_marks em
ORDER BY em.student_id, em.exam_date, em.exam_id;

-- JOIN-вариант: сначала ищем предыдущую дату, затем ещё раз присоединяем строку.
WITH previous_dates AS (
    SELECT cur.student_id, cur.exam_id, cur.exam_date,
           MAX(prev.exam_date) AS previous_exam_date
    FROM tmp_exam_marks cur
    LEFT JOIN tmp_exam_marks prev
           ON prev.student_id = cur.student_id
          AND prev.exam_date < cur.exam_date
    GROUP BY cur.student_id, cur.exam_id, cur.exam_date
)
SELECT cur.student_id, cur.exam_id, cur.exam_date, cur.mark,
       cur.mark - prev.mark AS diff_from_previous
FROM previous_dates pd
JOIN tmp_exam_marks cur
  ON cur.student_id = pd.student_id AND cur.exam_id = pd.exam_id
LEFT JOIN tmp_exam_marks prev
  ON prev.student_id = pd.student_id AND prev.exam_date = pd.previous_exam_date
ORDER BY cur.student_id, cur.exam_date, cur.exam_id;

-- Вывод: self JOIN сложнее корректно сделать при одинаковых датах и требует
-- нескольких этапов. LAG уже умеет работать с упорядоченным соседством строк.

-- ================================================================
-- 9. СОЕДИНЕНИЯ ПО ДИАПАЗОНУ (range join)
-- ================================================================

-- Диапазонное соединение связывает строку с интервалом, в который она попадает.
-- В отличие от equi JOIN условие использует <, <=, BETWEEN или оператор диапазона.

CREATE TEMP TABLE tmp_scholarship_rates (
    rate_id     integer PRIMARY KEY,
    kurs        integer NOT NULL,
    valid_from  date NOT NULL,
    valid_to    date NOT NULL,
    rate_amount integer NOT NULL,
    CHECK (valid_from < valid_to)
);

INSERT INTO tmp_scholarship_rates VALUES
    (1, 2, DATE '2026-01-01', DATE '2026-06-01', 10000),
    (2, 2, DATE '2026-06-01', DATE '2027-01-01', 12000),
    (3, 3, DATE '2026-01-01', DATE '2026-06-01', 14000),
    (4, 3, DATE '2026-06-01', DATE '2027-01-01', 16000);

-- 9.1. Соединение экзамена с тарифом стипендии по курсу и дате.
-- Используем полуинтервал [valid_from, valid_to), чтобы соседние интервалы
-- не пересекались на границе.
SELECT
    s.surname,
    s.kurs,
    r.valid_from,
    r.valid_to,
    r.rate_amount
FROM tmp_student s
JOIN tmp_scholarship_rates r
  ON r.kurs = s.kurs
 AND DATE '2026-03-01' >= r.valid_from
 AND DATE '2026-03-01' <  r.valid_to
ORDER BY s.kurs, s.surname;

-- 9.2. Range join для классификации каждой оценки по интервалу результата.
CREATE TEMP TABLE tmp_mark_intervals (
    label     text PRIMARY KEY,
    min_mark  integer NOT NULL,
    max_mark  integer NOT NULL,
    CHECK (min_mark <= max_mark)
);

INSERT INTO tmp_mark_intervals VALUES
    ('неудовлетворительно', 2, 2),
    ('удовлетворительно',   3, 3),
    ('хорошо',              4, 4),
    ('отлично',             5, 5);

SELECT em.exam_id, em.mark, mi.label
FROM tmp_exam_marks em
JOIN tmp_mark_intervals mi
  ON em.mark BETWEEN mi.min_mark AND mi.max_mark
ORDER BY em.exam_id;

-- 9.3. PostgreSQL-способ: range-типы и оператор пересечения/содержания.
-- Для точечной даты можно использовать daterange и оператор @> ("содержит").
SELECT
    s.surname,
    daterange(r.valid_from, r.valid_to, '[)') AS validity,
    r.rate_amount
FROM tmp_student s
JOIN tmp_scholarship_rates r
  ON r.kurs = s.kurs
 AND daterange(r.valid_from, r.valid_to, '[)') @> DATE '2026-09-01'
ORDER BY s.kurs, s.surname;

-- 9.4. Контроль качества интервалов: поиск перекрытий внутри одного курса.
SELECT a.kurs, a.rate_id AS first_rate, b.rate_id AS second_rate
FROM tmp_scholarship_rates a
JOIN tmp_scholarship_rates b
  ON a.kurs = b.kurs
 AND a.rate_id < b.rate_id
 AND daterange(a.valid_from, a.valid_to, '[)')
     && daterange(b.valid_from, b.valid_to, '[)');
-- Пустой результат означает, что интервалы не пересекаются.

-- ================================================================
-- 10. Когда range JOIN лучше оконной функции, а когда окно лучше JOIN
-- ================================================================

-- Range JOIN лучше, если справочник интервалов является бизнес-правилом:
-- дата попадает в тариф, региональный диапазон, налоговую ставку или SLA.
-- Оконная функция сама по себе не заменяет поиск строки-интервала.

-- Оконная функция лучше, если нужно сравнить строку с соседней строкой
-- или с группой строк: LAG, LEAD, RANK, SUM OVER, AVG OVER.

-- Плохой шаблон: соединение каждой оценки со всеми оценками того же студента.
-- Он раздувает число строк примерно до O(n^2) на одного студента.
-- Хороший шаблон для той же задачи: LAG (см. раздел 8).

-- Пример: максимальная стипендия на курсе без self JOIN.
SELECT
    s.univ_id,
    s.kurs,
    s.surname,
    s.stipend,
    MAX(s.stipend) OVER (PARTITION BY s.univ_id, s.kurs) AS max_on_course,
    MAX(s.stipend) OVER (PARTITION BY s.univ_id, s.kurs) - s.stipend
        AS difference_from_leader
FROM tmp_student s
WHERE s.stipend IS NOT NULL
ORDER BY s.univ_id, s.kurs, s.stipend DESC;

-- ================================================================
-- 11. Практические правила выбора решения
-- ================================================================

/*
  Используйте GROUP BY, если нужны только агрегированные строки групп.
  Используйте оконную функцию, если агрегат нужно сохранить рядом с деталями.
  Используйте ROW_NUMBER(), если нужна ровно одна строка по правилу сортировки.
  Используйте RANK(), если одинаковые значения должны делить место с пропусками.
  Используйте DENSE_RANK(), если одинаковые значения должны делить место без пропусков.
  Используйте LAG()/LEAD(), если нужна предыдущая/следующая строка.
  Используйте ROWS, когда важен номер физической строки.
  Используйте RANGE, когда важен интервал значений сортировочного ключа.
  Используйте range JOIN, когда строка должна попасть в справочный интервал.

  Важные детали:
    - Всегда задавайте детерминированный ORDER BY: добавляйте exam_id при равных датах.
    - Не фильтруйте результат оконной функции в том же SELECT; используйте CTE или subquery.
    - Для оконного кадра явно указывайте ROWS/RANGE, если смысл зависит от границ.
    - Для диапазонов используйте полуинтервал [from, to), чтобы избежать двойного попадания.
    - Проверяйте EXPLAIN (ANALYZE, BUFFERS) на реальных объёмах данных.
*/

-- Финальная памятка-проверка плана:
-- EXPLAIN (ANALYZE, BUFFERS)
-- SELECT ...;
