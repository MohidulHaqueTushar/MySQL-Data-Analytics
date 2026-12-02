-- 09 | String manipulation using the workforce directory and employee codes.
USE workforce_sql_lab;

-- LENGTH counts bytes; CHAR_LENGTH counts characters.
SELECT employee_id, 
    last_name, 
    LENGTH(last_name) AS bytes, 
    CHAR_LENGTH(last_name) AS characters
FROM employees 
ORDER BY characters, employee_id;

SELECT employee_code, 
    UPPER(city) AS uppercase_city, 
    LOWER(city) AS lowercase_city 
FROM employees;

-- Simulate messy input without changing the source records.
SELECT TRIM('   Data Governance   ') AS both_sides,
       LTRIM('   Data Governance   ') AS left_side,
       RTRIM('   Data Governance   ') AS right_side;

-- Extract the prefix, numeric suffix and office segment from structured IDs.
SELECT employee_code, LEFT(employee_code, 2) AS prefix,
       RIGHT(employee_code, 3) AS sequence_no,
       SUBSTRING(employee_code, 4, 3) AS office_code
FROM employees;

SELECT employee_code, 
    hire_date, 
    SUBSTRING(CAST(hire_date AS CHAR), 6, 2) AS hire_month
FROM employees;

SELECT employee_code, 
    REPLACE(employee_code, '-', '/') AS display_code,
    LOCATE('-', employee_code) AS first_separator_position 
FROM employees;

SELECT employee_id, 
    CONCAT(first_name, ' ', last_name) AS full_name 
FROM employees;