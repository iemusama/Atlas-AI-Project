###############################################################################
# Database Connection Module
# Handles PostgreSQL/SQLite connection using SQLAlchemy
###############################################################################

import os
from sqlalchemy import create_engine
from sqlalchemy.ext.declarative import declarative_base
from sqlalchemy.orm import sessionmaker, Session
from contextlib import contextmanager
from typing import Generator

# Get database URL from environment
DATABASE_URL = os.getenv(
    "DATABASE_URL",
    "sqlite:///./atlas_ai_dev.db"  # Default to SQLite for development
)

# Create SQLAlchemy engine
# For PostgreSQL: postgresql://user:password@host:port/dbname
# For SQLite: sqlite:///path/to/database.db
engine = create_engine(
    DATABASE_URL,
    pool_pre_ping=True,  # Verify connections before using them
    pool_recycle=3600,   # Recycle connections after 1 hour
    echo=False           # Set to True for SQL debugging
)

# Create session factory
SessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine)

# Base class for ORM models
Base = declarative_base()


def init_db():
    """
    Initialize database tables.
    Creates all tables defined in models.
    """
    from src.database.models import Base
    Base.metadata.create_all(bind=engine)


def get_db_session() -> Generator[Session, None, None]:
    """
    Get a database session.
    Use as context manager or dependency injection.
    
    Example:
        with get_db_session() as db:
            # Use db session
            pass
    """
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()


@contextmanager
def get_db_context() -> Generator[Session, None, None]:
    """
    Context manager for database sessions.
    Automatically handles commit/rollback.
    
    Example:
        with get_db_context() as db:
            user = db.query(User).first()
            db.add(new_user)
            # Auto-commits on success, rolls back on error
    """
    db = SessionLocal()
    try:
        yield db
        db.commit()
    except Exception:
        db.rollback()
        raise
    finally:
        db.close()
