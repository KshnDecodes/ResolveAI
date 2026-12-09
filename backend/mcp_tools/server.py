
import json

from mcp.server import MCPServer
from database import operations

mcp = MCPServer("Customer Support Tools")

# Order Tools

@mcp.tool()
def get_customer_orders(customer_id: str) -> str:
    """Retrieve all orders belonging to a customer."""

    orders = operations.get_customer_orders(customer_id)

    return json.dumps(orders, default=str)


@mcp.tool()
def get_order_status(customer_id: str, order_id: str) -> str:
    """Retrieve details and status of a specific customer's order."""

    order = operations.get_order_status(customer_id, order_id)

    if order is None:
        return "Order not found for this customer."

    return json.dumps(order, default=str)


# Refund Tools

@mcp.tool()
def check_refund_eligibility(
    customer_id: str,
    order_id: str
) -> str:
    """Check whether an order is eligible for a refund."""

    result = operations.check_refund_eligibility(
        customer_id,
        order_id
    )

    return json.dumps(result, default=str)


@mcp.tool()
def create_refund_request(
    customer_id: str,
    order_id: str,
    reason: str
) -> str:
    """Submit an eligible refund request for human approval.
    This does not execute or approve the refund."""

    result = operations.create_refund_request(
        customer_id,
        order_id,
        reason
    )

    return json.dumps(result, default=str)


if __name__ == "__main__":
    mcp.run(transport="stdio")
