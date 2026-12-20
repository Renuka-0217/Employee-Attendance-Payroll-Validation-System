# Expected Outputs (Sample Data Summary)

These are the key findings produced by the SQL queries on the October 2026 sample dataset.

## 1. Punctuality (`04_basic_attendance_queries.sql` - Q7)
| employee_name | late_count | status |
|---|---:|---|
| Sneha Joshi | 4 | Flagged |

## 2. Leave Balance (`05_leave_analysis_queries.sql` - Q14 / Q15)
| employee_name | total_allowed | paid_leaves_used | remaining_balance |
|---|---:|---:|---:|
| Meera Rao | 12 | 13 | -1 |
| Amit Deshmukh | 12 | 2 | 10 |
| Vikram Patil | 12 | 2 | 10 |
| Pooja Nair | 12 | 1 | 11 |

## 3. Overtime Mismatch (`06_overtime_analysis_queries.sql` - Q21)
| employee_name | calc_ot_hours | recorded_ot_hours | expected_ot_pay | recorded_ot_pay | ot_status |
|---|---:|---:|---:|---:|---|
| Pooja Nair | 2.00 | 2.00 | 600.00 | 100.00 | Mismatch |

## 4. Payroll Validation (`07_payroll_validation_queries.sql` - Q25 / Q26)
| employee_name | recorded_paid_days | expected_paid_days | recorded_net_salary | expected_net_salary | validation_status |
|---|---:|---:|---:|---:|---|
| Amit Deshmukh | 4 | 4 | 12800.00 | 25600.00 | Discrepancy |
| Karan Verma | 5 | 4 | 32000.00 | 25600.00 | Discrepancy |

*(Note: Pooja Nair's net salary matches the recorded `overtime_amount` in Q25, while Q21 catches that her recorded `overtime_amount` of `100.00` does not match her calculated `600.00`.)*

## 5. Data Quality Audits (`10_data_validation_queries.sql`)
- **V1 (Missing attendance):** Neha Sharma — missing `2026-10-09`.
- **V5 (Leave vs. attendance conflict):** Pooja Nair — `2026-12-09` marked `Present` despite an `Approved` Casual leave.
- **V2, V3, V4, V6:** Return 0 rows because table constraints prevent those errors.
