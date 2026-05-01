from fastapi import FastAPI
from app.core.database import create_db_and_tables
from app.api.auth_routes import router as auth_router
from app.api.member_routes import router as member_router
from app.api.facility_routes import router as facility_router
from app.api.qr_routes import router as qr_router

app = FastAPI(title="Club Membership API", version="1.0.0")

@app.on_event("startup")
def on_startup():
    create_db_and_tables()

app.include_router(auth_router)
app.include_router(member_router)
app.include_router(facility_router)
app.include_router(qr_router)

@app.get("/")
def root():
    return {"message": "Club Membership API is running"}