from datetime import date, datetime
from typing import Optional
from sqlmodel import SQLModel, Field

class Membership(SQLModel, table=True):
    id: Optional[int] = Field(default=None, primary_key=True)
    person_id: int = Field(foreign_key="person.id", index=True)
    membership_type: str = Field(index=True)
    start_date: date
    end_date: Optional[date] = None
    status: str = Field(default="Active", index=True)
    remarks: Optional[str] = None
    is_active: bool = Field(default=True, index=True)
    archived_at: Optional[datetime] = None

class DependentLink(SQLModel, table=True):
    id: Optional[int] = Field(default=None, primary_key=True)
    member_person_id: int = Field(foreign_key="person.id", index=True)
    dependent_person_id: int = Field(foreign_key="person.id", index=True)
    relationship_type: str
    dependent_start_date: date
    dependent_end_date: Optional[date] = None