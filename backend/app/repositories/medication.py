from sqlalchemy import case, insert, or_, select, update
from sqlalchemy.orm import Session

from app.models.medication import Medication


class MedicationRepository:
    def __init__(self, db: Session) -> None:
        self.db = db

    def search(self, term: str, limit: int = 20) -> list[Medication]:
        pattern = f"%{term}%"
        active_first = case((Medication.registration_status == "Ativo", 0), else_=1)
        query = (
            select(Medication)
            .where(
                or_(
                    Medication.name.ilike(pattern),
                    Medication.active_ingredient.ilike(pattern),
                )
            )
            .order_by(active_first, Medication.name)
            .limit(limit)
        )
        return list(self.db.scalars(query))

    def get_by_registration(self, registration_number: str) -> Medication | None:
        return self.db.get(Medication, registration_number)

    def upsert_many(self, rows: list[dict]) -> tuple[int, int]:
        existing = set(self.db.scalars(select(Medication.registration_number)))
        new_rows = [r for r in rows if r["registration_number"] not in existing]
        changed_rows = [r for r in rows if r["registration_number"] in existing]
        if new_rows:
            self.db.execute(insert(Medication), new_rows)
        if changed_rows:
            self.db.execute(update(Medication), changed_rows)
        self.db.commit()
        return len(new_rows), len(changed_rows)
