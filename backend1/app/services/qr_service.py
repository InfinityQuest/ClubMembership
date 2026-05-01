import uuid
import qrcode
from fastapi import HTTPException
from sqlmodel import Session, select
from app.core.config import QR_DIR
from app.models.qr_card import QRCard
from app.models.person import Person
from app.services.member_service import get_member_full_profile

def generate_qr_for_person(session: Session, person_id: int):
    person = session.get(Person, person_id)
    if not person:
        raise HTTPException(status_code=404, detail="Person not found")

    token = str(uuid.uuid4())
    qr_data = f"MEMBER_TOKEN:{token}"
    img = qrcode.make(qr_data)

    file_path = QR_DIR / f"member_{person_id}_{token[:8]}.png"
    img.save(file_path)

    qr = QRCard(
        person_id=person_id,
        qr_token=token,
        qr_image_path=str(file_path),
        is_active=True
    )
    session.add(qr)
    session.commit()
    session.refresh(qr)

    return {
        "person_id": person_id,
        "qr_token": token,
        "qr_image_path": str(file_path)
    }

def lookup_by_qr_token(session: Session, token: str):
    qr = session.exec(
        select(QRCard).where(QRCard.qr_token == token, QRCard.is_active == True)
    ).first()

    if not qr:
        raise HTTPException(status_code=404, detail="Invalid or revoked QR token")

    return get_member_full_profile(session, qr.person_id)