-- 03 | WHERE: compare values and combine row-level conditions.
USE workforce_sql_lab;

SELECT employee_id, first_name, city 
FROM employees 
WHERE city = 'Leipzig';

SELECT employee_id, annual_salary 
FROM compensation 
WHERE annual_salary >= 65000;

SELECT employee_id, annual_salary 
FROM compensation 
WHERE annual_salary < 50000;

SELECT * 
FROM employees 
WHERE employment_type = 'Part-time';

SELECT * 
FROM employees 
WHERE employment_type <> 'Full-time';

SELECT * 
FROM employees 
WHERE hire_date >= '2024-01-01';

-- AND requires both conditions; OR requires at least one; NOT negates a condition.
SELECT * 
FROM employees 
WHERE city = 'Berlin' AND employment_type = 'Full-time';

SELECT * 
FROM employees 
WHERE city = 'Dresden' OR employment_type = 'Contract';

SELECT * 
FROM employees 
WHERE city = 'Chemnitz' AND NOT employment_type = 'Part-time';

SELECT * 
FROM employees
WHERE (city = 'Berlin' AND hire_date >= '2023-01-01') OR employment_type = 'Contract';

-- LIKE: % matches any number of characters; _ matches exactly one character.
SELECT first_name 
FROM employees 
WHERE first_name LIKE '%ir%';

SELECT first_name 
FROM employees 
WHERE first_name LIKE 'A%';

SELECT first_name 
FROM employees 
WHERE first_name LIKE 'A___';

SELECT first_name 
FROM employees 
WHERE first_name LIKE 'A___%';

SELECT employee_code 
FROM employees 
WHERE employee_code LIKE 'WF-BER-%';

-- For DATE columns a range is generally preferable to a text pattern.
SELECT * 
FROM employees 
WHERE hire_date >= '2024-01-01' AND hire_date < '2025-01-01';

-- NULL is tested with IS NULL, not = NULL.
SELECT * 
FROM compensation 
WHERE department_id IS NULL;