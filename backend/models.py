from sqlalchemy import Column, Integer, String, UniqueConstraint
from pydantic import BaseModel, ConfigDict
from database import Base, UsersBase


# --- MODÈLE UTILISATEUR (stocké dans users.db) ---

class User(UsersBase):
    __tablename__ = "users"

    id = Column(Integer, primary_key=True, index=True)
    prenom = Column(String, default="")
    nom = Column(String, default="")
    username = Column(String, unique=True, index=True)
    hashed_password = Column(String)


# --- MODÈLE CONTACT (stocké dans contacts.db, lié à chaque utilisateur) ---

class Person(Base):
    __tablename__ = "persons"
    __table_args__ = (
        UniqueConstraint("owner_username", "telephone", name="uq_owner_telephone"),
    )

    id = Column(Integer, primary_key=True, index=True)
    owner_username = Column(String, index=True, nullable=False)
    nom = Column(String, index=True)
    prenom = Column(String, index=True)
    telephone = Column(String, index=True)


# --- SCHÉMAS PYDANTIC (validation JSON) ---

class PersonCreate(BaseModel):
    nom: str
    prenom: str
    telephone: str


class PersonResponse(BaseModel):
    id: int
    nom: str
    prenom: str
    telephone: str

    model_config = ConfigDict(from_attributes=True)


class Credentials(BaseModel):
    username: str
    password: str


class UserRegister(BaseModel):
    prenom: str
    nom: str
    username: str
    password: str
