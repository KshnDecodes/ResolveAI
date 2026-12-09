CREATE TABLE IF NOT EXISTS refunds (
    refund_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    order_id VARCHAR(12) NOT NULL UNIQUE
        REFERENCES orders(order_id),

    reason TEXT NOT NULL,

    refund_status VARCHAR(20) NOT NULL DEFAULT 'PENDING'
        CHECK (refund_status IN (
            'PENDING',
            'APPROVED',
            'REJECTED',
            'COMPLETED'
        )),

    requested_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    reviewed_at TIMESTAMPTZ
);

SELECT * FROM refunds;