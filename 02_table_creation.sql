CREATE TABLE departments (
    department_id   SERIAL PRIMARY KEY,
    department_name VARCHAR(100) NOT NULL UNIQUE,
    location        VARCHAR(100) NOT NULL
);

CREATE TABLE employees (
    employee_id          SERIAL PRIMARY KEY,
    employee_name        VARCHAR(100) NOT NULL,
    department_id        INT NOT NULL REFERENCES departments(department_id),
    designation          VARCHAR(100) NOT NULL,
    joining_date         DATE NOT NULL,
    monthly_basic_salary NUMERIC(10, 2) NOT NULL CHECK (monthly_basic_salary >= 0),
    monthly_allowances   NUMERIC(10, 2) NOT NULL DEFAULT 0 CHECK (monthly_allowances >= 0),
    overtime_rate        NUMERIC(10, 2) NOT NULL DEFAULT 0 CHECK (overtime_rate >= 0)
);

CREATE TABLE attendance (
    attendance_id     SERIAL PRIMARY KEY,
    employee_id       INT NOT NULL REFERENCES employees(employee_id),
    attendance_date   DATE NOT NULL,
    check_in          TIME,
    check_out         TIME,
    attendance_status VARCHAR(20) NOT NULL
        CHECK (attendance_status IN ('Present', 'Absent', 'Paid Leave', 'Unpaid Leave')),
    CONSTRAINT uq_attendance_emp_date UNIQUE (employee_id, attendance_date),
    CONSTRAINT chk_attendance_times CHECK (
        (attendance_status = 'Present'
         AND check_in IS NOT NULL
         AND check_out IS NOT NULL
         AND check_out > check_in)
        OR
        (attendance_status <> 'Present'
         AND check_in IS NULL
         AND check_out IS NULL)
    )
);

CREATE TABLE leave_records (
    leave_id     SERIAL PRIMARY KEY,
    employee_id  INT NOT NULL REFERENCES employees(employee_id),
    leave_type   VARCHAR(30) NOT NULL
        CHECK (leave_type IN ('Casual', 'Sick', 'Unpaid')),
    start_date   DATE NOT NULL,
    end_date     DATE NOT NULL,
    leave_days   INT NOT NULL CHECK (leave_days > 0),
    leave_status VARCHAR(20) NOT NULL
        CHECK (leave_status IN ('Approved', 'Rejected', 'Pending')),
    CONSTRAINT chk_leave_dates CHECK (end_date >= start_date)
);


CREATE TABLE payroll (
    payroll_id       SERIAL PRIMARY KEY,
    employee_id      INT NOT NULL REFERENCES employees(employee_id),
    payroll_month    DATE NOT NULL,
    paid_days        INT NOT NULL CHECK (paid_days >= 0),
    salary_deduction NUMERIC(10, 2) NOT NULL DEFAULT 0 CHECK (salary_deduction >= 0),
    overtime_hours   NUMERIC(6, 2) NOT NULL DEFAULT 0 CHECK (overtime_hours >= 0),
    overtime_amount  NUMERIC(10, 2) NOT NULL DEFAULT 0 CHECK (overtime_amount >= 0),
    other_deductions NUMERIC(10, 2) NOT NULL DEFAULT 0 CHECK (other_deductions >= 0),
    net_salary       NUMERIC(10, 2) NOT NULL CHECK (net_salary >= 0),
    payment_status   VARCHAR(20) NOT NULL CHECK (payment_status IN ('Paid', 'Pending')),
    CONSTRAINT uq_payroll_emp_month UNIQUE (employee_id, payroll_month)
);


