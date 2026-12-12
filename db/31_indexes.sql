
-- ЛР № 5. Индексы для онлайн-школы.

-- 1. Составной индекс:
-- быстрый поиск записей на курс за нужный период.
CREATE INDEX lab5_enrollments_course_date_idx
ON enrollments (course_id, enrolled_at);

-- 2. Покрывающий индекс:
-- поиск учеников по дате регистрации.
CREATE INDEX lab5_students_registered_cover_idx
ON students (registered_at)
INCLUDE (email, full_name);

-- 3. Функциональный индекс:
-- поиск ученика по email без учёта регистра.
CREATE INDEX lab5_students_email_lower_idx
ON students (lower(email));

-- 4. Частичный индекс:
-- поиск отменённых записей на курсы.
CREATE INDEX lab5_enrollments_cancelled_idx
ON enrollments (enrolled_at)
WHERE status = 'cancelled';

-- 5. GIN-индекс:
-- полнотекстовый поиск учеников.
CREATE INDEX lab5_students_search_idx
ON students
USING gin (to_tsvector('russian', full_name));

-- 6. Дополнительные индексы внешних ключей.
CREATE INDEX lab5_courses_author_idx
ON courses (author_id);

CREATE INDEX lab5_lesson_progress_lesson_idx
ON lesson_progress (lesson_id);

-- 7. Обновляем статистику и данные для Index Only Scan.
VACUUM (ANALYZE) students;
VACUUM (ANALYZE) enrollments;
