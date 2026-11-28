import os
import bcrypt
import jwt
from datetime import datetime, timedelta, timezone

SECRET = os.environ.get("JWT_SECRET", "mon_repertoire_jwt_secret_key_2026")


def hacher(mdp: str) -> bytes:
    return bcrypt.hashpw(mdp.encode("utf-8"), bcrypt.gensalt())


def verifier(mdp: str, h: bytes) -> bool:
    return bcrypt.checkpw(mdp.encode("utf-8"), h)


def creer_jeton(user: str) -> str:
    exp = datetime.now(timezone.utc) + timedelta(hours=1)
    return jwt.encode({"sub": user, "exp": exp}, SECRET, algorithm="HS256")
