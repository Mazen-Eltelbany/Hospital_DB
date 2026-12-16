grant create session to user2;

create table doctors (
   doctorid       number(10) generated always as identity primary key,
   name           varchar2(100) not null,
   specialty      varchar2(60) not null,
   consulationfee number(10,2) not null
      constraint ck_doc_fee check ( consulationfee > 0 )
);

create table patients (
   patientid number(10) generated always as identity primary key,
   name      varchar2(100) not null,
   phone     varchar2(25) not null unique
);

create table appointments (
   appointmentid number(10) generated always as identity primary key,
   doctorid      number(10) not null
      references doctors ( doctorid ),
   patientid     number(10) not null
      references patients ( patientid ),
   apptdate      date not null,
   fee           number(10,2) not null check ( fee > 0 ),
   status        varchar2(15) not null check ( status in ( 'SCHEDULED',
                                                    'COMPLETED',
                                                    'CANCELLED' ) )
);
create table appointment_log (
   logid         number(10) generated always as identity primary key,
   appointmentid number(10) not null,
   actiontype    varchar2(10) not null check ( actiontype in ( 'INSERT',
                                                            'UPDATE' ) ),
   actiontime    timestamp default systimestamp not null
);


insert into doctors (
   name,
   specialty,
   consulationfee
) values
   ( 'Dr. Salma Hassan',
     'Cardiology',
     600.00 );

insert into doctors (
   name,
   specialty,
   consulationfee
) values
   ( 'Dr. Karim Mansour',
     'Cardiology',
     550.00 );

insert into doctors (
   name,
   specialty,
   consulationfee
) values
   ( 'Dr. Nada El-Sayed',
     'Orthopedics',
     450.00 );

insert into doctors (
   name,
   specialty,
   consulationfee
) values
   ( 'Dr. Omar Farouk',
     'Orthopedics',
     500.00 );

insert into doctors (
   name,
   specialty,
   consulationfee
) values
   ( 'Dr. Mona Ibrahim',
     'Dermatology',
     350.00 );

insert into doctors (
   name,
   specialty,
   consulationfee
) values
   ( 'Dr. Tariq Adel',
     'Neurology',
     700.00 );

insert into patients (
   name,
   phone
) values
   ( 'Youssef Nabil',
     '+201001112233' );

insert into patients (
   name,
   phone
) values
   ( 'Heba Mahmoud',
     '+201002223344' );

insert into patients (
   name,
   phone
) values
   ( 'Ali Sherif',
     '+201003334455' );

insert into patients (
   name,
   phone
) values
   ( 'Mariam Gamal',
     '+201004445566' );

insert into patients (
   name,
   phone
) values
   ( 'Ziad Tarek',
     '+201005556677' );

insert into patients (
   name,
   phone
) values
   ( 'Rana Khaled',
     '+201006667788' );

grant select on doctors to user2 with grant option;
grant select on patients to user2;
grant select on appointments to user2;
grant select on appointment_log to user2;
grant insert,update on appointments to user2;
grant update on doctors to user2

select grantee,
       table_name,
       privilege,
       grantable
  from user_tab_privs_made
 order by grantee,
          table_name,
          privilege;

create function fn_avg_fee_by_specialty (
   p_specialty in doctors.specialty%type
) return number as
   res number;
begin
   select nvl(
      avg(a.fee),
      0
   )
     into res
     from appointments a
     join doctors d
   on d.doctorid = a.doctorid
    where upper(p_specialty) = upper(d.specialty)
      and a.status != 'CANCELLED';
   return res;
end;

create function fn_total_fees_by_patient (
   p_id in patients.patientid%type
) return number as
   res number;
begin
   select nvl(
      sum(a.fee),
      0
   )
     into res
     from appointments a
     join patients p
   on p.patientid = a.patientid
    where p.patientid = p_id
      and a.status != 'CANCELLED';
   return res;
end;


create function fn_top_doctor return varchar2 as
   docname varchar2(100);
begin
   select name
     into docname
     from (
      select d.name
        from doctors d
        join appointments a
      on a.doctorid = d.doctorid
       where a.status != 'CANCELLED'
       group by d.doctorid,
                d.name
       order by count(a.appointmentid) desc,
                d.doctorid asc
   )
    where rownum = 1;

   return docname;
exception
   when no_data_found then
      return null;
end;


select fn_avg_fee_by_specialty('Cardiology') as avg_cardiology_fee,
       fn_avg_fee_by_specialty('Pediatrics') as avg_empty_specialty_fee,
       fn_total_fees_by_patient(1) as pat1_total_fees,
       fn_total_fees_by_patient(999) as pat_missing_fees,
       fn_top_doctor() as top_doctor
  from dual;

create procedure book_appointment (
   p_doctorid  in appointments.doctorid%type,
   p_patientid in appointments.patientid%type,
   p_apptdate  in appointments.apptdate%type
) as
   res_fee         doctors.consulationfee%type;
   res_docconflict number := 0;
   res_patconflict number := 0;
