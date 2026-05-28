import express from 'express';
import cors from 'cors';
import pg from 'pg';
import bcrypt from 'bcryptjs';
import jwt from 'jsonwebtoken';

const { Pool } = pg;

const PORT = Number(process.env.PORT) || 8080;
const JWT_SECRET = process.env.JWT_SECRET || 'dev-only-change-me';
const JWT_EXPIRES = process.env.JWT_EXPIRES || '7d';
const DATABASE_URL =
  process.env.DATABASE_URL ||
  'postgres://fit:fit@localhost:5432/fit_ai';

const pool = new Pool({ connectionString: DATABASE_URL });

const app = express();
app.use(cors());
app.use(express.json({ limit: '1mb' }));

app.get('/health', (_req, res) => {
  res.json({ ok: true });
});

function signToken(user) {
  return jwt.sign(
    { sub: user.id, email: user.email },
    JWT_SECRET,
    { expiresIn: JWT_EXPIRES },
  );
}

function authMiddleware(req, res, next) {
  const h = req.headers.authorization;
  if (!h || !h.startsWith('Bearer ')) {
    return res.status(401).json({ error: 'Unauthorized' });
  }
  const token = h.slice(7);
  try {
    const payload = jwt.verify(token, JWT_SECRET);
    req.userId = payload.sub;
    req.userEmail = payload.email;
    next();
  } catch {
    return res.status(401).json({ error: 'Invalid token' });
  }
}

function mapUserRow(row) {
  return {
    id: row.id,
    email: row.email,
    height: row.height,
    weight: row.weight,
    gender: row.gender,
    goal: row.goal,
    createdAt: row.created_at,
  };
}

app.post('/api/auth/register', async (req, res) => {
  const { email, password } = req.body || {};
  if (!email || !password || typeof email !== 'string' || typeof password !== 'string') {
    return res.status(400).json({ error: 'email and password required' });
  }
  if (password.length < 6) {
    return res.status(400).json({ error: 'password too short' });
  }
  const passwordHash = await bcrypt.hash(password, 10);
  try {
    const r = await pool.query(
      `INSERT INTO users (email, password_hash)
       VALUES ($1, $2)
       RETURNING id, email, height, weight, gender, goal, created_at`,
      [email.trim().toLowerCase(), passwordHash],
    );
    const user = mapUserRow(r.rows[0]);
    const token = signToken(user);
    return res.status(201).json({ token, user });
  } catch (e) {
    if (e.code === '23505') {
      return res.status(409).json({ error: 'email already registered' });
    }
    console.error(e);
    return res.status(500).json({ error: 'server error' });
  }
});

app.post('/api/auth/login', async (req, res) => {
  const { email, password } = req.body || {};
  if (!email || !password) {
    return res.status(400).json({ error: 'email and password required' });
  }
  const r = await pool.query(
    `SELECT id, email, password_hash, height, weight, gender, goal, created_at
     FROM users WHERE email = $1`,
    [email.trim().toLowerCase()],
  );
  if (r.rows.length === 0) {
    return res.status(401).json({ error: 'invalid credentials' });
  }
  const row = r.rows[0];
  const ok = await bcrypt.compare(password, row.password_hash);
  if (!ok) {
    return res.status(401).json({ error: 'invalid credentials' });
  }
  const user = mapUserRow(row);
  const token = signToken(user);
  return res.json({ token, user });
});

app.get('/api/me', authMiddleware, async (req, res) => {
  const r = await pool.query(
    `SELECT id, email, height, weight, gender, goal, created_at FROM users WHERE id = $1`,
    [req.userId],
  );
  if (r.rows.length === 0) {
    return res.status(404).json({ error: 'not found' });
  }
  res.json(mapUserRow(r.rows[0]));
});

