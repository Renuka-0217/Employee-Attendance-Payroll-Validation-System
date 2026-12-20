-- File: 06_overtime_analysis_queries.sql
-- Purpose: Calculate daily/monthly overtime hours, expected overtime payout, and compare with payroll.
-- Run this while connected to: employee_attendance_payroll

-- Q17: Daily working hours and overtime hours (standard shift = 8 hours)
SELECT a.attendance_date,
       e.employee_name,
       a.check_in,
       a.check_out,
       (a.check_out - a.check_in) AS total_worked,
       CASE
           WHEN (a.check_out - a.check_in) > INTERVAL '8 hours'
           THEN (a.check_out - a.check_in) - INTERVAL '8 hours'
           ELSE INTERVAL '0 hours'
       END AS daily_overtime
FROM attendance a
JOIN employees e ON a.employee_id = e.employee_id
WHERE a.attendance_status = 'Present'
ORDER BY a.attendance_date, e.employee_name;

-- Q18: Only days where an employee actually worked overtime (> 8 hours)
SELECT a.attendance_date,
       e.employee_name,
       a.check_in,
       a.check_out,
       (a.check_out - a.check_in) - INTERVAL '8 hours' AS overtime_duration
FROM attendance a
JOIN employees e ON a.employee_id = e.employee_id
WHERE a.attendance_status = 'Present'
  AND (a.check_out - a.check_in) > INTERVAL '8 hours'
ORDER BY overtime_duration DESC;

-- Q19: Total monthly overtime hours per employee (October 2026)
SELECT e.employee_id,
       e.employee_name,
       COALESCE(SUM(
           CASE
               WHEN (a.check_out - a.check_in) > INTERVAL '8 hours'
               THEN EXTRACT(EPOCH FROM ((a.check_out - a.check_in) - INTERVAL '8 hours')) / 3600.0
               ELSE 0
           END
       ), 0) AS calc_overtime_hours
FROM employees e
LEFT JOIN attendance a
    ON e.employee_id = a.employee_id
   AND a.attendance_status = 'Present'
   AND a.attendance_date >= '2026-10-01'
   AND a.attendance_date <  '2026-11-01'
GROUP BY e.employee_id, e.employee_name
ORDER BY calc_overtime_hours DESC, e.employee_name;

-- Q20: Expected overtime payment per employee (October 2026)
SELECT e.employee_name,
       e.overtime_rate,
       ROUND(COALESCE(SUM(
           CASE
               WHEN (a.check_out - a.check_in) > INTERVAL '8 hours'
               THEN EXTRACT(EPOCH FROM ((a.check_out - a.check_in) - INTERVAL '8 hours')) / 3600.0
               ELSE 0
           END
       ), 0), 2) AS calc_overtime_hours,
       ROUND(COALESCE(SUM(
           CASE
               WHEN (a.check_out - a.check_in) > INTERVAL '8 hours'
               THEN EXTRACT(EPOCH FROM ((a.check_out - a.check_in) - INTERVAL '8 hours')) / 3600.0
               ELSE 0
           END
       ), 0) * e.overtime_rate, 2) AS expected_overtime_pay
FROM employees e
LEFT JOIN attendance a
    ON e.employee_id = a.employee_id
   AND a.attendance_status = 'Present'
   AND a.attendance_date >= '2026-10-01'
   AND a.attendance_date <  '2026-11-01'
GROUP BY e.employee_id, e.employee_name, e.overtime_rate
ORDER BY expected_overtime_pay DESC;

-- Q21: Compare expected overtime payment with recorded payroll overtime (October 2026)
WITH ot_calc AS (
    SELECT e.employee_id,
           e.employee_name,
           e.overtime_rate,
           ROUND(COALESCE(SUM(
               CASE
                   WHEN (a.check_out - a.check_in) > INTERVAL '8 hours'
                   THEN EXTRACT(EPOCH FROM ((a.check_out - a.check_in) - INTERVAL '8 hours')) / 3600.0
                   ELSE 0
               END
           ), 0), 2) AS calc_ot_hours
    FROM employees e
    LEFT JOIN attendance a
        ON e.employee_id = a.employee_id
       AND a.attendance_status = 'Present'
       AND a.attendance_date >= '2026-10-01'
       AND a.attendance_date <  '2026-11-01'
    GROUP BY e.employee_id, e.employee_name, e.overtime_rate
)
SELECT o.employee_name,
       o.calc_ot_hours,
       p.overtime_hours AS recorded_ot_hours,
       ROUND(o.calc_ot_hours * o.overtime_rate, 2) AS expected_ot_pay,
       p.overtime_amount AS recorded_ot_pay,
       CASE
           WHEN ROUND(o.calc_ot_hours * o.overtime_rate, 2) <> p.overtime_amount
           THEN 'Mismatch'
           ELSE 'Match'
       END AS ot_status
FROM ot_calc o
JOIN payroll p ON o.employee_id = p.employee_id
WHERE p.payroll_month = '2026-10-01'
ORDER BY ot_status DESC, o.employee_name;
