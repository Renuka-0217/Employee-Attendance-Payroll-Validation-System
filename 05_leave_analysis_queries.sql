-- File: 05_leave_analysis_queries.sql
-- Purpose: Analyze leave applications, paid leave balances, and leave-vs-attendance conflicts.
-- Run this while connected to: employee_attendance_payroll

-- Q11: All approved leave applications
SELECT l.leave_id, e.employee_name, d.department_name,
       l.leave_type, l.start_date, l.end_date, l.leave_days
FROM leave_records l
JOIN employees e ON l.employee_id = e.employee_id
JOIN departments d ON e.department_id = d.department_id
WHERE l.leave_status = 'Approved'
ORDER BY l.start_date;

-- Q12: All rejected and pending leave applications
SELECT l.leave_id, e.employee_name, l.leave_type,
       l.start_date, l.end_date, l.leave_days, l.leave_status
FROM leave_records l
JOIN employees e ON l.employee_id = e.employee_id
WHERE l.leave_status IN ('Rejected', 'Pending')
ORDER BY l.leave_status, l.start_date;

-- Q13: Total approved paid leaves used by each employee
-- Rule: Only Approved 'Casual' and 'Sick' leaves are paid.
SELECT e.employee_name,
       COALESCE(SUM(
           CASE
               WHEN l.leave_status = 'Approved'
                AND l.leave_type IN ('Casual', 'Sick')
               THEN l.leave_days
               ELSE 0
           END
       ), 0) AS paid_leaves_used
FROM employees e
LEFT JOIN leave_records l ON e.employee_id = l.employee_id
GROUP BY e.employee_name
ORDER BY paid_leaves_used DESC, e.employee_name;

-- Q14: Remaining paid leave balance (12 paid leaves allowed per year)
SELECT e.employee_name,
       12 AS total_allowed,
       COALESCE(SUM(
           CASE
               WHEN l.leave_status = 'Approved'
                AND l.leave_type IN ('Casual', 'Sick')
               THEN l.leave_days
               ELSE 0
           END
       ), 0) AS paid_leaves_used,
       12 - COALESCE(SUM(
           CASE
               WHEN l.leave_status = 'Approved'
                AND l.leave_type IN ('Casual', 'Sick')
               THEN l.leave_days
               ELSE 0
           END
       ), 0) AS remaining_balance
FROM employees e
LEFT JOIN leave_records l ON e.employee_id = l.employee_id
GROUP BY e.employee_name
ORDER BY remaining_balance ASC;

-- Q15: Employees who have exhausted or exceeded their 12-day paid leave limit
SELECT e.employee_name,
       SUM(l.leave_days) AS paid_leaves_used,
       12 - SUM(l.leave_days) AS remaining_balance
FROM employees e
JOIN leave_records l ON e.employee_id = l.employee_id
WHERE l.leave_status = 'Approved'
  AND l.leave_type IN ('Casual', 'Sick')
GROUP BY e.employee_name
HAVING SUM(l.leave_days) >= 12;

-- Q16: Conflict check - Approved leave dates where attendance is NOT marked as Leave
SELECT e.employee_name,
       a.attendance_date,
       a.attendance_status,
       l.leave_type,
       l.start_date,
       l.end_date
FROM leave_records l
JOIN employees e ON l.employee_id = e.employee_id
JOIN attendance a
    ON l.employee_id = a.employee_id
   AND a.attendance_date BETWEEN l.start_date AND l.end_date
WHERE l.leave_status = 'Approved'
  AND a.attendance_status IN ('Present', 'Absent')
ORDER BY a.attendance_date;
