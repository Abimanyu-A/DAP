from sqlalchemy import Column, String, Integer
from app.core.database import Base

class Dataset(Base):
    __tablename__ = "datasets"

    id = Column(String, primary_key=True)
    name = Column(String)
    original_filename = Column(String)
    row_count = Column(Integer)
    column_count = Column(Integer)
