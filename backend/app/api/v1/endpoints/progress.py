from typing import List, Optional

from fastapi import APIRouter, Depends, Query, status

from app.api.deps import get_progress_service
from app.core.security import require_api_key
from app.models.progress import (
    ProgressCreate,
    ProgressResponse,
    ProgressStats,
    ProgressUpdate,
)
from app.services.progress_service import ProgressService

router = APIRouter(prefix="/progress", tags=["progress"], dependencies=[Depends(require_api_key)])


@router.get("", response_model=List[ProgressResponse])
async def list_progress(
    workout_id: Optional[str] = Query(default=None),
    limit: int = Query(default=30, ge=1, le=500),
    service: ProgressService = Depends(get_progress_service),
):
    return await service.list_progress(workout_id=workout_id, limit=limit)


@router.post("", response_model=ProgressResponse, status_code=status.HTTP_201_CREATED)
async def create_progress(
    data: ProgressCreate, service: ProgressService = Depends(get_progress_service)
):
    return await service.create_entry(data)


@router.get("/stats", response_model=ProgressStats)
async def get_stats(service: ProgressService = Depends(get_progress_service)):
    return await service.compute_stats()


@router.get("/{progress_id}", response_model=ProgressResponse)
async def get_entry(progress_id: str, service: ProgressService = Depends(get_progress_service)):
    return await service.get_entry(progress_id)


@router.put("/{progress_id}", response_model=ProgressResponse)
async def update_entry(
    progress_id: str,
    data: ProgressUpdate,
    service: ProgressService = Depends(get_progress_service),
):
    return await service.update_entry(progress_id, data)


@router.delete("/{progress_id}", status_code=status.HTTP_204_NO_CONTENT)
async def delete_entry(
    progress_id: str, service: ProgressService = Depends(get_progress_service)
):
    await service.delete_entry(progress_id)
    return None
