-- Задание 1

-- Пункт 1
SELECT s.lastname AS `Фамилия`,
       s.firstname AS `Имя`,
       sub.name AS `Предмет`,
       GROUP_CONCAT(m.mark ORDER BY m.date, m.id SEPARATOR ', ') AS `Оценки`
FROM students s
CROSS JOIN subjects sub
LEFT JOIN student_marks m ON m.student_id = s.id AND m.subject_id = sub.id
GROUP BY s.id, s.lastname, s.firstname, sub.id, sub.name
ORDER BY s.lastname, s.firstname, sub.name;

-- Пункт 2

SELECT s.lastname AS `Фамилия`,
       s.firstname AS `Имя`,
       sub.name AS `Предмет`,
       ROUND(AVG(m.mark), 2) AS `Средний балл`
FROM students s
CROSS JOIN subjects sub
LEFT JOIN student_marks m ON m.student_id = s.id AND m.subject_id = sub.id
GROUP BY s.id, s.lastname, s.firstname, sub.id, sub.name
ORDER BY s.lastname, s.firstname, sub.name;

-- Пункт 3
SELECT s.lastname AS `Фамилия`,
       s.firstname AS `Имя`,
       m.mark AS `Оценка`,
       COUNT(*) AS `Количество`
FROM students s
JOIN student_marks m ON m.student_id = s.id
GROUP BY s.id, s.lastname, s.firstname, m.mark
ORDER BY s.lastname, s.firstname, m.mark DESC;

-- Пункт 4
SELECT s.lastname AS `Фамилия`,
       s.firstname AS `Имя`,
       ROUND(AVG(m.mark), 2) AS `Средний балл`
FROM students s
JOIN student_marks m ON m.student_id = s.id
GROUP BY s.id, s.lastname, s.firstname
ORDER BY AVG(m.mark) DESC
LIMIT 1;

SELECT s.lastname AS `Фамилия`,
       s.firstname AS `Имя`,
       ROUND(AVG(m.mark), 2) AS `Средний балл`
FROM students s
JOIN student_marks m ON m.student_id = s.id
GROUP BY s.id, s.lastname, s.firstname
ORDER BY AVG(m.mark) ASC
LIMIT 1;

-- Пункт 5
SELECT sub.name AS `Предмет`,
       ROUND(AVG(m.mark), 2) AS `Средний балл`
FROM subjects sub
JOIN student_marks m ON m.subject_id = sub.id
GROUP BY sub.id, sub.name
ORDER BY AVG(m.mark) DESC
LIMIT 1;

-- Пункт 6
SELECT sch.date AS `Дата`,
       GROUP_CONCAT(sub.name ORDER BY sch.id SEPARATOR ', ') AS `Предметы`
FROM subject_schedules sch
JOIN subjects sub ON sub.id = sch.subject_id
GROUP BY sch.date
ORDER BY sch.date;

-- Задание 2

-- Пункт 1
CREATE TABLE IF NOT EXISTS student_presents (
    student_id INT UNSIGNED NOT NULL,
    schedule_id INT UNSIGNED NOT NULL,
    is_present BOOLEAN NOT NULL,
    PRIMARY KEY (student_id, schedule_id),
    FOREIGN KEY (student_id) REFERENCES students(id),
    FOREIGN KEY (schedule_id) REFERENCES subject_schedules(id)
);

-- Пункт 2
INSERT IGNORE INTO student_presents (student_id, schedule_id, is_present)
SELECT s.id, sch.id, IF(m.id IS NOT NULL OR RAND() < 0.8, 1, 0)
FROM students s
CROSS JOIN subject_schedules sch
LEFT JOIN student_marks m ON m.student_id = s.id
                         AND m.subject_id = sch.subject_id
                         AND m.date = sch.date
WHERE sch.date < CURDATE();

-- Пункт 3
SELECT s.lastname AS `Фамилия`,
       s.firstname AS `Имя`,
       sub.name AS `Предмет`,
       COUNT(*) AS `Всего занятий`,
       SUM(p.is_present) AS `Посещено`,
       COUNT(*) - SUM(p.is_present) AS `Пропущено`,
       ROUND(100 * AVG(p.is_present), 2) AS `Посещаемость, %`
FROM student_presents p
JOIN students s ON s.id = p.student_id
JOIN subject_schedules sch ON sch.id = p.schedule_id
JOIN subjects sub ON sub.id = sch.subject_id
GROUP BY s.id, s.lastname, s.firstname, sub.id, sub.name
ORDER BY s.lastname, s.firstname, sub.name;
