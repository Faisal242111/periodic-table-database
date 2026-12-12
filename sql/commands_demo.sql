-- Demo of DDL, TCL and DCL commands. Run as PERIODIC. Uses a scratch table, so real data is safe.
SET ECHO ON

-- DDL
CREATE TABLE demo_note (id NUMBER PRIMARY KEY, note VARCHAR2(50));
ALTER TABLE demo_note ADD (author VARCHAR2(30));
INSERT INTO demo_note VALUES (1, 'first note', 'team');
COMMIT;
TRUNCATE TABLE demo_note;
SELECT COUNT(*) AS rows_after_truncate FROM demo_note;
DROP TABLE demo_note PURGE;

-- TCL: SAVEPOINT and partial rollback
INSERT INTO compound (compound_name, chemical_formula) VALUES ('Demo Compound', 'Xx');
SAVEPOINT after_insert;
UPDATE compound SET chemical_formula = 'Yy' WHERE compound_name = 'Demo Compound';
SELECT chemical_formula FROM compound WHERE compound_name = 'Demo Compound';
ROLLBACK TO after_insert;
SELECT chemical_formula FROM compound WHERE compound_name = 'Demo Compound';
ROLLBACK;

-- DCL: take a privilege away, then give it back
REVOKE SELECT ON compound FROM periodic_viewer;
GRANT  SELECT ON compound TO periodic_viewer;
