# SQL Basics

A simple PostgreSQL playground for learning basic SQL.

## 1. Start the database

```bash
podman-compose up -d
```

This starts PostgreSQL 15 with a ready-made database called `school`
containing two tables: `courses` and `students` (see `init/01-init.sql`).

| Setting  | Value       |
|----------|-------------|
| Host     | `localhost` |
| Port     | `5432`      |
| Database | `school`    |
| User     | `student`   |
| Password | `student`   |

### Tables (ER diagram)

```mermaid
erDiagram
    courses |o--o{ students : "has"

    courses {
        SERIAL       id PK
        VARCHAR(100) name "NOT NULL"
        VARCHAR(100) teacher
    }

    students {
        SERIAL      id PK
        VARCHAR(50) first_name "NOT NULL"
        VARCHAR(50) last_name "NOT NULL"
        INT         age
        VARCHAR(50) city
        INT         course_id FK "→ courses.id, nullable"
    }
```

- One course has **zero or many** students.
- Each student belongs to **zero or one** course (`course_id` can be `NULL`, e.g. Fatima).

## 2. Connect

```bash
podman-compose exec db psql -U student -d school
```

Useful `psql` commands:

| Command      | What it does          |
|--------------|-----------------------|
| `\dt`        | List tables           |
| `\d students`| Describe a table      |
| `\q`         | Quit                  |

## 3. Reading data (SELECT)

```sql
-- All columns, all rows
SELECT * FROM students;

-- Only some columns
SELECT first_name, city FROM students;

-- Filter rows
SELECT * FROM students WHERE city = 'London';
SELECT * FROM students WHERE age > 20;
SELECT * FROM students WHERE city = 'Paris' AND age >= 22;

-- Sort
SELECT * FROM students ORDER BY age DESC;

-- Limit results
SELECT * FROM students LIMIT 3;

-- Pattern matching
SELECT * FROM students WHERE first_name LIKE 'A%';

-- Missing values
SELECT * FROM students WHERE course_id IS NULL;
```

## 4. Aggregates (COUNT, AVG, GROUP BY)

```sql
SELECT COUNT(*) FROM students;

SELECT AVG(age) FROM students;

-- Number of students per city
SELECT city, COUNT(*) AS total
FROM students
GROUP BY city
ORDER BY total DESC;
```

## 5. Joining tables (JOIN)

```sql
-- Students with their course name
SELECT s.first_name, c.name AS course
FROM students s
JOIN courses c ON s.course_id = c.id;

-- Include students without a course
SELECT s.first_name, c.name AS course
FROM students s
LEFT JOIN courses c ON s.course_id = c.id;
```

## 6. Changing data (INSERT, UPDATE, DELETE)

```sql
-- Add a row
INSERT INTO students (first_name, last_name, age, city, course_id)
VALUES ('George', 'Hill', 24, 'Berlin', 3);

-- Change a row
UPDATE students SET city = 'Rome' WHERE first_name = 'George';

-- Remove a row
DELETE FROM students WHERE first_name = 'George';
```

> ⚠️ Always use `WHERE` with `UPDATE` and `DELETE`, otherwise every row is changed!

## 7. Creating a table (CREATE TABLE)

```sql
CREATE TABLE teachers (
    id    SERIAL PRIMARY KEY,
    name  VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE
);

INSERT INTO teachers (name, email) VALUES ('Mr. Smith', 'smith@school.com');

SELECT * FROM teachers;
```

## 8. Foreign keys (FOREIGN KEY)

A foreign key links a column to a row in another table.
`students.course_id` points to `courses.id`, so every student's course must exist.

```sql
-- See the foreign key (look for "Foreign-key constraints")
\d students

-- Works: course 1 exists
INSERT INTO students (first_name, last_name, course_id) VALUES ('Ivy', 'Stone', 1);

-- Fails: course 99 does not exist
INSERT INTO students (first_name, last_name, course_id) VALUES ('Sam', 'Reed', 99);

-- Fails: students are still linked to course 1
DELETE FROM courses WHERE id = 1;

-- Clean up
DELETE FROM students WHERE first_name = 'Ivy';
```

Create a new table with a foreign key:

```sql
CREATE TABLE exams (
    id        SERIAL PRIMARY KEY,
    course_id INT REFERENCES courses(id),
    exam_date DATE
);

INSERT INTO exams (course_id, exam_date) VALUES (2, '2026-06-15');

SELECT c.name, e.exam_date
FROM exams e
JOIN courses c ON e.course_id = c.id;
```

## 9. Changing a table (ALTER TABLE)

```sql
-- Add a column
ALTER TABLE teachers ADD COLUMN phone VARCHAR(20);

-- Rename a column
ALTER TABLE teachers RENAME COLUMN phone TO mobile;

-- Change a column's type
ALTER TABLE teachers ALTER COLUMN mobile TYPE VARCHAR(30);

-- Remove a column
ALTER TABLE teachers DROP COLUMN mobile;

-- Rename the table
ALTER TABLE teachers RENAME TO staff;
```

## 10. Deleting a table (DROP TABLE)

```sql
DROP TABLE staff;
```

## Reset the database

To start over with the original data:

```bash
podman-compose down -v
podman-compose up -d
```

`-v` deletes the data volume, so `init/01-init.sql` runs again on the next start.
