-- Periodic Table Database - sample data (elements 1-10 and 5 compounds)

INSERT ALL
  INTO element VALUES (1, 'Hydrogen', 'H')
  INTO element VALUES (2, 'Helium', 'He')
  INTO element VALUES (3, 'Lithium', 'Li')
  INTO element VALUES (4, 'Beryllium', 'Be')
  INTO element VALUES (5, 'Boron', 'B')
  INTO element VALUES (6, 'Carbon', 'C')
  INTO element VALUES (7, 'Nitrogen', 'N')
  INTO element VALUES (8, 'Oxygen', 'O')
  INTO element VALUES (9, 'Fluorine', 'F')
  INTO element VALUES (10, 'Neon', 'Ne')
SELECT 1 FROM dual;

INSERT INTO compound (compound_name, chemical_formula) VALUES ('Water', 'H2O');
INSERT INTO compound (compound_name, chemical_formula) VALUES ('Carbon Dioxide', 'CO2');
INSERT INTO compound (compound_name, chemical_formula) VALUES ('Ammonia', 'NH3');
INSERT INTO compound (compound_name, chemical_formula) VALUES ('Methane', 'CH4');
INSERT INTO compound (compound_name, chemical_formula) VALUES ('Hydrogen Fluoride', 'HF');

INSERT INTO compound_component SELECT 1, compound_id, 2 FROM compound WHERE chemical_formula = 'H2O';
INSERT INTO compound_component SELECT 8, compound_id, 1 FROM compound WHERE chemical_formula = 'H2O';
INSERT INTO compound_component SELECT 6, compound_id, 1 FROM compound WHERE chemical_formula = 'CO2';
INSERT INTO compound_component SELECT 8, compound_id, 2 FROM compound WHERE chemical_formula = 'CO2';
INSERT INTO compound_component SELECT 7, compound_id, 1 FROM compound WHERE chemical_formula = 'NH3';
INSERT INTO compound_component SELECT 1, compound_id, 3 FROM compound WHERE chemical_formula = 'NH3';
INSERT INTO compound_component SELECT 6, compound_id, 1 FROM compound WHERE chemical_formula = 'CH4';
INSERT INTO compound_component SELECT 1, compound_id, 4 FROM compound WHERE chemical_formula = 'CH4';
INSERT INTO compound_component SELECT 1, compound_id, 1 FROM compound WHERE chemical_formula = 'HF';
INSERT INTO compound_component SELECT 9, compound_id, 1 FROM compound WHERE chemical_formula = 'HF';

COMMIT;
