from pydantic import BaseModel

class QRGenerateRequest(BaseModel):
    person_id: int