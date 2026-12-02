-- 08 | Set operations: result sets must have compatible columns in the same order.
USE workforce_sql_lab;

-- Combine employees registered in payroll and training. UNION removes duplicates.
SELECT employee_id 
FROM compensation
UNION DISTINCT
    SELECT employee_id 
    FROM training_enrollments 
    ORDER BY employee_id;

-- UNION without a modifier also removes duplicate rows.
SELECT employee_id 
FROM compensation
UNION
    SELECT employee_id 
    FROM training_enrollments 
    ORDER BY employee_id;

-- UNION ALL retains every source record, including repeated course enrollments.
SELECT employee_id 
FROM compensation
UNION ALL
    SELECT employee_id 
    FROM training_enrollments 
    ORDER BY employee_id;

-- Combine different HR review categories into a single list.
-- A worker may legitimately have more than one distinct label.
SELECT employee_id, 
    'High base salary' AS review_reason 
FROM compensation 
WHERE annual_salary >= 75000
UNION
    SELECT employee_id, 
    'Training in progress' 
    FROM training_enrollments 
    WHERE training_status = 'Enrolled'
UNION
    SELECT employee_id, 
    'Department pending' 
    FROM compensation 
    WHERE department_id IS NULL
    ORDER BY employee_id, review_reason;