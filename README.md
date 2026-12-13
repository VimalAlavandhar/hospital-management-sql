# Hospital Management System (MySQL)

**Project 2 of 5** | Data Analytics Course

## Overview
A SQL project built on a `hospital_management` database. It shows how
to query, modify and automate a relational database that tracks
doctors, patients, appointments, admissions, rooms and billing.

## Database Tables
Department, Doctor, Patient, Appointment, Admission, Room, Billing

## Concepts Covered
| Task | Topics |
|------|--------|
| Task 1 | String and date functions: CONCAT, SUBSTR, CURRENT_DATE, NOW |
| Task 2 | INNER, LEFT, RIGHT joins and UNION (full outer join) |
| Task 3 | GROUP BY with joins, HAVING, aggregate functions |
| Task 4 | ALTER TABLE: ADD, MODIFY, CHANGE column |
| Stored Procedures | IN and OUT parameters, patient admission procedure |
| Triggers | Auto-update room status on admission and discharge |
| Views | Active admissions, doctor workload |
| Temporary Tables | Pending bills |
| Event Scheduler | Auto-cancel stale appointments, scheduled bill update |
| TCL | START TRANSACTION, SAVEPOINT |

## Sample Business Questions Answered
- How many appointments does each doctor have?
- Which patients visited more than twice?
- What is the total revenue from paid bills?
- Which rooms are free or occupied, and who is currently admitted?

## Tools
MySQL, MySQL Workbench

## Files
- `hospital_management_queries.sql` – all queries and database objects

