alter session set container = freepdb1


create role manager_role;

grant create session,
   create user,
   alter user,
   grant any privilege
to manager_role;

grant select on sys.v_$session to manager_role;

create user manager_user identified by "MANAGER1234";

grant manager_role to manager_user;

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

CONN MANAGER_USER/MANAGER1234@localhost:1521/FREEPDB1;