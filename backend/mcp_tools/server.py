
import json

from mcp.server import MCPServer
from database import operations

mcp = MCPServer("Customer Support Tools")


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


if __name__ == "__main__":
    mcp.run(transport="stdio")
