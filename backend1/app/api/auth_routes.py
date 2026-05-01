from typing import Annotated
from fastapi import APIRouter, Depends, HTTPException, status
from fastapi.security import OAuth2PasswordRequestForm
from sqlmodel import Session
from app.core.database import get_session
from app.core.security import authenticate_admin, create_access_token, get_current_admin
from app.models.admin_user import AdminUser
from app.schemas.auth import AdminCreate, Token
from app.services.auth_service import register_admin

router = APIRouter(prefix="/auth", tags=["Auth"])

SessionDep = Annotated[Session, Depends(get_session)]
AdminDep = Annotated[AdminUser, Depends(get_current_admin)]

@router.post("/register")
def register_admin_route(payload: AdminCreate, session: SessionDep):
    return register_admin(session, payload.username, payload.full_name, payload.email, payload.password)

@router.post("/token", response_model=Token)
def login_for_access_token(
    form_data: Annotated[OAuth2PasswordRequestForm, Depends()],
    session: SessionDep
):
    admin = authenticate_admin(session, form_data.username, form_data.password)
    if not admin:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Incorrect username or password",
            headers={"WWW-Authenticate": "Bearer"},
        )
    access_token = create_access_token(data={"sub": admin.username})
    return {"access_token": access_token, "token_type": "bearer"}

@router.get("/me")
def read_me(current_admin: AdminDep):
    return current_admin