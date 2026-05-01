from datetime import datetime
from typing import Optional
from sqlmodel import SQLModel, Field

class QRCard(SQLModel, table=True):
    id: Optional[int] = Field(default=None, primary_key=True)
    person_id: int = Field(foreign_key="person.id", index=True)
    qr_token: str = Field(unique=True, index=True)
    qr_image_path: Optional[str] = None
    is_active: bool = Field(default=True, index=True)
    revoked_at: Optional[datetime] = None
    created_at: datetime = Field(default_factory=datetime.utcnow)