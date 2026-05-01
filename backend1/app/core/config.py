import os
from pathlib import Path

BASE_DIR = Path(__file__).resolve().parent.parent.parent
QR_DIR = BASE_DIR / "qrcodes"
QR_DIR.mkdir(parents=True, exist_ok=True)

DATABASE_URL = os.getenv(
    "DATABASE_URL",
    "postgresql+psycopg://postgres:postgres@localhost:5432/club_membership",
)
SECRET_KEY = os.getenv("SECRET_KEY", "replace-this-with-a-long-random-secret")
ALGORITHM = os.getenv("ALGORITHM", "HS256")
ACCESS_TOKEN_EXPIRE_MINUTES = int(os.getenv("ACCESS_TOKEN_EXPIRE_MINUTES", "60"))