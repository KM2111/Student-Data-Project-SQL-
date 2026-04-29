-- DROP TABLES (child to parent)
DROP TABLE IF EXISTS Enrollments;
DROP TABLE IF EXISTS Courses;
DROP TABLE IF EXISTS Instructors;
DROP TABLE IF EXISTS Students;
DROP TABLE IF EXISTS Departments;

-- CREATE DATABASE
CREATE DATABASE IF NOT EXISTS FINAL;
USE FINAL;

-- CREATE TABLES
CREATE TABLE Departments (
    DepartmentID INT PRIMARY KEY,
    DepartmentName VARCHAR(100) NOT NULL
);

CREATE TABLE Students (
    StudentID INT PRIMARY KEY,
    FirstName VARCHAR(50) NOT NULL,
    LastName VARCHAR(50) NOT NULL,
    Email VARCHAR(100) UNIQUE,
    BirthDate DATE,
    EnrollmentDate DATE NOT NULL
);

CREATE TABLE Courses (
    CourseID INT PRIMARY KEY,
    CourseName VARCHAR(100) NOT NULL,
    DepartmentID INT,
    Credits INT CHECK (Credits > 0),
    FOREIGN KEY (DepartmentID) REFERENCES Departments(DepartmentID)
);

CREATE TABLE Instructors (
    InstructorID INT PRIMARY KEY,
    FirstName VARCHAR(50),
    LastName VARCHAR(50),
    Email VARCHAR(100) UNIQUE,
    DepartmentID INT,
    Salary DECIMAL(10,2),
    FOREIGN KEY (DepartmentID) REFERENCES Departments(DepartmentID)
);

CREATE TABLE Enrollments (
    EnrollmentID INT PRIMARY KEY,
    StudentID INT,
    CourseID INT,
    EnrollmentDate DATE,
    FOREIGN KEY (StudentID) REFERENCES Students(StudentID),
    FOREIGN KEY (CourseID) REFERENCES Courses(CourseID)
);

-- INSERT DATA
INSERT INTO Departments VALUES
(1,'Computer Science'),
(2,'Mathematics');

INSERT INTO Students VALUES
(1,'John','Doe','john.doe@email.com','2000-01-15','2022-08-01'),
(2,'Jane','Smith','jane.smith@email.com','1990-05-25','2021-08-01');

INSERT INTO Courses VALUES
(101,'Introduction to SQL',1,3),
(102,'Data Structures',2,4);

INSERT INTO Instructors VALUES
(1,'Alice','Johnson','alice.johnson@univ.com',1,75000.00),
(2,'Bob','Lee','bob.lee@univ.com',2,72000.00);

INSERT INTO Enrollments VALUES
(1,1,101,'2022-08-01'),
(2,2,102,'2021-08-01');

-- DISPLAY DATA
SELECT * FROM Students;
SELECT * FROM Courses;
SELECT * FROM Enrollments;
SELECT * FROM Instructors;
SELECT * FROM Departments;


-- 1. CRUD OPERATIONS (example on Students table)
INSERT INTO Students VALUES (3,'Mark','Taylor','mark@email.com','1999-02-10','2023-01-10');
SELECT * FROM Students;
UPDATE Students SET Email='mark.taylor@email.com' WHERE StudentID=3;
DELETE FROM Students WHERE StudentID=3;

-- 2. Students enrolled after 2022
SELECT * FROM Students
WHERE EnrollmentDate > '2022-12-31';

-- 3. Courses offered by Mathematics department (limit 5)
SELECT c.*
FROM Courses c
JOIN Departments d ON c.DepartmentID = d.DepartmentID
WHERE d.DepartmentName = 'Mathematics'
LIMIT 5;

-- 4. Number of students in each course (more than 5 students)
SELECT c.CourseName, COUNT(e.StudentID) AS StudentCount
FROM Enrollments e
JOIN Courses c ON e.CourseID = c.CourseID
GROUP BY c.CourseName
HAVING COUNT(e.StudentID) > 5;

-- 5. Students enrolled in BOTH Introduction to SQL and Data Structures
SELECT s.*
FROM Students s
JOIN Enrollments e ON s.StudentID = e.StudentID
JOIN Courses c ON e.CourseID = c.CourseID
WHERE c.CourseName IN ('Introduction to SQL','Data Structures')
GROUP BY s.StudentID
HAVING COUNT(DISTINCT c.CourseName) = 2;

