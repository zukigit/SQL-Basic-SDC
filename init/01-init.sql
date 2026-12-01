-- Runs automatically the first time the container starts.

CREATE TABLE courses (
    id    SERIAL PRIMARY KEY,
    name  VARCHAR(100) NOT NULL,
    teacher VARCHAR(100)
);

CREATE TABLE students (
    id         SERIAL PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name  VARCHAR(50) NOT NULL,
    age        INT,
    city       VARCHAR(50),
    course_id  INT REFERENCES courses(id)
);

INSERT INTO courses (name, teacher) VALUES
    ('Math',    'Mr. Smith'),
    ('English', 'Ms. Brown'),
    ('Science', 'Dr. Lee');

INSERT INTO students (first_name, last_name, age, city, course_id) VALUES
    ('Alice', 'Walker', 20, 'London',  1),
    ('Bob',   'Martin', 22, 'Paris',   2),
    ('Chen',  'Wei',    19, 'London',  3),
    ('Diana', 'Lopez',  21, 'Madrid',  1),
    ('Ethan', 'Brown',  23, 'Paris',   2),
    ('Fatima','Khan',   20, 'London',  NULL);
