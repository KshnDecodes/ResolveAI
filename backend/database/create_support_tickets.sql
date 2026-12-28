-- Run once in the same development database as orders and refunds.
CREATE TABLE IF NOT EXISTS support_tickets (
    ticket_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    customer_id VARCHAR(12) NOT NULL,
    thread_id TEXT NOT NULL,
    reason TEXT NOT NULL,
    conversation_summary TEXT NOT NULL,
    recent_messages JSONB NOT NULL,
    ticket_status VARCHAR(10) NOT NULL DEFAULT 'OPEN'
        CHECK (ticket_status IN ('OPEN', 'RESOLVED')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    resolved_at TIMESTAMPTZ
);

-- Only one open ticket per customer conversation, even during concurrent retries.
CREATE UNIQUE INDEX IF NOT EXISTS one_open_ticket_per_chat
    ON support_tickets (customer_id, thread_id)
    WHERE ticket_status = 'OPEN';