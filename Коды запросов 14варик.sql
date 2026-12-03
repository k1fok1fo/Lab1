DROP TABLE IF EXISTS selected_teachers;
DROP TABLE IF EXISTS workload;
DROP TABLE IF EXISTS disciplines;
DROP TABLE IF EXISTS teachers;

CREATE TABLE teachers (
    id SERIAL PRIMARY KEY,
    last_name VARCHAR(50) NOT NULL,
    first_name VARCHAR(50) NOT NULL,
    education VARCHAR(50),
    experience INT,
    hourly_rate NUMERIC(10, 2),
    phone VARCHAR(20)
);

CREATE TABLE disciplines (
    id SERIAL PRIMARY KEY,
    title VARCHAR(100) NOT NULL
);

CREATE TABLE workload (
    id SERIAL PRIMARY KEY,
    teacher_id INT REFERENCES teachers(id),
    discipline_id INT REFERENCES disciplines(id),
    rate_per_hour NUMERIC(10, 2)
);

INSERT INTO teachers (last_name, first_name, education, experience, hourly_rate, phone) VALUES
('Абрамов', 'Иван', 'Высшее', 12, 200.00, '+7(499)111-22-33'),
('Борисов', 'Петр', 'Среднее специальное', 5, 140.00, '+7(495)222-33-44'),
('Волков', 'Сергей', 'Неоконченное высшее', 4, 180.00, NULL),
('Громов', 'Алексей', 'Высшее', 2, 160.00, '+7(499)333-44-55'),
('Егоров', 'Дмитрий', 'Среднее специальное', 8, 130.00, '+7(499)555-66-77'),
('Крылов', 'Антон', 'Высшее', 15, 250.00, ''),
('Морозов', 'Николай', 'Среднее специальное', 6, 170.00, '+7(916)777-88-99'),
('Соколов', 'Павел', 'Высшее', 9, 300.00, '+7(495)888-99-00');

INSERT INTO disciplines (title) VALUES
('Базы данных'),
('Программирование'),
('Математика'),
('Операционные системы');

INSERT INTO workload (teacher_id, discipline_id, rate_per_hour) VALUES
(1, 1, 200.00),
(1, 4, 220.00),
(2, 3, 140.00),
(3, 2, 180.00),
(4, 1, 160.00),
(7, 2, 170.00),
(7, 3, 190.00);

-- ВАРИАНТ 12. 
-- 1

SELECT *
FROM teachers
WHERE education <> 'Высшее'
  AND experience BETWEEN 3 AND 10;

-- 2
SELECT *
FROM teachers
WHERE last_name ~ '^[А-К]'
  AND hourly_rate >= 150;

-- 3
CREATE TABLE selected_teachers (
    id INT PRIMARY KEY,
    last_name VARCHAR(50),
    first_name VARCHAR(50),
    education VARCHAR(50),
    experience INT,
    hourly_rate NUMERIC(10, 2),
    phone VARCHAR(20)
);

INSERT INTO selected_teachers (id, last_name, first_name, education, experience, hourly_rate, phone)
SELECT id, last_name, first_name, education, experience, hourly_rate, phone
FROM teachers
WHERE last_name ~ '^[А-К]'
  AND hourly_rate >= 150;

-- 4
INSERT INTO selected_teachers (id, last_name, first_name, education, experience, hourly_rate, phone)
SELECT id, last_name, first_name, education, experience, hourly_rate, phone
FROM teachers
WHERE education <> 'Высшее'
  AND experience BETWEEN 3 AND 10
  AND id NOT IN (SELECT id FROM selected_teachers);

-- 5
UPDATE selected_teachers
SET phone = REPLACE(phone, '499', '495')
WHERE phone LIKE '%499%';

-- 6
DELETE FROM selected_teachers
WHERE phone IS NULL OR TRIM(phone) = '';

SELECT * FROM selected_teachers;

-- 7
SELECT 
    t.last_name AS "Фамилия",
    t.first_name AS "Имя",
    COUNT(w.discipline_id) AS "Количество дисциплин",
    COALESCE(ROUND(AVG(w.rate_per_hour), 2), 0) AS "Средняя оплата часа",
    COALESCE(MIN(w.rate_per_hour), 0) AS "Мин. оплата часа",
    COALESCE(MAX(w.rate_per_hour), 0) AS "Макс. оплата часа"
FROM teachers t
LEFT JOIN workload w ON t.id = w.teacher_id
GROUP BY t.id, t.last_name, t.first_name
ORDER BY t.last_name;
