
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
