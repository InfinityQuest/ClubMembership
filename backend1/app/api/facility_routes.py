from typing import Annotated
from fastapi import APIRouter, Depends
from sqlmodel import Session
from app.core.database import get_session
from app.core.security import get_current_admin
from app.models.admin_user import AdminUser
from app.schemas.facility import FacilityCreate, FacilityAccessCreate
from app.services.member_service import create_facility, add_facility_access

router = APIRouter(prefix="/facilities", tags=["Facilities"])

SessionDep = Annotated[Session, Depends(get_session)]
AdminDep = Annotated[AdminUser, Depends(get_current_admin)]

@router.post("/")
def create_facility_route(payload: FacilityCreate, session: SessionDep, current_admin: AdminDep):
    return create_facility(session, payload)

@router.post("/access")
def add_facility_access_route(payload: FacilityAccessCreate, session: SessionDep, current_admin: AdminDep):
    return add_facility_access(session, payload)