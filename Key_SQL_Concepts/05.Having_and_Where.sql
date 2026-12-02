-- 05 | WHERE filters input rows; HAVING filters aggregated groups.
USE workforce_sql_lab;

-- Which cities have at least five registered employees?
SELECT city, 
    COUNT(*) AS headcount 
FROM employees
GROUP BY city 
HAVING COUNT(*) >= 5 
ORDER BY headcount DESC, city;

-- First restrict to non-manager positions, then compare department averages.
SELECT department_id, 
    ROUND(AVG(annual_salary), 2) AS average_base_salary,
    COUNT(*) AS non_manager_count
FROM compensation
WHERE job_title NOT LIKE '%Manager%' AND department_id IS NOT NULL
GROUP BY department_id
HAVING AVG(annual_salary) >= 45000 AND COUNT(*) >= 2
ORDER BY average_base_salary DESC;