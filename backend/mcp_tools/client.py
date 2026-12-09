
import asyncio
import sys

from mcp import Client, StdioServerParameters
from mcp.types import TextContent


async def main():

    server = StdioServerParameters(
        command=sys.executable,
        args=["-m", "mcp_tools.server"]
    )

    async with Client(server) as client:

        tools = await client.list_tools()

        print("Available tools:")

        for tool in tools.tools:
            print("-", tool.name)

        result = await client.call_tool(
            "check_refund_eligibility",
            {
                "customer_id": "C001",
                "order_id": "ORD1001"
            }
        )

        if result.is_error:
            raise RuntimeError(str(result.content))

        print("\nTool response:")

        for block in result.content:
            if isinstance(block, TextContent):
                print(block.text)


if __name__ == "__main__":
    asyncio.run(main())
