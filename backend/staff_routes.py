"""Local staff API. All four routes use the same server-side access check."""
import os
from datetime import datetime
from decimal import Decimal
from secrets import compare_digest
from typing import Annotated, Literal

from fastapi import APIRouter, Depends, HTTPException, Path, Response
from fastapi.security import APIKeyHeader
from psycopg import Error as DatabaseError
from pydantic import BaseModel, ConfigDict

from database import operations

staff_key = APIKeyHeader(name="X-Staff-Key", scheme_name="StaffKey", auto_error=False)


def require_staff(response: Response, key: str | None = Depends(staff_key)):
    expected = os.getenv("RESOLVEAI_STAFF_KEY", "").strip()
    if not expected:
        raise HTTPException(503, "Staff access is not configured.")
    if not key or not compare_digest(key.encode(), expected.encode()):
        raise HTTPException(401, "Invalid or missing staff key.", headers={"WWW-Authenticate": "APIKey"})
    response.headers["Cache-Control"] = "no-store"


router = APIRouter(prefix="/staff", tags=["Staff"], dependencies=[Depends(require_staff)])
RecordID = Annotated[int, Path(gt=0, le=2147483647)]


class ReviewRequest(BaseModel):
    model_config = ConfigDict(extra="forbid")
    action: Literal["approve", "reject", "complete"]


class RefundItem(BaseModel):
    refund_id: int
    order_id: str
    customer_id: str
    product_name: str
    amount: Decimal
    reason: str
    refund_status: Literal["PENDING", "APPROVED"]


class RefundResult(BaseModel):
    refund_id: int
    order_id: str
    refund_status: Literal["APPROVED", "REJECTED", "COMPLETED"]
    reviewed_at: datetime | None


class TicketItem(BaseModel):
    ticket_id: int
    customer_id: str
    reason: str
    conversation_summary: str
    recent_messages: list[dict[str, str]]
    ticket_status: Literal["OPEN"]
    created_at: datetime


class TicketResult(BaseModel):
    ticket_id: int
    ticket_status: Literal["RESOLVED"]
    resolved_at: datetime


def run_db(operation, *args):
    try:
        result = operation(*args)
    except DatabaseError:
        raise HTTPException(503, "Database error. Refresh the queue before retrying.") from None
    # A guarded UPDATE returns None for a missing row or an invalid transition.
    if result is None:
        raise HTTPException(409, "Record missing or action no longer allowed. Refresh the queue.")
    return result


@router.get("/refunds")
def refund_queue() -> list[RefundItem]:
    return run_db(operations.list_refunds)


@router.post("/refunds/{refund_id}/review")
def review_refund(refund_id: RecordID, body: ReviewRequest) -> RefundResult:
    """Approve or reject a pending refund. Complete records a simulated payout."""
    return run_db(operations.review_refund, refund_id, body.action)


@router.get("/tickets")
def ticket_inbox() -> list[TicketItem]:
    return run_db(operations.list_support_tickets)


@router.post("/tickets/{ticket_id}/resolve")
def resolve_ticket(ticket_id: RecordID) -> TicketResult:
    return run_db(operations.resolve_support_ticket, ticket_id)
