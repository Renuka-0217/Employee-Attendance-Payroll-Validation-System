-- File: 07_payroll_validation_queries.sql
-- Purpose: Compare attendance records with monthly payroll to find salary mismatches.
-- Run this while connected to: employee_attendance_payroll

-- Q22: Count payable days for each employee in October 2026
-- Rule: Payable days = Present days + Paid Leave days
SELECT e.employee_id,
       e.employee_name,
       SUM(CASE WHEN a.attendance_status IN ('Present', 'Paid Leave') THEN 1 ELSE 0 END) AS expected_paid_days
FROM employees e
LEFT JOIN attendance a
    ON e.employee_id = a.employee_id
   AND a.attendance_date >= '2026-10-01'
   AND a.attendance_date <  '2026-11-01'
GROUP BY e.employee_id, e.employee_name
ORDER BY e.employee_id;

-- Q23: Find employees whose recorded paid_days do not match attendance
SELECT e.employee_name,
       SUM(CASE WHEN a.attendance_status IN ('Present', 'Paid Leave') THEN 1 ELSE 0 END) AS expected_paid_days,
       p.paid_days AS recorded_paid_days,
       CASE
           WHEN SUM(CASE WHEN a.attendance_status IN ('Present', 'Paid Leave') THEN 1 ELSE 0 END) <> p.paid_days
           THEN 'Mismatch'
           ELSE 'Match'
       END AS paid_days_status
FROM employees e
JOIN payroll p ON e.employee_id = p.employee_id
LEFT JOIN attendance a
    ON e.employee_id = a.employee_id
   AND a.attendance_date >= '2026-10-01'
   AND a.attendance_date <  '2026-11-01'
WHERE p.payroll_month = '2026-10-01'
GROUP BY e.employee_name, p.paid_days
ORDER BY paid_days_status DESC, e.employee_name;

-- Q24: Calculate daily salary rate and expected absence deduction (5 scheduled days in Oct)
WITH att AS (
    SELECT employee_id,
           SUM(CASE WHEN attendance_status IN ('Present', 'Paid Leave') THEN 1 ELSE 0 END) AS expected_paid_days
    FROM attendance
    WHERE attendance_date >= '2026-10-01'
      AND attendance_date <  '2026-11-01'
    GROUP BY employee_id
)
SELECT e.employee_name,
       (e.monthly_basic_salary + e.monthly_allowances) AS gross_salary,
       ROUND((e.monthly_basic_salary + e.monthly_allowances) / 5.0, 2) AS daily_rate,
       (5 - a.expected_paid_days) AS unpaid_days,
       ROUND(((e.monthly_basic_salary + e.monthly_allowances) / 5.0) * (5 - a.expected_paid_days), 2) AS expected_deduction,
       p.salary_deduction AS recorded_deduction
FROM employees e
JOIN att a ON e.employee_id = a.employee_id
JOIN payroll p ON e.employee_id = p.employee_id
WHERE p.payroll_month = '2026-10-01'
ORDER BY e.employee_id;

-- Q25: Main Payroll Validation Report (Expected vs Recorded Net Salary)
WITH att AS (
    SELECT employee_id,
           SUM(CASE WHEN attendance_status IN ('Present', 'Paid Leave') THEN 1 ELSE 0 END) AS expected_paid_days
    FROM attendance
    WHERE attendance_date >= '2026-10-01'
      AND attendance_date <  '2026-11-01'
    GROUP BY employee_id
)
SELECT e.employee_name,
       p.paid_days AS recorded_paid_days,
       a.expected_paid_days,
       p.net_salary AS recorded_net_salary,
       ROUND(
           (e.monthly_basic_salary + e.monthly_allowances)
           - (((e.monthly_basic_salary + e.monthly_allowances) / 5.0) * (5 - a.expected_paid_days))
           + p.overtime_amount
           - p.other_deductions,
           2
       ) AS expected_net_salary,
       CASE
           WHEN p.net_salary <> ROUND(
               (e.monthly_basic_salary + e.monthly_allowances)
               - (((e.monthly_basic_salary + e.monthly_allowances) / 5.0) * (5 - a.expected_paid_days))
               + p.overtime_amount
               - p.other_deductions,
               2
           )
           THEN 'Discrepancy'
           ELSE 'Correct'
       END AS validation_status
FROM employees e
JOIN att a ON e.employee_id = a.employee_id
JOIN payroll p ON e.employee_id = p.employee_id
WHERE p.payroll_month = '2026-10-01'
ORDER BY validation_status DESC, e.employee_name;

-- Q26: Show ONLY employees with a salary discrepancy
WITH att AS (
    SELECT employee_id,
           SUM(CASE WHEN attendance_status IN ('Present', 'Paid Leave') THEN 1 ELSE 0 END) AS expected_paid_days
    FROM attendance
    WHERE attendance_date >= '2026-10-01'
      AND attendance_date <  '2026-11-01'
    GROUP BY employee_id
)
SELECT e.employee_name,
       p.net_salary AS recorded_net_salary,
       ROUND(
           (e.monthly_basic_salary + e.monthly_allowances)
           - (((e.monthly_basic_salary + e.monthly_allowances) / 5.0) * (5 - a.expected_paid_days))
           + p.overtime_amount
           - p.other_deductions,
           2
       ) AS expected_net_salary
FROM employees e
JOIN att a ON e.employee_id = a.employee_id
JOIN payroll p ON e.employee_id = p.employee_id
WHERE p.payroll_month = '2026-10-01'
  AND p.net_salary <> ROUND(
      (e.monthly_basic_salary + e.monthly_allowances)
      - (((e.monthly_basic_salary + e.monthly_allowances) / 5.0) * (5 - a.expected_paid_days))
      + p.overtime_amount
      - p.other_deductions,
      2
  );
