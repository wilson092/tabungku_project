from datetime import date

import jwt
from fastapi import Depends, FastAPI, HTTPException, status
from fastapi.security import OAuth2PasswordBearer, OAuth2PasswordRequestForm
from jwt.exceptions import InvalidTokenError
from sqlalchemy import select
from sqlalchemy.orm import Session

from .database import Base, engine, get_db
from .models import Todo, Transaction, User
from .schemas import (
    TodoCreate,
    TodoRead,
    TodoUpdate,
    TransactionCreate,
    TransactionRead,
    TransactionUpdate,
    UserRead,
)
from .security import ALGORITHM, create_access_token, get_secret_key, verify_password

Base.metadata.create_all(bind=engine)
app = FastAPI(title="TabungKu API", version="1.0.0", description="API TabungKu untuk autentikasi, to-do, dan transaksi.")
oauth2_scheme = OAuth2PasswordBearer(tokenUrl="/auth/login")


def current_user(token: str = Depends(oauth2_scheme), db: Session = Depends(get_db)) -> User:
    unauthorized = HTTPException(
        status_code=status.HTTP_401_UNAUTHORIZED,
        detail="Token tidak valid atau sudah kedaluwarsa.",
        headers={"WWW-Authenticate": "Bearer"},
    )
    try:
        payload = jwt.decode(token, get_secret_key(), algorithms=[ALGORITHM])
        username = payload.get("sub")
        if not isinstance(username, str):
            raise unauthorized
    except (InvalidTokenError, RuntimeError):
        raise unauthorized
    user = db.scalar(select(User).where(User.username == username))
    if user is None:
        raise unauthorized
    return user


@app.post("/auth/login", tags=["auth"])
def login(form_data: OAuth2PasswordRequestForm = Depends(), db: Session = Depends(get_db)):
    user = db.scalar(select(User).where(User.username == form_data.username))
    if user is None or not verify_password(form_data.password, user.password_hash):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Username atau password salah.",
            headers={"WWW-Authenticate": "Bearer"},
        )
    return {"access_token": create_access_token(user.username), "token_type": "bearer"}


@app.get("/auth/me", response_model=UserRead, tags=["auth"])
def read_me(user: User = Depends(current_user)):
    return user


@app.get("/todos", response_model=list[TodoRead], tags=["todos"])
def list_todos(db: Session = Depends(get_db), user: User = Depends(current_user)):
    return db.scalars(select(Todo).where(Todo.user_id == user.id).order_by(Todo.id)).all()


@app.post("/todos", response_model=TodoRead, status_code=status.HTTP_201_CREATED, tags=["todos"])
def create_todo(payload: TodoCreate, db: Session = Depends(get_db), user: User = Depends(current_user)):
    todo = Todo(user_id=user.id, **payload.model_dump())
    db.add(todo)
    db.commit()
    db.refresh(todo)
    return todo


@app.put("/todos/{todo_id}", response_model=TodoRead, tags=["todos"])
def update_todo(
    todo_id: int, payload: TodoUpdate, db: Session = Depends(get_db), user: User = Depends(current_user)
):
    todo = db.scalar(select(Todo).where(Todo.id == todo_id, Todo.user_id == user.id))
    if todo is None:
        raise HTTPException(status_code=404, detail="Data tidak ditemukan.")
    for field, value in payload.model_dump().items():
        setattr(todo, field, value)
    db.commit()
    db.refresh(todo)
    return todo


@app.get("/transactions", response_model=list[TransactionRead], tags=["transactions"])
def list_transactions(db: Session = Depends(get_db), user: User = Depends(current_user)):
    return db.scalars(
        select(Transaction).where(Transaction.user_id == user.id).order_by(Transaction.date.desc(), Transaction.id.desc())
    ).all()


@app.post(
    "/transactions", response_model=TransactionRead, status_code=status.HTTP_201_CREATED, tags=["transactions"]
)
def create_transaction(
    payload: TransactionCreate, db: Session = Depends(get_db), user: User = Depends(current_user)
):
    transaction = Transaction(user_id=user.id, **payload.model_dump())
    db.add(transaction)
    db.commit()
    db.refresh(transaction)
    return transaction


@app.put("/transactions/{transaction_id}", response_model=TransactionRead, tags=["transactions"])
def update_transaction(
    transaction_id: int,
    payload: TransactionUpdate,
    db: Session = Depends(get_db),
    user: User = Depends(current_user),
):
    transaction = db.scalar(
        select(Transaction).where(Transaction.id == transaction_id, Transaction.user_id == user.id)
    )
    if transaction is None:
        raise HTTPException(status_code=404, detail="Data tidak ditemukan.")
    for field, value in payload.model_dump().items():
        setattr(transaction, field, value)
    db.commit()
    db.refresh(transaction)
    return transaction