-- 06 | LIMIT, offset-based pagination and aliases.
USE workforce_sql_lab;

SELECT employee_id, 
    first_name, 
    last_name 
FROM employees 
ORDER BY employee_id 
LIMIT 5;

-- Five highest salaries; unique ID resolves salary ties deterministically.
SELECT employee_id, 
    annual_salary 
FROM compensation 
ORDER BY annual_salary DESC, employee_id 
LIMIT 5;

-- Both offset forms skip five rows and return the next five.
SELECT employee_id, 
    annual_salary 
FROM compensation 
ORDER BY annual_salary DESC, employee_id 
LIMIT 5, 5;

SELECT employee_id, 
    annual_salary 
FROM compensation 
ORDER BY annual_salary DESC, employee_id 
LIMIT 5 OFFSET 5;

SELECT c.department_id AS department, 
    ROUND(AVG(c.annual_salary), 2) AS avg_salary
FROM compensation AS c 
WHERE c.department_id IS NOT NULL
GROUP BY c.department_id 
HAVING avg_salary >= 55000 
ORDER BY avg_salary DESC;

-- AS is optional for aliases but explicit AS improves readability.
SELECT city office_city, 
    COUNT(*) headcount 
FROM employees 
GROUP BY city 
ORDER BY headcount DESC, office_city;