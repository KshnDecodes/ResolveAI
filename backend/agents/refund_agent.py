"""The model can check eligibility or propose a refund. Only the workflow submits it."""
import asyncio
import json
import os
import sys

from dotenv import load_dotenv
from langchain.agents import create_agent
from langchain.tools import tool
from langchain_groq import ChatGroq
from mcp import Client, StdioServerParameters
from mcp.types import TextContent

load_dotenv()

llm = ChatGroq(
    model=os.getenv("GROQ_MODEL", "openai/gpt-oss-120b"),
    temperature=0.1,
    timeout=30,
    max_retries=1,
)

SYSTEM_PROMPT = """
You are an electronics store refund assistant. Use earlier messages only
to understand the latest request. Never invent an order ID or reason.
- If the order is missing or ambiguous, ask which order the customer means.
- For eligibility questions, only call check_refund_eligibility.
- For an explicit refund request, ask for the reason if missing.
- Once the customer provides the order and reason, call prepare_refund_request
  alone. It checks eligibility too. Use the customer's own reason.
- Never reuse a reason from another order or a cancelled request.
- Select one tool at most. You cannot submit, approve or complete a refund.
- Never claim an action happened. Keep questions brief in the customer's language.
"""


async def call_refund_tool(name: str, customer_id: str, order_id: str, **extra):
    server = StdioServerParameters(command=sys.executable, args=["-m", "mcp_tools.server"])
    arguments = {"customer_id": customer_id, "order_id": order_id, **extra}
    async with Client(server) as client:
        result = await client.call_tool(name, arguments)

    if result.is_error:
        raise RuntimeError("Refund tool failed. Check the database before retrying.")
    text = next(block.text for block in result.content if isinstance(block, TextContent))
    return json.loads(text)


async def run_refund_agent(query: str, customer_id: str, history=None):
    drafts = []

    @tool(return_direct=True)
    async def check_refund_eligibility(order_id: str) -> str:
        """Check refund eligibility without preparing or submitting anything."""
        result = await call_refund_tool("check_refund_eligibility", customer_id, order_id)
        return result["message"]

    @tool(return_direct=True)
    async def prepare_refund_request(order_id: str, reason: str) -> str:
        """Check eligibility and prepare one explicit request for customer confirmation."""
        order_id = order_id.strip().upper()
        reason = reason.strip()
        if not reason:
            return "What is the reason for your refund request?"
        result = await call_refund_tool("check_refund_eligibility", customer_id, order_id)
        if result.get("eligible") is not True:
            return result["message"]

        drafts.append({"order_id": order_id, "reason": reason})
        return f"Submit a refund request for {order_id!r}, reason {reason!r}? Type YES or NO."

    agent = create_agent(
        model=llm,
        tools=[check_refund_eligibility, prepare_refund_request],
        system_prompt=SYSTEM_PROMPT,
        checkpointer=False,
    )
    messages = list(history or [])
    messages.append({"role": "user", "content": query})
    response = await agent.ainvoke({"messages": messages}, config={"recursion_limit": 15})
    output = response["messages"]
    # Multiple tool results make the intended order ambiguous.
    if sum(message.type == "tool" for message in output) > 1:
        return "Please ask about one order at a time.", None
    return output[-1].text, drafts[0] if drafts else None


async def submit_refund(customer_id: str, draft: dict) -> str:
    result = await call_refund_tool(
        "create_refund_request", customer_id, draft["order_id"], reason=draft["reason"]
    )
    if not result["created"]:
        return result["message"]
    refund = result["refund"]
    return (
        f"Refund #{refund['refund_id']} for {refund['order_id']} "
        f"is {refund['refund_status']}. Awaiting staff review."
    )

async def main():
    # Standalone demo. The normal multi-turn CLI runs via python -m workflow.
    answer, draft = await run_refund_agent(input("Customer: "), "C001")
    print("Refund Agent:", answer)
    if draft:
        if input("Customer: ").strip() == "YES":
            print(await submit_refund("C001", draft))
        else:
            print("Cancelled. No new refund request was submitted.")


if __name__ == "__main__":
    asyncio.run(main())
