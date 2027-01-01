"""ResolveAI customer API. Run locally with one Uvicorn worker."""
import logging
from dataclasses import dataclass
from secrets import token_urlsafe
from uuid import UUID, uuid4

from fastapi import FastAPI, HTTPException, Request, Response
from pydantic import BaseModel, ConfigDict, Field

from workflow import chat
from staff_routes import router as staff_router

app = FastAPI(title="ResolveAI", version="0.1.0")
app.include_router(staff_router)
DEMO_CUSTOMER = "C001"
COOKIE = "resolveai_session"


class ChatRequest(BaseModel):
    model_config = ConfigDict(
        extra="forbid", str_strip_whitespace=True,
        json_schema_extra={"examples": [{"message": "Track ORD1003"}]},
    )
    message: str = Field(min_length=1)
    conversation_id: UUID | None = None
    confirmation_id: UUID | None = None


class ChatResponse(BaseModel):
    conversation_id: UUID
    intent: str
    answer: str
    awaiting_confirmation: bool
    confirmation_id: UUID | None
    ticket_id: int | None


@dataclass
class Session:
    conversation_id: UUID | None = None
    confirmation_id: UUID | None = None
    busy: bool = False


# One active chat per browser. LangGraph still owns the history and refund draft.
sessions: dict[str, Session] = {}


@app.post("/chat")
async def send_message(body: ChatRequest, request: Request, response: Response) -> ChatResponse:
    """Omit conversation_id for a new chat. Send the current confirmation_id with YES."""
    if body.message.lower() in {"/new", "/exit"}:
        raise HTTPException(422, "CLI command. Omit conversation_id to start a new chat.")

    token = request.cookies.get(COOKIE, "")
    session = sessions.get(token)
    if session is None:
        token = token_urlsafe(32)
        session = Session()

    if body.conversation_id and body.conversation_id != session.conversation_id:
        raise HTTPException(404, "Chat not found in this session. Start a new chat.")
    if session.busy:
        raise HTTPException(409, "Wait for the previous reply.")

    # A delayed click on an old YES button must never approve a newer draft.
    if body.message == "YES" or body.confirmation_id is not None:
        pending = session.confirmation_id if body.conversation_id else None
        if pending is None or body.confirmation_id != pending:
            raise HTTPException(409, "Missing or stale confirmation. Check the latest draft.")

    conversation_id = body.conversation_id or uuid4()
    session.busy = True
    try:
        result = await chat(body.message, DEMO_CUSTOMER, conversation_id)
    except Exception as error:
        logging.error("Chat request failed (%s)", type(error).__name__)
        if body.message == "YES":
            session.confirmation_id = None
            raise HTTPException(502, "Refund outcome unknown. Check its status before retrying.") from None
        raise HTTPException(502, "Unable to process this message. Please try again.") from None
    finally:
        session.busy = False

    paused = bool(result.get("__interrupt__"))
    session.conversation_id = conversation_id
    session.confirmation_id = uuid4() if paused else None
    sessions[token] = session
    response.set_cookie(COOKIE, token, httponly=True, samesite="strict", path="/")
    response.headers["Cache-Control"] = "no-store"

    return ChatResponse(
        conversation_id=conversation_id,
        intent=result["intent"],
        answer=result["answer"],
        awaiting_confirmation=paused,
        confirmation_id=session.confirmation_id,
        ticket_id=result.get("ticket_id"),
    )
