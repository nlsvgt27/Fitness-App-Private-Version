from fastapi import APIRouter, Depends, UploadFile, File, status

from app.core.security import require_api_key
from app.services.media_service import media_service

router = APIRouter(prefix="/media", tags=["media"], dependencies=[Depends(require_api_key)])


@router.post("/upload", status_code=status.HTTP_201_CREATED)
async def upload_video(file: UploadFile = File(...)):
    return await media_service.save_video(file)


@router.delete("/{filename}", status_code=status.HTTP_204_NO_CONTENT)
async def delete_video(filename: str):
    media_service.delete_video(filename)
    return None
