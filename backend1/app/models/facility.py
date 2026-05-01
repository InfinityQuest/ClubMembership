from datetime import date
from typing import Optional
from sqlmodel import SQLModel, Field

class Facility(SQLModel, table=True):
    id: Optional[int] = Field(default=None, primary_key=True)
    name: str = Field(unique=True, index=True)

class FacilityAccess(SQLModel, table=True):
    id: Optional[int] = Field(default=None, primary_key=True)
    membership_id: int = Field(foreign_key="membership.id", index=True)
    facility_id: int = Field(foreign_key="facility.id", index=True)
    is_active: bool = Field(default=True, index=True)
    valid_from: date
    valid_upto: Optional[date] = None