-- 12 | Windows retain original rows; GROUP BY produces one row per group.
USE workforce_sql_lab;

SELECT department_id, 
    ROUND(AVG(annual_salary), 2) AS avg_salary
FROM compensation 
WHERE department_id IS NOT NULL 
GROUP BY department_id;

SELECT c.employee_id, 
    e.first_name, 
    c.department_id, 
    c.annual_salary,
    ROUND(AVG(c.annual_salary) OVER (PARTITION BY c.department_id), 2) AS dept_avg_salary
FROM compensation AS c 
JOIN employees AS e 
    ON c.employee_id = e.employee_id
WHERE c.department_id IS NOT NULL 
ORDER BY c.department_id, c.employee_id;

-- Running sum ordered by hire date, with unique ID to resolve same-day hires.
SELECT c.department_id, 
       e.employee_id, 
       e.hire_date, 
       c.annual_salary,
       SUM(c.annual_salary) OVER (PARTITION BY c.department_id
                                  ORDER BY e.hire_date, 
                                           e.employee_id ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS running_payroll
FROM compensation AS c 
JOIN employees AS e 
    ON c.employee_id = e.employee_id
WHERE c.department_id IS NOT NULL 
ORDER BY c.department_id, e.hire_date, e.employee_id;

-- ROW_NUMBER is unique; RANK skips ranks after ties; DENSE_RANK does not.
-- Employees 8 and 9 have equal pay in Engineering, illustrating the tie behavior.
SELECT department_id, 
       employee_id, 
       annual_salary,
       ROW_NUMBER() OVER (PARTITION BY department_id ORDER BY annual_salary DESC, employee_id) AS row_num,
       RANK() OVER (PARTITION BY department_id ORDER BY annual_salary DESC) AS salary_rank,
       DENSE_RANK() OVER (PARTITION BY department_id ORDER BY annual_salary DESC) AS dense_salary_rank
FROM compensation 
WHERE department_id IS NOT NULL
ORDER BY department_id, row_num;