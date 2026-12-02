-- 16 | Triggers react to row changes; events perform scheduled tasks.
-- All writes are confined to the synthetic lab. No server-wide setting is changed.
USE workforce_sql_lab;
DROP EVENT IF EXISTS refresh_payroll_monitor;
DROP TRIGGER IF EXISTS audit_compensation_insert;
DROP TABLE IF EXISTS compensation_audit;
DROP TABLE IF EXISTS payroll_monitor;

CREATE TABLE compensation_audit (
    audit_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    employee_id INT UNSIGNED NOT NULL,
    recorded_salary DECIMAL(10,2) NOT NULL,
    recorded_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

DELIMITER $$
CREATE TRIGGER audit_compensation_insert AFTER INSERT ON compensation
FOR EACH ROW
BEGIN
    INSERT INTO compensation_audit (employee_id, recorded_salary)
    VALUES (NEW.employee_id, NEW.annual_salary);
END$$
DELIMITER ;

-- Test the trigger with the new hire (ID 24) and roll back both InnoDB writes.
START TRANSACTION;
INSERT INTO compensation VALUES (24, 3, 'Operations Trainee', 34000, 0);
SELECT employee_id, 
       recorded_salary 
FROM compensation_audit 
WHERE employee_id = 24;
ROLLBACK;

-- Both counts should be zero after rollback; the seed remains unchanged.
SELECT COUNT(*) AS new_pay_rows_after_rollback 
FROM compensation 
WHERE employee_id = 24;

SELECT COUNT(*) AS audit_rows_after_rollback 
FROM compensation_audit 
WHERE employee_id = 24;

-- A fixed-size monitor records aggregate payroll without deleting employee data.
CREATE TABLE payroll_monitor (
    monitor_id INT PRIMARY KEY,
    paid_headcount INT UNSIGNED NOT NULL,
    total_base_pay DECIMAL(14,2) NOT NULL,
    refreshed_at DATETIME NULL
) ENGINE=InnoDB;
INSERT INTO payroll_monitor VALUES (1, 0, 0, NULL);

-- Run the event's logic manually once to demonstrate its observable effect.
UPDATE payroll_monitor
SET paid_headcount = (SELECT COUNT(*) FROM compensation),
    total_base_pay = (SELECT COALESCE(SUM(annual_salary), 0) FROM compensation),
    refreshed_at = CURRENT_TIMESTAMP
WHERE monitor_id = 1;
SELECT * FROM payroll_monitor;

-- Create the event DISABLED: scheduling is opt-in and requires EVENT privilege.
-- Enabling the event requires an already enabled server Event Scheduler.
DELIMITER $$
CREATE EVENT refresh_payroll_monitor
ON SCHEDULE EVERY 1 DAY STARTS CURRENT_TIMESTAMP + INTERVAL 1 DAY
ON COMPLETION PRESERVE
DISABLE
DO
BEGIN
    UPDATE payroll_monitor
    SET paid_headcount = (SELECT COUNT(*) FROM compensation),
        total_base_pay = (SELECT COALESCE(SUM(annual_salary), 0) FROM compensation),
        refreshed_at = CURRENT_TIMESTAMP
    WHERE monitor_id = 1;
END$$
DELIMITER ;

SHOW VARIABLES LIKE 'event_scheduler';
SHOW EVENTS FROM workforce_sql_lab;
-- Optional (only in your own lab): ALTER EVENT refresh_payroll_monitor ENABLE;
-- To stop it: ALTER EVENT refresh_payroll_monitor DISABLE;
-- To remove it: DROP EVENT IF EXISTS refresh_payroll_monitor;