-- 13 | Common table expressions: named query results scoped to one statement.
USE workforce_sql_lab;

-- Single CTE: compare the payroll of each department against its budget.
WITH dept_payroll AS (
    SELECT department_id, 
           SUM(annual_salary) AS total_salary, 
           COUNT(*) AS paid_headcount
    FROM compensation 
    WHERE department_id IS NOT NULL 
    GROUP BY department_id
)
SELECT d.department_name, 
       p.paid_headcount, 
       p.total_salary, 
       d.annual_payroll_budget,
       d.annual_payroll_budget - p.total_salary AS budget_remaining
FROM dept_payroll AS p 
JOIN departments AS d 
    ON p.department_id = d.department_id
ORDER BY budget_remaining;

-- Two CTEs: recent hires and employees with completed training.
WITH recent_hires AS (
    SELECT employee_id, 
           first_name, 
           hire_date 
    FROM employees 
    WHERE hire_date >= '2023-01-01'
), completed_training AS (
    SELECT employee_id, 
           COUNT(*) AS completed_courses 
    FROM training_enrollments
    WHERE training_status = 'Completed' 
    GROUP BY employee_id
)
SELECT r.employee_id, 
       r.first_name, 
       r.hire_date, 
       t.completed_courses
FROM recent_hires AS r 
JOIN completed_training AS t 
    ON r.employee_id = t.employee_id
ORDER BY r.employee_id;

-- Explicit column names and chained CTEs: top two distinct salary levels per dept.
WITH salary_rankings (dept_id, emp_id, base_pay, pay_rank) AS (
    SELECT department_id, 
           employee_id, 
           annual_salary,
           DENSE_RANK() OVER (PARTITION BY department_id ORDER BY annual_salary DESC)
    FROM compensation 
    WHERE department_id IS NOT NULL
), top_earners AS (
    SELECT dept_id, 
           emp_id, 
           base_pay, 
           pay_rank 
    FROM salary_rankings 
    WHERE pay_rank <= 2
)

SELECT d.department_name, 
       t.emp_id, 
       t.base_pay, 
       t.pay_rank
FROM top_earners AS t 
JOIN departments AS d 
    ON t.dept_id = d.department_id
ORDER BY d.department_id, t.pay_rank, t.emp_id;