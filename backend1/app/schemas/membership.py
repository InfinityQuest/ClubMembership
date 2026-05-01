from datetime import date
from typing import Optional
from pydantic import BaseModel

class MembershipCreate(BaseModel):
    person_id: int
    membership_type: str
    start_date: date
    end_date: Optional[date] = None
    status: str = "Active"
    remarks: Optional[str] = None

class DependentCreate(BaseModel):
    member_person_id: int
    dependent_person_id: int
    relationship_type: str
    dependent_start_date: date
    dependent_end_date: Optional[date] = None