from typing import List

from fastapi import APIRouter, Depends, status

from app.api.deps import get_workout_service
from app.core.security import require_api_key
from app.models.workout import WorkoutCreate, WorkoutResponse, WorkoutUpdate
from app.services.workout_service import WorkoutService

router = APIRouter(prefix="/workouts", tags=["workouts"], dependencies=[Depends(require_api_key)])


@router.get("", response_model=List[WorkoutResponse])
async def list_workouts(service: WorkoutService = Depends(get_workout_service)):
    return await service.list_workouts()


@router.post("", response_model=WorkoutResponse, status_code=status.HTTP_201_CREATED)
async def create_workout(data: WorkoutCreate, service: WorkoutService = Depends(get_workout_service)):
    return await service.create_workout(data)


@router.get("/{workout_id}", response_model=WorkoutResponse)
async def get_workout(workout_id: str, service: WorkoutService = Depends(get_workout_service)):
    return await service.get_workout(workout_id)


@router.put("/{workout_id}", response_model=WorkoutResponse)
async def update_workout(
    workout_id: str, data: WorkoutUpdate, service: WorkoutService = Depends(get_workout_service)
):
    return await service.update_workout(workout_id, data)


@router.delete("/{workout_id}", status_code=status.HTTP_204_NO_CONTENT)
async def delete_workout(workout_id: str, service: WorkoutService = Depends(get_workout_service)):
    await service.delete_workout(workout_id)
    return None
