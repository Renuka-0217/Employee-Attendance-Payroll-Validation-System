-- File: 09_views_and_indexes.sql
-- Purpose: Create 4 reusable reporting views and 4 indexes for faster searching.
-- Run this while connected to: employee_attendance_payroll

-- =========================================================
-- PART A: 4 USEFUL VIEWS (Saved Queries)
-- =========================================================

-- View 1: Employee Attendance Summary (October 2026)
CREATE OR REPLACE VIEW employee_attendance_summary AS
SELECT e.employee_id,
       e.employee_name,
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
GROUP BY e.employee_id, e.employee_name, d.department_name;

-- View 2: Monthly Overtime Summary (October 2026)
CREATE OR REPLACE VIEW monthly_overtime_summary AS
SELECT e.employee_id,
       e.employee_name,
       p.overtime_hours,
       e.overtime_rate,
       p.overtime_amount AS recorded_overtime_pay
FROM employees e
JOIN payroll p ON e.employee_id = p.employee_id
WHERE p.payroll_month = '2026-10-01';

-- View 3: Employee Leave Balance (12 paid leaves allowed per year)
CREATE OR REPLACE VIEW employee_leave_balance AS
SELECT e.employee_id,
       e.employee_name,
       12 AS allowed_paid_leaves,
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
GROUP BY e.employee_id, e.employee_name;

-- View 4: Payroll Validation Report (Expected vs Recorded Net Salary)
CREATE OR REPLACE VIEW payroll_validation_report AS
WITH att AS (
    SELECT employee_id,
           SUM(CASE WHEN attendance_status IN ('Present', 'Paid Leave') THEN 1 ELSE 0 END) AS expected_paid_days
    FROM attendance
    WHERE attendance_date >= '2026-10-01'
      AND attendance_date <  '2026-11-01'
    GROUP BY employee_id
)
SELECT e.employee_id,
       e.employee_name,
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
WHERE p.payroll_month = '2026-10-01';


-- =========================================================
-- PART B: 4 INDEXES (Faster Searching & Filtering)
-- =========================================================

-- Index 1 & 2: Speeds up monthly attendance lookups per employee
CREATE INDEX idx_attendance_emp_id   ON attendance (employee_id);
CREATE INDEX idx_attendance_date     ON attendance (attendance_date);

-- Index 3: Speeds up monthly payroll lookups per employee
CREATE INDEX idx_payroll_emp_month   ON payroll (employee_id, payroll_month);

-- Index 4: Speeds up leave balance lookups per employee
CREATE INDEX idx_leave_emp_id        ON leave_records (employee_id);