-- 6. Students enrolled in EITHER Introduction to SQL OR Data Structures
SELECT DISTINCT s.*
FROM Students s
JOIN Enrollments e ON s.StudentID = e.StudentID
JOIN Courses c ON e.CourseID = c.CourseID
WHERE c.CourseName IN ('Introduction to SQL','Data Structures');

-- 7. Average credits of all courses
SELECT AVG(Credits) AS AvgCredits FROM Courses;

-- 8. Maximum salary in Computer Science department
SELECT MAX(i.Salary) AS MaxSalary
FROM Instructors i
JOIN Departments d ON i.DepartmentID = d.DepartmentID
WHERE d.DepartmentName = 'Computer Science';

-- 9. Number of students in each department
SELECT d.DepartmentName, COUNT(DISTINCT e.StudentID) AS StudentCount
FROM Departments d
JOIN Courses c ON d.DepartmentID = c.DepartmentID
JOIN Enrollments e ON c.CourseID = e.CourseID
GROUP BY d.DepartmentName;

-- 10. INNER JOIN: students and their courses
SELECT s.FirstName, s.LastName, c.CourseName
FROM Students s
INNER JOIN Enrollments e ON s.StudentID = e.StudentID
INNER JOIN Courses c ON e.CourseID = c.CourseID;

-- 11. LEFT JOIN: all students and their courses (if any)
SELECT s.FirstName, s.LastName, c.CourseName
FROM Students s
LEFT JOIN Enrollments e ON s.StudentID = e.StudentID
LEFT JOIN Courses c ON e.CourseID = c.CourseID;

-- 12. Subquery: students in courses with more than 10 students
SELECT *
FROM Students
WHERE StudentID IN (
    SELECT StudentID
    FROM Enrollments
    WHERE CourseID IN (
        SELECT CourseID
        FROM Enrollments
        GROUP BY CourseID
        HAVING COUNT(StudentID) > 10
    )
);

-- 13. Extract year from EnrollmentDate
SELECT StudentID, YEAR(EnrollmentDate) AS EnrollmentYear
FROM Students;

-- 14. Concatenate instructor first and last name
SELECT CONCAT(FirstName,' ',LastName) AS InstructorName
FROM Instructors;

-- 15. Running total of students enrolled per course
SELECT CourseID,
       COUNT(StudentID) OVER (ORDER BY CourseID) AS RunningTotal
FROM Enrollments;

-- 16. Label students as Senior or Junior
SELECT StudentID, FirstName, LastName,
CASE
    WHEN EnrollmentDate <= DATE_SUB(CURDATE(), INTERVAL 4 YEAR)
    THEN 'Senior'
    ELSE 'Junior'
END AS Status
FROM Students;




---------------------------------------------
------------------- RESULTS -----------------
---------------------------------------------





+-----------+-----------+----------+----------------------+------------+----------------+
| StudentID | FirstName | LastName | Email                | BirthDate  | EnrollmentDate |
+-----------+-----------+----------+----------------------+------------+----------------+
|         1 | John      | Doe      | john.doe@email.com   | 2000-01-15 | 2022-08-01     |
|         2 | Jane      | Smith    | jane.smith@email.com | 1990-05-25 | 2021-08-01     |
+-----------+-----------+----------+----------------------+------------+----------------+
2 rows in set (0.011 sec)

+----------+---------------------+--------------+---------+
| CourseID | CourseName          | DepartmentID | Credits |
+----------+---------------------+--------------+---------+
|      101 | Introduction to SQL |            1 |       3 |
|      102 | Data Structures     |            2 |       4 |
+----------+---------------------+--------------+---------+
2 rows in set (0.001 sec)

+--------------+-----------+----------+----------------+
| EnrollmentID | StudentID | CourseID | EnrollmentDate |
+--------------+-----------+----------+----------------+
|            1 |         1 |      101 | 2022-08-01     |
|            2 |         2 |      102 | 2021-08-01     |
+--------------+-----------+----------+----------------+
2 rows in set (0.001 sec)

+--------------+-----------+----------+------------------------+--------------+--------+
| InstructorID | FirstName | LastName | Email                  | DepartmentID | Salary |
+--------------+-----------+----------+------------------------+--------------+--------+
|            1 | Alice     | Johnson  | alice.johnson@univ.com |            1 |   NULL |
|            2 | Bob       | Lee      | bob.lee@univ.com       |            2 |   NULL |
+--------------+-----------+----------+------------------------+--------------+--------+
2 rows in set (0.002 sec)

+--------------+------------------+
| DepartmentID | DepartmentName   |
+--------------+------------------+
|            1 | Computer Science |
|            2 | Mathematics      |
+--------------+------------------+
2 rows in set (0.001 sec)

