from datetime import date
from typing import Optional
from pydantic import BaseModel

class FacilityCreate(BaseModel):
    name: str

class FacilityAccessCreate(BaseModel):
    membership_id: int
    facility_id: int
    is_active: bool = True
    valid_from: date
    valid_upto: Optional[date] = None