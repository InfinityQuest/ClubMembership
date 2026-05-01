from datetime import date, datetime
from typing import Optional
from sqlmodel import SQLModel, Field

class Person(SQLModel, table=True):
    id: Optional[int] = Field(default=None, primary_key=True)
    full_name: str = Field(index=True)
    date_of_birth: Optional[date] = None
    is_employee: bool = Field(default=False, index=True)
    employee_code: Optional[str] = Field(default=None, index=True, unique=True)
    cc_number: Optional[str] = Field(default=None, index=True)
    mobile_no: Optional[str] = None
    email: Optional[str] = None
    is_active: bool = Field(default=True, index=True)
    archived_at: Optional[datetime] = None