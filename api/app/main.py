from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from sqlalchemy.orm import Session

from app.core.config import settings
from app.core.logging import setup_logging
from app.core.exceptions import register_exception_handlers
from app.core.database import SessionLocal, engine, Base
from app.api.v1 import api_router
from app.models.user import User
from app.core.security import hash_password

setup_logging()

app = FastAPI(
    title=settings.APP_NAME,
    openapi_url=f"{settings.API_V1_STR}/openapi.json",
)

# Set CORS middleware
if settings.BACKEND_CORS_ORIGINS:
    app.add_middleware(
        CORSMiddleware,
        allow_origins=[str(origin) for origin in settings.BACKEND_CORS_ORIGINS],
        allow_credentials=True,
        allow_methods=["*"],
        allow_headers=["*"],
    )

# Register exceptions
register_exception_handlers(app)

# Include API Router
app.include_router(api_router, prefix=settings.API_V1_STR)

@app.on_event("startup")
def on_startup():
    # Automatically create tables for ease of testing / local SQLite dev
    Base.metadata.create_all(bind=engine)
    
    # Initialize default Super Admin user if none exists
    db = SessionLocal()
    try:
        admin = db.query(User).filter(User.role == "super_admin").first()
        if not admin:
            admin_user = User(
                email="admin@epr.com",
                hashed_password=hash_password("admin123"),
                full_name="System Super Admin",
                role="super_admin",
                is_active=True,
            )
            db.add(admin_user)
            db.commit()
            print("Default super_admin created: admin@epr.com / admin123")
    finally:
        db.close()

@app.get("/")
def read_root():
    return {"message": "Welcome to EPR API Platform", "docs": "/docs"}
