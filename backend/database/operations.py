from psycopg.types.json import Jsonb

from database.connection import get_connection


def get_customer_orders(customer_id: str):
    query = """
        SELECT * FROM orders
        WHERE customer_id = %s
        ORDER BY order_date DESC
    """

    with get_connection() as conn:
        with conn.cursor() as cursor:
            cursor.execute(query, (customer_id,))
            return cursor.fetchall()


def get_order_status(customer_id: str, order_id: str):
    query = """
        SELECT * FROM orders
        WHERE customer_id = %s
        AND order_id = %s
    """

    with get_connection() as conn:
        with conn.cursor() as cursor:
            cursor.execute(query, (customer_id, order_id))
            return cursor.fetchone()


def _check_refund_eligibility(cursor, customer_id: str, order_id: str):

    query = """
        SELECT
            o.order_status,
            o.delivery_date,
            CURRENT_DATE AS today,
            r.refund_id
        FROM orders o
        LEFT JOIN refunds r
            ON o.order_id = r.order_id
        WHERE o.customer_id = %s
        AND o.order_id = %s
    """

    cursor.execute(query, (customer_id, order_id))
    order = cursor.fetchone()

    if order is None:
        return {
            "eligible": False,
            "message": "Order not found for this customer."
        }

    if order["order_status"].upper() != "DELIVERED":
        return {
            "eligible": False,
            "message": "Order has not been delivered yet."
        }

    if order["delivery_date"] is None:
        return {
            "eligible": False,
            "message": "Delivery date is unavailable."
        }

    days_since_delivery = (
        order["today"] - order["delivery_date"]
    ).days

    if not 0 <= days_since_delivery <= 7:
        return {
            "eligible": False,
            "message": "Order is outside the 7-day refund window."
        }

    if order["refund_id"] is not None:
        return {
            "eligible": False,
            "message": "A refund request already exists."
        }

    return {
        "eligible": True,
        "message": "Order is eligible for a refund."
    }


def check_refund_eligibility(customer_id: str, order_id: str):

    with get_connection() as conn:
        with conn.cursor() as cursor:

            return _check_refund_eligibility(
                cursor, customer_id, order_id
            )


def create_refund_request(
    customer_id: str,
    order_id: str,
    reason: str
):

    reason = reason.strip()

    if not reason:
        return {
            "created": False,
            "message": "Refund reason is required."
        }

    with get_connection() as conn:
        with conn.cursor() as cursor:

            eligibility = _check_refund_eligibility(
                cursor, customer_id, order_id
            )

            if not eligibility["eligible"]:
                return {
                    "created": False,
                    "message": eligibility["message"]
                }

            query = """
                INSERT INTO refunds (order_id, reason)
                VALUES (%s, %s)
                ON CONFLICT (order_id) DO NOTHING
                RETURNING refund_id, order_id, refund_status
            """

            cursor.execute(query, (order_id, reason))
            refund = cursor.fetchone()

            if refund is None:
                return {
                    "created": False,
                    "message": "A refund request already exists."
                }

            return {
                "created": True,
                "message": "Refund request submitted for approval.",
                "refund": refund
            }


# Staff only. The API must verify the staff role before calling these functions.
# "complete" records a simulated payout.
TRANSITIONS = {
    "approve": ("PENDING", "APPROVED"),
    "reject": ("PENDING", "REJECTED"),
    "complete": ("APPROVED", "COMPLETED"),
}


def list_refunds():
    """List refunds waiting for review or simulated completion."""
    query = """
        SELECT r.refund_id, r.order_id, o.customer_id, o.product_name,
               o.amount, r.reason, r.refund_status
        FROM refunds r
        JOIN orders o ON o.order_id = r.order_id
        WHERE r.refund_status IN ('PENDING', 'APPROVED')
        ORDER BY r.refund_id
    """

    with get_connection() as conn:
        return conn.execute(query).fetchall()


def review_refund(refund_id: int, action: str):
    """Return the updated row, or None for a missing ID or invalid state change."""
    if action not in TRANSITIONS:
        raise ValueError("Expected approve, reject or complete.")

    current, target = TRANSITIONS[action]

    # Checking the current status in the UPDATE also handles duplicate clicks.
    query = """
        UPDATE refunds
        SET refund_status = %s,
            reviewed_at = CASE
                WHEN refund_status = 'PENDING' THEN CURRENT_TIMESTAMP
                ELSE reviewed_at
            END
        WHERE refund_id = %s AND refund_status = %s
        RETURNING refund_id, order_id, refund_status, reviewed_at
    """

    with get_connection() as conn:
        return conn.execute(query, (target, refund_id, current)).fetchone()


def open_support_ticket(customer_id: str, thread_id: str, reason: str,
                        summary: str, messages: list[dict]):
    """Keep the opening summary and refresh the recent chat on a repeat request."""
    query = """
        INSERT INTO support_tickets (
            customer_id, thread_id, reason, conversation_summary, recent_messages
        )
        VALUES (%s, %s, %s, %s, %s)
        ON CONFLICT (customer_id, thread_id) WHERE ticket_status = 'OPEN'
        DO UPDATE SET recent_messages = EXCLUDED.recent_messages
        RETURNING ticket_id, ticket_status
    """
    with get_connection() as conn:
        params = (customer_id, thread_id, reason, summary, Jsonb(messages))
        return conn.execute(query, params).fetchone()


# Staff inbox. Only authorized staff endpoints should expose these two functions.
def list_support_tickets():
    query = """
        SELECT ticket_id, customer_id, reason, conversation_summary,
               recent_messages, ticket_status, created_at
        FROM support_tickets
        WHERE ticket_status = 'OPEN'
        ORDER BY created_at, ticket_id
    """
    with get_connection() as conn:
        return conn.execute(query).fetchall()


def resolve_support_ticket(ticket_id: int):
    """Return None if the ticket is missing or already resolved."""
    query = """
        UPDATE support_tickets
        SET ticket_status = 'RESOLVED', resolved_at = CURRENT_TIMESTAMP
        WHERE ticket_id = %s AND ticket_status = 'OPEN'
        RETURNING ticket_id, ticket_status, resolved_at
    """
    with get_connection() as conn:
        return conn.execute(query, (ticket_id,)).fetchone()
