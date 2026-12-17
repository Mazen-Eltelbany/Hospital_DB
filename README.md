# Hospital Database Project

## Purpose

This project is an Oracle SQL/PL/SQL demonstration database for a small hospital appointment workflow. It models doctors, patients, and appointments; supports appointment booking with basic double-booking checks; provides fee and activity reports; and logs appointment inserts and updates. The SQL scripts also demonstrate database roles, account management, object privileges, stored functions and procedures, views, and triggers.

The schema owner and application objects are `USER1`. The scripts include sample doctors, patients, and appointment activity. They are SQL*Plus-style scripts targeting the `FREEPDB1` pluggable database.

## Data model

```mermaid
erDiagram
    DOCTORS ||--o{ APPOINTMENTS : attends
    PATIENTS ||--o{ APPOINTMENTS : books
    APPOINTMENTS ||--o{ APPOINTMENT_LOG : generates

    DOCTORS {
        NUMBER doctorid PK
        VARCHAR2 name
        VARCHAR2 specialty
        NUMBER consulationfee
    }
    PATIENTS {
        NUMBER patientid PK
        VARCHAR2 name
        VARCHAR2 phone UK
    }
    APPOINTMENTS {
        NUMBER appointmentid PK
        NUMBER doctorid FK
        NUMBER patientid FK
        DATE apptdate
        NUMBER fee
        VARCHAR2 status
    }
    APPOINTMENT_LOG {
        NUMBER logid PK
        NUMBER appointmentid
        VARCHAR2 actiontype
        TIMESTAMP actiontime
    }
```

### Tables

All four tables are created under `USER1`. Identity columns generate numeric primary keys.

| Table | Columns and constraints | Purpose |
|---|---|---|
| `DOCTORS` | `DOCTORID NUMBER(10)` primary key, generated always as identity; `NAME VARCHAR2(100)` required; `SPECIALTY VARCHAR2(60)` required; `CONSULATIONFEE NUMBER(10,2)` required and greater than zero (`CK_DOC_FEE`). | Doctor directory and current consultation fee. The source spells the column `CONSULATIONFEE` (one “t” after “cons”). |
| `PATIENTS` | `PATIENTID NUMBER(10)` primary key, generated always as identity; `NAME VARCHAR2(100)` required; `PHONE VARCHAR2(25)` required and unique. | Patient directory with a unique phone number. |
| `APPOINTMENTS` | `APPOINTMENTID NUMBER(10)` primary key, generated always as identity; `DOCTORID NUMBER(10)` required foreign key to `DOCTORS.DOCTORID`; `PATIENTID NUMBER(10)` required foreign key to `PATIENTS.PATIENTID`; `APPTDATE DATE` required; `FEE NUMBER(10,2)` required and greater than zero; `STATUS VARCHAR2(15)` required and limited to `SCHEDULED`, `COMPLETED`, or `CANCELLED`. | Doctor/patient booking with its appointment time, charged fee, and lifecycle status. The fee is stored on the appointment, preserving the charged amount independently of later doctor fee changes. |

| Table | Columns and constraints | Purpose |
|---|---|---|
| `APPOINTMENT_LOG` | `LOGID NUMBER(10)` primary key, generated always as identity; `APPOINTMENTID NUMBER(10)` required; `ACTIONTYPE VARCHAR2(10)` required and limited to `INSERT` or `UPDATE`; `ACTIONTIME TIMESTAMP` required, defaults to `SYSTIMESTAMP`. | Audit events generated when an appointment is inserted or updated. `APPOINTMENTID` is not declared as a foreign key in the source. |

### Relationships and derived objects

- One doctor can have many appointments; each appointment references one doctor.
- One patient can have many appointments; each appointment references one patient.
- The trigger `TRG_APPOINTMENTS_LOG` inserts a log row after every appointment insert or update.
- `V_APPOINTMENTS_DETAILS` joins appointments to doctor and patient names, specialty, and phone.
- `V_APPOINTMENTS_SUMMARY` groups by specialty and reports appointment count and total fees, excluding cancelled appointments from the joined totals.
- `FN_AVG_FEE_BY_SPECIALTY` returns the average non-cancelled appointment fee for a specialty (zero when none exist).
- `FN_TOTAL_FEES_BY_PATIENT` returns a patient's total non-cancelled appointment fees (zero when none exist).
- `FN_TOP_DOCTOR` returns the doctor with the most non-cancelled appointments, with doctor ID as a tie-breaker; returns null when there are no matching appointments.
- `BOOK_APPOINTMENT` looks up the doctor's current fee, rejects missing doctors and same-time non-cancelled appointments for the doctor or patient, then inserts a scheduled appointment.

## Database users and access

| User or role | Intended responsibility | Privileges in the scripts |
|---|---|---|
| `MANAGER_ROLE` | Administrative role for managing database accounts. | `CREATE SESSION`, `CREATE USER`, `ALTER USER`, and `GRANT ANY PRIVILEGE`; also `SELECT` on `SYS.V_$SESSION`. |
| `MANAGER_USER` | Account assigned the manager role. | Receives `MANAGER_ROLE`. The script creates it with a sample password. |
| `USER1` | Application schema owner and developer account. | `CREATE SESSION` with admin option, plus `CREATE TABLE`, `CREATE SEQUENCE`, `CREATE VIEW`, `CREATE PROCEDURE`, and `CREATE TRIGGER`; unlimited quota on the `USERS` tablespace. Owns the tables, functions, procedure, views, and trigger. |
| `USER2` | Restricted consumer/operator account. | Receives `SELECT` on the four tables (with grant option only for `DOCTORS`); `INSERT` and `UPDATE` on `APPOINTMENTS`; `UPDATE` on `DOCTORS`; and `EXECUTE` on `USER1.BOOK_APPOINTMENT`. It also receives `CREATE SESSION` from `USER1`. |

The scripts use sample credentials (`MANAGER_USER`, `USER1`, and `USER2` passwords are embedded in the SQL). Treat them as local demonstration credentials only and replace them before using this project outside a disposable development database. `USER2` is locked and unlocked in the setup script as an account-management example; the final state depends on which statements are run.

## Script guide

- [`Hospital-DB/Main.sql`](Hospital-DB/Main.sql): creates `MANAGER_ROLE` and `MANAGER_USER`, grants administrative privileges, and queries privilege/session metadata.
- [`Hospital-DB/ManagerSQL.sql`](Hospital-DB/ManagerSQL.sql): creates `USER1` and `USER2`, grants their system privileges, and demonstrates account and session administration.
- [`Hospital-DB/User1SQL.sql`](Hospital-DB/User1SQL.sql): creates the application tables and database objects, seeds doctors and patients, grants `USER2` access, and demonstrates queries, booking, views, and audit logging.
- [`Hospital-DB/User2SQL.sql`](Hospital-DB/User2SQL.sql): demonstrates appointment inserts, calling the booking procedure, and updates as `USER2`.

Run these scripts in the intended order and connection context, following the `CONN` statements. The files are teaching/demo scripts rather than a polished migration system, so review the connection commands and statement boundaries before running them in an environment with important data.
