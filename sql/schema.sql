-- Periodic Table Database - Oracle DDL
-- Run as user PERIODIC on FREEPDB1

CREATE TABLE element (
  atomic_number NUMBER(3) CONSTRAINT pk_element PRIMARY KEY,
  element_name  VARCHAR2(50) NOT NULL UNIQUE,
  symbol        VARCHAR2(3)  NOT NULL UNIQUE,
  CONSTRAINT ck_atomic CHECK (atomic_number BETWEEN 1 AND 118)
);

CREATE TABLE compound (
  compound_id      NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  compound_name    VARCHAR2(100) NOT NULL UNIQUE,
  chemical_formula VARCHAR2(50)  NOT NULL
);

CREATE TABLE compound_component (
  atomic_number NUMBER(3) NOT NULL,
  compound_id   NUMBER    NOT NULL,
  atom_count    NUMBER(3) NOT NULL,
  CONSTRAINT pk_cc PRIMARY KEY (atomic_number, compound_id),
  CONSTRAINT fk_cc_element  FOREIGN KEY (atomic_number)
    REFERENCES element(atomic_number),
  CONSTRAINT fk_cc_compound FOREIGN KEY (compound_id)
    REFERENCES compound(compound_id) ON DELETE CASCADE,
  CONSTRAINT ck_cc_count CHECK (atom_count > 0)
);
