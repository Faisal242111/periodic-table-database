# Test plan

Fill the last column when each test is done.

## Integrity (run `sql/tests.sql` as `periodic`)
| Test | Expected | Done |
|---|---|---|
| T1 non-existent element | ORA-02291 | ✅ ORA-02291 (FK_CC_ELEMENT), 2026-12-12 |
| T2 non-existent compound | ORA-02291 | ✅ ORA-02291 (FK_CC_COMPOUND), 2026-12-12 |
| T3 atom_count = 0 | ORA-02290 | ✅ ORA-02290 (CK_CC_COUNT), 2026-12-12 |
| T4 duplicate component | ORA-00001 | ✅ ORA-00001 (PK_CC), 2026-12-12 |
| T5 delete element in use | ORA-02292 | ✅ ORA-02292 (FK_CC_ELEMENT), 2026-12-12 |
| T6 duplicate compound name | ORA-00001 | ✅ ORA-00001 (UNIQUE compound_name), 2026-12-12 |
| T7 atomic number 119 | ORA-02290 | ✅ ORA-02290 (CK_ATOMIC), 2026-12-12 |
| T8 cascade delete | components_before = 1, orphans = 0 | ✅ components_before = 1, orphans = 0, 2026-12-12 |

## Website: search, add, delete
| Test | Expected | Done |
|---|---|---|
| Type `gold` or `Au` in the element search | all other elements fade | |
| Click Oxygen | 21 compounds with the original data | |
| Type `acid` in the compound search | 4 compounds | |
| Click Water | H and O are highlighted | |
| Teacher adds MgCl2 (Mg x1, Cl x2) | green confirmation, compound appears | |
| Teacher adds the same name again | error: name already exists | |
| Teacher deletes the test compound | compound disappears | |

## Permissions
| Test | Expected | Done |
|---|---|---|
| Student `INSERT INTO periodic.compound ...` in SQL*Plus | ORA-41900 (missing INSERT privilege) | |
| Teacher `INSERT` into compound, then `ROLLBACK` | 1 row created | |
| Teacher `UPDATE periodic.element ...` | insufficient privileges | |
| Website, student mode | no Add form, no Delete buttons | |
| Website login with a wrong password | error message | |
| Website login with `student_user` | rejected: not a teacher account | |

## SQL command demo (run `sql/commands_demo.sql` as `periodic`)
| Test | Expected | Done |
|---|---|---|
| DDL: CREATE, ALTER, TRUNCATE, DROP on `demo_note` | each succeeds, 0 rows after TRUNCATE | ✅ 2026-12-12 |
| TCL: SAVEPOINT, then ROLLBACK TO savepoint | formula `Yy` before, `Xx` after the partial rollback | ✅ 2026-12-12 |
| DCL: REVOKE then GRANT SELECT on `compound` | Revoke succeeded, Grant succeeded | ✅ 2026-12-12 |

