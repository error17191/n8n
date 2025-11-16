mport express from 'express';
import getRawBody from 'raw-body';
import { Pool } from 'pg';
import crypto from 'crypto';

const app = express();
const port = process.env.PORT || 3001;

// Middleware to parse form-encoded data (Twilio uses application/x-www-form-urlencoded)
app.use(express.urlencoded({ extended: true }));
app.use(express.json());

// Postgres connection config from env
const pool = new Pool({
	host: process.env.DB_HOST || 'twilio-mock-db',
	port: Number(process.env.DB_PORT || 5432),
	database: process.env.DB_NAME || 'store',
	user: process.env.DB_USER || 'store',
	password: process.env.DB_PASSWORD || 'store_password',
	max: 5,
	idleTimeoutMillis: 30000,
});

// Helper function to generate Twilio-like SID (SM + 32 hex chars = 34 chars total)
function generateMessageSid() {
	const randomBytes = crypto.randomBytes(16);
	return 'SM' + randomBytes.toString('hex');
}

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

// Random success endpoint
app.get('/random-success', (_req, res) => {
	const success = Math.random() >= 0.5;
	res.json({ success });
});

// Twilio API: Send a message
// POST /2010-04-01/Accounts/{AccountSid}/Messages.json
app.post('/2010-04-01/Accounts/:AccountSid/Messages.json', async (req, res) => {
	try {
		const { AccountSid } = req.params;
		const { To, From, template_id, template_variables } = req.body;

		// Generate a Twilio-like message SID
		const messageSid = generateMessageSid();
		const now = new Date().toISOString();

		// Prepare message data to store
		const messageData = {
			sid: messageSid,
			account_sid: AccountSid,
			to: To,
			from: From,
			template_id: template_id || null,
			template_variables: template_variables || null,
			status: 'queued',
			date_created: now,
			date_sent: null,
			date_updated: now,
		};

		// Store in items table
		await pool.query('INSERT INTO items (data) VALUES ($1)', [messageData]);

		// Return Twilio-like response
		res.status(201).json({
			sid: messageSid,
			date_created: now,
			date_updated: now,
			date_sent: null,
			account_sid: AccountSid,
			to: To,
			from: From,
			messaging_service_sid: null,
			body: null,
			status: 'queued',
			num_segments: '1',
			num_media: '0',
			direction: 'outbound-api',
			api_version: '2010-04-01',
			price: null,
			price_unit: null,
			error_code: null,
			error_message: null,
			uri: `/2010-04-01/Accounts/${AccountSid}/Messages/${messageSid}.json`,
		});
	} catch (err) {
		console.error('Error sending message:', err);
		res.status(500).json({ error: err.message });
	}
});

// Twilio API: Get message by SID
// GET /2010-04-01/Accounts/{AccountSid}/Messages/{MessageSid}.json
app.get('/2010-04-01/Accounts/:AccountSid/Messages/:MessageSid.json', async (req, res) => {
	try {
		const { AccountSid, MessageSid } = req.params;

		// Find message in items table by SID
		const result = await pool.query(
			"SELECT data FROM items WHERE data->>'sid' = $1 AND data->>'account_sid' = $2 ORDER BY created_at DESC LIMIT 1",
			[MessageSid, AccountSid]
		);

		if (result.rows.length === 0) {
			return res.status(404).json({
				status: 404,
				message: `The requested resource /2010-04-01/Accounts/${AccountSid}/Messages/${MessageSid}.json was not found`,
				code: 20404,
				more_info: 'https://www.twilio.com/docs/errors/20404',
			});
		}

		const messageData = result.rows[0].data;
		const now = new Date().toISOString();

		// Randomly set status: sent, delivered, or failed
		const statuses = ['sent', 'delivered', 'failed'];
		const randomStatus = statuses[Math.floor(Math.random() * statuses.length)];
		
		// Update status and dates based on the random status
		let dateSent = messageData.date_sent;
		let errorCode = messageData.error_code;
		let errorMessage = messageData.error_message;

		if (randomStatus === 'sent' || randomStatus === 'delivered') {
			dateSent = messageData.date_sent || now;
			errorCode = null;
			errorMessage = null;
		} else if (randomStatus === 'failed') {
			dateSent = null;
			errorCode = messageData.error_code || 30008; // Twilio error code for unknown error
			errorMessage = messageData.error_message || 'Unknown error';
		}

		// Update the message data in the database
		const updatedData = {
			...messageData,
			status: randomStatus,
			date_sent: dateSent,
			date_updated: now,
			error_code: errorCode,
			error_message: errorMessage,
		};

		await pool.query(
			"UPDATE items SET data = $1 WHERE data->>'sid' = $2 AND data->>'account_sid' = $3",
			[updatedData, MessageSid, AccountSid]
		);

		// Return Twilio-like response
		res.json({
			sid: messageData.sid,
			date_created: messageData.date_created || now,
			date_updated: now,
			date_sent: dateSent,
			account_sid: messageData.account_sid,
			to: messageData.to,
			from: messageData.from,
			messaging_service_sid: null,
			body: messageData.body || null,
			status: randomStatus,
			num_segments: '1',
			num_media: '0',
			direction: 'outbound-api',
			api_version: '2010-04-01',
			price: null,
			price_unit: null,
			error_code: errorCode,
			error_message: errorMessage,
			uri: `/2010-04-01/Accounts/${AccountSid}/Messages/${MessageSid}.json`,
			// Include template info if present
			...(messageData.template_id && { template_id: messageData.template_id }),
			...(messageData.template_variables && { template_variables: messageData.template_variables }),
		});
	} catch (err) {
		console.error('Error retrieving message:', err);
		res.status(500).json({ error: err.message });
	}
});

app.listen(port, () => {
	console.log(`twilio-mock listening on :${port}`);
});

