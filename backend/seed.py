from datetime import date

from sqlalchemy import select

from app.database import Base, SessionLocal, engine
from app.models import Todo, Transaction, User
from app.security import hash_password


def seed() -> None:
    Base.metadata.create_all(bind=engine)
    with SessionLocal() as db:
        accounts = (("alya", "TabungKu123!"), ("bima", "TabungKu123!"))
        for username, password in accounts:
            user = db.scalar(select(User).where(User.username == username))
            if user is None:
                user = User(username=username, password_hash=hash_password(password))
                db.add(user)
                db.flush()
                db.add_all(
                    [
                        Todo(
                            user_id=user.id,
                            title="Catat pengeluaran minggu ini",
                            description="Periksa kembali pengeluaran harian.",
                            due_date=date(2027, 1, 15),
                            completed=False,
                        ),
                        Transaction(
                            user_id=user.id,
                            title="Uang saku",
                            amount=500_000,
                            type="pemasukan",
                            category="Uang saku",
                            date=date(2027, 1, 1),
                        ),
                    ]
                )
        db.commit()
    print("Seed selesai. Akun uji: alya dan bima (password: TabungKu123!).")


if __name__ == "__main__":
    seed()