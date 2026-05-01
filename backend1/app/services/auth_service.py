from sqlmodel import Session, select
from fastapi import HTTPException
from app.models.admin_user import AdminUser
from app.core.security import get_password_hash

def register_admin(session: Session, username: str, full_name: str, email: str | None, password: str):
    existing = session.exec(select(AdminUser).where(AdminUser.username == username)).first()
    if existing:
        raise HTTPException(status_code=400, detail="Username already exists")

    admin = AdminUser(
        username=username,
        full_name=full_name,
        email=email,
        hashed_password=get_password_hash(password),
        is_active=True,
        is_superuser=False,
    )
    session.add(admin)
    session.commit()
    session.refresh(admin)
    return admin