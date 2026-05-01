from typing import Annotated
from fastapi import APIRouter, Depends
from sqlmodel import Session
from app.core.database import get_session
from app.core.security import get_current_admin
from app.models.admin_user import AdminUser
from app.schemas.qr import QRGenerateRequest
from app.services.qr_service import generate_qr_for_person, lookup_by_qr_token

router = APIRouter(prefix="/qr", tags=["QR"])

SessionDep = Annotated[Session, Depends(get_session)]
AdminDep = Annotated[AdminUser, Depends(get_current_admin)]

@router.post("/generate")
def generate_qr(payload: QRGenerateRequest, session: SessionDep, current_admin: AdminDep):
    return generate_qr_for_person(session, payload.person_id)

@router.get("/lookup/{token}")
def lookup_member_by_qr(token: str, session: SessionDep, current_admin: AdminDep):
    return lookup_by_qr_token(session, token)