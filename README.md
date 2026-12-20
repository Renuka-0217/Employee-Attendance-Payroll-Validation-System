# Employee Attendance & Payroll Validation System (PostgreSQL)

## Overview
A database-only SQL project built in **PostgreSQL** and **pgAdmin 4** that checks whether employee attendance, leave records, overtime, and monthly payroll calculations are consistent.

Instead of a basic Employee CRUD system, this project focuses on **data validation, discrepancy detection, and HR reporting** using clean, readable SQL queries.

## Problem Statement
Organizations often face payroll mistakes caused by:
- Missing attendance entries or unrecorded working days.
- Repeated late arrivals going unnoticed.
- Incorrect overtime calculations or payouts.
- Approved leave dates conflicting with attendance statuses.
- Recorded payroll `paid_days` or deductions not matching attendance.

## Technologies Used
- **PostgreSQL** (Relational Database)
- **pgAdmin 4** (Query execution and management)
- **SQL** (DDL, DML, Joins, CTEs, Views, Indexes, Window Functions)

## Database Schema & ER Diagram

```mermaid
erDiagram
    DEPARTMENTS ||--o{ EMPLOYEES : "has"
    EMPLOYEES ||--o{ ATTENDANCE : "logs"
    EMPLOYEES ||--o{ LEAVE_RECORDS : "requests"
    EMPLOYEES ||--o{ PAYROLL : "receives"

    DEPARTMENTS {
        int department_id PK
        varchar department_name UK
        varchar location
    }
    EMPLOYEES {
        int employee_id PK
        varchar employee_name
        int department_id FK
        varchar designation
        date joining_date
        numeric monthly_basic_salary
        numeric monthly_allowances
        numeric overtime_rate
    }
    ATTENDANCE {
        int attendance_id PK
        int employee_id FK
        date attendance_date
        time check_in
        time check_out
        varchar attendance_status
    }
    LEAVE_RECORDS {
        int leave_id PK
        int employee_id FK
        varchar leave_type
        date start_date
        date end_date
        int leave_days
        varchar leave_status
    }
    PAYROLL {
        int payroll_id PK
        int employee_id FK
        date payroll_month
        int paid_days
        numeric salary_deduction
        numeric overtime_hours
        numeric overtime_amount
        numeric other_deductions
        numeric net_salary
        varchar payment_status
    }
