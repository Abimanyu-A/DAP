from fastapi import APIRouter, UploadFile, File, Depends
import pandas as pd
from sqlalchemy.orm import Session
from uuid import uuid4

from app.services.pii_detector import detect_pii
from app.core.database import SessionLocal
from app.models.dataset import Dataset
from app.models.pii_column import PIIColumn

router = APIRouter()


# Database dependency
def get_db():
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()


# =========================
# Upload Dataset API
# =========================
@router.post("/datasets/upload")
async def upload_dataset(
    file: UploadFile = File(...),
    db: Session = Depends(get_db)
):

    # Read CSV file
    df = pd.read_csv(file.file)

    # Dataset information
    row_count = len(df)
    column_count = len(df.columns)
    dataset_id = str(uuid4())

    # Save dataset metadata
    dataset = Dataset(
        id=dataset_id,
        name=file.filename,
        original_filename=file.filename,
        row_count=row_count,
        column_count=column_count
    )

    db.add(dataset)
    db.commit()

    # Schema detection
    schema = []
    for col in df.columns:
        schema.append({
            "column_name": col,
            "type": str(df[col].dtype)
        })

    # Preview rows
    preview_rows = df.head(5).to_dict(orient="records")

    # PII detection
    pii_columns = []

    for column in df.columns:
        sample_values = df[column].dropna().astype(str).head(5)

        for value in sample_values:
            pii_type = detect_pii(value)

            if pii_type:

                # Save PII column to database
                pii_record = PIIColumn(
                    dataset_id=dataset_id,
                    column_name=column,
                    pii_type=pii_type
                )

                db.add(pii_record)

                pii_columns.append({
                    "column_name": column,
                    "pii_type": pii_type
                })

                break

    db.commit()

    # API response
    return {
        "dataset_name": file.filename,
        "row_count": row_count,
        "column_count": column_count,
        "schema": schema,
        "preview_rows": preview_rows,
        "pii_columns": pii_columns
    }


# =========================
# Get All Datasets
# =========================
@router.get("/datasets")
def get_datasets(db: Session = Depends(get_db)):

    datasets = db.query(Dataset).all()

    result = []

    for d in datasets:
        result.append({
            "dataset_id": d.id,
            "name": d.name,
            "row_count": d.row_count,
            "column_count": d.column_count
        })

    return result


# =========================
# Get PII for a Dataset
# =========================
@router.get("/datasets/{dataset_id}/pii")
def get_dataset_pii(dataset_id: str, db: Session = Depends(get_db)):

    pii_records = db.query(PIIColumn).filter(
        PIIColumn.dataset_id == dataset_id
    ).all()

    result = []

    for r in pii_records:
        result.append({
            "column_name": r.column_name,
            "pii_type": r.pii_type
        })

    return result