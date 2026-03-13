from sqlalchemy import Column, String
from uuid import uuid4
from app.core.database import Base


class PIIColumn(Base):
    __tablename__ = "pii_columns"

    id = Column(String, primary_key=True, default=lambda: str(uuid4()))
    dataset_id = Column(String)
    column_name = Column(String)
    pii_type = Column(String)