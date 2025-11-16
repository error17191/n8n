CREATE TABLE IF NOT EXISTS items (
	id SERIAL PRIMARY KEY,
	data JSONB NOT NULL,
	created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Index for faster lookups by message SID
CREATE INDEX IF NOT EXISTS idx_items_message_sid ON items((data->>'sid'));
CREATE INDEX IF NOT EXISTS idx_items_account_sid ON items((data->>'account_sid'));



