from datetime import date, timedelta
import os

import pytest
from fastapi.testclient import TestClient
from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker
from sqlalchemy.pool import StaticPool

from app.database import Base, get_db
from app.main import app
from app.models import Todo, User
from app.security import create_access_token, hash_password


@pytest.fixture
def client(monkeypatch):
    monkeypatch.setenv("SECRET_KEY", "test-secret-key-that-is-long-enough")
    monkeypatch.setenv("ACCESS_TOKEN_EXPIRE_MINUTES", "60")
    from app import security

    monkeypatch.setattr(security, "get_secret_key", lambda: os.environ["SECRET_KEY"])
    engine = create_engine(
        "sqlite://", connect_args={"check_same_thread": False}, poolclass=StaticPool
    )
    Base.metadata.create_all(engine)
    TestingSession = sessionmaker(bind=engine, autoflush=False, autocommit=False)

    def override_get_db():
        db = TestingSession()
        try:
            yield db
        finally:
            db.close()

    app.dependency_overrides[get_db] = override_get_db
    with TestingSession() as db:
        alya = User(username="alya", password_hash=hash_password("sandi-alya"))
        bima = User(username="bima", password_hash=hash_password("sandi-bima"))
        db.add_all([alya, bima])
        db.flush()
        db.add(
            Todo(
                user_id=alya.id,
                title="Milik Alya",
                description="",
                due_date=date(2027, 1, 1),
                completed=False,
            )
        )
        db.commit()
    with TestClient(app) as test_client:
        yield test_client
    app.dependency_overrides.clear()
    Base.metadata.drop_all(engine)
    engine.dispose()


def token_for(client, username="alya", password="sandi-alya"):
    response = client.post("/auth/login", data={"username": username, "password": password})
    return response.json()["access_token"]


def test_login_returns_bearer_token_and_me(client):
    response = client.post("/auth/login", data={"username": "alya", "password": "sandi-alya"})
    assert response.status_code == 200
    assert response.json()["token_type"] == "bearer"
    me = client.get("/auth/me", headers={"Authorization": f"Bearer {response.json()['access_token']}"})
    assert me.status_code == 200
    assert me.json() == {"id": 1, "username": "alya"}


def test_login_rejects_wrong_password(client):
    response = client.post("/auth/login", data={"username": "alya", "password": "salah"})
    assert response.status_code == 401


def test_expired_token_is_rejected(client):
    expired = create_access_token("alya", expires_delta=timedelta(seconds=-1))
    response = client.get("/auth/me", headers={"Authorization": f"Bearer {expired}"})
    assert response.status_code == 401


def test_users_only_see_and_edit_their_own_data(client):
    alya_token = token_for(client)
    bima_token = token_for(client, "bima", "sandi-bima")
    alya_headers = {"Authorization": f"Bearer {alya_token}"}
    bima_headers = {"Authorization": f"Bearer {bima_token}"}

    assert [todo["title"] for todo in client.get("/todos", headers=bima_headers).json()] == []
    created = client.post(
        "/todos",
        headers=bima_headers,
        json={"title": "Tugas Bima", "description": "", "due_date": None, "completed": False},
    )
    assert created.status_code == 201
    assert created.json()["title"] == "Tugas Bima"
    assert client.put(
        f"/todos/{created.json()['id']}",
        headers=alya_headers,
        json={"title": "Diubah Alya", "description": "", "due_date": None, "completed": False},
    ).status_code == 404

    transaction = client.post(
        "/transactions",
        headers=bima_headers,
        json={
            "title": "Belanja",
            "amount": 12_000,
            "type": "pengeluaran",
            "category": "Makanan",
            "date": "2027-01-02",
        },
    )
    assert transaction.status_code == 201
    assert client.get("/transactions", headers=alya_headers).json() == []
    assert client.put(
        f"/transactions/{transaction.json()['id']}",
        headers=alya_headers,
        json={
            "title": "Akses silang",
            "amount": 100,
            "type": "pemasukan",
            "category": "Lainnya",
            "date": "2027-01-02",
        },
    ).status_code == 404


def test_todo_and_transaction_create_list_update(client):
    token = token_for(client)
    headers = {"Authorization": f"Bearer {token}"}
    todo_payload = {
        "title": "Tes tugas",
        "description": "sebelum ubah",
        "due_date": "2027-02-01",
        "completed": False,
    }
    created_todo = client.post("/todos", headers=headers, json=todo_payload)
    assert created_todo.status_code == 201
    todo_id = created_todo.json()["id"]
    assert created_todo.json()["due_date"] == "2027-02-01"
    updated_todo = client.put(
        f"/todos/{todo_id}",
        headers=headers,
        json={**todo_payload, "title": "Tugas diubah", "completed": True},
    )
    assert updated_todo.status_code == 200
    assert updated_todo.json()["title"] == "Tugas diubah"
    assert updated_todo.json()["completed"] is True
    assert any(item["id"] == todo_id for item in client.get("/todos", headers=headers).json())

    transaction_payload = {
        "title": "Tes transaksi",
        "amount": 25000,
        "type": "pemasukan",
        "category": "Tes",
        "date": "2027-02-02",
    }
    created = client.post("/transactions", headers=headers, json=transaction_payload)
    assert created.status_code == 201
    transaction_id = created.json()["id"]
    updated = client.put(
        f"/transactions/{transaction_id}",
        headers=headers,
        json={**transaction_payload, "title": "Transaksi diubah", "amount": 99999},
    )
    assert updated.status_code == 200
    assert updated.json()["amount"] == 99999
    assert any(item["id"] == transaction_id for item in client.get("/transactions", headers=headers).json())


@pytest.mark.parametrize(
    "path,payload",
    [
        ("/todos", {"title": "", "description": "", "due_date": None, "completed": False}),
        ("/transactions", {"title": "X", "amount": 0, "type": "pemasukan", "category": "X", "date": "2027-01-01"}),
        ("/transactions", {"title": "X", "amount": 1, "type": "lainnya", "category": "X", "date": "2027-01-01"}),
    ],
)
def test_invalid_payloads_return_422(client, path, payload):
    token = token_for(client)
    response = client.post(path, headers={"Authorization": f"Bearer {token}"}, json=payload)
    assert response.status_code == 422
    assert isinstance(response.json()["detail"], list)


def test_missing_and_malformed_tokens_are_rejected(client):
    assert client.get("/auth/me").status_code == 401
    assert client.get("/todos", headers={"Authorization": "Bearer not-a-jwt"}).status_code == 401