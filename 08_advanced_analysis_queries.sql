-- File: 08_advanced_analysis_queries.sql
-- Purpose: Department-wise HR reports and employee rankings (simple CTEs and window functions).
-- Run this while connected to: employee_attendance_payroll

-- Q27: Department-wise attendance summary (October 2026)
SELECT d.department_name,
       COUNT(a.attendance_id) AS total_records,
       SUM(CASE WHEN a.attendance_status = 'Present' THEN 1 ELSE 0 END) AS present_days,
       SUM(CASE WHEN a.attendance_status = 'Absent' THEN 1 ELSE 0 END) AS absent_days,
       SUM(CASE WHEN a.attendance_status = 'Paid Leave' THEN 1 ELSE 0 END) AS paid_leaves,
       SUM(CASE WHEN a.attendance_status = 'Unpaid Leave' THEN 1 ELSE 0 END) AS unpaid_leaves
FROM departments d
LEFT JOIN employees e ON d.department_id = e.department_id
LEFT JOIN attendance a
    ON e.employee_id = a.employee_id
   AND a.attendance_date >= '2026-10-01'
   AND a.attendance_date <  '2026-11-01'
GROUP BY d.department_name
ORDER BY d.department_name;

-- Q28: Department with the highest absenteeism (October 2026)
SELECT d.department_name,
       SUM(CASE WHEN a.attendance_status = 'Absent' THEN 1 ELSE 0 END) AS total_absent_days
FROM departments d
JOIN employees e ON d.department_id = e.department_id
JOIN attendance a ON e.employee_id = a.employee_id
WHERE a.attendance_date >= '2026-10-01'
  AND a.attendance_date <  '2026-11-01'
GROUP BY d.department_name
ORDER BY total_absent_days DESC
LIMIT 1;

-- Q29: Department-wise overtime hours (from Payroll table for October 2026)
SELECT d.department_name,
       COALESCE(SUM(p.overtime_hours), 0) AS total_overtime_hours,
       COALESCE(SUM(p.overtime_amount), 0) AS total_overtime_paid
FROM departments d
LEFT JOIN employees e ON d.department_id = e.department_id
LEFT JOIN payroll p
    ON e.employee_id = p.employee_id
   AND p.payroll_month = '2026-10-01'
GROUP BY d.department_name
ORDER BY total_overtime_hours DESC;

-- Q30: Department with the highest overtime hours
SELECT d.department_name,
       SUM(p.overtime_hours) AS total_overtime_hours
FROM departments d
JOIN employees e ON d.department_id = e.department_id
JOIN payroll p ON e.employee_id = p.employee_id
WHERE p.payroll_month = '2026-10-01'
GROUP BY d.department_name
ORDER BY total_overtime_hours DESC
LIMIT 1;

-- Q31: Rank employees by attendance percentage (October 2026)
WITH emp_att AS (
    SELECT e.employee_name,
           d.department_name,
           SUM(CASE WHEN a.attendance_status = 'Present' THEN 1 ELSE 0 END) AS present_days,
           ROUND(
               SUM(CASE WHEN a.attendance_status = 'Present' THEN 1 ELSE 0 END) * 100.0 / 5,
               2
           ) AS attendance_pct
    FROM employees e
    JOIN departments d ON e.department_id = d.department_id
    LEFT JOIN attendance a
        ON e.employee_id = a.employee_id
       AND a.attendance_date >= '2026-10-01'
       AND a.attendance_date <  '2026-11-01'
    GROUP BY e.employee_name, d.department_name
)
SELECT employee_name,
       department_name,
       present_days,
       attendance_pct,
       RANK() OVER (ORDER BY attendance_pct DESC) AS attendance_rank
FROM emp_att
ORDER BY attendance_rank, employee_name;

-- Q32: Monthly attendance summary per employee (October 2026)
SELECT e.employee_name,
       d.department_name,
       SUM(CASE WHEN a.attendance_status = 'Present' THEN 1 ELSE 0 END) AS present_days,
       SUM(CASE WHEN a.attendance_status = 'Absent' THEN 1 ELSE 0 END) AS absent_days,
       SUM(CASE WHEN a.attendance_status = 'Paid Leave' THEN 1 ELSE 0 END) AS paid_leaves,
       SUM(CASE WHEN a.attendance_status = 'Unpaid Leave' THEN 1 ELSE 0 END) AS unpaid_leaves,
       SUM(CASE WHEN a.attendance_status = 'Present' AND a.check_in > '09:15:00' THEN 1 ELSE 0 END) AS late_days
FROM employees e
JOIN departments d ON e.department_id = d.department_id
LEFT JOIN attendance a
    ON e.employee_id = a.employee_id
   AND a.attendance_date >= '2026-10-01'
   AND a.attendance_date <  '2026-11-01'
GROUP BY e.employee_name, d.department_name
ORDER BY e.employee_name;
