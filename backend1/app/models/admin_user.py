from typing import Optional
from sqlmodel import SQLModel, Field

class AdminUser(SQLModel, table=True):
    id: Optional[int] = Field(default=None, primary_key=True)
    username: str = Field(index=True, unique=True)
    full_name: str
    email: Optional[str] = None
    hashed_password: str
    is_active: bool = True
    is_superuser: bool = False