app.patch('/api/me', authMiddleware, async (req, res) => {
  const { height, weight, gender, goal } = req.body || {};
  const r = await pool.query(
    `UPDATE users SET
       height = COALESCE($1, height),
       weight = COALESCE($2, weight),
       gender = COALESCE($3, gender),
       goal = COALESCE($4, goal)
     WHERE id = $5
     RETURNING id, email, height, weight, gender, goal, created_at`,
    [height ?? null, weight ?? null, gender ?? null, goal ?? null, req.userId],
  );
  if (r.rows.length === 0) {
    return res.status(404).json({ error: 'not found' });
  }
  res.json(mapUserRow(r.rows[0]));
});

app.get('/api/workouts', authMiddleware, async (req, res) => {
  const limit = Math.min(Number(req.query.limit) || 100, 500);
  const r = await pool.query(
    `SELECT id, workout_date, total_minutes, total_calories, exercises
     FROM workouts WHERE user_id = $1
     ORDER BY workout_date DESC
     LIMIT $2`,
    [req.userId, limit],
  );
  const list = r.rows.map((row) => ({
    id: row.id,
    date: row.workout_date,
    totalMinutes: row.total_minutes,
    totalCalories: row.total_calories,
    exercises: row.exercises,
  }));
  res.json({ workouts: list });
});

app.post('/api/workouts', authMiddleware, async (req, res) => {
  const { totalMinutes, totalCalories, exercises } = req.body || {};
  if (
    totalMinutes == null ||
    totalCalories == null ||
    !Array.isArray(exercises)
  ) {
    return res.status(400).json({
      error: 'totalMinutes, totalCalories, exercises[] required',
    });
  }
  const r = await pool.query(
    `INSERT INTO workouts (user_id, total_minutes, total_calories, exercises)
     VALUES ($1, $2, $3, $4::jsonb)
     RETURNING id, workout_date, total_minutes, total_calories, exercises`,
    [req.userId, totalMinutes, totalCalories, JSON.stringify(exercises)],
  );
  const row = r.rows[0];
  res.status(201).json({
    id: row.id,
    date: row.workout_date,
    totalMinutes: row.total_minutes,
    totalCalories: row.total_calories,
    exercises: row.exercises,
  });
});

function dateOnlyUtc(d) {
  return new Date(Date.UTC(d.getUTCFullYear(), d.getUTCMonth(), d.getUTCDate()));
}

app.get('/api/workouts/statistics', authMiddleware, async (req, res) => {
  const days = Math.min(Math.max(Number(req.query.days) || 7, 1), 90);
  const r = await pool.query(
    `SELECT workout_date, total_minutes, total_calories, exercises
     FROM workouts WHERE user_id = $1
     ORDER BY workout_date DESC`,
    [req.userId],
  );

  const now = new Date();
  const today = dateOnlyUtc(now);
  const startDay = new Date(today);
  startDay.setUTCDate(startDay.getUTCDate() - (days - 1));

  const recentHistory = [];
  let totalMinutes = 0;
  let totalCalories = 0;
  const caloriesByDay = {};
  const minutesByDay = {};

  for (const row of r.rows) {
    const wd = new Date(row.workout_date);
    const dOnly = dateOnlyUtc(wd);
    if (dOnly < startDay || dOnly > today) continue;

    const dayKey = `${dOnly.getUTCFullYear()}-${String(dOnly.getUTCMonth() + 1).padStart(2, '0')}-${String(dOnly.getUTCDate()).padStart(2, '0')}`;
    totalMinutes += row.total_minutes;
    totalCalories += row.total_calories;
    caloriesByDay[dayKey] = (caloriesByDay[dayKey] || 0) + row.total_calories;
    minutesByDay[dayKey] = (minutesByDay[dayKey] || 0) + row.total_minutes;

    recentHistory.push({
      date: wd.toISOString(),
      totalMinutes: row.total_minutes,
      totalCalories: row.total_calories,
      exercises: row.exercises || [],
    });
  }

  res.json({
    totalMinutes,
    totalCalories,
    workoutCount: recentHistory.length,
    caloriesByDay,
    minutesByDay,
    recentHistory,
  });
});

app.use((err, _req, res, _next) => {
  console.error(err);
  res.status(500).json({ error: 'server error' });
});

app.listen(PORT, '0.0.0.0', () => {
  console.log(`fit-ai-api listening on 0.0.0.0:${PORT}`);
});
