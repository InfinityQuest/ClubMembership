from datetime import date
from typing import Optional
from pydantic import BaseModel, EmailStr, field_validator

class PersonCreate(BaseModel):
    full_name: str
    date_of_birth: Optional[date] = None
    is_employee: bool = False
    employee_code: Optional[str] = None
    cc_number: Optional[str] = None
    mobile_no: Optional[str] = None
    email: Optional[EmailStr] = None

    @field_validator("employee_code")
    @classmethod
    def validate_employee_code(cls, v):
        if v is None or v == "":
            return None
        if not (v.isdigit() and 6 <= len(v) <= 8):
            raise ValueError("employee_code must be 6 to 8 digits")
        return v

    @field_validator("cc_number")
    @classmethod
    def validate_cc_number(cls, v):
        if v is None or v == "":
            return None
        if not (v.isdigit() and len(v) == 4):
            raise ValueError("cc_number must be 4 digits")
        return v