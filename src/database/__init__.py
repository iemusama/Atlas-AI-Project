"""
Database module for Atlas AI
Supports PostgreSQL in production, SQLite for development
"""

from src.database.models import db, ChatSession, ChatMessage, AuditLog, Feedback
from src.database.connection import get_db_session, init_db

__all__ = ['db', 'ChatSession', 'ChatMessage', 'AuditLog', 'Feedback', 'get_db_session', 'init_db']
