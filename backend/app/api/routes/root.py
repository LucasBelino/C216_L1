from fastapi import APIRouter

router = APIRouter(tags=["Root"])


@router.get("/")
def root():
    return {"message": "API da Farmacinha funcionando!"}
