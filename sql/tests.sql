-- Referential integrity and constraint tests. Run as PERIODIC.
-- Each test should FAIL with the error shown; the last test proves ON DELETE CASCADE.
SET ECHO ON
WHENEVER SQLERROR CONTINUE

PROMPT T1: component with a non-existent element  -> expect ORA-02291 (FK to element)
INSERT INTO compound_component SELECT 200, compound_id, 1 FROM compound WHERE chemical_formula = 'H2O';

PROMPT T2: component with a non-existent compound -> expect ORA-02291 (FK to compound)
INSERT INTO compound_component VALUES (1, 99999, 1);

PROMPT T3: atom_count = 0 -> expect ORA-02290 (CHECK atom_count > 0)
INSERT INTO compound_component SELECT 2, compound_id, 0 FROM compound WHERE chemical_formula = 'H2O';

PROMPT T4: same element twice in one compound -> expect ORA-00001 (composite primary key)
INSERT INTO compound_component SELECT 1, compound_id, 5 FROM compound WHERE chemical_formula = 'H2O';

PROMPT T5: delete an element that is used by compounds -> expect ORA-02292 (child records found)
DELETE FROM element WHERE atomic_number = 1;

PROMPT T6: duplicate compound name -> expect ORA-00001 (UNIQUE compound_name)
INSERT INTO compound (compound_name, chemical_formula) VALUES ('Water', 'H2O');

PROMPT T7: atomic number outside 1-118 -> expect ORA-02290 (CHECK ck_atomic)
INSERT INTO element VALUES (119, 'Testium', 'Tt');

PROMPT T8: deleting a compound also deletes its components (ON DELETE CASCADE)
INSERT INTO compound (compound_name, chemical_formula) VALUES ('Cascade Test', 'XX');
INSERT INTO compound_component SELECT 1, compound_id, 1 FROM compound WHERE compound_name = 'Cascade Test';
SELECT COUNT(*) AS components_before FROM compound_component cc JOIN compound c ON c.compound_id = cc.compound_id WHERE c.compound_name = 'Cascade Test';
DELETE FROM compound WHERE compound_name = 'Cascade Test';
PROMPT Orphan components (expect 0):
SELECT COUNT(*) AS orphans FROM compound_component WHERE compound_id NOT IN (SELECT compound_id FROM compound);
ROLLBACK;
