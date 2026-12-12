
-- ЛР № 5. Генерация данных онлайн-школы.
-- Создаём 120 000 учеников и их записи на курсы.

SELECT setseed(0.5);

-- 1. Добавляем новых учеников
INSERT INTO students (full_name, email, registered_at)
SELECT
    CASE
        WHEN n % 997 = 0 THEN 'Ученик SQL ' || n
        ELSE 'Ученик онлайн-школы ' || n
    END,
    'lab5-student-' || n || '@example.test',
    TIMESTAMPTZ '2025-01-01 00:00:00+00'
       + ((n - 1) % 365) * INTERVAL '1 day'
       + ((n - 1) % 86400) * INTERVAL '1 second'
FROM generate_series(1, 120000) AS g(n)
ON CONFLICT (email) DO NOTHING;

-- 2. Записываем учеников на курсы
INSERT INTO enrollments
    (student_id, course_id, enrolled_at, status)
SELECT
    s.id,
    ((s.id - 1) % 10) + 1,
    s.registered_at + INTERVAL '1 hour',
    CASE
        WHEN s.id % 47 = 0 THEN 'cancelled'
        ELSE 'active'
    END
FROM students AS s
WHERE s.email LIKE 'lab5-student-%@example.test'
ON CONFLICT (student_id, course_id) DO NOTHING;

-- 3. Обновляем отчёт по курсам
REFRESH MATERIALIZED VIEW mv_course_report;

-- 4. Обновляем статистику базы
ANALYZE students;
ANALYZE enrollments;
