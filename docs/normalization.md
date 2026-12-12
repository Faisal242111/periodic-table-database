# Normalization (1NF to BCNF)

## Tables and dependencies
| Table | Candidate keys | Functional dependencies |
|---|---|---|
| `element` | `atomic_number`, `element_name`, `symbol` | each of the three determines the other two |
| `compound` | `compound_id`, `compound_name` | `compound_id` -> name, formula; `compound_name` -> id, formula |
| `compound_component` | (`atomic_number`, `compound_id`) | (`atomic_number`, `compound_id`) -> `atom_count` |

## Steps
- **1NF:** every column holds a single atomic value and there are no repeating groups. Storing a compound's elements inside the `compound` row (for example "H:2, O:1", or columns `element1`, `count1`, `element2`, `count2`) would break 1NF, so the components are rows in `compound_component`.
- **2NF:** the only table with a composite key is `compound_component`, and `atom_count` depends on the whole key. Hydrogen alone or water alone does not determine the count, so there is no partial dependency.
- **3NF:** no non-key attribute depends on another non-key attribute, so there are no transitive dependencies.
- **BCNF:** in every table, each determinant is a candidate key. `element` has three candidate keys (the primary key plus two `UNIQUE` columns), `compound` has two, and `compound_component` has one.

## Design notes
- `chemical_formula` is not unique and is not a key. Different compounds can share a formula (ethanol and dimethyl ether are both C2H6O), and no column depends on it.
- The formula text can also be derived from the components. We keep it deliberately for display and search, and do not count it as a dependency inside one table.
