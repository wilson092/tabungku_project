import base64
import hashlib
import hmac
import os
from datetime import datetime, timedelta, timezone

import jwt

ALGORITHM = "HS256"
PBKDF2_ITERATIONS = 310_000


def get_secret_key() -> str:
    key = os.getenv("SECRET_KEY")
    if not key:
        raise RuntimeError("SECRET_KEY wajib diatur melalui file .env atau environment.")
    return key


def get_access_token_expire_minutes() -> int:
    value = int(os.getenv("ACCESS_TOKEN_EXPIRE_MINUTES", "60"))
    if value <= 0:
        raise RuntimeError("ACCESS_TOKEN_EXPIRE_MINUTES harus lebih besar dari 0.")
    return value


def hash_password(password: str) -> str:
    salt = os.urandom(16)
    digest = hashlib.pbkdf2_hmac("sha256", password.encode(), salt, PBKDF2_ITERATIONS)
    return f"pbkdf2_sha256${PBKDF2_ITERATIONS}${base64.b64encode(salt).decode()}${base64.b64encode(digest).decode()}"


def verify_password(password: str, encoded: str) -> bool:
    try:
        algorithm, iterations, salt_b64, digest_b64 = encoded.split("$")
        if algorithm != "pbkdf2_sha256":
            return False
        salt = base64.b64decode(salt_b64)
        expected = base64.b64decode(digest_b64)
        actual = hashlib.pbkdf2_hmac("sha256", password.encode(), salt, int(iterations))
        return hmac.compare_digest(actual, expected)
    except (ValueError, TypeError):
        return False


def create_access_token(subject: str, expires_delta: timedelta | None = None) -> str:
    now = datetime.now(timezone.utc)
    expires = now + (expires_delta or timedelta(minutes=get_access_token_expire_minutes()))
    return jwt.encode({"sub": subject, "iat": now, "exp": expires}, get_secret_key(), algorithm=ALGORITHM)