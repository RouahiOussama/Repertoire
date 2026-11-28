import os
import sqlite3
from typing import List
import jwt
from fastapi import FastAPI, HTTPException, Depends
from fastapi.middleware.cors import CORSMiddleware
from fastapi.security import HTTPBearer
from sqlalchemy.orm import Session

from database import (
    Base,
    UsersBase,
    engine,
    users_engine,
    SessionLocal,
    UsersSessionLocal,
    CONTACTS_DB_FILE,
    get_db,
    get_users_db,
)
from models import Person, User, PersonCreate, PersonResponse, Credentials, UserRegister
from security import SECRET, hacher, verifier, creer_jeton

app = FastAPI(title="Contact API")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],  # à restreindre en production
    allow_methods=["*"],
    allow_headers=["*"],
)

bearer = HTTPBearer()


def utilisateur(cred=Depends(bearer)) -> str:
    try:
        data = jwt.decode(cred.credentials, SECRET, algorithms=["HS256"])
    except jwt.PyJWTError:
        raise HTTPException(status_code=401, detail="Jeton invalide")
    return data["sub"]


def _migrate_contacts_schema_if_needed() -> None:
    if not os.path.exists(CONTACTS_DB_FILE):
        return
    conn = sqlite3.connect(CONTACTS_DB_FILE)
    try:
        tables = {
            r[0]
            for r in conn.execute(
                "SELECT name FROM sqlite_master WHERE type='table'"
            ).fetchall()
        }

        # Si l'ancienne table users était dans contacts.db, la copier vers users.db
        if "users" in tables:
            old_users = conn.execute(
                "SELECT prenom, nom, username, hashed_password FROM users"
            ).fetchall()
            udb = UsersSessionLocal()
            try:
                for prenom, nom, uname, hpwd in old_users:
                    if udb.query(User).filter(User.username == uname).first() is None:
                        udb.add(User(
                            prenom=prenom,
                            nom=nom,
                            username=uname,
                            hashed_password=hpwd,
                        ))
                        udb.flush()
                udb.commit()
            finally:
                udb.close()
            conn.execute("DROP TABLE IF EXISTS users")
            conn.commit()

        # Si la table persons existe sans la colonne owner_username, migrer le schéma
        if "persons" in tables:
            cols = {r[1] for r in conn.execute("PRAGMA table_info(persons)").fetchall()}
            if "owner_username" not in cols:
                old_rows = conn.execute(
                    "SELECT id, nom, prenom, telephone FROM persons"
                ).fetchall()
                conn.execute("DROP TABLE persons")
                conn.commit()
                Base.metadata.create_all(bind=engine)
                for _, nom, prenom, tel in old_rows:
                    conn.execute(
                        "INSERT OR IGNORE INTO persons (owner_username, nom, prenom, telephone) VALUES (?, ?, ?, ?)",
                        ("admin@email.com", nom, prenom, tel),
                    )
                conn.commit()
    finally:
        conn.close()


def init_db() -> None:
    UsersBase.metadata.create_all(bind=users_engine)
    _migrate_contacts_schema_if_needed()
    Base.metadata.create_all(bind=engine)

    # 1. Initialisation de la base utilisateurs (users.db)
    udb = UsersSessionLocal()
    try:
        if udb.query(User).filter(User.username == "admin@email.com").first() is None:
            udb.add(User(
                prenom="Admin",
                nom="User",
                username="admin@email.com",
                hashed_password=hacher("password123").decode("utf-8"),
            ))
        udb.commit()
    finally:
        udb.close()

    # 2. Initialisation de la base contacts (contacts.db) pour admin@email.com
    db = SessionLocal()
    try:
        if db.query(Person).count() == 0:
            db.add_all([
                Person(
                    owner_username="admin@email.com",
                    nom="Trabelsi",
                    prenom="Sami",
                    telephone="98 123 456",
                ),
                Person(
                    owner_username="admin@email.com",
                    nom="Gharbi",
                    prenom="Leila",
                    telephone="22 456 789",
                ),
                Person(
                    owner_username="admin@email.com",
                    nom="Mejri",
                    prenom="Youssef",
                    telephone="55 987 654",
                ),
            ])
        db.commit()
    finally:
        db.close()