begin
   begin
      select doctors.consulationfee
        into res_fee
        from doctors
       where doctorid = p_doctorid;
   exception
      when no_data_found then
         raise_application_error(
            -20003,
            'DoctorID '
            || p_doctorid
            || ' does not exist. '
         );
   end;
   select count(*)
     into res_docconflict
     from appointments a
    where a.doctorid = p_doctorid
      and a.apptdate = p_apptdate
      and a.status != 'CANCELLED';
   if ( res_docconflict > 0 ) then
      raise_application_error(
         -20001,
         'Doctor '
         || p_doctorid
         || 'Aleardy has a non-canclled appointment at '
         || to_char(
            p_apptdate,
            'YYYY-MM-DD HH24:MI'
         )
      );
   end if;
   select count(*)
     into res_patconflict
     from appointments a
    where a.patientid = p_patientid
      and a.apptdate = p_apptdate
      and a.status != 'CANCELLED';
   if ( res_patconflict > 0 ) then
      raise_application_error(
         -20002,
         'Patient '
         || p_patientid
         || 'Already has a non-cancelled appointment at '
         || to_char(
            p_apptdate,
            'YYYY-MM-DD HH24:MI'
         )
      );
   end if;
   insert into appointments (
      doctorid,
      patientid,
      apptdate,
      fee,
      status
   ) values
      ( p_doctorid,
        p_patientid,
        p_apptdate,
        res_fee,
        'SCHEDULED' );
end;

grant execute on book_appointment to user2;

   SET SERVEROUTPUT ON;
declare
   res_label varchar2(30);
begin
   for rec in (
      select d.name as doc_name,
             p.name as patient_name,
             d.specialty as specialty,
             a.apptdate as appt_date,
             a.fee as fee,
             a.status as status
        from appointments a
        join patients p
      on p.patientid = a.patientid
        join doctors d
      on d.doctorid = a.doctorid
       order by a.appointmentid
   ) loop
      if rec.status = 'SCHEDULED' then
         res_label := '[UPCOMING SLOT]';
      elsif rec.status = 'COMPLETED' then
         res_label := '[VISITED]';
      else
         res_label := '[CANCELLED]';
      end if;
      dbms_output.put_line(res_label
                           || ' Doctor: '
                           || rec.doc_name
                           || ' | Patient: '
                           || rec.patient_name
                           || ' | Specialty: '
                           || rec.specialty
                           || ' | Date: '
                           || to_char(
         rec.appt_date,
         'YYYY-MM-DD HH24:MI'
      )
                           || ' | Fee: '
                           || to_char(
         rec.fee,
         '999,990.00'
      )
                           || ' | Status: ' || rec.status);
   end loop;
end;

select d.name,
       d.specialty,
       count(a.appointmentid) as numofappointments,
       nvl(
          sum(a.fee),
          0
       ) as total_fees
  from appointments a
  join doctors d
on d.doctorid = a.doctorid
 group by d.name,
          d.specialty
 order by total_fees;

create view v_appointments_details as
   select a.appointmentid,
          a.apptdate,
          a.fee,
          a.status,
          d.doctorid,
          d.name as doctorname,
          d.specialty,
          p.patientid,
          p.name as patientname,
          p.phone
     from appointments a
     join doctors d
   on d.doctorid = a.doctorid
     join patients p
   on p.patientid = a.patientid;


create view v_appointments_summary as
   select d.specialty,
          count(a.appointmentid) as appointmentcount,
          nvl(
             sum(a.fee),
             0
          ) as totalfee
     from doctors d
     left join appointments a
   on a.doctorid = d.doctorid
      and a.status != 'CANCELLED'
    group by d.specialty;

select *
  from v_appointments_details
 order by appointmentid;
select *
  from v_appointments_summary
 order by specialty;

create trigger trg_appointments_log after
   insert or update on appointments
   for each row
declare
   res_action appointment_log.actiontype%type;
begin
   if inserting then
      res_action := 'INSERT';
   elsif updating then
      res_action := 'UPDATE';
   end if;
   insert into appointment_log (
      appointmentid,
      actiontype,
      actiontime
   ) values
      ( :new.appointmentid,
        res_action,
        systimestamp );
end;
insert into appointments (
   doctorid,
   patientid,
   apptdate,
   fee,
   status
) values
   ( 1,
     3,
     to_date('2026-11-25 13:00','YYYY-MM-DD HH24:MI'),
     600.00,
     'SCHEDULED' );

update appointments
   set
   status = 'COMPLETED'
 where appointmentid = 3;

commit;

select logid,
       appointmentid,
       actiontype,
       actiontime
  from appointment_log
 order by logid;


update appointments
   set
   fee = fee + 50
 where appointmentid = 1;
commit;

update appointments
   set
   status = 'COMPLETED'
 where appointmentid = 2;
update doctors
   set
   doctors.consulationfee = consulationfee + 50
 where doctorid = 4;
rollback;
CONN USER2/USER2_123@localhost:1521/FREEPDB1