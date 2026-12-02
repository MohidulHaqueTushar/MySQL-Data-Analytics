-- 01 | Build a standalone fictional workforce database (MySQL 8.0+).
-- WARNING: rerunning this script resets ONLY workforce_sql_lab, including its tables.
-- All employees, compensation figures and training records are synthetic.
DROP DATABASE IF EXISTS workforce_sql_lab;
CREATE DATABASE workforce_sql_lab CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE workforce_sql_lab;

-- A department may have no employees. AUTO_INCREMENT supplies its identifier.
CREATE TABLE departments (
    department_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    department_name VARCHAR(80) NOT NULL UNIQUE,
    office_city VARCHAR(60) NOT NULL,
    annual_payroll_budget DECIMAL(12,2) NOT NULL,
    CHECK (annual_payroll_budget > 0)
) ENGINE=InnoDB;

-- The self-referencing foreign key models reporting relationships.
CREATE TABLE employees (
    employee_id INT UNSIGNED PRIMARY KEY,
    employee_code VARCHAR(20) NOT NULL UNIQUE,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    city VARCHAR(60) NOT NULL,
    employment_type VARCHAR(20) NOT NULL,
    hire_date DATE NOT NULL,
    manager_id INT UNSIGNED NULL,
    FOREIGN KEY (manager_id) REFERENCES employees(employee_id),
    CHECK (employment_type IN ('Full-time', 'Part-time', 'Contract'))
) ENGINE=InnoDB;

-- Compensation is separate from the employee directory: a new hire can have
-- no salary record yet, and a salary record may await department allocation.
CREATE TABLE compensation (
    employee_id INT UNSIGNED PRIMARY KEY,
    department_id INT UNSIGNED NULL,
    job_title VARCHAR(80) NOT NULL,
    annual_salary DECIMAL(10,2) NOT NULL,
    bonus_pct DECIMAL(5,2) NOT NULL DEFAULT 0,
    FOREIGN KEY (employee_id) REFERENCES employees(employee_id),
    FOREIGN KEY (department_id) REFERENCES departments(department_id),
    CHECK (annual_salary > 0),
    CHECK (bonus_pct BETWEEN 0 AND 100)
) ENGINE=InnoDB;

CREATE TABLE training_enrollments (
    enrollment_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    employee_id INT UNSIGNED NOT NULL,
    course_name VARCHAR(100) NOT NULL,
    enrollment_date DATE NOT NULL,
    training_status VARCHAR(20) NOT NULL,
    FOREIGN KEY (employee_id) REFERENCES employees(employee_id),
    UNIQUE (employee_id, course_name),
    CHECK (training_status IN ('Enrolled', 'Completed'))
) ENGINE=InnoDB;

INSERT INTO departments (department_name, office_city, annual_payroll_budget) VALUES
    ('Engineering', 'Berlin', 340000.00),
    ('Data and Analytics', 'Leipzig', 290000.00),
    ('Operations', 'Chemnitz', 215000.00),
    ('Customer Success', 'Berlin', 205000.00),
    ('Finance', 'Dresden', 180000.00),
    ('People and Culture', 'Leipzig', 170000.00),
    ('Research Lab', 'Dresden', 120000.00);

-- Insert managers first so their IDs are valid foreign-key references.
INSERT INTO employees VALUES
    (1, 'WF-BER-001', 'Mira', 'Keller', 'Berlin', 'Full-time', '2018-03-12', NULL),
    (2, 'WF-LEI-002', 'Daniel', 'Sen', 'Leipzig', 'Full-time', '2019-07-01', NULL),
    (3, 'WF-CHE-003', 'Nadia', 'Weber', 'Chemnitz', 'Full-time', '2017-11-06', NULL),
    (4, 'WF-BER-004', 'Jonas', 'Malik', 'Berlin', 'Full-time', '2020-02-17', NULL),
    (5, 'WF-DRE-005', 'Lina', 'Voss', 'Dresden', 'Full-time', '2018-08-20', NULL),
    (6, 'WF-LEI-006', 'Omar', 'Beck', 'Leipzig', 'Full-time', '2021-01-11', NULL);

