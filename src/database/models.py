###############################################################################
# Database Models (ORM)
# Defines the structure of database tables using SQLAlchemy
###############################################################################

from sqlalchemy import (
    Column, String, DateTime, Boolean, Integer, Text,
    ForeignKey, Index, CheckConstraint
)
from sqlalchemy.dialects.postgresql import UUID
from sqlalchemy.orm import relationship
from sqlalchemy.sql import func
import uuid
from datetime import datetime

from src.database.connection import Base


class ChatSession(Base):
    """
    Chat Session Model
    Represents a user conversation session
    """
    __tablename__ = "chat_sessions"

    # Primary key
    id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    
    # Session token (sent to client)
    session_token = Column(String(255), unique=True, nullable=False, index=True)
    
    # Timestamps
    created_at = Column(DateTime(timezone=True), server_default=func.now())
    updated_at = Column(DateTime(timezone=True), server_default=func.now(), onupdate=func.now())
    
    # Session status
    is_active = Column(Boolean, default=True)
    
    # Optional metadata
    user_agent = Column(Text)
    ip_address = Column(String(45))  # IPv6 compatible

    # Relationships
    messages = relationship("ChatMessage", back_populates="session", cascade="all, delete-orphan")
    feedbacks = relationship("Feedback", back_populates="session", cascade="all, delete-orphan")
    audit_logs = relationship("AuditLog", back_populates="session")

    def __repr__(self):
        return f"<ChatSession(id={self.id}, token={self.session_token})>"


class ChatMessage(Base):
    """
    Chat Message Model
    Stores individual messages in a conversation
    """
    __tablename__ = "chat_messages"

    # Primary key
    id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    
    # Foreign key to session
    session_id = Column(UUID(as_uuid=True), ForeignKey("chat_sessions.id", ondelete="CASCADE"), nullable=False)
    
    # Message content
    role = Column(String(50), nullable=False)  # 'user', 'assistant', 'system'
    content = Column(Text, nullable=False)
    
    # Optional metadata
    intent = Column(String(100))
    confidence = Column(Integer)  # 0-100 percentage
    metadata = Column(String)  # JSON string for additional data
    
    # Timestamp
    created_at = Column(DateTime(timezone=True), server_default=func.now())

    # Relationships
    session = relationship("ChatSession", back_populates="messages")

    # Constraints
    __table_args__ = (
        CheckConstraint("role IN ('user', 'assistant', 'system')", name='check_role'),
        Index('idx_chat_messages_session_id', 'session_id'),
        Index('idx_chat_messages_created_at', 'created_at'),
    )

    def __repr__(self):
        return f"<ChatMessage(id={self.id}, role={self.role})>"


class AuditLog(Base):
    """
    Audit Log Model
    Tracks all system events for compliance and debugging
    """
    __tablename__ = "audit_logs"

    # Primary key
    id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    
    # Event details
    event_type = Column(String(100), nullable=False, index=True)
    
    # Optional session reference
    session_id = Column(UUID(as_uuid=True), ForeignKey("chat_sessions.id", ondelete="SET NULL"))
    
    # Event data
    user_input = Column(Text)
    ai_response = Column(Text)
    metadata = Column(String)  # JSON string
    
    # Request metadata
    ip_address = Column(String(45))
    user_agent = Column(Text)
    
    # Timestamp
    created_at = Column(DateTime(timezone=True), server_default=func.now())

    # Relationships
    session = relationship("ChatSession", back_populates="audit_logs")

    def __repr__(self):
        return f"<AuditLog(id={self.id}, event_type={self.event_type})>"


class Feedback(Base):
    """
    Feedback Model
    Stores user feedback for model improvement
    """
    __tablename__ = "feedback"

    # Primary key
    id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    
    # Foreign keys
    session_id = Column(UUID(as_uuid=True), ForeignKey("chat_sessions.id", ondelete="CASCADE"), nullable=False)
    message_id = Column(UUID(as_uuid=True), ForeignKey("chat_messages.id", ondelete="CASCADE"))
    
    # Feedback data
    rating = Column(Integer)  # 1-5 stars
    feedback_text = Column(Text)
    
    # Timestamp
    created_at = Column(DateTime(timezone=True), server_default=func.now())

    # Relationships
    session = relationship("ChatSession", back_populates="feedbacks")

    # Constraints
    __table_args__ = (
        CheckConstraint("rating >= 1 AND rating <= 5", name='check_rating'),
    )

    def __repr__(self):
        return f"<Feedback(id={self.id}, rating={self.rating})>"
