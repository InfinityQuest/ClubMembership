from datetime import datetime
from sqlmodel import Session, select, or_
from fastapi import HTTPException
from app.models.person import Person
from app.models.membership import Membership, DependentLink
from app.models.facility import Facility, FacilityAccess
from app.models.qr_card import QRCard
from app.utils.helpers import calculate_age

def create_person(session: Session, payload):
    person = Person(**payload.model_dump())
    session.add(person)
    session.commit()
    session.refresh(person)
    return person

def create_membership(session: Session, payload):
    person = session.get(Person, payload.person_id)
    if not person:
        raise HTTPException(status_code=404, detail="Person not found")

    end_date = payload.end_date
    if person.is_employee and payload.status == "Active":
        end_date = None

    membership = Membership(
        person_id=payload.person_id,
        membership_type=payload.membership_type,
        start_date=payload.start_date,
        end_date=end_date,
        status=payload.status,
        remarks=payload.remarks,
    )
    session.add(membership)
    session.commit()
    session.refresh(membership)
    return membership

def add_dependent(session: Session, payload):
    member = session.get(Person, payload.member_person_id)
    dependent = session.get(Person, payload.dependent_person_id)
    if not member or not dependent:
        raise HTTPException(status_code=404, detail="Member or dependent not found")

    link = DependentLink(**payload.model_dump())
    session.add(link)
    session.commit()
    session.refresh(link)
    return link

def create_facility(session: Session, payload):
    facility = Facility(**payload.model_dump())
    session.add(facility)
    session.commit()
    session.refresh(facility)
    return facility

def add_facility_access(session: Session, payload):
    membership = session.get(Membership, payload.membership_id)
    facility = session.get(Facility, payload.facility_id)
    if not membership or not facility:
        raise HTTPException(status_code=404, detail="Membership or facility not found")

    access = FacilityAccess(**payload.model_dump())
    session.add(access)
    session.commit()
    session.refresh(access)
    return access

def get_member_full_profile(session: Session, person_id: int):
    person = session.get(Person, person_id)
    if not person:
        raise HTTPException(status_code=404, detail="Person not found")

    memberships = session.exec(select(Membership).where(Membership.person_id == person_id)).all()
    dependents = session.exec(select(DependentLink).where(DependentLink.member_person_id == person_id)).all()

    dependent_profiles = []
    for dep in dependents:
        dep_person = session.get(Person, dep.dependent_person_id)
        if dep_person:
            dependent_profiles.append({
                "dependent_id": dep_person.id,
                "full_name": dep_person.full_name,
                "relationship_type": dep.relationship_type,
                "age": calculate_age(dep_person.date_of_birth),
                "start_date": str(dep.dependent_start_date),
                "end_date": str(dep.dependent_end_date) if dep.dependent_end_date else None,
            })

    membership_blocks = []
    for m in memberships:
        accesses = session.exec(
            select(FacilityAccess, Facility)
            .join(Facility, Facility.id == FacilityAccess.facility_id)
            .where(FacilityAccess.membership_id == m.id)
        ).all()

        membership_blocks.append({
            "membership_id": m.id,
            "membership_type": m.membership_type,
            "start_date": str(m.start_date),
            "end_date": str(m.end_date) if m.end_date else None,
            "status": m.status,
            "facilities": [
                {
                    "facility_name": facility.name,
                    "is_active": access.is_active,
                    "valid_from": str(access.valid_from),
                    "valid_upto": str(access.valid_upto) if access.valid_upto else None,
                }
                for access, facility in accesses
            ],
        })

    return {
        "person_id": person.id,
        "full_name": person.full_name,
        "age": calculate_age(person.date_of_birth),
        "is_employee": person.is_employee,
        "employee_code": person.employee_code,
        "cc_number": person.cc_number,
        "is_active": person.is_active,
        "memberships": membership_blocks,
        "dependents": dependent_profiles,
    }

def search_members(session: Session, query: str):
    people = session.exec(
        select(Person).where(
            or_(
                Person.employee_code == query,
                Person.cc_number == query,
                Person.full_name.ilike(f"%{query}%")
            )
        )
    ).all()

    dependent_links = session.exec(
        select(DependentLink)
        .join(Person, Person.id == DependentLink.dependent_person_id)
        .where(Person.full_name.ilike(f"%{query}%"))
    ).all()

    member_ids = {d.member_person_id for d in dependent_links}
    owners = session.exec(select(Person).where(Person.id.in_(member_ids))).all() if member_ids else []

    unique = {}
    for p in list(people) + list(owners):
        unique[p.id] = {
            "id": p.id,
            "full_name": p.full_name,
            "employee_code": p.employee_code,
            "cc_number": p.cc_number,
            "is_employee": p.is_employee,
            "is_active": p.is_active,
        }

    return list(unique.values())

def archive_member(session: Session, person_id: int):
    person = session.get(Person, person_id)
    if not person:
        raise HTTPException(status_code=404, detail="Person not found")

    person.is_active = False
    person.archived_at = datetime.utcnow()

    memberships = session.exec(
        select(Membership).where(
            Membership.person_id == person_id,
            Membership.is_active == True
        )
    ).all()

    for membership in memberships:
        membership.is_active = False
        membership.status = "Left"
        membership.archived_at = datetime.utcnow()

    qr_cards = session.exec(
        select(QRCard).where(
            QRCard.person_id == person_id,
            QRCard.is_active == True
        )
    ).all()

    for qr in qr_cards:
        qr.is_active = False
        qr.revoked_at = datetime.utcnow()

    session.add(person)
    session.commit()
    return {"message": "Member archived and QR codes revoked"}