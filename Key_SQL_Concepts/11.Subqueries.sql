-- 11 | Subqueries in WHERE, SELECT and FROM; plus a correlated EXISTS.
USE workforce_sql_lab;

-- Find employees in the Data and Analytics department.
SELECT employee_id, 
    first_name, 
    last_name 
FROM employees
WHERE employee_id IN (
    SELECT c.employee_id 
    FROM compensation AS c 
    JOIN departments AS d
        ON c.department_id = d.department_id 
    WHERE d.department_name = 'Data and Analytics'
);

-- Scalar subquery: compare every base salary with the overall average.
SELECT employee_id, 
       annual_salary,
       (SELECT ROUND(AVG(annual_salary), 2) 
        FROM compensation) AS company_avg_salary
FROM compensation 
ORDER BY employee_id;

SELECT employee_id, 
    annual_salary 
FROM compensation
WHERE annual_salary > (SELECT AVG(annual_salary) FROM compensation);

-- A derived table summarizes payroll per department, then averages those totals.
-- This is an unweighted mean of staffed departments, excluding unallocated pay.
SELECT ROUND(AVG(dept_payroll), 2) AS mean_department_payroll
FROM (SELECT department_id, 
             SUM(annual_salary) AS dept_payroll
      FROM compensation 
      WHERE department_id IS NOT NULL 
      GROUP BY department_id) AS dept_totals;

-- EXISTS: at least one completed training course, without duplicating employees.
SELECT e.employee_id, 
       e.first_name 
FROM employees AS e
WHERE EXISTS (SELECT 1 
              FROM training_enrollments AS t
              WHERE t.employee_id = e.employee_id AND t.training_status = 'Completed');