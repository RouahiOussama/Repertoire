import os
from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker, declarative_base

# Base de données dédiée aux contacts
CONTACTS_DB_FILE = os.path.join(os.path.dirname(__file__), "contacts.db")
URL = f"sqlite:///{CONTACTS_DB_FILE}"

engine = create_engine(
    URL, connect_args={"check_same_thread": False}
)
SessionLocal = sessionmaker(
    autocommit=False, autoflush=False, bind=engine
)
Base = declarative_base()

# Base de données dédiée aux utilisateurs
USERS_DB_FILE = os.path.join(os.path.dirname(__file__), "users.db")
USERS_URL = f"sqlite:///{USERS_DB_FILE}"

users_engine = create_engine(
    USERS_URL, connect_args={"check_same_thread": False}
)
UsersSessionLocal = sessionmaker(
    autocommit=False, autoflush=False, bind=users_engine
)
UsersBase = declarative_base()


def get_db():
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()


def get_users_db():
    db = UsersSessionLocal()
    try:
        yield db
    finally:
        db.close()