INSERT INTO employees VALUES
    (7, 'WF-BER-007', 'Amira', 'Hahn', 'Berlin', 'Full-time', '2022-05-09', 1),
    (8, 'WF-BER-008', 'Leo', 'Sato', 'Berlin', 'Full-time', '2023-02-06', 1),
    (9, 'WF-BER-009', 'Eva', 'Berg', 'Berlin', 'Full-time', '2023-02-06', 1),
    (10, 'WF-LEI-010', 'Aria', 'Khan', 'Leipzig', 'Full-time', '2022-09-19', 2),
    (11, 'WF-LEI-011', 'Felix', 'Costa', 'Leipzig', 'Full-time', '2024-01-08', 2),
    (12, 'WF-LEI-012', 'Mira', 'Das', 'Leipzig', 'Part-time', '2024-06-03', 2),
    (13, 'WF-CHE-013', 'Noah', 'Fischer', 'Chemnitz', 'Full-time', '2021-04-12', 3),
    (14, 'WF-CHE-014', 'Sara', 'Ito', 'Chemnitz', 'Contract', '2025-03-10', 3),
    (15, 'WF-CHE-015', 'Anton', 'Reed', 'Chemnitz', 'Part-time', '2023-10-02', 3),
    (16, 'WF-BER-016', 'Ella', 'Patel', 'Berlin', 'Full-time', '2022-08-15', 4),
    (17, 'WF-BER-017', 'Amir', 'Wolff', 'Berlin', 'Part-time', '2024-02-12', 4),
    (18, 'WF-BER-018', 'Sofia', 'Ng', 'Berlin', 'Contract', '2025-06-02', 4),
    (19, 'WF-DRE-019', 'Hana', 'Meier', 'Dresden', 'Full-time', '2021-11-15', 5),
    (20, 'WF-DRE-020', 'Luis', 'Roth', 'Dresden', 'Full-time', '2024-04-08', 5),
    (21, 'WF-LEI-021', 'Anya', 'Roy', 'Leipzig', 'Full-time', '2023-01-09', 6),
    (22, 'WF-LEI-022', 'Ben', 'Ali', 'Leipzig', 'Part-time', '2025-01-13', 6),
    (23, 'WF-DRE-023', 'Zara', 'Klein', 'Dresden', 'Contract', '2025-09-01', NULL),
    (24, 'WF-CHE-024', 'Iris', 'Kim', 'Chemnitz', 'Full-time', '2025-12-01', 3);

-- Salary ties, boundary values, zero bonuses and an unallocated department
-- are deliberate examples for ranking, CASE, NULL and outer-join exercises.
INSERT INTO compensation VALUES
    (1, 1, 'Engineering Manager', 96000, 12),
    (2, 2, 'Analytics Manager', 88000, 10),
    (3, 3, 'Operations Manager', 72000, 8),
    (4, 4, 'Customer Success Manager', 70000, 8),
    (5, 5, 'Finance Manager', 82000, 10),
    (6, 6, 'People Manager', 69000, 7),
    (7, 1, 'Software Engineer', 60000, 8),
    (8, 1, 'Software Engineer', 68000, 5),
    (9, 1, 'QA Engineer', 68000, 5),
    (10, 2, 'Data Scientist', 76000, 8),
    (11, 2, 'Data Analyst', 62000, 5),
    (12, 2, 'Data Analyst', 36000, 3),
    (13, 3, 'Logistics Specialist', 54000, 4),
    (14, 3, 'Process Analyst', 50000, 0),
    (15, 3, 'Operations Assistant', 28000, 2),
    (16, 4, 'Account Specialist', 58000, 6),
    (17, 4, 'Support Associate', 32000, 2),
    (18, 4, 'Support Associate', 42000, 0),
    (19, 5, 'Financial Analyst', 64000, 6),
    (20, 5, 'Accountant', 52000, 4),
    (21, 6, 'Talent Specialist', 56000, 5),
    (22, 6, 'HR Assistant', 30000, 2),
    (23, NULL, 'Project Consultant', 65000, 0);
-- Employee 24 intentionally has no compensation record; Research Lab is vacant.

INSERT INTO training_enrollments (employee_id, course_name, enrollment_date, training_status) VALUES
    (7, 'Cloud Fundamentals', '2025-04-07', 'Completed'),
    (8, 'SQL for Reporting', '2025-04-07', 'Completed'),
    (8, 'Cloud Fundamentals', '2025-07-14', 'Enrolled'),
    (10, 'SQL for Reporting', '2025-04-07', 'Completed'),
    (11, 'Data Governance', '2025-07-14', 'Enrolled'),
    (13, 'Data Governance', '2025-07-14', 'Completed'),
    (15, 'SQL for Reporting', '2025-10-06', 'Enrolled'),
    (16, 'Customer Analytics', '2025-10-06', 'Completed'),
    (19, 'SQL for Reporting', '2025-10-06', 'Enrolled'),
    (22, 'Data Governance', '2025-10-06', 'Enrolled'),
    (24, 'New Hire Orientation', '2025-12-01', 'Enrolled');