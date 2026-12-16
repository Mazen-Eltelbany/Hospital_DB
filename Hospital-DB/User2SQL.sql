insert into user1.appointments (
   doctorid,
   patientid,
   apptdate,
   fee,
   status
) values
   ( 1,
     1,
     to_date('2026-11-10 10:00','YYYY-MM-DD HH24:MI'),
     600.00,
     'COMPLETED' );

insert into user1.appointments (
   doctorid,
   patientid,
   apptdate,
   fee,
   status
) values
   ( 1,
     2,
     to_date('2026-11-10 11:00','YYYY-MM-DD HH24:MI'),
     600.00,
     'COMPLETED' );

insert into user1.appointments (
   doctorid,
   patientid,
   apptdate,
   fee,
   status
) values
   ( 3,
     3,
     to_date('2026-11-12 14:30','YYYY-MM-DD HH24:MI'),
     450.00,
     'SCHEDULED' );

insert into user1.appointments (
   doctorid,
   patientid,
   apptdate,
   fee,
   status
) values
   ( 5,
     4,
     to_date('2026-11-15 16:00','YYYY-MM-DD HH24:MI'),
     350.00,
     'CANCELLED' );

insert into user1.appointments (
   doctorid,
   patientid,
   apptdate,
   fee,
   status
) values
   ( 2,
     5,
     to_date('2026-11-18 09:30','YYYY-MM-DD HH24:MI'),
     550.00,
     'SCHEDULED' );

insert into user1.appointments (
   doctorid,
   patientid,
   apptdate,
   fee,
   status
) values
   ( 6,
     6,
     to_date('2026-11-20 12:00','YYYY-MM-DD HH24:MI'),
     700.00,
     'COMPLETED' );

commit;

Exec  USER1.BOOK_APPOINTMENT(2, 1, TO_DATE('2026-11-28 15:00', 'YYYY-MM-DD HH24:MI'));

EXEC USER1.BOOK_APPOINTMENT(1, 3, TO_DATE('2026-11-10 10:00', 'YYYY-MM-DD HH24:MI'));

EXEC USER1.BOOK_APPOINTMENT(4, 1, TO_DATE('2026-11-10 10:00', 'YYYY-MM-DD HH24:MI'));

update user1.appointments
   set
   status = 'COMPLETED'
 where appointmentid = 1;
commit;
update user1.doctors
   set
   consulationfee = consulationfee + 25
 where doctorid = 4;

update user1.appointments
   set
   status = 'CANCELLED'
 where appointmentid = 2;
rollback;