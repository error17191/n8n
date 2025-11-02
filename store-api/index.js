import express from 'express';
import getRawBody from 'raw-body';
import { Pool } from 'pg';

const app = express();
const port = process.env.PORT || 3001;

// Postgres connection config from env
const pool = new Pool({
	host: process.env.DB_HOST || 'store-postgres',
	port: Number(process.env.DB_PORT || 5432),
	database: process.env.DB_NAME || 'store',
	user: process.env.DB_USER || 'store',
	password: process.env.DB_PASSWORD || 'store_password',
	max: 5,
	idleTimeoutMillis: 30000,
});

// Health endpoint
app.get('/health', async (_req, res) => {
	try {
		await pool.query('SELECT 1');
		res.json({ status: 'ok' });
	} catch (e) {
		res.status(500).json({ status: 'error', error: e.message });
	}
});

// Accept any payload and store it as JSON
app.post('/items', async (req, res) => {
	try {
		const raw = await getRawBody(req, { encoding: true });
		let jsonData;
		try {
			jsonData = JSON.parse(raw);
		} catch {
			// Not JSON, store as wrapper with raw string
			jsonData = { raw };
		}

		await pool.query('INSERT INTO items (data) VALUES ($1)', [jsonData]);
		return res.status(201).json({ success: true });
	} catch (err) {
		return res.status(500).json({ success: false, error: err.message });
	}
});

app.listen(port, () => {
	console.log(`store-api listening on :${port}`);
});
