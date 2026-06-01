from typing import List, Optional

from fastapi import APIRouter, Depends, Query, status

from app.api.deps import get_exercise_service
from app.core.security import require_api_key
from app.models.common import MuscleGroup
from app.models.exercise import ExerciseCreate, ExerciseResponse, ExerciseUpdate
from app.services.exercise_service import ExerciseService

router = APIRouter(prefix="/exercises", tags=["exercises"], dependencies=[Depends(require_api_key)])


@router.get("", response_model=List[ExerciseResponse])
async def list_exercises(
    muscle_group: Optional[MuscleGroup] = Query(default=None),
    service: ExerciseService = Depends(get_exercise_service),
):
    return await service.list_exercises(muscle_group=muscle_group)


@router.post("", response_model=ExerciseResponse, status_code=status.HTTP_201_CREATED)
async def create_exercise(
    data: ExerciseCreate, service: ExerciseService = Depends(get_exercise_service)
):
    return await service.create_exercise(data)


@router.get("/{exercise_id}", response_model=ExerciseResponse)
async def get_exercise(
    exercise_id: str, service: ExerciseService = Depends(get_exercise_service)
):
    return await service.get_exercise(exercise_id)


@router.put("/{exercise_id}", response_model=ExerciseResponse)
async def update_exercise(
    exercise_id: str,
    data: ExerciseUpdate,
    service: ExerciseService = Depends(get_exercise_service),
):
    return await service.update_exercise(exercise_id, data)


@router.delete("/{exercise_id}", status_code=status.HTTP_204_NO_CONTENT)
async def delete_exercise(
    exercise_id: str, service: ExerciseService = Depends(get_exercise_service)
):
    await service.delete_exercise(exercise_id)
    return None
