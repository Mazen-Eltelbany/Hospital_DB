create user user1 identified by "USER1_1234";

create user user2 identified by "USER2_1234";

grant create session to user1 with admin option;

grant create table,
   create sequence,
   create view,
   create procedure,
   create trigger
to user1;

alter user user1
   quota unlimited on users;

alter user user2 identified by "USER2_123";
alter user user2
   account lock;
alter user user2
   account unlock;


select username,
       sid,
       serial#
  from v$session
 where sid = sys_context(
   'USERENV',
   'SID'
);

select grantee,
       privilege,
       admin_option
  from dba_sys_privs
 where grantee in ( 'MANAGER_ROLE',
                    'MANAGER_USER',
                    'USER1',
                    'USER2' )
 order by grantee,
          privilege;

select grantee,
       granted_role,
       admin_option
  from dba_role_privs
 where grantee in ( 'MANAGER_USER',
                    'USER1',
                    'USER2' )
 order by grantee,
          granted_role;

select sid,
       serial#,
       username,
       status,
       blocking_session,
       event
  from v$session
 where blocking_session is not null;
CONN USER1/USER1_1234@localhost:1521/FREEPDB1