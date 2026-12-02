-- 04 | Summarize groups and sort results. Compatible with ONLY_FULL_GROUP_BY.
USE workforce_sql_lab;

SELECT city 
FROM employees 
GROUP BY city;

SELECT employment_type,
       COUNT(*) AS headcount 
FROM employees 
GROUP BY employment_type;

SELECT job_title 
FROM compensation 
GROUP BY job_title;

SELECT job_title, 
    annual_salary, 
    COUNT(*) AS records_at_salary
FROM compensation 
GROUP BY job_title, annual_salary;

SELECT department_id, COUNT(*) AS paid_headcount,
       ROUND(AVG(annual_salary), 2) AS avg_salary,
       MIN(annual_salary) AS min_salary, MAX(annual_salary) AS max_salary,
       SUM(annual_salary) AS base_payroll
FROM compensation 
GROUP BY department_id 
ORDER BY base_payroll DESC, department_id;

SELECT employee_id, 
    first_name, 
    last_name 
FROM employees 
ORDER BY first_name ASC, employee_id;

SELECT employee_id, 
    first_name, 
    last_name 
FROM employees 
ORDER BY first_name DESC, employee_id;

SELECT employee_id, 
    city, 
    hire_date 
FROM employees 
ORDER BY city, hire_date ASC, employee_id;

SELECT employee_id, 
    city, 
    hire_date 
FROM employees 
ORDER BY city, hire_date DESC, employee_id;

-- Later sort keys resolve ties in earlier keys, so a unique ID is useful LAST.
SELECT employee_id, 
    annual_salary, 
    job_title 
FROM compensation 
ORDER BY annual_salary DESC, employee_id;

-- Positional ordering works, but named columns are clearer and more robust.
SELECT city, 
    employment_type, 
    employee_id 
FROM employees 
ORDER BY 1, 2, 3;