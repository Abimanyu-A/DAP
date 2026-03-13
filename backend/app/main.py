from fastapi import FastAPI
from app.api.dataset_api import router as dataset_router
from app.core.database import Base, engine
from app.models import dataset, user, pii_column, report

app = FastAPI()

Base.metadata.create_all(bind=engine)

app.include_router(dataset_router)

@app.get("/")
def home():
    return {"message": "DAP Backend Running"}