@app.on_event("startup")
def on_startup():
    init_db()


@app.get("/")
def root():
    return {"message": "Contact API en ligne", "docs": "/docs"}


# --- AUTHENTIFICATION JWT (users.db) ---

@app.post("/register", status_code=201)
def register(u: UserRegister, db: Session = Depends(get_users_db)):
    username = u.username.strip().lower()
    if db.query(User).filter(User.username == username).first():
        raise HTTPException(status_code=400, detail="Cet email est déjà utilisé")
    db_user = User(
        prenom=u.prenom.strip(),
        nom=u.nom.strip(),
        username=username,
        hashed_password=hacher(u.password).decode("utf-8"),
    )
    db.add(db_user)
    db.commit()
    return {"message": "Compte créé avec succès"}


@app.post("/login")
def login(d: Credentials, db: Session = Depends(get_users_db)):
    user = db.query(User).filter(User.username == d.username.strip().lower()).first()
    if user is None or not verifier(d.password, user.hashed_password.encode("utf-8")):
        raise HTTPException(status_code=401, detail="Identifiants invalides")
    return {"token": creer_jeton(user.username)}


# --- ENDPOINTS REST /personnes (contacts.db, filtrés par utilisateur connecté) ---

@app.post("/personnes", response_model=PersonResponse)
def create_person(
    person: PersonCreate,
    user: str = Depends(utilisateur),
    db: Session = Depends(get_db),
):
    existe = db.query(Person).filter(
        Person.owner_username == user,
        Person.telephone == person.telephone,
    ).first()
    if existe:
        raise HTTPException(
            status_code=400,
            detail="Ce numéro de téléphone existe déjà",
        )
    db_person = Person(owner_username=user, **person.model_dump())
    db.add(db_person)
    db.commit()
    db.refresh(db_person)
    return db_person


@app.get("/personnes", response_model=List[PersonResponse])
def get_persons(
    user: str = Depends(utilisateur),
    db: Session = Depends(get_db),
):
    return (
        db.query(Person)
        .filter(Person.owner_username == user)
        .order_by(Person.nom.asc())
        .all()
    )


@app.get("/personnes/{person_id}", response_model=PersonResponse)
def get_person(
    person_id: int,
    user: str = Depends(utilisateur),
    db: Session = Depends(get_db),
):
    person = db.query(Person).filter(
        Person.id == person_id,
        Person.owner_username == user,
    ).first()
    if person is None:
        raise HTTPException(status_code=404, detail="Personne non trouvée")
    return person


@app.put("/personnes/{pid}", response_model=PersonResponse)
def update_person(
    pid: int,
    p: PersonCreate,
    user: str = Depends(utilisateur),
    db: Session = Depends(get_db),
):
    c = db.query(Person).filter(
        Person.id == pid,
        Person.owner_username == user,
    ).first()
    if c is None:
        raise HTTPException(status_code=404, detail="Personne non trouvée")
    doublon = db.query(Person).filter(
        Person.owner_username == user,
        Person.telephone == p.telephone,
        Person.id != pid,
    ).first()
    if doublon:
        raise HTTPException(
            status_code=400,
            detail="Ce numéro de téléphone existe déjà",
        )
    c.nom, c.prenom, c.telephone = p.nom, p.prenom, p.telephone
    db.commit()
    db.refresh(c)
    return c


@app.delete("/personnes/{person_id}")
def delete_person(
    person_id: int,
    user: str = Depends(utilisateur),
    db: Session = Depends(get_db),
):
    person = db.query(Person).filter(
        Person.id == person_id,
        Person.owner_username == user,
    ).first()
    if person is None:
        raise HTTPException(status_code=404, detail="Personne non trouvée")
    db.delete(person)
    db.commit()
    return {"message": "Personne supprimée avec succès"}


if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8000)
