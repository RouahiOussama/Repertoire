from pydantic import BaseModel
from typing import Optional

# --- SCHÉMAS UTILISATEUR & AUTHENTIFICATION ---
class UserRegister(BaseModel):
    prenom: str
    nom: str
    email: str
    password: str

class UserLogin(BaseModel):
    email: str
    password: str

class TokenResponse(BaseModel):
    access_token: str
    token_type: str
    user: dict

# --- SCHÉMAS CONTACT ---
class ContactBase(BaseModel):
    prenom: str
    nom: str
    telephone: str
    email: Optional[str] = None

class ContactCreate(ContactBase):
    pass

class ContactUpdate(ContactBase):
    pass

class ContactResponse(ContactBase):
    id: int
