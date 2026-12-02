-- 02 | SELECT: inspect tables, project columns, calculate and remove duplicates.
USE workforce_sql_lab;

SELECT * 
FROM departments;

SELECT employee_code, first_name, last_name, hire_date 
FROM employees;

-- Multiplication and parentheses: annual base pay plus percentage bonus.
SELECT employee_id, annual_salary, bonus_pct,
       ROUND(annual_salary * (1 + bonus_pct / 100), 2) AS annual_total_pay,
       ROUND(annual_salary / 12, 2) AS monthly_base_pay
FROM compensation;

SELECT DISTINCT first_name 
FROM employees 
ORDER BY first_name;

SELECT DISTINCT city 
FROM employees 
ORDER BY city;

-- DISTINCT applies to the complete combination of selected columns.
SELECT DISTINCT city, employment_type 
FROM employees 
ORDER BY city, employment_type;