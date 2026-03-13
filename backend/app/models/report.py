from sqlalchemy import Column, String
from app.core.database import Base


class Report(Base):
    __tablename__ = "reports"

    id = Column(String, primary_key=True)
    dataset_id = Column(String)
    report_path = Column(String)