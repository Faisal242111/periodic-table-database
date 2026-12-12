const path = require('path'), crypto = require('crypto');
const express = require('express'), oracledb = require('oracledb');
oracledb.outFormat = oracledb.OUT_FORMAT_OBJECT;
const { DB_CONNECT, STUDENT_USER, STUDENT_PASSWORD, PORT = 3000 } = process.env;
const app = express(), sessions = new Map();
let pool;
app.use(express.json());
app.use(express.static(path.join(__dirname, 'public')));

// creds = null -> student pool (read only); creds = {user,password} -> that Oracle account
async function withConn(creds, fn) {
  const c = creds
    ? await oracledb.getConnection({ ...creds, connectString: DB_CONNECT })
    : await pool.getConnection();
  try { return await fn(c); } finally { await c.close(); }
}
const query = (sql, b = {}) => withConn(null, async c => (await c.execute(sql, b)).rows);

function auth(req, res, next) {
  const s = sessions.get(req.get('x-token'));
  if (!s) return res.status(401).json({ error: 'Teacher login required' });
  req.creds = s; next();
}

app.get('/api/elements', async (req, res) => {
  try {
    res.json(await query('SELECT atomic_number "n", element_name "name", symbol "sym" FROM periodic.element ORDER BY atomic_number'));
  } catch (e) { res.status(500).json({ error: e.message }); }
});

app.get('/api/compounds', async (req, res) => {
  const q = (req.query.q || '').trim(), el = parseInt(req.query.el, 10);
  let where = '1=1'; const b = {};
  if (q) { where += ' AND (UPPER(c.compound_name) LIKE :q OR UPPER(c.chemical_formula) LIKE :q)'; b.q = '%' + q.toUpperCase() + '%'; }
  if (el) { where += ' AND c.compound_id IN (SELECT compound_id FROM periodic.compound_component WHERE atomic_number = :el)'; b.el = el; }
  try {
    const rows = await query(`SELECT c.compound_id "id", c.compound_name "name", c.chemical_formula "formula",
        e.atomic_number "n", e.symbol "sym", cc.atom_count "cnt"
      FROM periodic.compound c
      JOIN periodic.compound_component cc ON cc.compound_id = c.compound_id
      JOIN periodic.element e ON e.atomic_number = cc.atomic_number
      WHERE ${where} ORDER BY c.compound_name, e.atomic_number`, b);
    const map = new Map();
    for (const r of rows) {
      if (!map.has(r.id)) map.set(r.id, { id: r.id, name: r.name, formula: r.formula, parts: [] });
      map.get(r.id).parts.push({ n: r.n, sym: r.sym, cnt: r.cnt });
    }
    res.json([...map.values()]);
  } catch (e) { res.status(500).json({ error: e.message }); }
});

// Login = real Oracle authentication, then check the account holds the teacher role
app.post('/api/login', async (req, res) => {
  const { user, password } = req.body || {};
  try {
    const ok = await withConn({ user, password }, async c =>
      (await c.execute("SELECT COUNT(*) AS n FROM session_roles WHERE role = 'PERIODIC_TEACHER'")).rows[0].N > 0);
    if (!ok) return res.status(403).json({ error: 'This account is not a teacher account' });
    const token = crypto.randomUUID();
    sessions.set(token, { user, password });
    res.json({ token, user: user.toLowerCase() });
  } catch { res.status(401).json({ error: 'Invalid username or password' }); }
});
app.post('/api/logout', (req, res) => { sessions.delete(req.get('x-token')); res.json({ ok: true }); });

app.post('/api/compounds', auth, async (req, res) => {
  const { name, formula, components } = req.body || {};
  const bad = !name || name.length > 100 || !/^[A-Za-z0-9()]{1,50}$/.test(formula || '') ||
    !Array.isArray(components) || !components.length ||
    components.some(x => !Number.isInteger(x.atomic_number) || x.atomic_number < 1 || x.atomic_number > 118 ||
      !Number.isInteger(x.count) || x.count < 1 || x.count > 999) ||
    new Set(components.map(x => x.atomic_number)).size !== components.length;
  if (bad) return res.status(400).json({ error: 'Invalid data: check name, formula, and components (no repeated elements)' });
  try {
    const id = await withConn(req.creds, async c => {
      const r = await c.execute(
        'INSERT INTO periodic.compound (compound_name, chemical_formula) VALUES (:n, :f) RETURNING compound_id INTO :id',
        { n: name.trim(), f: formula, id: { dir: oracledb.BIND_OUT, type: oracledb.NUMBER } });
      const id = r.outBinds.id[0];
      for (const x of components)
        await c.execute('INSERT INTO periodic.compound_component VALUES (:a, :i, :n)', { a: x.atomic_number, i: id, n: x.count });
      await c.commit();
      return id;
    });
    res.json({ id });
  } catch (e) { res.status(e.errorNum === 1 ? 409 : 500).json({ error: e.errorNum === 1 ? 'A compound with this name already exists' : e.message }); }
});

app.delete('/api/compounds/:id', auth, async (req, res) => {
  try {
    await withConn(req.creds, async c => {
      await c.execute('DELETE FROM periodic.compound WHERE compound_id = :id', { id: parseInt(req.params.id, 10) });
      await c.commit();
    });
    res.json({ ok: true });
  } catch (e) { res.status(500).json({ error: e.message }); }
});

(async () => {
  pool = await oracledb.createPool({ user: STUDENT_USER, password: STUDENT_PASSWORD, connectString: DB_CONNECT, poolMin: 1, poolMax: 4 });
  app.listen(PORT, () => console.log(`Periodic Table Database running at http://localhost:${PORT}`));
})().catch(e => { console.error('Startup failed:', e.message); process.exit(1); });
