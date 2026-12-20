-- File: 10_data_validation_queries.sql
-- Purpose: Check data quality and catch existing inconsistencies across tables.
-- Note: Constraints PREVENT bad data on insert; these SELECT queries DETECT issues.
-- Run this while connected to: employee_attendance_payroll

-- V1: Missing attendance records in October 2026
-- (Finds employees who are missing one or more scheduled October working days)
WITH oct_dates AS (
    SELECT DISTINCT attendance_date
    FROM attendance
    WHERE attendance_date >= '2026-10-01'
      AND attendance_date <  '2026-11-01'
)
SELECT e.employee_name,
       d.attendance_date AS missing_date
FROM employees e
CROSS JOIN oct_dates d
LEFT JOIN attendance a
    ON e.employee_id = a.employee_id
   AND a.attendance_date = d.attendance_date
WHERE a.attendance_id IS NULL
ORDER BY e.employee_name, d.attendance_date;

-- V2: Audit check for duplicate attendance entries
-- (Returns 0 rows because UNIQUE(employee_id, attendance_date) prevents duplicates)
SELECT employee_id,
       attendance_date,
       COUNT(*) AS entry_count
FROM attendance
GROUP BY employee_id, attendance_date
HAVING COUNT(*) > 1;

-- V3: Audit check for invalid check-in / check-out times on Present days
-- (Returns 0 rows because chk_attendance_times enforces check_out > check_in)
SELECT attendance_id,
       employee_id,
       attendance_date,
       check_in,
       check_out
FROM attendance
WHERE attendance_status = 'Present'
  AND (check_in IS NULL OR check_out IS NULL OR check_out <= check_in);

-- V4: Audit check for invalid leave date ranges or non-positive leave days
-- (Returns 0 rows because chk_leave_dates and CHECK (leave_days > 0) block them)
SELECT leave_id,
       employee_id,
       start_date,
       end_date,
       leave_days
FROM leave_records
WHERE end_date < start_date
   OR leave_days <= 0;

-- V5: Leave vs Attendance conflict (Approved leave marked Present or Absent)
SELECT e.employee_name,
       a.attendance_date,
       a.attendance_status,
       l.leave_type
FROM leave_records l
JOIN employees e ON l.employee_id = e.employee_id
JOIN attendance a
    ON l.employee_id = a.employee_id
   AND a.attendance_date BETWEEN l.start_date AND l.end_date
WHERE l.leave_status = 'Approved'
  AND a.attendance_status IN ('Present', 'Absent')
ORDER BY a.attendance_date;

-- V6: Audit check for negative salary or overtime values
-- (Returns 0 rows because CHECK (>= 0) prevents negative money values)
SELECT employee_id, employee_name, monthly_basic_salary, monthly_allowances, overtime_rate
FROM employees
WHERE monthly_basic_salary < 0
   OR monthly_allowances < 0
   OR overtime_rate < 0;

-- V7: Payroll records with mismatched paid_days
-- (Simple shortcut using our Part 9 view)
SELECT employee_name,
       recorded_paid_days,
       expected_paid_days
FROM payroll_validation_report
WHERE recorded_paid_days <> expected_paid_days;

-- V8: Payroll records with salary discrepancies
-- (Simple shortcut using our Part 9 view)
SELECT employee_name,
       recorded_net_salary,
       expected_net_salary,
       (recorded_net_salary - expected_net_salary) AS difference
FROM payroll_validation_report
WHERE validation_status = 'Discrepancy';
