-- File: 03_sample_data_insertion.sql
-- Purpose: Seed 3 months of sample data (Oct, Nov, Dec 2026) with intentional validation cases.
-- Run this while connected to: employee_attendance_payroll

BEGIN;

-- 1. Departments (5 rows)
INSERT INTO departments (department_name, location) VALUES
    ('Human Resources', 'Pune'),
    ('Information Technology', 'Pune'),
    ('Finance', 'Mumbai'),
    ('Sales', 'Bengaluru'),
    ('Operations', 'Hyderabad');

-- 2. Employees (10 rows - small enough to trace every calculation by hand in interviews)
INSERT INTO employees (
    employee_name, department_id, designation, joining_date,
    monthly_basic_salary, monthly_allowances, overtime_rate
) VALUES
    ('Rohan Kulkarni', 2, 'Junior Developer', '2024-06-01', 30000.00, 10000.00, 300.00), -- Perfect attendance / clean pay
    ('Sneha Joshi',    2, 'QA Analyst',       '2024-09-15', 28000.00,  8000.00, 250.00), -- Frequent late arrivals
    ('Amit Deshmukh',  4, 'Sales Executive',  '2023-11-01', 25000.00,  7000.00, 200.00), -- Payroll mismatch: over-deducted absences
    ('Pooja Nair',     3, 'Accountant',       '2024-02-10', 32000.00, 10000.00, 300.00), -- Overtime payout mismatch
    ('Vikram Patil',   5, 'Ops Coordinator',  '2025-01-20', 24000.00,  6000.00, 180.00), -- Paid leave + unpaid leave mix
    ('Neha Sharma',    1, 'HR Executive',     '2024-04-05', 26000.00,  6000.00, 200.00), -- Missing attendance day in Oct
    ('Karan Verma',    2, 'Support Engineer', '2025-03-01', 27000.00,  5000.00, 220.00), -- Mismatched paid_days in payroll
    ('Divya Iyer',     4, 'Account Manager',  '2023-07-12', 35000.00, 12000.00, 350.00), -- Heavy overtime, clean payroll
    ('Sagar Pawar',    5, 'Logistics Lead',   '2024-08-19', 29000.00,  7000.00, 240.00), -- Unpaid leave + pending payroll
    ('Meera Rao',      3, 'Financial Analyst','2025-05-01', 31000.00,  9000.00, 280.00); -- Near leave limit

-- 3. Leave_Records (mix of Approved, Rejected, Pending, and an attendance conflict)
INSERT INTO leave_records (
    employee_id, leave_type, start_date, end_date, leave_days, leave_status
) VALUES
    (3, 'Sick',   '2026-10-14', '2026-10-15', 2, 'Approved'),
    (5, 'Casual', '2026-10-21', '2026-10-22', 2, 'Approved'),
    (5, 'Unpaid', '2026-11-12', '2026-11-12', 1, 'Approved'),
    (9, 'Unpaid', '2026-10-08', '2026-10-09', 2, 'Approved'),
    (2, 'Casual', '2026-11-05', '2026-11-05', 1, 'Rejected'),
    (7, 'Sick',   '2026-11-18', '2026-11-19', 2, 'Pending'),
    (10,'Casual', '2026-10-01', '2026-10-10', 10,'Approved'),
    (10,'Sick',   '2026-11-02', '2026-11-04', 3, 'Approved'), -- Exceeds 12-day demo entitlement
    (4, 'Casual', '2026-12-09', '2026-12-09', 1, 'Approved'); -- Conflict: marked Present on 2026-12-09 below

