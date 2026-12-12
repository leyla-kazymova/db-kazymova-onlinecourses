
-- ЛР № 5. Производительность онлайн-школы.
-- Сравнение запросов до и после индексов.


-- 1. Поиск записей на курс БЕЗ индекса
-- expect: plan seq
BEGIN;
DROP INDEX IF EXISTS lab5_enrollments_course_date_idx;

EXPLAIN (ANALYZE, BUFFERS)
SELECT id, student_id, enrolled_at
FROM enrollments
WHERE course_id = 1
  AND enrolled_at >= '2025-03-01 00:00:00+00'
  AND enrolled_at < '2025-03-02 00:00:00+00';

ROLLBACK;


-- 2. Тот же поиск С индексом
-- expect: plan index
EXPLAIN (ANALYZE, BUFFERS)
SELECT id, student_id, enrolled_at
FROM enrollments
WHERE course_id = 1
  AND enrolled_at >= '2025-03-01 00:00:00+00'
  AND enrolled_at < '2025-03-02 00:00:00+00';


-- 3. Поиск ученика по email БЕЗ индекса
-- expect: plan seq
BEGIN;
DROP INDEX IF EXISTS lab5_students_email_lower_idx;

EXPLAIN (ANALYZE, BUFFERS)
SELECT id, full_name, email
FROM students
WHERE lower(email) =
      'lab5-student-77777@example.test';

ROLLBACK;


-- 4. Поиск ученика по email С индексом
-- expect: plan index
EXPLAIN (ANALYZE, BUFFERS)
SELECT id, full_name, email
FROM students
WHERE lower(email) =
      'lab5-student-77777@example.test';


-- 5. Поиск по дате регистрации БЕЗ индекса
-- expect: plan seq
BEGIN;
DROP INDEX IF EXISTS lab5_students_registered_cover_idx;

EXPLAIN (ANALYZE, BUFFERS)
SELECT registered_at, email, full_name
FROM students
WHERE registered_at >= '2025-06-01 00:00:00+00'
  AND registered_at < '2025-06-02 00:00:00+00';

ROLLBACK;


-- 6. Поиск по дате регистрации С индексом
-- expect: plan only
EXPLAIN (ANALYZE, BUFFERS)
SELECT registered_at, email, full_name
FROM students
WHERE registered_at >= '2025-06-01 00:00:00+00'
  AND registered_at < '2025-06-02 00:00:00+00';


-- 7. Пример, когда индекс не помогает
-- expect: plan seq
EXPLAIN (ANALYZE, BUFFERS)
SELECT id, full_name
FROM students
WHERE full_name LIKE '%SQL%';


-- 8. Частичный индекс для отменённых записей
-- expect: plan lab5_enrollments_cancelled_idx
EXPLAIN (ANALYZE, BUFFERS)
SELECT enrolled_at
FROM enrollments
WHERE status = 'cancelled'
  AND enrolled_at >= '2025-07-01 00:00:00+00'
  AND enrolled_at < '2025-07-08 00:00:00+00';


-- 9. Полнотекстовый поиск через GIN-индекс
-- expect: plan index
EXPLAIN (ANALYZE, BUFFERS)
SELECT id, full_name
FROM students
WHERE to_tsvector('russian', full_name)
      @@ plainto_tsquery('russian', 'SQL');


-- 10. Сравнение с обычным LIKE
-- expect: plan seq
EXPLAIN (ANALYZE, BUFFERS)
SELECT id, full_name
FROM students
WHERE full_name LIKE '%SQL%';


-- 11. Размер таблицы учеников и её индексов
SELECT
    pg_size_pretty(pg_relation_size('students'))
        AS table_size,
    pg_size_pretty(pg_indexes_size('students'))
        AS indexes_size;


-- 12. Размер таблицы записей на курсы и её индексов
SELECT
    pg_size_pretty(pg_relation_size('enrollments'))
        AS table_size,
    pg_size_pretty(pg_indexes_size('enrollments'))
        AS indexes_size;
