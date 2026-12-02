-- 10 | CASE: derive categories and calculate a hypothetical pay review.
USE workforce_sql_lab;

SELECT employee_id, 
       annual_salary,
       CASE WHEN annual_salary < 50000 THEN 'Band A'
            WHEN annual_salary BETWEEN 50000 AND 74999.99 THEN 'Band B'
            ELSE 'Band C' END AS pay_band
FROM compensation 
ORDER BY annual_salary, employee_id;

-- Illustrative raises, not actual payroll updates. All boundary values covered.
SELECT employee_id, 
       annual_salary,
       ROUND(annual_salary * CASE WHEN annual_salary < 50000 THEN 1.06
                                  WHEN annual_salary < 75000 THEN 1.04
                                  ELSE 1.02 END, 2) AS proposed_salary,
       ROUND(annual_salary * bonus_pct / 100, 2) AS existing_bonus_amount,
       CASE WHEN department_id IS NULL THEN 'Allocation pending'
            WHEN bonus_pct = 0 THEN 'No scheduled bonus'
            ELSE 'Bonus scheduled' END AS review_status
FROM compensation 
ORDER BY employee_id;