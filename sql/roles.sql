-- Roles and users (DCL). Run as SYSTEM:
--   sqlplus system@//localhost:1521/FREEPDB1
-- Passwords are typed when the script runs, so they are never stored in the repo.
-- (Avoid the & character in a password.)
ALTER SESSION SET CONTAINER = FREEPDB1;

ACCEPT student_pw CHAR PROMPT 'Choose a password for student_user: ' HIDE
ACCEPT teacher_pw CHAR PROMPT 'Choose a password for teacher_user: ' HIDE

CREATE ROLE periodic_viewer;
CREATE ROLE periodic_teacher;

GRANT CREATE SESSION TO periodic_viewer;
GRANT CREATE SESSION TO periodic_teacher;

-- Student: read only
GRANT SELECT ON periodic.element            TO periodic_viewer;
GRANT SELECT ON periodic.compound           TO periodic_viewer;
GRANT SELECT ON periodic.compound_component TO periodic_viewer;

-- Teacher: read + add/edit/delete compounds and their components
GRANT SELECT ON periodic.element            TO periodic_teacher;
GRANT SELECT, INSERT, UPDATE, DELETE ON periodic.compound           TO periodic_teacher;
GRANT SELECT, INSERT, UPDATE, DELETE ON periodic.compound_component TO periodic_teacher;

CREATE USER student_user IDENTIFIED BY "&student_pw";
CREATE USER teacher_user IDENTIFIED BY "&teacher_pw";

GRANT periodic_viewer  TO student_user;
GRANT periodic_teacher TO teacher_user;
