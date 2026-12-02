-- 07 | Join matching keys; outer joins also preserve unmatched rows.
USE workforce_sql_lab;

-- INNER JOIN: only employees with a compensation record (23 rows).
SELECT employees.employee_id, 
    employees.first_name, 
    compensation.annual_salary
FROM employees 
INNER JOIN compensation 
    ON employees.employee_id = compensation.employee_id;

-- The same relationship with concise table aliases.
SELECT e.employee_code, 
    e.first_name, 
    c.job_title, 
    c.annual_salary
FROM employees AS e 
JOIN compensation AS c 
    ON e.employee_id = c.employee_id
ORDER BY e.employee_id;

-- LEFT JOIN: all employees, including Iris (ID 24), whose salary is missing.
SELECT e.employee_id, 
    e.first_name, 
    c.annual_salary
FROM employees AS e 
LEFT OUTER JOIN compensation AS c 
    ON e.employee_id = c.employee_id
ORDER BY e.employee_id;

-- RIGHT JOIN: preserve every department, including the unstaffed Research Lab.
SELECT d.department_name, 
    c.employee_id, 
    c.job_title
FROM compensation AS c 
RIGHT OUTER JOIN departments AS d 
    ON c.department_id = d.department_id
ORDER BY d.department_id, c.employee_id;

-- Find employees awaiting a compensation record (anti-join).
SELECT e.employee_id, 
    e.first_name 
FROM employees AS e
LEFT JOIN compensation AS c 
    ON e.employee_id = c.employee_id 
WHERE c.employee_id IS NULL;

-- SELF JOIN: link each worker to their actual manager, not an adjacent ID.
SELECT e.employee_code, 
    CONCAT(e.first_name, ' ', e.last_name) AS employee_name,
    CONCAT(m.first_name, ' ', m.last_name) AS manager_name
FROM employees AS e 
LEFT JOIN employees AS m 
    ON e.manager_id = m.employee_id
ORDER BY e.employee_id;

-- Three-table join: preserve employees without pay or assigned departments.
SELECT e.employee_id, 
    e.first_name, 
    c.job_title, 
    c.annual_salary, 
    d.department_name
FROM employees AS e
LEFT JOIN compensation AS c 
    ON e.employee_id = c.employee_id
LEFT JOIN departments AS d 
    ON c.department_id = d.department_id
ORDER BY e.employee_id;