-- 14 | Stored routines: reuse parameterized queries. Use MySQL CLI or Workbench.
USE workforce_sql_lab;
DROP PROCEDURE IF EXISTS list_unallocated_pay;
DROP PROCEDURE IF EXISTS department_report;
DROP PROCEDURE IF EXISTS employees_above_salary;

-- A simple procedure has one statement and needs no custom delimiter.
CREATE PROCEDURE list_unallocated_pay()
SELECT employee_id, 
       job_title, 
       annual_salary 
FROM compensation 
WHERE department_id IS NULL;
CALL list_unallocated_pay();

-- A compound routine returns a summary and a detailed roster.
DELIMITER $$
CREATE PROCEDURE department_report(IN p_department_id INT UNSIGNED)
BEGIN
    SELECT d.department_name, 
           COUNT(c.employee_id) AS paid_headcount,
           COALESCE(SUM(c.annual_salary), 0) AS total_payroll
    FROM departments AS d 
    LEFT JOIN compensation AS c 
        ON d.department_id = c.department_id
    WHERE d.department_id = p_department_id 
    GROUP BY d.department_id, d.department_name;

    SELECT e.employee_code, 
           e.first_name, 
           c.job_title, 
           c.annual_salary
    FROM compensation AS c 
    JOIN employees AS e 
        ON c.employee_id = e.employee_id
    WHERE c.department_id = p_department_id 
    ORDER BY c.annual_salary DESC, e.employee_id;
END$$

CREATE PROCEDURE employees_above_salary(IN p_min_salary DECIMAL(10,2))
BEGIN
    IF p_min_salary IS NULL OR p_min_salary < 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Minimum salary must be nonnegative';
    END IF;
    SELECT employee_id, 
           job_title, 
           annual_salary 
    FROM compensation
    WHERE annual_salary >= p_min_salary 
    ORDER BY annual_salary DESC, employee_id;
END$$
DELIMITER ;

CALL department_report(1);
CALL department_report(7); -- vacant department: zero paid employees
CALL employees_above_salary(75000);