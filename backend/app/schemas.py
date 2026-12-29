from datetime import date

from pydantic import BaseModel, ConfigDict, Field


class UserRead(BaseModel):
    id: int
    username: str

    model_config = ConfigDict(from_attributes=True)


class TodoCreate(BaseModel):
    title: str = Field(min_length=1, max_length=200)
    description: str = ""
    due_date: date | None = None
    completed: bool = False


class TodoUpdate(BaseModel):
    title: str = Field(min_length=1, max_length=200)
    description: str = ""
    due_date: date | None = None
    completed: bool = False


class TodoRead(TodoCreate):
    id: int

    model_config = ConfigDict(from_attributes=True)


class TransactionCreate(BaseModel):
    title: str = Field(min_length=1, max_length=200)
    amount: int = Field(gt=0)
    type: str = Field(pattern="^(pemasukan|pengeluaran)$")
    category: str = Field(min_length=1, max_length=100)
    date: date


class TransactionUpdate(TransactionCreate):
    pass


class TransactionRead(TransactionCreate):
    id: int

    model_config = ConfigDict(from_attributes=True)