Query OK, 0 rows affected (0.001 sec)

Query OK, 1 row affected (0.008 sec)

+-----------+-----------+----------+----------------------+------------+----------------+
| StudentID | FirstName | LastName | Email                | BirthDate  | EnrollmentDate |
+-----------+-----------+----------+----------------------+------------+----------------+
|         1 | John      | Doe      | john.doe@email.com   | 2000-01-15 | 2022-08-01     |
|         2 | Jane      | Smith    | jane.smith@email.com | 1990-05-25 | 2021-08-01     |
|         3 | Mark      | Taylor   | mark@email.com       | 1999-02-10 | 2023-01-10     |
+-----------+-----------+----------+----------------------+------------+----------------+
3 rows in set (0.001 sec)

Query OK, 1 row affected (0.019 sec)
Rows matched: 1  Changed: 1  Warnings: 0

Query OK, 1 row affected (0.010 sec)

Query OK, 0 rows affected (0.001 sec)

Empty set (0.009 sec)

Query OK, 0 rows affected (0.000 sec)

+----------+-----------------+--------------+---------+
| CourseID | CourseName      | DepartmentID | Credits |
+----------+-----------------+--------------+---------+
|      102 | Data Structures |            2 |       4 |
+----------+-----------------+--------------+---------+
1 row in set (0.003 sec)

Query OK, 0 rows affected (0.000 sec)

Empty set (0.017 sec)

Query OK, 0 rows affected (0.001 sec)

Empty set (0.008 sec)

Query OK, 0 rows affected (0.000 sec)

+-----------+-----------+----------+----------------------+------------+----------------+
| StudentID | FirstName | LastName | Email                | BirthDate  | EnrollmentDate |
+-----------+-----------+----------+----------------------+------------+----------------+
|         1 | John      | Doe      | john.doe@email.com   | 2000-01-15 | 2022-08-01     |
|         2 | Jane      | Smith    | jane.smith@email.com | 1990-05-25 | 2021-08-01     |
+-----------+-----------+----------+----------------------+------------+----------------+
2 rows in set (0.003 sec)

Query OK, 0 rows affected (0.001 sec)

+------------+
| AvgCredits |
+------------+
|     3.5000 |
+------------+
1 row in set (0.001 sec)

Query OK, 0 rows affected (0.000 sec)

+-----------+
| MaxSalary |
+-----------+
|      NULL |
+-----------+
1 row in set (0.002 sec)

Query OK, 0 rows affected (0.000 sec)

+------------------+--------------+
| DepartmentName   | StudentCount |
+------------------+--------------+
| Computer Science |            1 |
| Mathematics      |            1 |
+------------------+--------------+
2 rows in set (0.002 sec)

Query OK, 0 rows affected (0.001 sec)

+-----------+----------+---------------------+
| FirstName | LastName | CourseName          |
+-----------+----------+---------------------+
| John      | Doe      | Introduction to SQL |
| Jane      | Smith    | Data Structures     |
+-----------+----------+---------------------+
2 rows in set (0.002 sec)

Query OK, 0 rows affected (0.001 sec)

+-----------+----------+---------------------+
| FirstName | LastName | CourseName          |
+-----------+----------+---------------------+
| John      | Doe      | Introduction to SQL |
| Jane      | Smith    | Data Structures     |
+-----------+----------+---------------------+
2 rows in set (0.005 sec)

Query OK, 0 rows affected (0.000 sec)

Empty set (0.004 sec)

Query OK, 0 rows affected (0.000 sec)

+-----------+----------------+
| StudentID | EnrollmentYear |
+-----------+----------------+
|         1 |           2022 |
|         2 |           2021 |
+-----------+----------------+
2 rows in set (0.002 sec)

Query OK, 0 rows affected (0.001 sec)

+----------------+
| InstructorName |
+----------------+
| Alice Johnson  |
| Bob Lee        |
+----------------+
2 rows in set (0.005 sec)

Query OK, 0 rows affected (0.000 sec)

+----------+--------------+
| CourseID | RunningTotal |
+----------+--------------+
|      101 |            1 |
|      102 |            2 |
+----------+--------------+
2 rows in set (0.005 sec)

Query OK, 0 rows affected (0.001 sec)

+-----------+-----------+----------+--------+
| StudentID | FirstName | LastName | Status |
+-----------+-----------+----------+--------+
|         1 | John      | Doe      | Junior |
|         2 | Jane      | Smith    | Senior |
+-----------+-----------+----------+--------+
2 rows in set (0.004 sec)
