from typing import Annotated
from fastapi import APIRouter, Depends, Query
from sqlmodel import Session
from app.core.database import get_session
from app.core.security import get_current_admin
from app.models.admin_user import AdminUser
from app.schemas.person import PersonCreate
from app.schemas.membership import MembershipCreate, DependentCreate
from app.services.member_service import (
    create_person,
    create_membership,
    add_dependent,
    get_member_full_profile,
    search_members,
    archive_member,
)

router = APIRouter(prefix="/members", tags=["Members"])

SessionDep = Annotated[Session, Depends(get_session)]
AdminDep = Annotated[AdminUser, Depends(get_current_admin)]

@router.post("/")
def create_person_route(payload: PersonCreate, session: SessionDep, current_admin: AdminDep):
    return create_person(session, payload)

@router.post("/membership")
def create_membership_route(payload: MembershipCreate, session: SessionDep, current_admin: AdminDep):
    return create_membership(session, payload)

@router.post("/dependents")
def add_dependent_route(payload: DependentCreate, session: SessionDep, current_admin: AdminDep):
    return add_dependent(session, payload)

@router.get("/search")
def search_member_route(q: str = Query(..., min_length=1), session: SessionDep = None, current_admin: AdminDep = None):
    return search_members(session, q)

@router.get("/{person_id}")
def get_member_route(person_id: int, session: SessionDep, current_admin: AdminDep):
    return get_member_full_profile(session, person_id)

@router.post("/{person_id}/archive")
def archive_member_route(person_id: int, session: SessionDep, current_admin: AdminDep):
    return archive_member(session, person_id)