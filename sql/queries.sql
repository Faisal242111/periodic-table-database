-- Periodic Table Database - demo queries

-- 1) All compounds with their elements and atom counts (3-table JOIN)
SELECT c.compound_name, c.chemical_formula, e.symbol, e.element_name, cc.atom_count
FROM compound c
JOIN compound_component cc ON c.compound_id = cc.compound_id
JOIN element e ON e.atomic_number = cc.atomic_number
ORDER BY c.compound_name, e.atomic_number;

-- 2) Compounds that contain Oxygen
SELECT c.compound_name, c.chemical_formula
FROM compound c
JOIN compound_component cc ON c.compound_id = cc.compound_id
JOIN element e ON e.atomic_number = cc.atomic_number
WHERE e.symbol = 'O';

-- 3) Number of distinct elements per compound
SELECT c.compound_name, COUNT(*) AS element_types, SUM(cc.atom_count) AS total_atoms
FROM compound c
JOIN compound_component cc ON c.compound_id = cc.compound_id
GROUP BY c.compound_name
ORDER BY total_atoms DESC;
