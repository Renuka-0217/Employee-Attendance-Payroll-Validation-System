-- Q1: All employees with their department name
SELECT e.employee_id, e.employee_name, d.department_name,
       (e.monthly_basic_salary + e.monthly_allowances) AS gross_salary
FROM employees e
JOIN departments d ON e.department_id = d.department_id
ORDER BY e.employee_id;

-- Q2: Employee count per department
SELECT d.department_name, COUNT(e.employee_id) AS total_employees
FROM departments d
LEFT JOIN employees e ON d.department_id = e.department_id
GROUP BY d.department_name;

-- Q3: Employees earning more than 40,000
SELECT employee_name,
       (monthly_basic_salary + monthly_allowances) AS gross_salary
FROM employees
WHERE (monthly_basic_salary + monthly_allowances) > 40000;

-- Q4: Daily attendance list for October 2026
SELECT a.attendance_date, e.employee_name, a.attendance_status,
       a.check_in, a.check_out
FROM attendance a
JOIN employees e ON a.employee_id = e.employee_id
WHERE a.attendance_date >= '2026-10-01'
  AND a.attendance_date <  '2026-11-01'
ORDER BY a.attendance_date, e.employee_name;

-- Q5: Absent employees
SELECT a.attendance_date, e.employee_name, d.department_name
FROM attendance a
JOIN employees e ON a.employee_id = e.employee_id
JOIN departments d ON e.department_id = d.department_id
WHERE a.attendance_status = 'Absent';

-- Q6: Late arrivals (after 9:15 AM)
SELECT a.attendance_date, e.employee_name, a.check_in
FROM attendance a
JOIN employees e ON a.employee_id = e.employee_id
WHERE a.attendance_status = 'Present'
  AND a.check_in > '09:15:00';

-- Q7: Total late arrivals per employee (flag > 3)
SELECT e.employee_name,
       COUNT(*) AS late_count,
       CASE
           WHEN COUNT(*) > 3 THEN 'Flagged'
           ELSE 'Normal'
       END AS status
FROM attendance a
JOIN employees e ON a.employee_id = e.employee_id
WHERE a.attendance_status = 'Present'
  AND a.check_in > '09:15:00'
GROUP BY e.employee_name;

-- Q8: Daily working hours (Present days)
SELECT a.attendance_date, e.employee_name,
       a.check_in, a.check_out,
       (a.check_out - a.check_in) AS hours_worked
FROM attendance a
JOIN employees e ON a.employee_id = e.employee_id
WHERE a.attendance_status = 'Present';

-- Q9: Present days per employee in October
SELECT e.employee_name,
       SUM(CASE WHEN a.attendance_status = 'Present' THEN 1 ELSE 0 END) AS present_days
FROM employees e
LEFT JOIN attendance a
    ON e.employee_id = a.employee_id
   AND a.attendance_date >= '2026-10-01'
   AND a.attendance_date <  '2026-11-01'
GROUP BY e.employee_name;

-- Q10: Attendance percentage per employee (using total scheduled days)
WITH total_days AS (
    SELECT COUNT(DISTINCT attendance_date) AS scheduled_days
    FROM attendance
    WHERE attendance_date >= '2026-10-01'
      AND attendance_date <  '2026-11-01'
)
SELECT e.employee_name,
       SUM(CASE WHEN a.attendance_status = 'Present' THEN 1 ELSE 0 END) AS present_days,
       t.scheduled_days,
       ROUND(
           SUM(CASE WHEN a.attendance_status = 'Present' THEN 1 ELSE 0 END) * 100.0
           / t.scheduled_days,
           2
       ) AS attendance_pct
FROM employees e
CROSS JOIN total_days t
LEFT JOIN attendance a
    ON e.employee_id = a.employee_id
   AND a.attendance_date >= '2026-10-01'
   AND a.attendance_date <  '2026-11-01'
GROUP BY e.employee_name, t.scheduled_days
ORDER BY attendance_pct DESC;
