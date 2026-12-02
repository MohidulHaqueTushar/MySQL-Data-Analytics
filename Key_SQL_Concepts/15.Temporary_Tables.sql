-- 15 | Temporary tables are private to the current database connection.
-- Run every statement in this file in the same session.
USE workforce_sql_lab;
DROP TEMPORARY TABLE IF EXISTS training_review;
DROP TEMPORARY TABLE IF EXISTS high_pay_snapshot;

-- Explicit schema: working shortlist for training follow-up.
CREATE TEMPORARY TABLE training_review (
    employee_id INT UNSIGNED PRIMARY KEY,
    review_note VARCHAR(100) NOT NULL
);
INSERT INTO training_review VALUES (11, 'Confirm governance course date'), (24, 'Complete orientation');
SELECT e.employee_code, 
       e.first_name, 
       t.review_note 
FROM training_review AS t
JOIN employees AS e 
    ON t.employee_id = e.employee_id 
ORDER BY e.employee_id;

-- CREATE TEMPORARY TABLE ... SELECT copies a result into a session-local snapshot.
CREATE TEMPORARY TABLE high_pay_snapshot AS
SELECT employee_id, 
       department_id, 
       annual_salary 
FROM compensation 
WHERE annual_salary >= 65000;

SELECT * 
FROM high_pay_snapshot 
ORDER BY annual_salary DESC, employee_id;

SELECT department_id, 
       COUNT(*) AS high_pay_count 
FROM high_pay_snapshot 
GROUP BY department_id;

-- Clean up explicitly; closing the session would also remove both tables.
DROP TEMPORARY TABLE training_review;
DROP TEMPORARY TABLE high_pay_snapshot;