-- 4. Attendance (5 scheduled working days per month for a compact, auditable demo:
--    Oct: 2026-10-05..09, Nov: 2026-11-02..06, Dec: 2026-12-07..11)
INSERT INTO attendance (employee_id, attendance_date, check_in, check_out, attendance_status) VALUES
    -- Employee 1 (Rohan - clean attendance + 1h OT in Oct)
    (1, '2026-10-05', '09:00', '18:00', 'Present'), (1, '2026-10-06', '09:05', '17:05', 'Present'),
    (1, '2026-10-07', '09:00', '17:00', 'Present'), (1, '2026-10-08', '09:02', '17:02', 'Present'),
    (1, '2026-10-09', '09:00', '17:00', 'Present'),
    -- Employee 2 (Sneha - frequent late arrivals > 09:15)
    (2, '2026-10-05', '09:30', '17:30', 'Present'), (2, '2026-10-06', '09:25', '17:25', 'Present'),
    (2, '2026-10-07', '09:40', '17:40', 'Present'), (2, '2026-10-08', '09:20', '17:20', 'Present'),
    (2, '2026-10-09', '09:00', '17:00', 'Present'),
    -- Employee 3 (Amit - 1 absent, 1 paid leave; payroll over-deducted)
    (3, '2026-10-05', '09:00', '17:00', 'Present'), (3, '2026-10-06', '09:00', '17:00', 'Present'),
    (3, '2026-10-07', NULL,    NULL,    'Absent'),  (3, '2026-10-08', NULL,    NULL,    'Paid Leave'),
    (3, '2026-10-09', '09:00', '17:00', 'Present'),
    -- Employee 4 (Pooja - 2h OT in Oct, conflict on 2026-12-09)
    (4, '2026-10-05', '09:00', '19:00', 'Present'), (4, '2026-10-06', '09:00', '17:00', 'Present'),
    (4, '2026-10-07', '09:00', '17:00', 'Present'), (4, '2026-10-08', '09:00', '17:00', 'Present'),
    (4, '2026-10-09', '09:00', '17:00', 'Present'),
    (4, '2026-12-09', '09:00', '17:00', 'Present'),
    -- Employee 5 (Vikram - paid & unpaid leave mix)
    (5, '2026-10-05', '09:00', '17:00', 'Present'), (5, '2026-10-06', NULL,    NULL,    'Paid Leave'),
    (5, '2026-10-07', NULL,    NULL,    'Unpaid Leave'), (5, '2026-10-08', '09:00', '17:00', 'Present'),
    (5, '2026-10-09', '09:00', '17:00', 'Present'),
    -- Employee 6 (Neha - missing 2026-10-09 intentionally)
    (6, '2026-10-05', '09:00', '17:00', 'Present'), (6, '2026-10-06', '09:00', '17:00', 'Present'),
    (6, '2026-10-07', '09:00', '17:00', 'Present'), (6, '2026-10-08', '09:00', '17:00', 'Present'),
    -- Employee 7 (Karan - 4 present, 1 absent; payroll records 5 paid_days)
    (7, '2026-10-05', '09:00', '17:00', 'Present'), (7, '2026-10-06', '09:00', '17:00', 'Present'),
    (7, '2026-10-07', '09:00', '17:00', 'Present'), (7, '2026-10-08', '09:00', '17:00', 'Present'),
    (7, '2026-10-09', NULL,    NULL,    'Absent'),
    -- Employee 8 (Divya - 3h OT in Oct, matching payroll)
    (8, '2026-10-05', '09:00', '20:00', 'Present'), (8, '2026-10-06', '09:00', '17:00', 'Present'),
    (8, '2026-10-07', '09:00', '17:00', 'Present'), (8, '2026-10-08', '09:00', '17:00', 'Present'),
    (8, '2026-10-09', '09:00', '17:00', 'Present'),
    -- Employee 9 (Sagar - unpaid leave + Pending payroll)
    (9, '2026-10-05', '09:00', '17:00', 'Present'), (9, '2026-10-06', NULL,    NULL,    'Unpaid Leave'),
    (9, '2026-10-07', '09:00', '17:00', 'Present'), (9, '2026-10-08', '09:00', '17:00', 'Present'),
    (9, '2026-10-09', '09:00', '17:00', 'Present'),
    -- Employee 10 (Meera - clean Oct attendance)
    (10,'2026-10-05', '09:00', '17:00', 'Present'), (10,'2026-10-06', '09:00', '17:00', 'Present'),
    (10,'2026-10-07', '09:00', '17:00', 'Present'), (10,'2026-10-08', '09:00', '17:00', 'Present'),
    (10,'2026-10-09', '09:00', '17:00', 'Present');

-- 5. Payroll (October 2026 snapshots - intentional mismatches on employees 3, 4, 7)
INSERT INTO payroll (
    employee_id, payroll_month, paid_days, salary_deduction,
    overtime_hours, overtime_amount, other_deductions, net_salary, payment_status
) VALUES
    (1,  '2026-10-01', 5, 0.00,    1.00, 300.00, 0.00, 40300.00, 'Paid'),    -- Matches
    (2,  '2026-10-01', 5, 0.00,    0.00, 0.00,   0.00, 36000.00, 'Paid'),    -- Matches
    (3,  '2026-10-01', 4, 19200.00,0.00, 0.00,   0.00, 12800.00, 'Paid'),    -- Discrepancy: expected deduction ~6400
    (4,  '2026-10-01', 5, 0.00,    2.00, 100.00, 0.00, 42100.00, 'Paid'),    -- Discrepancy: expected OT 600
    (5,  '2026-10-01', 4, 6000.00, 0.00, 0.00,   0.00, 24000.00, 'Paid'),    -- Matches
    (6,  '2026-10-01', 4, 6400.00, 0.00, 0.00,   0.00, 25600.00, 'Paid'),    -- Matches 4 recorded days
    (7,  '2026-10-01', 5, 0.00,    0.00, 0.00,   0.00, 32000.00, 'Paid'),    -- Discrepancy: paid_days 5 vs 4 attended
    (8,  '2026-10-01', 5, 0.00,    3.00, 1050.00,0.00, 48050.00, 'Paid'),    -- Matches
    (9,  '2026-10-01', 4, 7200.00, 0.00, 0.00,   0.00, 28800.00, 'Pending'), -- Pending payout
    (10, '2026-10-01', 5, 0.00,    0.00, 0.00,   0.00, 40000.00, 'Paid');    -- Matches

COMMIT;
